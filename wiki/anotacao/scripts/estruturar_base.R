#!/usr/bin/env Rscript

# Estrutura a base de julgados para análise: junta os metadados da CJPG
# (baixar_base_cjpg.R) às respostas da LLM (anotar_llm.py), uma linha por
# julgado, com variáveis tipadas e um dicionário.
#
# Uso, a partir da raiz do projeto Esmat_II:
#   Rscript wiki/anotacao/scripts/estruturar_base.R wiki/anotacao/dados/cjpg_20261101_20261130
#
# Saídas em <pasta>/base/ (fora do git):
#   julgados.rds    todos os julgados da busca, com as respostas da LLM (sem o texto)
#   julgados.csv    o mesmo, em CSV (múltipla escolha como colunas 0/1)
#   analises.rds    análise e JSON devolvidos pela LLM, para auditoria
#   dicionario.csv  descrição de cada variável
#   amostra_conferencia.csv  40 julgados sorteados para conferência humana
#
# Leitura na análise:
#   julgados <- readr::read_rds("wiki/anotacao/dados/cjpg_20261101_20261130/base/julgados.rds")

library(tidyverse)

args <- commandArgs(trailingOnly = TRUE)
stopifnot(length(args) == 1)
pasta <- args[[1]]
dir_base <- file.path(pasta, "base")
dir.create(dir_base, showWarnings = FALSE)

# ---------------------------------------------------------------- metadados da busca
decisoes <- read_rds(file.path(pasta, "decisoes.rds"))

metadados <- decisoes |>
  transmute(
    cd_doc, processo, classe, assunto, magistrado, comarca, foro, vara,
    disponibilizacao = as.Date(disponibilizacao),
    origem_texto, situacao_teor, caracteres, tipo_documento, classe_penal, vai_para_llm
  ) |>
  add_count(processo, name = "julgados_no_processo")

# ---------------------------------------------------------------- respostas da LLM
arquivos <- list.files(file.path(pasta, "llm"), pattern = "\\.json$", full.names = TRUE)
lidos <- map(arquivos, \(f) jsonlite::read_json(f, simplifyVector = FALSE))

valor <- function(x) if (is.null(x)) NA else x
lista <- function(x) if (is.null(x)) character() else as.character(unlist(x))

respostas <- map_dfr(lidos, \(d) {
  r <- d$respostas
  tibble(
    cd_doc = d$cd_doc,
    llm_modelo = d$modelo,
    llm_prompt = d$prompt,
    llm_data = ymd_hms(d$data, quiet = TRUE),
    llm_custo_usd = d$uso$custo_usd %||% NA_real_,
    llm_texto_cortado = isTRUE(d$texto_cortado),
    llm_problemas = length(d$problemas),
    llm_problemas_txt = if (length(d$problemas)) str_c(names(d$problemas), ": ", unlist(d$problemas), collapse = "; ") else NA_character_,
    desfecho = valor(r[["1"]]),
    pedido_desclassificacao = valor(r[["2"]]),
    drogas = list(lista(r[["3"]])),
    gramas_maconha = as.numeric(valor(r[["4"]])),
    gramas_cocaina_crack = as.numeric(valor(r[["5"]])),
    indicios = list(lista(r[["6"]])),
    autoria_so_policiais = valor(r[["7"]]),
    flagrante = valor(r[["8"]]),
    reincidencia_antecedentes = valor(r[["9"]]),
    tema_506 = valor(r[["10"]]),
    preso_na_sentenca = valor(r[["11"]]),
    trafico_privilegiado = valor(r[["12"]]),
    pena_meses = as.numeric(valor(r[["13"]])),
    data_sentenca = as.Date(valor(r[["14"]]))
  )
})

analises <- map_dfr(lidos, \(d) tibble(cd_doc = d$cd_doc, analise = d$analise, estruturada = d$estruturada))
write_rds(analises, file.path(dir_base, "analises.rds"), compress = "gz")

erros <- list.files(file.path(pasta, "llm", "erros"), pattern = "\\.json$") |> str_remove("\\.json$")

