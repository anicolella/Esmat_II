# Camada de dados do relatório: lê a base estruturada e os resultados dos modelos e define
# formatadores, rótulos, o tema gráfico e as funções de tabela. Nenhum número do texto é digitado
# à mão: tudo vem daqui ou dos chunks do .qmd.
#
# Pré-requisitos (da raiz do repositório):
#   Rscript wiki/anotacao/scripts/estruturar_base.R wiki/anotacao/dados/cjpg_20261101_20261130
#   Rscript wiki/anotacao/scripts/modelar_desclassificacao.R wiki/anotacao/dados/cjpg_20261101_20261130

suppressMessages({
  library(tidyverse)
  library(knitr)
  library(kableExtra)
  library(scales)
})

PASTA <- "../dados/cjpg_20261101_20261130"
julgados <- readRDS(file.path(PASTA, "base", "julgados.rds"))
res <- readRDS(file.path(PASTA, "modelos", "resultados.rds"))

# ── formatadores (pt-BR) ────────────────────────────────────────────────────────────────────────
fmt_n <- function(x) format(round(x), big.mark = ".", decimal.mark = ",", scientific = FALSE, trim = TRUE)
fmt_pct <- function(x, d = 1) paste0(formatC(100 * x, format = "f", digits = d, decimal.mark = ","), "%")
fmt_d <- function(x, d = 2) formatC(x, format = "f", digits = d, decimal.mark = ",", big.mark = ".")
fmt_ic <- function(a, b, d = 2) paste0(fmt_d(a, d), " a ", fmt_d(b, d))
fmt_usd <- function(x) paste0("US$ ", fmt_d(x, 2))

# ── cores ───────────────────────────────────────────────────────────────────────────────────────
# identidade do relatório
PETROLEO <- "#0F3B57"; AMBAR <- "#D98E04"; CINZA_TEXTO <- "#52514e"; GRADE <- "#e3e2de"
# séries (slots 1 a 3 da paleta categórica validada, superfície clara) e neutro
AZUL <- "#257de0"; LARANJA <- "#f47230"; VERDE_AGUA <- "#00b894"; NEUTRO <- "#9a9893"
COR_DESFECHO <- c("Condenação por tráfico" = AZUL, "Desclassificação para o art. 28" = LARANJA,
                  "Absolvição" = VERDE_AGUA, "Outro" = NEUTRO)
COR_MODELO <- c("Regressão logística" = AZUL, "LightGBM" = LARANJA)
ROT_MODELO <- c(logistica = "Regressão logística", lightgbm = "LightGBM")

tema_rel <- theme_minimal(base_size = 10, base_family = "DejaVu Sans") +
  theme(panel.grid.minor = element_blank(),
        panel.grid.major = element_line(color = GRADE, linewidth = 0.3),
        plot.title = element_text(face = "bold", size = 11, color = "#191919"),
        plot.subtitle = element_text(color = CINZA_TEXTO),
        plot.caption = element_text(color = CINZA_TEXTO, hjust = 0, size = 8),
        axis.text = element_text(color = CINZA_TEXTO), axis.title = element_text(color = CINZA_TEXTO),
        legend.position = "bottom", legend.title = element_blank(),
        strip.text = element_text(hjust = 0, face = "bold", color = "#191919"))
theme_set(tema_rel)

