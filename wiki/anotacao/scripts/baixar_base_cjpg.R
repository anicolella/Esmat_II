#!/usr/bin/env Rscript

# Baixa e organiza a base completa de julgados de primeiro grau sobre drogas
# no Banco de Sentenças (CJPG) do TJSP, para a anotação pela LLM com o livro de
# códigos 2.1. Usa só o acesso público, sem login; parte dos inteiros teores
# exige autenticação e fica sem texto (a situação de cada um é registrada).
#
# Uso, a partir da raiz do projeto Esmat_II:
#   Rscript wiki/anotacao/scripts/baixar_base_cjpg.R INICIO FIM [etapa]
# Exemplo:
#   Rscript wiki/anotacao/scripts/baixar_base_cjpg.R 01/11/2026 30/11/2026
#
# Etapas, em ordem (cada uma reaproveita o que já foi gravado, então o script
# pode ser interrompido e retomado):
#   busca    páginas de resultado da CJPG               -> html/
#   leitura  metadados e texto exibido na busca          -> decisoes_busca.rds
#   teor     PDF do inteiro teor dos julgados sem texto  -> pdf/  (opcional)
#   triagem  tipo de documento e arquivos para a LLM     -> decisoes.rds, textos/
# Sem a terceira, roda busca, leitura e triagem. A etapa "teor" fica de fora
# porque os julgados listados sem texto são certidões de trânsito em julgado:
# assim foi na oficina (semana de 1 a 7/11/2026) e em 12 de 12 sorteados nesta
# base. Baixá-los levaria horas sem acrescentar sentenças. Para conferir ou
# completar, rode a etapa à parte: ... 01/11/2026 30/11/2026 teor
#
# Pasta de saída (fora do git): wiki/anotacao/dados/cjpg_AAAAMMDD_AAAAMMDD/

library(tidyverse)

args <- commandArgs(trailingOnly = TRUE)
stopifnot(length(args) %in% 2:3)
inicio <- args[[1]]
fim <- args[[2]]
etapas <- if (length(args) == 3) args[[3]] else c("busca", "leitura", "triagem")

# Assuntos da tabela do CNJ pedidos para a base (crimes da Lei de Drogas)
assuntos <- "3607,5885,6317,6318,3608,5894,5895,5896,5897,5898,5899,5900,5901"

# Classes de ação penal em que a pergunta 1 do livro de códigos faz sentido.
# As demais (execução, habeas corpus, incidentes) ficam na base, fora da LLM.
classes_penais <- c(
  "Procedimento Especial da Lei Antitóxicos",
  "Ação Penal - Procedimento Ordinário",
  "Ação Penal - Procedimento Sumário",
  "Ação Penal - Procedimento Sumaríssimo",
  "Termo Circunstanciado",
  "Procedimento Especial dos Crimes de Competência do Júri",
  "Ação Penal de Competência do Júri"
)
# Abaixo disso o texto não costuma ser sentença de mérito (certidão, despacho)
caracteres_min <- 1500
pausa_teor <- 1.5  # segundos entre os downloads de inteiro teor

pasta <- file.path(
  "wiki/anotacao/dados",
  str_c("cjpg_", format(dmy(inicio), "%Y%m%d"), "_", format(dmy(fim), "%Y%m%d"))
)
dir_html <- file.path(pasta, "html")
dir_pdf <- file.path(pasta, "pdf")
dir_textos <- file.path(pasta, "textos")
walk(c(dir_html, dir_pdf, dir_textos), \(d) dir.create(d, recursive = TRUE, showWarnings = FALSE))
arq_busca <- file.path(pasta, "decisoes_busca.rds")
arq_teor <- file.path(pasta, "teor_situacao.csv")
arq_decisoes <- file.path(pasta, "decisoes.rds")

eh_pdf <- function(arquivo) {
  file.exists(arquivo) && identical(rawToChar(readBin(arquivo, "raw", n = 4)), "%PDF")
}
arquivo_pdf <- function(cd_doc) file.path(dir_pdf, str_c(cd_doc, ".pdf"))

# Segue o link público "Visualizar inteiro teor" (mesma rotina de coletar_cjpg_tjsp.R)
baixar_inteiro_teor <- function(cd_doc) {
  arquivo <- arquivo_pdf(cd_doc)
  if (eh_pdf(arquivo)) return("baixado")
  partes <- str_split_1(cd_doc, "-")
  url_teor <- str_c(
    "https://esaj.tjsp.jus.br/cjpg/obterArquivo.do?cdProcesso=", partes[[1]],
    "&cdForo=", partes[[2]], "&nmAlias=", partes[[3]], "&cdDocumento=", partes[[4]]
  )
  visualizador <- httr::RETRY("GET", url_teor, times = 3, quiet = TRUE)
  if (str_detect(visualizador$url, "sajcas/login")) return("exige login")
  parametros <- httr::content(visualizador, "text", encoding = "UTF-8") |>
    str_extract('"parametros":"([^"]+)"', group = 1) |>
    str_remove("&deTipoDocumento=.*$")
  if (is.na(parametros)) return("sem parâmetros")
  if (str_detect(parametros, "sigiloExterno=S")) return("sigiloso")
  resposta <- httr::RETRY(
    "GET", str_c("https://esaj.tjsp.jus.br/pastadigital/getPDF.do?", parametros),
    httr::write_disk(arquivo, overwrite = TRUE), times = 3, quiet = TRUE
  )
  if (!eh_pdf(arquivo)) {
    file.remove(arquivo)
    return(str_c("resposta inválida (HTTP ", httr::status_code(resposta), ")"))
  }
  "baixado"
}

