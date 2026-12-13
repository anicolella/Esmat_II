#!/usr/bin/env Rscript

# Coleta sentenças de tráfico de drogas no Banco de Sentenças (CJPG) do TJSP
# para a oficina de anotação. Adaptado de scripts/coletar-cjpg-feminicidio.R,
# do Livro de Jurimetria.
#
# Usa apenas o acesso público ao e-SAJ, sem login. A busca e a leitura usam o
# pacote tjsp; o PDF segue o link "Visualizar Inteiro Teor" da página pública.
#
# Uso, a partir da raiz do projeto Esmat_II:
#   Rscript wiki/anotacao/scripts/coletar_cjpg_tjsp.R INICIO FIM
# Exemplo:
#   Rscript wiki/anotacao/scripts/coletar_cjpg_tjsp.R 01/11/2026 07/11/2026
#
# Saídas (fora do git):
#   wiki/anotacao/dados/tjsp/html/        páginas de resultado da busca
#   wiki/anotacao/dados/tjsp/decisoes.rds todas as sentenças, com a triagem
#   wiki/anotacao/dados/tjsp/coleta.csv   amostra sorteada, sem o texto
#   wiki/anotacao/dados/sentencas/        PDFs da amostra (entrada de montar_amostra.R)

library(tidyverse)

args <- commandArgs(trailingOnly = TRUE)
stopifnot(length(args) == 2)
inicio <- args[[1]]
fim <- args[[2]]

# Sorteio estratificado pelo desfecho da triagem. A desclassificação é rara
# (cerca de 2,5% das sentenças de mérito) e quase não apareceria num sorteio
# simples. Cada sentença recebe um peso (elegíveis do estrato / sorteadas) para
# que estimativas posteriores corrijam a sobrerrepresentação.
cotas <- c("condenação" = 36, "desclassificação" = 14, "absolvição" = 12)

# "Tráfico de Drogas e Condutas Afins" na tabela de assuntos do CNJ
assunto_trafico <- "3608"
# O assunto aparece também em ações do juizado (procedimento sumaríssimo),
# que tratam do porte desde a denúncia. A oficina estuda a fronteira entre
# tráfico e porte, por isso fica só com as ações por tráfico.
classes_incluidas <- c(
  "Procedimento Especial da Lei Antitóxicos",
  "Ação Penal - Procedimento Ordinário"
)
# Tamanho que cabe em 12 a 15 minutos de leitura (cerca de 3 a 10 páginas)
caracteres_min <- 8000
caracteres_max <- 35000
semente <- 20261214

pasta <- "wiki/anotacao/dados"
dir_html <- file.path(pasta, "tjsp", "html")
dir_doc <- file.path(pasta, "tjsp", "pdf")      # todos os PDFs baixados, pelo código do documento
dir_amostra <- file.path(pasta, "sentencas")    # só a amostra, pelo número do processo
walk(c(dir_html, dir_doc, dir_amostra), \(d) dir.create(d, recursive = TRUE, showWarnings = FALSE))

# Um PDF válido começa com "%PDF"
eh_pdf <- function(arquivo) {
  file.exists(arquivo) &&
    identical(rawToChar(readBin(arquivo, "raw", n = 4)), "%PDF")
}

# Triagem pelo dispositivo: o trecho depois da primeira expressão que o anuncia
# ("ante o exposto", "posto isso"...) na segunda metade do texto ou, sem ela,
# os últimos 8 mil caracteres.
# Olhar só o fim do texto deixava de fora as condenações com dosimetria longa.
# É só uma triagem para o sorteio: o desfecho é anotado pelas pessoas.
marcadores_dispositivo <- regex(
  "(ante|diante|pelo|por todo) o exposto|posto isso|isto posto|isso posto|em face do exposto",
  ignore_case = TRUE
)

extrair_dispositivo <- function(julgado) {
  map_chr(julgado, \(texto) {
    if (is.na(texto)) return(NA_character_)
    posicoes <- str_locate_all(texto, marcadores_dispositivo)[[1]][, "start"]
    posicoes <- posicoes[posicoes > nchar(texto) / 2]
    inicio <- if (length(posicoes) > 0) min(posicoes) else nchar(texto) - 8000
    str_to_lower(str_sub(texto, max(inicio, 1)))
  })
}

classificar_desfecho <- function(julgado) {
  final <- extrair_dispositivo(julgado)
  case_when(
    is.na(final) ~ "sem texto",
    str_detect(final, "\\bdesclassific(o|ar|ando)\\b") & str_detect(final, "art(igo)?\\.? ?28") ~ "desclassificação",
    str_detect(final, "\\bcondeno\\b|\\bcondenar\\b|\\bcondená-l|julgo (parcialmente )?procedente") ~ "condenação",
    str_detect(final, "\\babsolvo\\b|\\babsolver\\b|\\babsolvê-l|julgo improcedente") ~ "absolvição",
    .default = "outra"
  )
}

# Segue o link público do inteiro teor
arquivo_doc <- function(cd_doc) file.path(dir_doc, str_c(cd_doc, ".pdf"))