# ── tabelas: kableExtra no PDF, flextable no Word ──────────────────────────────────────────────
eh_pdf <- knitr::is_latex_output()
tab <- function(d, align = NULL, caption = NULL, fonte = 9, larguras = NULL, longa = FALSE) {
  if (!eh_pdf) {
    ft <- flextable::flextable(as.data.frame(d))
    ft <- flextable::theme_booktabs(ft)
    ft <- flextable::bg(ft, bg = PETROLEO, part = "header")
    ft <- flextable::color(ft, color = "white", part = "header")
    ft <- flextable::bold(ft, part = "header")
    ft <- flextable::font(ft, fontname = "DejaVu Sans", part = "all")
    ft <- flextable::fontsize(ft, size = min(fonte, 9), part = "all")
    ft <- flextable::autofit(ft)
    ft <- flextable::set_table_properties(ft, layout = "autofit", width = 1)
    if (!is.null(caption)) {
      ft <- flextable::add_header_lines(ft, values = caption)
      ft <- flextable::bg(ft, i = 1, bg = "white", part = "header")
      ft <- flextable::color(ft, i = 1, color = PETROLEO, part = "header")
      ft <- flextable::align(ft, i = 1, align = "left", part = "header")
      ft <- flextable::fontsize(ft, i = 1, size = 10, part = "header")
    }
    return(ft)
  }
  k <- kable(d, format = "latex", booktabs = TRUE, linesep = "", escape = TRUE, align = align,
             caption = caption, longtable = longa)
  k <- kable_styling(k, latex_options = c(if (!longa) "hold_position", if (longa) "repeat_header"),
                     font_size = fonte)
  for (i in seq_along(larguras)) if (!is.na(larguras[i])) k <- column_spec(k, i, width = larguras[i])
  k
}
mostrar <- function(x) if (eh_pdf) cat(x) else cat(flextable::flextable_to_rmd(x, print = FALSE))

# ── conjuntos ───────────────────────────────────────────────────────────────────────────────────
anotados <- julgados |> filter(situacao_llm == "anotado")
DESFECHOS <- levels(anotados$desfecho)
populacao <- anotados |>
  filter(desfecho %in% c("Condenação por tráfico", "Desclassificação para o art. 28"),
         !is.na(pedido_desclassificacao))
taxa_desc <- mean(populacao$desfecho == "Desclassificação para o art. 28")

n <- list(
  julgados = nrow(julgados),
  processos = n_distinct(julgados$processo),
  sem_texto = sum(julgados$tipo_documento == "sem texto"),
  llm = sum(julgados$vai_para_llm),
  anotados = nrow(anotados),
  comarcas = n_distinct(anotados$comarca),
  populacao = nrow(populacao),
  desc = sum(populacao$desfecho == "Desclassificação para o art. 28"),
  custo = sum(anotados$llm_custo_usd, na.rm = TRUE),
  problemas = sum(anotados$llm_problemas > 0, na.rm = TRUE),
  cortados = sum(anotados$llm_texto_cortado, na.rm = TRUE)
)
periodo <- range(julgados$disponibilizacao, na.rm = TRUE)
modelo_llm <- names(sort(table(anotados$llm_modelo), decreasing = TRUE))[1]

conta_desfecho <- anotados |> count(desfecho) |> mutate(p = n / sum(n))
p_desfecho <- function(x) conta_desfecho$p[conta_desfecho$desfecho == x]
n_desfecho <- function(x) conta_desfecho$n[conta_desfecho$desfecho == x]

# ── resultados dos modelos ──────────────────────────────────────────────────────────────────────
pont <- res$pontual |> mutate(modelo = ROT_MODELO[modelo])
ic <- res$intervalos |> mutate(modelo = ROT_MODELO[modelo])
m_val <- function(mod, met) pont[[met]][pont$modelo == mod]
m_ic <- function(mod, met, d = 2) {
  r <- ic |> filter(modelo == mod, metrica == met)
  fmt_ic(r$inf, r$sup, d)
}
lim <- res$limiares |> mutate(modelo = ROT_MODELO[modelo])
dif <- res$diferencas
rep_resumo <- res$repeticoes |>
  mutate(modelo = ROT_MODELO[modelo]) |>
  group_by(modelo) |>
  summarise(ap_med = median(precisao_media), ap_min = min(precisao_media), ap_max = max(precisao_media),
            auc_med = median(auc_roc), .groups = "drop")
rep_lgb_vence <- res$repeticoes |>
  select(sorteio, modelo, precisao_media) |>
  pivot_wider(names_from = modelo, values_from = precisao_media) |>
  summarise(p = mean(lightgbm > logistica)) |> pull(p)
or <- res$or_tabela
or_de <- function(termo) or |> filter(termo == !!termo)