ler_pdf <- function(cd_doc) {
  arquivo <- arquivo_pdf(cd_doc)
  if (!eh_pdf(arquivo)) return(NA_character_)
  tryCatch(str_c(pdftools::pdf_text(arquivo), collapse = "\n"), error = \(e) NA_character_)
}

# Tipo de documento pelo texto. Só uma triagem para decidir o que vai à LLM;
# o desfecho é anotado pela LLM (pergunta 1).
tipo_documento <- function(texto) {
  inicio_texto <- str_to_lower(str_sub(texto, 1, 3000))
  case_when(
    is.na(texto) ~ "sem texto",
    nchar(texto) < caracteres_min ~ "texto curto",
    str_detect(inicio_texto, "^\\W*certid[aã]o|certifico que") ~ "certidão",
    str_detect(
      str_to_lower(texto),
      str_c(
        "\\b(condeno|condenar|condená-l|absolvo|absolver|absolvê-l|desclassific(o|ar)|",
        "julgo,? (pois,? )?(parcialmente )?(procedente|improcedente)|procedente (em parte )?a (pretensão|denúncia|ação)|",
        "declar(o|ar) extint|julgo extint|extingo|homologo|pronuncio|impronuncio|rejeito a denúncia)"
      )
    ) ~ "sentença",
    .default = "outro"
  )
}

# 1. Busca (não repete se já houver páginas gravadas)
if ("busca" %in% etapas && length(list.files(dir_html)) == 0) {
  message("busca: ", inicio, " a ", fim)
  tjsp::tjsp_baixar_cjpg(assunto = assuntos, inicio = inicio, fim = fim, diretorio = dir_html)
  message("páginas gravadas: ", length(list.files(dir_html)))
}

# 2. Leitura das páginas
if ("leitura" %in% etapas) {
  decisoes <- tjsp::tjsp_ler_cjpg(diretorio = dir_html) |>
    distinct(cd_doc, .keep_all = TRUE)
  write_rds(decisoes, arq_busca)
  message("julgados lidos: ", nrow(decisoes), "; sem texto na busca: ", sum(is.na(decisoes$julgado)))
}

# 3. Inteiro teor dos julgados de ação penal listados sem texto
if ("teor" %in% etapas) {
  decisoes <- read_rds(arq_busca)
  ja <- if (file.exists(arq_teor)) read_csv(arq_teor, show_col_types = FALSE) else tibble(cd_doc = character(), situacao = character())
  pendentes <- decisoes |>
    filter(is.na(julgado), classe %in% classes_penais, !cd_doc %in% ja$cd_doc) |>
    pull(cd_doc)
  message("inteiros teores a buscar: ", length(pendentes))
  walk(seq_along(pendentes), \(i) {
    cd_doc <- pendentes[[i]]
    situacao <- tryCatch(baixar_inteiro_teor(cd_doc), error = \(e) str_c("erro: ", conditionMessage(e)))
    write_csv(tibble(cd_doc = cd_doc, situacao = situacao), arq_teor, append = file.exists(arq_teor))
    if (i %% 100 == 0) message("  ", i, " de ", length(pendentes))
    Sys.sleep(pausa_teor)
  })
}

# 4. Triagem e arquivos de texto para a LLM
if ("triagem" %in% etapas) {
  decisoes <- read_rds(arq_busca)
  teor <- if (file.exists(arq_teor)) read_csv(arq_teor, show_col_types = FALSE) else tibble(cd_doc = character(), situacao = character())
  decisoes <- decisoes |>
    left_join(distinct(teor, cd_doc, .keep_all = TRUE) |> rename(situacao_teor = situacao), by = "cd_doc") |>
    mutate(
      origem_texto = case_when(
        !is.na(julgado) ~ "busca",
        map_lgl(cd_doc, \(x) eh_pdf(arquivo_pdf(x))) ~ "pdf",
        .default = NA_character_
      ),
      julgado = if_else(is.na(julgado), map_chr(cd_doc, ler_pdf), julgado),
      caracteres = nchar(julgado),
      tipo_documento = tipo_documento(julgado),
      classe_penal = classe %in% classes_penais,
      vai_para_llm = classe_penal & tipo_documento == "sentença"
    )
  write_rds(decisoes, arq_decisoes)

  # Um arquivo de texto por julgado que vai à LLM, com o código do documento
  decisoes |>
    filter(vai_para_llm) |>
    select(cd_doc, julgado) |>
    pwalk(\(cd_doc, julgado) {
      arquivo <- file.path(dir_textos, str_c(cd_doc, ".txt"))
      if (!file.exists(arquivo)) write_file(julgado, arquivo)
    })

  print(count(decisoes, classe, sort = TRUE), n = 30)
  print(count(decisoes, classe_penal, origem_texto, tipo_documento))
  print(count(decisoes, situacao_teor))
  message("julgados para a LLM: ", sum(decisoes$vai_para_llm))
}
