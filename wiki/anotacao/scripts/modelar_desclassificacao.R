# O que separa o tráfico do porte? Modelos de classificação da desclassificação para o art. 28.
#
# Uso, da raiz do repositório:
#   Rscript wiki/anotacao/scripts/modelar_desclassificacao.R wiki/anotacao/dados/cjpg_20261101_20261130
#
# Lê base/julgados.rds (gerada por estruturar_base.R) e grava em modelos/:
#   resultados.rds  lista com divisão, ajuste de hiperparâmetros, métricas de teste, coeficientes,
#                   importâncias, valores SHAP e curvas, usada pelo relatório.
#
# Desenho:
#   - população: sentenças anotadas cujo desfecho é condenação por tráfico ou desclassificação
#     para o art. 28; evento = desclassificação (cerca de 5%, classe rara);
#   - preditores: só características do caso narradas na sentença (drogas, quantidades,
#     indícios de comércio, reincidência, flagrante, pedido da defesa, capital). Ficam fora as
#     consequências da decisão (pena, privilégio, prisão na sentença), a menção ao Tema 506
#     (argumento da própria decisão) e a classe processual (reflete a capitulação inicial);
#   - divisão: 75% treino e 25% teste, estratificada pelo desfecho e agrupada por processo;
#   - ajuste: validação cruzada 5 x 3 no treino, agrupada por processo e estratificada, com a
#     precisão média (área sob a curva precisão-sensibilidade) como critério, porque a acurácia e
#     a AUC ROC são pouco exigentes com a classe rara;
#   - desbalanceamento: pesos de classe tratados como hiperparâmetro (sem peso, peso balanceado e,
#     no LightGBM, raiz da razão) e limiar de decisão escolhido nas previsões fora da dobra
#     (máximo F1), em vez do limiar 0,5;
#   - o teste é usado uma única vez, com intervalos bootstrap estratificados;
#   - com poucas desclassificações no teste, a métrica depende do sorteio: os hiperparâmetros
#     escolhidos são reavaliados em 30 divisões repetidas, só para medir essa variabilidade.

suppressMessages({
  library(tidyverse)
  library(glmnet)
  library(lightgbm)
  library(rsample)
  library(yardstick)
})

args <- commandArgs(trailingOnly = TRUE)
pasta <- if (length(args) >= 1) args[1] else "wiki/anotacao/dados/cjpg_20261101_20261130"
saida <- file.path(pasta, "modelos")
dir.create(saida, showWarnings = FALSE)

SEMENTE <- 20261216
N_CONFIG_LGB <- 80
N_BOOT <- 2000
FIOS <- max(1L, parallel::detectCores() - 1L)

# ── dados ───────────────────────────────────────────────────────────────────────────────────────
julgados <- readRDS(file.path(pasta, "base", "julgados.rds"))

d <- julgados |>
  filter(situacao_llm == "anotado",
         desfecho %in% c("Condenação por tráfico", "Desclassificação para o art. 28"),
         !is.na(pedido_desclassificacao)) |>
  mutate(y = factor(if_else(desfecho == "Desclassificação para o art. 28", "desclassificacao", "trafico"),
                    levels = c("desclassificacao", "trafico")))

# quantidades em log10(1 + g); droga ausente vale 0 e droga presente sem peso tem indicador próprio
log_g <- function(g, presente) if_else(presente & !is.na(g), log10(1 + g), 0)

matriz <- function(d) {
  tibble(
    maconha = d$droga_maconha,
    cocaina = d$droga_cocaina,
    crack = d$droga_crack,
    outra_droga = d$droga_outra,
    droga_nao_informada = d$droga_nao_informada,
    log_g_maconha = log_g(d$gramas_maconha, d$droga_maconha),
    log_g_cocaina_crack = log_g(d$gramas_cocaina_crack, d$droga_cocaina | d$droga_crack),
    maconha_sem_peso = d$droga_maconha & is.na(d$gramas_maconha),
    cocaina_crack_sem_peso = (d$droga_cocaina | d$droga_crack) & is.na(d$gramas_cocaina_crack),
    ind_fracionada = d$indicio_fracionada,
    ind_dinheiro = d$indicio_dinheiro,
    ind_petrechos = d$indicio_petrechos,
    ind_local = d$indicio_local,
    ind_denuncia = d$indicio_denuncia,
    reinc_sim = d$reincidencia_antecedentes == "Sim",
    reinc_nao_informado = d$reincidencia_antecedentes == "Não informado",
    flagrante_nao = d$flagrante == "Não",
    flagrante_nao_informado = d$flagrante == "Não informado",
    pedido_defesa = d$pedido_desclassificacao,
    capital = d$comarca == "SÃO PAULO"
  ) |>
    mutate(across(everything(), as.numeric)) |>
    as.matrix()
}