# ---------------------------------------------------------------- tipos e variáveis derivadas
sim_nao <- \(x) case_when(x == "Sim" ~ TRUE, x == "Não" ~ FALSE, .default = NA)
tres <- \(x) factor(x, levels = c("Sim", "Não", "Não informado"))
tem <- \(l, item) map_lgl(l, \(x) item %in% x)

julgados <- metadados |>
  left_join(respostas, by = "cd_doc") |>
  mutate(
    situacao_llm = case_when(
      !vai_para_llm ~ "fora da LLM",
      cd_doc %in% respostas$cd_doc ~ "anotado",
      cd_doc %in% erros ~ "erro",
      .default = "pendente"
    ),
    desfecho = factor(desfecho, levels = c("Condenação por tráfico", "Desclassificação para o art. 28", "Absolvição", "Outro")),
    pedido_desclassificacao = sim_nao(pedido_desclassificacao),
    autoria_so_policiais = sim_nao(autoria_so_policiais),
    tema_506 = sim_nao(tema_506),
    flagrante = tres(flagrante),
    reincidencia_antecedentes = tres(reincidencia_antecedentes),
    preso_na_sentenca = tres(preso_na_sentenca),
    trafico_privilegiado = factor(trafico_privilegiado, levels = c("Reconhecido", "Afastado", "Não discutido")),
    droga_maconha = tem(drogas, "Maconha"),
    droga_cocaina = tem(drogas, "Cocaína"),
    droga_crack = tem(drogas, "Crack"),
    droga_outra = tem(drogas, "Outra"),
    droga_nao_informada = tem(drogas, "Não informado"),
    indicio_fracionada = tem(indicios, "Droga fracionada ou embalada"),
    indicio_dinheiro = tem(indicios, "Dinheiro apreendido"),
    indicio_petrechos = tem(indicios, "Balança ou outros petrechos"),
    indicio_local = tem(indicios, "Local conhecido de venda"),
    indicio_denuncia = tem(indicios, "Denúncia anônima ou investigação prévia"),
    n_indicios = indicio_fracionada + indicio_dinheiro + indicio_petrechos + indicio_local + indicio_denuncia,
    # Derivadas: só maconha e até 40 g (presunção de uso do Tema 506)
    so_maconha = droga_maconha & !droga_cocaina & !droga_crack & !droga_outra,
    maconha_ate_40g = so_maconha & !is.na(gramas_maconha) & gramas_maconha <= 40
  ) |>
  mutate(across(c(starts_with("droga_"), starts_with("indicio_"), n_indicios, so_maconha, maconha_ate_40g),
                \(x) if_else(situacao_llm == "anotado", x, NA))) |>
  relocate(situacao_llm, .after = vai_para_llm)

write_rds(julgados, file.path(dir_base, "julgados.rds"), compress = "gz")
julgados |>
  select(-drogas, -indicios) |>
  mutate(across(where(is.logical), as.integer)) |>
  write_csv(file.path(dir_base, "julgados.csv"), na = "")

