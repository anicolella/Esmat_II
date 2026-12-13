# Organiza as sentenças baixadas para a oficina de anotação.
#
# Entrada: PDFs em wiki/anotacao/dados/sentencas/ (baixados pelo navegador no
#          portal de jurisprudência ou coletados no plano B).
# Saída:   dados/amostra.csv, uma linha por PDF, sem texto e sem nomes;
#          dados/preteste/, com as 2 sentenças do pré-teste em grupo;
#          dados/upload/, com as demais, para enviar ao validador.
#
# A pasta dados/ fica fora do git: as sentenças trazem nomes de réus.
# Rode a partir da raiz do projeto Esmat_II.

library(tidyverse)
library(pdftools)

pasta <- "wiki/anotacao/dados"
semente <- 20261214
n_preteste <- 2

arquivos <- list.files(file.path(pasta, "sentencas"), pattern = "\\.pdf$",
                       full.names = TRUE, ignore.case = TRUE)
stopifnot("nenhum PDF em dados/sentencas" = length(arquivos) > 0)

# Aceita o número com ou sem máscara e as variantes de hífen que os PDFs produzem
sep <- "[-\u2010\u2011\u2012\u2013\u2212.]?"
padrao_cnj <- str_glue("\\d{{7}}{sep}\\d{{2}}{sep}\\d{{4}}{sep}8{sep}\\d{{2}}{sep}\\d{{4}}")

# Número CNJ com máscara, a partir de 20 dígitos
formatar_cnj <- function(x) {
  d <- str_remove_all(x, "\\D")
  str_c(str_sub(d, 1, 7), "-", str_sub(d, 8, 9), ".", str_sub(d, 10, 13), ".",
        str_sub(d, 14, 14), ".", str_sub(d, 15, 16), ".", str_sub(d, 17, 20))
}

ler_pdf <- function(arquivo) {
  texto <- tryCatch(pdf_text(arquivo), error = \(e) NA_character_)
  tibble(
    arquivo = basename(arquivo),
    paginas = if (anyNA(texto)) NA_integer_ else length(texto),
    caracteres = sum(nchar(texto), na.rm = TRUE),
    # O número do arquivo tem prioridade; senão, o primeiro número do texto
    numero = coalesce(
      str_extract(basename(arquivo), padrao_cnj),
      str_extract(paste(texto, collapse = " "), padrao_cnj)
    )
  )
}

amostra <- map(arquivos, ler_pdf) |>
  list_rbind() |>
  mutate(
    numero_cnj = if_else(is.na(numero), NA_character_, formatar_cnj(numero)),
    tribunal = str_sub(str_remove_all(numero, "\\D"), 14, 16),
    tribunal = case_when(
      tribunal == "827" ~ "TJTO",
      tribunal == "826" ~ "TJSP",
      .default = tribunal
    ),
    origem = str_sub(str_remove_all(numero, "\\D"), 17, 20),
    # Pouco texto indica PDF digitalizado; o validador aplica OCR, mas convém conferir
    possivel_digitalizada = caracteres < 1500,
    duplicada = !is.na(numero_cnj) & duplicated(numero_cnj)
  ) |>
  select(-numero)

# Sorteio do pré-teste entre as sentenças legíveis, numeradas e não duplicadas
set.seed(semente)
preteste <- amostra |>
  filter(!is.na(numero_cnj), !possivel_digitalizada, !duplicada) |>
  slice_sample(n = n_preteste) |>
  pull(arquivo)

amostra <- amostra |>
  mutate(uso = case_when(
    duplicada ~ "excluída (duplicada)",
    arquivo %in% preteste ~ "pré-teste",
    .default = "anotação"
  ))

# Cópias para o pré-teste e para o envio ao validador (as pastas são refeitas)
walk(c("preteste", "upload"), \(p) {
  dir.create(file.path(pasta, p), showWarnings = FALSE)
  unlink(list.files(file.path(pasta, p), pattern = "\\.pdf$", full.names = TRUE))
})
amostra |>
  filter(uso != "excluída (duplicada)") |>
  mutate(
    origem_pdf = file.path(pasta, "sentencas", arquivo),
    destino = file.path(pasta, if_else(uso == "pré-teste", "preteste", "upload"), arquivo)
  ) |>
  with(file.copy(origem_pdf, destino, overwrite = TRUE)) |>
  invisible()

write_csv(amostra, file.path(pasta, "amostra.csv"))

# Conferência
amostra |> count(tribunal, uso)
amostra |> filter(is.na(numero_cnj) | possivel_digitalizada | duplicada)