ROTULOS <- c(
  maconha = "Maconha apreendida", cocaina = "Cocaína apreendida", crack = "Crack apreendido",
  outra_droga = "Outra droga apreendida", droga_nao_informada = "Droga não informada",
  log_g_maconha = "Maconha, log10(1 + g)", log_g_cocaina_crack = "Cocaína e crack, log10(1 + g)",
  maconha_sem_peso = "Maconha sem peso informado", cocaina_crack_sem_peso = "Cocaína ou crack sem peso informado",
  ind_fracionada = "Indício: droga fracionada ou embalada", ind_dinheiro = "Indício: dinheiro apreendido",
  ind_petrechos = "Indício: balança ou petrechos", ind_local = "Indício: local conhecido de venda",
  ind_denuncia = "Indício: denúncia ou investigação prévia",
  reinc_sim = "Reincidência ou maus antecedentes", reinc_nao_informado = "Reincidência não informada",
  flagrante_nao = "Sem flagrante", flagrante_nao_informado = "Flagrante não informado",
  pedido_defesa = "Defesa pediu desclassificação", capital = "Comarca da capital")

# ── divisão em treino e teste ───────────────────────────────────────────────────────────────────
set.seed(SEMENTE)
divisao <- group_initial_split(d, group = processo, prop = 0.75, strata = y)
treino <- training(divisao)
teste <- testing(divisao)

set.seed(SEMENTE)
dobras <- group_vfold_cv(treino, group = processo, v = 5, repeats = 3, strata = y)
id_validacao <- map(dobras$splits, \(s) complement(s))   # índices de validação de cada dobra

X_tr <- matriz(treino); y_tr <- as.integer(treino$y == "desclassificacao")
X_te <- matriz(teste);  y_te <- as.integer(teste$y == "desclassificacao")
razao <- sum(y_tr == 0) / sum(y_tr == 1)

cat(sprintf("treino: %d sentenças (%d desclassificações); teste: %d (%d)\n",
            nrow(treino), sum(y_tr), nrow(teste), sum(y_te)))

precisao_media <- function(y, p) {
  average_precision_vec(factor(y, levels = c(1, 0)), p, event_level = "first")
}
pesos_de <- function(y, esquema) {
  if (esquema == "balanceado") if_else(y == 1, razao, 1) else rep(1, length(y))
}

# ── regressão logística penalizada (glmnet) ─────────────────────────────────────────────────────
grade_alfa <- c(0, 0.25, 0.5, 0.75, 1)
esquemas_peso <- c("sem peso", "balanceado")
caminho_lambda <- exp(seq(log(0.2), log(1e-4), length.out = 60))

cv_glmnet <- expand_grid(alfa = grade_alfa, peso = esquemas_peso) |>
  mutate(res = map2(alfa, peso, \(a, w) {
    map_dfr(seq_along(id_validacao), \(k) {
      val <- id_validacao[[k]]
      fit <- glmnet(X_tr[-val, ], y_tr[-val], family = "binomial", alpha = a,
                    lambda = caminho_lambda, weights = pesos_de(y_tr[-val], w))
      p <- predict(fit, X_tr[val, ], type = "response")
      tibble(dobra = k, lambda = fit$lambda, ap = apply(p, 2, \(pp) precisao_media(y_tr[val], pp)))
    })
  })) |>
  unnest(res) |>
  group_by(alfa, peso, lambda) |>
  summarise(ap_media = mean(ap), ap_ep = sd(ap) / sqrt(n()), .groups = "drop")