# ---------------------------------------------------------------- dicionário
dicionario <- tribble(
  ~variavel, ~origem, ~descricao,
  "cd_doc", "CJPG", "Código do documento no e-SAJ (processo-foro-alias-documento); chave da base",
  "processo", "CJPG", "Número CNJ do processo",
  "classe", "CJPG", "Classe processual informada na busca",
  "assunto", "CJPG", "Assunto informado na busca",
  "magistrado", "CJPG", "Magistrado que assinou o julgado",
  "comarca", "CJPG", "Comarca",
  "foro", "CJPG", "Foro",
  "vara", "CJPG", "Vara",
  "disponibilizacao", "CJPG", "Data de disponibilização do julgado na consulta",
  "origem_texto", "coleta", "De onde veio o texto: busca (exibido na listagem) ou pdf (inteiro teor)",
  "situacao_teor", "coleta", "Resultado do download do inteiro teor, para os julgados listados sem texto",
  "caracteres", "coleta", "Tamanho do texto, em caracteres",
  "tipo_documento", "triagem", "Sentença, certidão, texto curto, outro ou sem texto (triagem por expressões; não é o desfecho)",
  "classe_penal", "triagem", "Classe de ação penal em que o livro de códigos se aplica",
  "vai_para_llm", "triagem", "Julgado enviado à LLM (classe penal e tipo sentença)",
  "situacao_llm", "LLM", "anotado, erro, pendente ou fora da LLM",
  "julgados_no_processo", "coleta", "Quantos julgados do mesmo processo estão na base",
  "llm_modelo", "LLM", "Modelo usado (OpenRouter)",
  "llm_prompt", "LLM", "Versão do prompt (v2.1 = livro de códigos 2.1)",
  "llm_data", "LLM", "Data e hora da anotação",
  "llm_custo_usd", "LLM", "Custo das duas chamadas, em dólares",
  "llm_texto_cortado", "LLM", "Texto acima de 250 mil caracteres, enviado sem o trecho do meio",
  "llm_problemas", "LLM", "Número de respostas fora do formato (ficaram em branco)",
  "llm_problemas_txt", "LLM", "Quais perguntas e qual problema",
  "desfecho", "pergunta 1", "Desfecho quanto ao art. 33",
  "pedido_desclassificacao", "pergunta 2", "A defesa pediu desclassificação para o art. 28",
  "drogas", "pergunta 3", "Drogas apreendidas (lista; só no .rds)",
  "droga_maconha, droga_cocaina, droga_crack, droga_outra, droga_nao_informada", "pergunta 3", "Uma coluna por opção da pergunta 3",
  "gramas_maconha", "pergunta 4", "Gramas de maconha (só se maconha apreendida)",
  "gramas_cocaina_crack", "pergunta 5", "Gramas de cocaína e crack, somados (só se apreendidos)",
  "indicios", "pergunta 6", "Indícios de comércio na fundamentação (lista; só no .rds)",
  "indicio_fracionada, indicio_dinheiro, indicio_petrechos, indicio_local, indicio_denuncia", "pergunta 6", "Uma coluna por indício",
  "n_indicios", "derivada", "Número de indícios de comércio mencionados (0 a 5)",
  "autoria_so_policiais", "pergunta 7", "A prova da autoria se resume aos depoimentos de policiais (só condenação ou desclassificação)",
  "flagrante", "pergunta 8", "Houve prisão em flagrante",
  "reincidencia_antecedentes", "pergunta 9", "A sentença reconhece reincidência ou maus antecedentes",
  "tema_506", "pergunta 10", "A sentença menciona o Tema 506 ou o RE 635.659",
  "preso_na_sentenca", "pergunta 11", "O réu estava preso quando a sentença foi proferida",
  "trafico_privilegiado", "pergunta 12", "§ 4º reconhecido, afastado ou não discutido (só condenação)",
  "pena_meses", "pergunta 13", "Pena privativa de liberdade definitiva pelo tráfico, em meses (só condenação)",
  "data_sentenca", "pergunta 14", "Data da sentença",
  "so_maconha", "derivada", "Só maconha entre as drogas apreendidas",
  "maconha_ate_40g", "derivada", "Só maconha e até 40 g (presunção de uso do Tema 506)"
)
write_csv(dicionario, file.path(dir_base, "dicionario.csv"))

# ---------------------------------------------------------------- amostra para conferência
# Sorteio simples de 40 julgados anotados, para leitura humana com o livro de
# códigos 2.1 antes de publicar resultados. A semente fixa mantém a mesma
# amostra enquanto a base não mudar.
set.seed(20261216)
julgados |>
  filter(situacao_llm == "anotado") |>
  slice_sample(n = 40) |>
  select(cd_doc, processo, classe, comarca, vara, desfecho:data_sentenca) |>
  mutate(across(c(drogas, indicios), \(l) map_chr(l, \(x) str_c(x, collapse = "; ")))) |>
  write_csv(file.path(dir_base, "amostra_conferencia.csv"), na = "")

# ---------------------------------------------------------------- resumo
message("julgados na base: ", nrow(julgados))
print(count(julgados, situacao_llm))
print(count(filter(julgados, situacao_llm == "anotado"), desfecho))
message("custo total da LLM: US$ ", round(sum(julgados$llm_custo_usd, na.rm = TRUE), 2))
