# Base completa · julgados de primeiro grau sobre drogas no TJSP

Aplicação do [livro de códigos 2.1](livro-de-codigos.md) e do [prompt v2.1](prompt/README.md) a todos os julgados de primeiro grau do Banco de Sentenças (CJPG) do TJSP sobre crimes da Lei de Drogas, disponibilizados em novembro de 2026. A anotação é feita pela LLM, fora do validador, com o mesmo fluxo testado nas 24 sentenças da oficina.

## Como rodar

Da raiz do repositório, em três passos. Cada um pode ser interrompido e retomado: o que já foi gravado não é refeito.

```bash
# 1. Busca, leitura e triagem (cerca de 1 a 2 horas, pelo ritmo da CJPG)
Rscript wiki/anotacao/scripts/baixar_base_cjpg.R 01/11/2026 30/11/2026

# 2. Anotação pela LLM (piloto com --limite 5; sem ele, todos os julgados)
uv run wiki/anotacao/scripts/anotar_llm.py wiki/anotacao/dados/cjpg_20261101_20261130 --concorrencia 16

# 3. Base para análise
Rscript wiki/anotacao/scripts/estruturar_base.R wiki/anotacao/dados/cjpg_20261101_20261130
```

O passo 2 usa a chave da OpenRouter da variável `OPEN_ROUTER_API_KEY` do `~/.Renviron`. O script não imprime nem grava a chave.

## Pastas

Tudo fica em `wiki/anotacao/dados/cjpg_20261101_20261130/`. A pasta está no repositório, por decisão dos responsáveis, para que os participantes tenham acesso à base (16/12/2026). Os textos e as análises da LLM trazem nomes de réus e de testemunhas: os julgados são públicos na consulta do TJSP, mas o uso deve se limitar a fins de ensino e pesquisa, sem reprodução de nomes em trabalhos ou publicações. As demais pastas de `dados/` (material da oficina) continuam fora do git.

| Caminho | Conteúdo |
| --- | --- |
| `html/` | Páginas de resultado da busca na CJPG |
| `decisoes_busca.rds` | Metadados e texto exibido na busca, um julgado por linha |
| `decisoes.rds` | O mesmo, com a triagem (tipo de documento, classe penal, envio à LLM) |
| `textos/` | Um arquivo de texto por julgado enviado à LLM, com o código do documento |
| `llm/` | Um JSON por julgado anotado: respostas, análise da LLM, JSON devolvido, custo |
| `llm/erros/` | Julgados em que a chamada falhou; voltam na próxima execução do passo 2 |
| `base/julgados.rds` | Base para análise, com as respostas tipadas |
| `base/julgados.csv` | O mesmo em CSV, com as perguntas de múltipla escolha em colunas 0/1 |
| `base/analises.rds` | Análise e JSON da LLM por julgado, para auditoria |
| `base/dicionario.csv` | Descrição de cada variável |
| `base/amostra_conferencia.csv` | 40 julgados anotados sorteados para conferência humana |

Na análise:

```r
julgados <- readr::read_rds("wiki/anotacao/dados/cjpg_20261101_20261130/base/julgados.rds")
anotados <- dplyr::filter(julgados, situacao_llm == "anotado")
```

## Decisões da coleta

- **Assuntos:** 3607, 5885, 6317, 6318, 3608 e 5894 a 5901 da tabela do CNJ, a pedido do professor. A busca de novembro de 2026 devolveu 7.244 julgados, 7.050 deles únicos.
- **Sem login.** A busca e a leitura usam só o acesso público, pelo pacote `tjsp`.
- **Julgados sem texto na busca.** 3.284 (47%) vêm sem texto na listagem. Na oficina e em 12 de 12 sorteados nesta base, eram certidões de trânsito em julgado. Por isso, o download do inteiro teor (`teor`) não roda por padrão; a etapa continua disponível no script.
- **O que vai à LLM:** julgados de classes de ação penal (procedimento da Lei Antitóxicos, ordinário, sumário, sumaríssimo, termo circunstanciado e júri) cujo texto tem pelo menos 1.500 caracteres e alguma expressão de julgamento ("condeno", "para condenar", "absolvo", "desclassifico", "julgo procedente", "declaro extinta", "homologo", "pronuncio"…). São 3.265 julgados; 66 textos de classe penal sem essas expressões ficaram de fora (decisões sem julgamento). Os demais ficam na base com `situacao_llm = "fora da LLM"`.

## Decisões da anotação

- **Modelo:** `gpt-6-luna`, pela OpenRouter, o mesmo da oficina. Custo de cerca de US$ 0,004 por julgado.
- **Fluxo em duas chamadas,** como no validador: análise com trecho e raciocínio por pergunta, depois o JSON. As regras de aplicabilidade do questionário anulam as perguntas que não se aplicam (por exemplo, a pena quando não há condenação).
- **Fidelidade ao validador.** Em 5 sentenças da oficina, o script e o validador deram a mesma resposta em 67 de 70 perguntas. As 3 diferenças caíram nas perguntas 6, 7 e 8, que já variavam entre rodadas do próprio validador.
- **Sentenças muito longas** (acima de 250 mil caracteres) vão sem o trecho do meio, e a base registra isso em `llm_texto_cortado`.

## Limites para a análise

- **A base é de sentenças, não de processos distribuídos.** Ela é condicionada ao desfecho e não serve para medir duração (P4C03). Para o tempo do processo, parta de uma coorte de distribuição.
- **Unidade:** o primeiro réu nomeado no dispositivo. Processos com vários réus aparecem uma vez por julgado, e `julgados_no_processo` indica processos com mais de um julgado na base.
- **A LLM não foi validada nesta base.** O teste com as 24 sentenças da oficina sugere acerto alto, mas a pergunta 6 (indícios de comércio) é a menos estável. Antes de publicar resultados, confira com leitura humana, pelo livro de códigos 2.1, a amostra aleatória de `base/amostra_conferencia.csv`.
- **Triagem por expressões.** O campo `tipo_documento` só decide o envio à LLM. Uma sentença sem as expressões procuradas fica de fora, e a contagem por `tipo_documento` mostra quantas.

## Análise: o que separa o tráfico do porte?

O relatório [relatorio/relatorio.pdf](relatorio/relatorio.pdf) (também em [Word](relatorio/relatorio.docx)) traz as estatísticas descritivas e dois modelos de classificação da desclassificação para o art. 28: regressão logística penalizada e LightGBM, com divisão em treino e teste agrupada por processo, ajuste de hiperparâmetros por validação cruzada e tratamento do desbalanceamento (pesos de classe e limiar de decisão). Para refazer, da raiz do repositório:

```bash
Rscript wiki/anotacao/scripts/modelar_desclassificacao.R wiki/anotacao/dados/cjpg_20261101_20261130   # cerca de 10 min
cd wiki/anotacao/relatorio && quarto render relatorio.qmd   # PDF e Word
```

O script grava em `modelos/` os resultados usados no relatório (`resultados.rds`) e os modelos finais (`lightgbm.txt`, `glmnet.rds`). Exige os pacotes `glmnet`, `lightgbm`, `rsample` e `yardstick`.