melhor_glmnet <- cv_glmnet |> slice_max(ap_media, n = 1, with_ties = FALSE)
cat(sprintf("glmnet: alfa %.2f, %s, lambda %.5f, precisão média %.3f\n",
            melhor_glmnet$alfa, melhor_glmnet$peso, melhor_glmnet$lambda, melhor_glmnet$ap_media))

ajusta_glmnet <- function(X, y, cfg) {
  glmnet(X, y, family = "binomial", alpha = cfg$alfa, lambda = caminho_lambda,
         weights = pesos_de(y, cfg$peso))
}

# ── LightGBM ────────────────────────────────────────────────────────────────────────────────────
# feature_pre_filter = FALSE: a grade varia min_data_in_leaf sobre o mesmo Dataset
dados_lgb <- lgb.Dataset(X_tr, label = y_tr, free_raw_data = FALSE, params = list(feature_pre_filter = FALSE))

set.seed(SEMENTE)
grade_lgb <- tibble(
  config = seq_len(N_CONFIG_LGB),
  num_leaves = sample(c(4L, 8L, 15L, 31L), N_CONFIG_LGB, replace = TRUE),
  learning_rate = 10^runif(N_CONFIG_LGB, -2.3, -1),
  min_data_in_leaf = sample(c(5L, 10L, 20L, 40L, 80L), N_CONFIG_LGB, replace = TRUE),
  feature_fraction = runif(N_CONFIG_LGB, 0.5, 1),
  bagging_fraction = runif(N_CONFIG_LGB, 0.6, 1),
  lambda_l2 = 10^runif(N_CONFIG_LGB, -3, 1),
  peso = sample(c("sem peso", "raiz da razão", "balanceado"), N_CONFIG_LGB, replace = TRUE)
)

parametros_lgb <- function(cfg) {
  list(objective = "binary", metric = "average_precision",
       num_leaves = cfg$num_leaves, learning_rate = cfg$learning_rate,
       min_data_in_leaf = cfg$min_data_in_leaf, feature_fraction = cfg$feature_fraction,
       bagging_fraction = cfg$bagging_fraction, bagging_freq = 1L, lambda_l2 = cfg$lambda_l2,
       scale_pos_weight = switch(cfg$peso, "sem peso" = 1, "raiz da razão" = sqrt(razao), "balanceado" = razao),
       num_threads = FIOS, seed = SEMENTE, deterministic = TRUE, force_row_wise = TRUE, verbose = -1L)
}

cv_lgb <- grade_lgb |>
  mutate(res = pmap(grade_lgb, \(...) {
    cfg <- list(...)
    cv <- lgb.cv(params = parametros_lgb(cfg), data = dados_lgb, nrounds = 3000L,
                 folds = id_validacao, early_stopping_rounds = 150L, verbose = -1L, eval_freq = 1000L)
    tibble(rodadas = cv$best_iter, ap_media = cv$best_score)
  })) |>
  unnest(res) |>
  arrange(desc(ap_media))

melhor_lgb <- cv_lgb |> slice(1)
cat(sprintf("LightGBM: %d folhas, taxa %.3f, %s, %d rodadas, precisão média %.3f\n",
            melhor_lgb$num_leaves, melhor_lgb$learning_rate, melhor_lgb$peso,
            melhor_lgb$rodadas, melhor_lgb$ap_media))

ajusta_lgb <- function(X, y, cfg) {
  lgb.train(params = parametros_lgb(cfg), data = lgb.Dataset(X, label = y),
            nrounds = cfg$rodadas, verbose = -1L)
}

# ── previsões fora da dobra (primeira repetição) e escolha do limiar ────────────────────────────
dobras_rep1 <- which(dobras$id == "Repeat1")
oof <- map_dfr(dobras_rep1, \(k) {
  val <- id_validacao[[k]]
  g <- ajusta_glmnet(X_tr[-val, ], y_tr[-val], melhor_glmnet)
  l <- ajusta_lgb(X_tr[-val, ], y_tr[-val], melhor_lgb)
  tibble(linha = val, y = y_tr[val],
         logistica = as.numeric(predict(g, X_tr[val, ], s = melhor_glmnet$lambda, type = "response")),
         lightgbm = predict(l, X_tr[val, ]))
}) |>
  pivot_longer(c(logistica, lightgbm), names_to = "modelo", values_to = "p")

