# Sentenças de tráfico de drogas do TJSP · novembro de 2026

Julgados de primeiro grau disponibilizados na consulta de julgados de primeiro grau (CJPG) do TJSP de 1º a 30/11/2026, nos assuntos de tráfico de drogas e condutas afins, anotados por uma LLM com o [livro de códigos 2.1](../../livro-de-codigos.md).

- Como a base foi montada, o que há em cada pasta e os limites: [base-completa.md](../../base-completa.md).
- Variáveis: [base/dicionario.csv](base/dicionario.csv).
- Para começar: `readr::read_rds("base/julgados.rds")` ou `base/julgados.csv`.

Cuidados:

- A anotação da LLM não foi conferida nesta base. Trate os resultados como exploratórios; `base/amostra_conferencia.csv` traz 40 julgados sorteados para conferência.
- Os textos e as análises da LLM trazem nomes de réus e de testemunhas. Os julgados são públicos na consulta do TJSP, mas o uso se limita a fins de ensino e pesquisa. Não reproduza nomes em trabalhos, slides ou publicações.
- A base reúne só julgados proferidos no mês; não serve para medir duração de processos (ela condiciona ao desfecho).