baixar_inteiro_teor <- function(cd_doc) {
  arquivo <- arquivo_doc(cd_doc)
  if (eh_pdf(arquivo)) return("já baixado")

  partes <- str_split_1(cd_doc, "-")
  url_teor <- str_c(
    "https://esaj.tjsp.jus.br/cjpg/obterArquivo.do?cdProcesso=", partes[[1]],
    "&cdForo=", partes[[2]], "&nmAlias=", partes[[3]],
    "&cdDocumento=", partes[[4]]
  )

  visualizador <- httr::RETRY("GET", url_teor, times = 3, quiet = TRUE)
  if (str_detect(visualizador$url, "sajcas/login")) return("exige login")

  parametros <- httr::content(visualizador, "text", encoding = "UTF-8") |>
    str_extract('"parametros":"([^"]+)"', group = 1) |>
    str_remove("&deTipoDocumento=.*$")
  if (is.na(parametros)) return("sem parâmetros")
  if (str_detect(parametros, "sigiloExterno=S")) return("sigiloso")

  resposta <- httr::RETRY(
    "GET",
    str_c("https://esaj.tjsp.jus.br/pastadigital/getPDF.do?", parametros),
    httr::write_disk(arquivo, overwrite = TRUE),
    times = 3,
    quiet = TRUE
  )

  if (!eh_pdf(arquivo)) {
    file.remove(arquivo)
    return(str_c("resposta inválida (HTTP ", httr::status_code(resposta), ")"))
  }
  "baixado"
}

# 1. Resultado da busca (não repete a busca se ela já estiver gravada)
if (length(list.files(dir_html)) == 0) {
  tjsp::tjsp_baixar_cjpg(
    assunto = assunto_trafico,
    inicio = inicio,
    fim = fim,
    diretorio = dir_html
  )
}

# 2. Metadados e texto exibido na busca
decisoes <- tjsp::tjsp_ler_cjpg(diretorio = dir_html) |>
  distinct(cd_doc, .keep_all = TRUE)

# Parte das sentenças é listada sem texto. Sortear só as que têm texto
# restringiria a amostra sem que nada o indicasse (P3C02). O texto delas vem
# do PDF do inteiro teor, baixado com uma pausa entre as consultas.
sem_texto <- decisoes |>
  filter(is.na(julgado), classe %in% classes_incluidas) |>
  pull(cd_doc)

situacao_triagem <- map_chr(sem_texto, \(cd_doc) {
  if (!eh_pdf(arquivo_doc(cd_doc))) Sys.sleep(2)
  tryCatch(baixar_inteiro_teor(cd_doc), error = \(erro) str_c("erro: ", conditionMessage(erro)))
})

ler_pdf <- function(cd_doc) {
  arquivo <- arquivo_doc(cd_doc)
  if (!eh_pdf(arquivo)) return(NA_character_)
  tryCatch(str_c(pdftools::pdf_text(arquivo), collapse = "\n"), error = \(e) NA_character_)
}

decisoes <- decisoes |>
  mutate(
    origem_texto = if_else(is.na(julgado), "pdf", "busca"),
    julgado = if_else(is.na(julgado), map_chr(cd_doc, ler_pdf), julgado),
    caracteres = nchar(julgado),
    desfecho_triagem = classificar_desfecho(julgado)
  )

write_rds(decisoes, file.path(pasta, "tjsp", "decisoes.rds"))

# 3. Sorteio estratificado entre as sentenças de mérito, um documento por processo
elegiveis <- decisoes |>
  filter(
    classe %in% classes_incluidas,
    desfecho_triagem %in% names(cotas),
    between(caracteres, caracteres_min, caracteres_max)
  ) |>
  distinct(processo, .keep_all = TRUE)

set.seed(semente)
amostra <- elegiveis |>
  group_by(desfecho_triagem) |>
  group_modify(\(estrato, chave) {
    n <- min(nrow(estrato), cotas[[chave$desfecho_triagem]])
    slice_sample(estrato, n = n) |> mutate(elegiveis_estrato = nrow(estrato), peso = nrow(estrato) / n)
  }) |>
  ungroup()

# 4. PDFs da amostra, com uma pausa entre as consultas, copiados para
# dados/sentencas/ com o número do processo (a pasta é refeita a cada sorteio)
situacao <- map_chr(amostra$cd_doc, \(cd_doc) {
  if (!eh_pdf(arquivo_doc(cd_doc))) Sys.sleep(2)
  tryCatch(baixar_inteiro_teor(cd_doc), error = \(erro) str_c("erro: ", conditionMessage(erro)))
})

unlink(list.files(dir_amostra, pattern = "\\.pdf$", full.names = TRUE))
amostra <- amostra |>
  mutate(
    situacao_pdf = situacao,
    arquivo = str_c(processo, ".pdf"),
    copiado = file.copy(map_chr(cd_doc, arquivo_doc), file.path(dir_amostra, arquivo))
  )
write_csv(select(amostra, -julgado), file.path(pasta, "tjsp", "coleta.csv"))

# Resumo da coleta
print(count(decisoes, classe, sort = TRUE))
print(count(tibble(situacao_triagem), situacao_triagem))
print(count(decisoes, classe %in% classes_incluidas, origem_texto, desfecho_triagem))
print(count(amostra, desfecho_triagem, situacao_pdf))