metricas_limiar <- function(y, p, limiar) {
  prev <- p >= limiar
  vp <- sum(prev & y == 1); fp <- sum(prev & y == 0); fn <- sum(!prev & y == 1); vn <- sum(!prev & y == 0)
  sens <- vp / (vp + fn); prec <- if (vp + fp == 0) NA_real_ else vp / (vp + fp)
  tibble(limiar = limiar, sensibilidade = sens, especificidade = vn / (vn + fp), precisao = prec,
         f1 = if (is.na(prec) || prec + sens == 0) 0 else 2 * prec * sens / (prec + sens),
         vp = vp, fp = fp, fn = fn, vn = vn)
}

curva_limiar <- oof |>
  group_by(modelo) |>
  reframe(map_dfr(sort(unique(round(p, 4))), \(t) metricas_limiar(y, p, t)))
limiares <- curva_limiar |> group_by(modelo) |> slice_max(f1, n = 1, with_ties = FALSE) |> ungroup()
print(limiares)

# ── modelos finais no treino inteiro e avaliação única no teste ─────────────────────────────────
final_glmnet <- ajusta_glmnet(X_tr, y_tr, melhor_glmnet)
final_lgb <- ajusta_lgb(X_tr, y_tr, melhor_lgb)

prev_teste <- tibble(
  linha = seq_len(nrow(teste)), y = y_te,
  logistica = as.numeric(predict(final_glmnet, X_te, s = melhor_glmnet$lambda, type = "response")),
  lightgbm = predict(final_lgb, X_te)) |>
  pivot_longer(c(logistica, lightgbm), names_to = "modelo", values_to = "p") |>
  left_join(limiares |> select(modelo, limiar), by = "modelo")

metricas_teste <- function(y, p, limiar) {
  yf <- factor(y, levels = c(1, 0))
  bind_cols(
    tibble(auc_roc = roc_auc_vec(yf, p, event_level = "first"),
           precisao_media = average_precision_vec(yf, p, event_level = "first"),
           brier = mean((p - y)^2)),
    metricas_limiar(y, p, limiar) |> select(sensibilidade, especificidade, precisao, f1))
}

pontual <- prev_teste |>
  group_by(modelo) |>
  reframe(metricas_teste(y, p, first(limiar)))

# bootstrap estratificado e pareado (as mesmas reamostras para os dois modelos)
set.seed(SEMENTE)
pos <- which(y_te == 1); neg <- which(y_te == 0)
largo <- prev_teste |> select(linha, y, modelo, p, limiar) |>
  pivot_wider(names_from = modelo, values_from = c(p, limiar))
boot <- map_dfr(seq_len(N_BOOT), \(b) {
  i <- c(sample(pos, replace = TRUE), sample(neg, replace = TRUE))
  r <- largo[i, ]
  bind_rows(
    metricas_teste(r$y, r$p_logistica, r$limiar_logistica[1]) |> mutate(modelo = "logistica"),
    metricas_teste(r$y, r$p_lightgbm, r$limiar_lightgbm[1]) |> mutate(modelo = "lightgbm")) |>
    mutate(b = b)
})
intervalos <- boot |>
  pivot_longer(-c(modelo, b), names_to = "metrica") |>
  group_by(modelo, metrica) |>
  summarise(inf = quantile(value, 0.025, na.rm = TRUE), sup = quantile(value, 0.975, na.rm = TRUE), .groups = "drop")
diferencas <- boot |>
  select(b, modelo, auc_roc, precisao_media, brier) |>
  pivot_longer(-c(b, modelo), names_to = "metrica") |>
  pivot_wider(names_from = modelo) |>
  mutate(dif = lightgbm - logistica) |>
  group_by(metrica) |>
  summarise(inf = quantile(dif, 0.025), sup = quantile(dif, 0.975), .groups = "drop") |>
  left_join(pontual |> select(modelo, auc_roc, precisao_media, brier) |>
              pivot_longer(-modelo, names_to = "metrica") |>
              pivot_wider(names_from = modelo) |>
              transmute(metrica, dif = lightgbm - logistica), by = "metrica")

# curvas ROC e precisão-sensibilidade no teste
curvas_teste <- prev_teste |>
  group_by(modelo) |>
  reframe(bind_rows(
    roc_curve(tibble(yf = factor(y, levels = c(1, 0)), p = p), yf, p, event_level = "first") |>
      transmute(curva = "roc", x = 1 - specificity, y = sensitivity),
    pr_curve(tibble(yf = factor(y, levels = c(1, 0)), p = p), yf, p, event_level = "first") |>
      transmute(curva = "pr", x = recall, y = precision)))

# calibração no teste, por quintis da probabilidade prevista
calibracao <- prev_teste |>
  group_by(modelo) |>
  mutate(faixa = ntile(p, 5)) |>
  group_by(modelo, faixa) |>
  summarise(prevista = mean(p), observada = mean(y), n = n(), eventos = sum(y), .groups = "drop")

# ── interpretação ───────────────────────────────────────────────────────────────────────────────
# (a) regressão logística sem penalização e sem pesos, no treino: razões de chances
glm_dados <- as_tibble(X_tr) |> mutate(y = y_tr)
glm_or <- glm(y ~ ., data = glm_dados, family = binomial())
or_tabela <- tibble(termo = names(coef(glm_or)), coef = coef(glm_or)) |>
  left_join(as_tibble(confint.default(glm_or), rownames = "termo") |> rename(inf = 2, sup = 3), by = "termo") |>
  left_join(tibble(termo = names(coef(glm_or)), p_valor = summary(glm_or)$coefficients[names(coef(glm_or)), 4]), by = "termo") |>
  filter(termo != "(Intercept)") |>
  mutate(rotulo = ROTULOS[termo], or = exp(coef), or_inf = exp(inf), or_sup = exp(sup))

# (b) coeficientes do glmnet escolhido
coef_glmnet <- as.matrix(coef(final_glmnet, s = melhor_glmnet$lambda)) |>
  as_tibble(rownames = "termo") |> rename(coef = 2) |>
  filter(termo != "(Intercept)") |> mutate(rotulo = ROTULOS[termo])

# (c) LightGBM: ganho e SHAP no teste
importancia <- lgb.importance(final_lgb) |> as_tibble() |> mutate(rotulo = ROTULOS[Feature])
shap <- predict(final_lgb, X_te, type = "contrib")
colnames(shap) <- c(colnames(X_te), "base")
shap_longo <- as_tibble(shap) |>
  mutate(linha = row_number()) |>
  select(-base) |>
  pivot_longer(-linha, names_to = "variavel", values_to = "shap") |>
  left_join(as_tibble(X_te) |> mutate(linha = row_number()) |>
              pivot_longer(-linha, names_to = "variavel", values_to = "valor"), by = c("linha", "variavel")) |>
  mutate(rotulo = ROTULOS[variavel])

# ── variabilidade da divisão: 30 sorteios com os hiperparâmetros escolhidos ─────────────────────
repeticoes <- map_dfr(1:30, \(s) {
  set.seed(SEMENTE + s)
  sp <- group_initial_split(d, group = processo, prop = 0.75, strata = y)
  a <- training(sp); b <- testing(sp)
  Xa <- matriz(a); ya <- as.integer(a$y == "desclassificacao")
  Xb <- matriz(b); yb <- as.integer(b$y == "desclassificacao")
  pg <- as.numeric(predict(ajusta_glmnet(Xa, ya, melhor_glmnet), Xb, s = melhor_glmnet$lambda, type = "response"))
  pl <- predict(ajusta_lgb(Xa, ya, melhor_lgb), Xb)
  yf <- factor(yb, levels = c(1, 0))
  tibble(sorteio = s, eventos_teste = sum(yb),
         modelo = c("logistica", "lightgbm"),
         precisao_media = c(average_precision_vec(yf, pg, event_level = "first"),
                            average_precision_vec(yf, pl, event_level = "first")),
         auc_roc = c(roc_auc_vec(yf, pg, event_level = "first"), roc_auc_vec(yf, pl, event_level = "first")))
})

# ── sensibilidade: sem os indicadores de "não informado" ────────────────────────────────────────
# "Reincidência não informada" e "flagrante não informado" descrevem a redação da sentença, não o
# caso: a sentença que desclassifica raramente discute antecedentes. Os mesmos hiperparâmetros,
# reavaliados só com as características materiais do caso.
redigidas <- c("reinc_nao_informado", "flagrante_nao_informado", "droga_nao_informada",
               "maconha_sem_peso", "cocaina_crack_sem_peso")
manter <- setdiff(colnames(X_tr), redigidas)
avalia_conjunto <- function(cols) {
  cv <- map_dfr(seq_along(id_validacao), \(k) {
    val <- id_validacao[[k]]
    pg <- as.numeric(predict(ajusta_glmnet(X_tr[-val, cols], y_tr[-val], melhor_glmnet), X_tr[val, cols],
                             s = melhor_glmnet$lambda, type = "response"))
    pl <- predict(ajusta_lgb(X_tr[-val, cols], y_tr[-val], melhor_lgb), X_tr[val, cols])
    tibble(modelo = c("logistica", "lightgbm"),
           ap = c(precisao_media(y_tr[val], pg), precisao_media(y_tr[val], pl)))
  }) |> group_by(modelo) |> summarise(ap_cv = mean(ap), ap_cv_ep = sd(ap) / sqrt(n()))
  pg <- as.numeric(predict(ajusta_glmnet(X_tr[, cols], y_tr, melhor_glmnet), X_te[, cols],
                           s = melhor_glmnet$lambda, type = "response"))
  pl <- predict(ajusta_lgb(X_tr[, cols], y_tr, melhor_lgb), X_te[, cols])
  yf <- factor(y_te, levels = c(1, 0))
  cv |> left_join(tibble(modelo = c("logistica", "lightgbm"),
                         ap_teste = c(average_precision_vec(yf, pg, event_level = "first"),
                                      average_precision_vec(yf, pl, event_level = "first")),
                         auc_teste = c(roc_auc_vec(yf, pg, event_level = "first"),
                                       roc_auc_vec(yf, pl, event_level = "first"))), by = "modelo")
}
sensibilidade <- bind_rows(
  avalia_conjunto(colnames(X_tr)) |> mutate(conjunto = "Todos os preditores"),
  avalia_conjunto(manter) |> mutate(conjunto = "Sem indicadores de informação ausente"))
print(sensibilidade)

# ── grava ───────────────────────────────────────────────────────────────────────────────────────
resultados <- list(
  criado_em = Sys.time(), semente = SEMENTE, versoes = list(
    R = as.character(getRversion()), lightgbm = as.character(packageVersion("lightgbm")),
    glmnet = as.character(packageVersion("glmnet")), rsample = as.character(packageVersion("rsample"))),
  n = list(total = nrow(d), treino = nrow(treino), teste = nrow(teste),
           eventos_treino = sum(y_tr), eventos_teste = sum(y_te), razao = razao,
           processos_treino = n_distinct(treino$processo), processos_teste = n_distinct(teste$processo),
           dobras = nrow(dobras)),
  rotulos = ROTULOS,
  cv_glmnet = cv_glmnet, melhor_glmnet = melhor_glmnet,
  cv_lgb = cv_lgb, melhor_lgb = melhor_lgb,
  curva_limiar = curva_limiar, limiares = limiares,
  pontual = pontual, intervalos = intervalos, diferencas = diferencas,
  curvas_teste = curvas_teste, calibracao = calibracao,
  or_tabela = or_tabela, coef_glmnet = coef_glmnet,
  importancia = importancia, shap = shap_longo,
  repeticoes = repeticoes, sensibilidade = sensibilidade, redigidas = redigidas
)
saveRDS(resultados, file.path(saida, "resultados.rds"))
lgb.save(final_lgb, file.path(saida, "lightgbm.txt"))
saveRDS(final_glmnet, file.path(saida, "glmnet.rds"))

print(pontual)
print(diferencas)
cat("gravado em", saida, "\n")
