# Jurimetria II • Esmat

**Ementa para revisão dos autores · 24 horas · 3 dias de 8 horas**

O curso acompanha uma pesquisa desde a leitura de decisões até a interpretação dos resultados. Os participantes organizam um projeto, transformam textos em dados, definem quais processos entram na análise e escolhem um modelo de acordo com a pergunta jurídica. Na oficina final, justificam essas escolhas e apresentam as limitações da conclusão.

| Dia | Manhã · 4h | Tarde · 4h |
| --- | --- | --- |
| 1 | 1. Recapitulação e instalação | 2. Uso do ecossistema (2h) e 3. Início da anotação (2h) |
| 2 | 4. Validação da anotação (2h) e 5. Número de processos (2h) | 6. Modelo linear (1h30), 7. Logístico (1h15) e 8. Contagem (1h15) |
| 3 | 9. Análise de sobrevivência (2h) e 10. Modelo de Cox (2h) | 11. Oficina prática (4h) |

Os tempos internos, os exemplos e as entregas são propostas. Os links indicam trechos de apoio e apresentações do Livro. A seleção de trechos permite reservar tempo para a prática.

## Dia 1 — Ambiente de trabalho e construção dos dados

### 1. Manhã · Recapitulação e instalação do ambiente · 4h

- **30 min** — Retomar Jurimetria I com uma pergunta sobre processos judiciais. Identificar a população, a unidade de análise e a evidência necessária. Preparar os slides específicos em etapa posterior.
- **1h30** — Apresentar as funções de R, Python, Positron e Quarto. Instalar ou verificar as ferramentas e selecionar os interpretadores.
- **1h** — Configurar Git e acesso ao GitHub. Distinguir arquivos compartilháveis, dados restritos e credenciais. Apresentar os agentes de IA e os limites de acesso ao projeto.
- **1h** — Verificar o ambiente em cada computador. Abrir uma pasta, executar um comando em cada linguagem, gerar um HTML de teste e conferir o estado do repositório local.

**Resultado esperado** — Cada participante consegue abrir o projeto e identificar eventuais pendências de instalação.

| Código | Capítulo do Livro | Apresentação |
| --- | --- | --- |
| P1C02 | [Da pergunta à conclusão](https://jurimetria-usp.github.io/livro/capitulos/P1C02-pergunta-dados-evidencia.html) | [Slides](https://jurimetria-usp.github.io/livro/slides/fundamentos/pergunta-dados-evidencia/index.html) |
| P2C01 | [Ambiente computacional para a pesquisa jurimétrica](https://jurimetria-usp.github.io/livro/capitulos/P2C01-ambiente-computacional.html) | [Slides](https://jurimetria-usp.github.io/livro/slides/ambiente-trabalho/ambiente-computacional/index.html) |
| P2C02 | [R e Python: linguagens do ambiente de pesquisa](https://jurimetria-usp.github.io/livro/capitulos/P2C02-r-python-linguagens.html) | [Slides](https://jurimetria-usp.github.io/livro/slides/ambiente-trabalho/r-python/index.html) |
| P2C03 | [Positron e Quarto: ambiente de trabalho e documentos reproduzíveis](https://jurimetria-usp.github.io/livro/capitulos/P2C03-positron-quarto.html) | [Slides](https://jurimetria-usp.github.io/livro/slides/ambiente-trabalho/positron-quarto/index.html) |
| P2C04 | [Git e GitHub: versões, colaboração e proteção do projeto](https://jurimetria-usp.github.io/livro/capitulos/P2C04-git-github.html) | [Slides](https://jurimetria-usp.github.io/livro/slides/ambiente-trabalho/git-github/index.html) |
| P2C05 | [Agentes de inteligência artificial no projeto](https://jurimetria-usp.github.io/livro/capitulos/P2C05-agentes-projeto.html) | [Slides](https://jurimetria-usp.github.io/livro/slides/ambiente-trabalho/agentes-projeto/index.html) |

### 2. Tarde · Utilização do ecossistema · 2h

Seguir o exemplo integrado do Livro. Em duplas, organizar pastas e arquivos, gerar uma pequena base em R, conferir os registros em Python e produzir uma tabela em Quarto. Revisar as alterações e registrar a versão do trabalho no Git.

**Entrega proposta** — Projeto com dados de exemplo, código e relatório que o colega consiga reproduzir.

| Código | Capítulo do Livro | Apresentação |
| --- | --- | --- |
| P2C06 | [Um exemplo integrado do ecossistema](https://jurimetria-usp.github.io/livro/capitulos/P2C06-exemplo-integrado-ecossistema.html) | [Slides](https://jurimetria-usp.github.io/livro/slides/ambiente-trabalho/exemplo-integrado/index.html) |

### 3. Tarde · Início da anotação de processos · 2h

Usar o exemplo de decisões de pronúncia do Livro para distinguir processo, decisão e trecho de texto. Ler o livro de códigos, discutir categorias e testar o questionário em duas decisões. Depois do pré-teste, distribuir novas decisões para leitura independente por duas pessoas.

**Entrega proposta** — Fichas individuais com identificador da decisão, categoria, trecho que fundamenta a resposta e dúvida de classificação. Guardar as respostas originais para a manhã seguinte.

| Código | Capítulo do Livro | Apresentação |
| --- | --- | --- |
| P3C02 | [Análise de conteúdo de textos jurídicos](https://jurimetria-usp.github.io/livro/capitulos/P3C02-analise-conteudo.html) | [Slides](https://jurimetria-usp.github.io/livro/slides/construcao-dados/analise-conteudo/index.html) |

## Dia 2 — Da anotação à escolha do modelo

### 4. Manhã · Concordância e validação da anotação · 2h

Concluir as leituras independentes. Comparar respostas por pergunta, calcular a concordância observada e discutir o alfa de Krippendorff com o exemplo do Livro. Examinar uma divergência, revisar a regra ambígua e pedir a uma terceira pessoa que justifique a classificação final.

**Entrega proposta** — Quadro com respostas originais, decisão de consenso ou adjudicação e justificativa. Manter um registro das mudanças no livro de códigos.

| Código | Capítulo do Livro | Apresentação |
| --- | --- | --- |
| P3C02 | [Análise de conteúdo de textos jurídicos](https://jurimetria-usp.github.io/livro/capitulos/P3C02-analise-conteudo.html) | [Slides](https://jurimetria-usp.github.io/livro/slides/construcao-dados/analise-conteudo/index.html) |

### 5. Manhã · Número de processos · 2h

**Ponto para revisão** — O roteiro contempla duas perguntas possíveis. Os autores ainda podem escolher qual delas aprofundar.

- **Quantos processos temos?** Distinguir linhas de anotação, decisões e processos únicos. Conferir duplicidades, datas e identificadores. Contar processos distribuídos por unidade e mês, separando meses sem casos de meses sem informação.
- **Quantos processos precisamos anotar?** Definir população, critérios de inclusão e seleção aleatória. Discutir como precisão desejada e recursos disponíveis afetam o planejamento amostral. Um exercício de cálculo do tamanho da amostra exigirá complemento da Esmat.

**Entrega proposta** — Tabela de contagens e nota explicando a população, os critérios de seleção e a diferença entre processos e anotações.

| Código | Capítulo do Livro | Apresentação |
| --- | --- | --- |
| P3C03 | [Limpeza e estruturação de dados jurídicos](https://jurimetria-usp.github.io/livro/capitulos/P3C03-limpeza-estruturacao.html) | [Slides](https://jurimetria-usp.github.io/livro/slides/construcao-dados/limpeza-estruturacao/index.html) |
| P4C01 | [Uma Introdução à Estatística](https://jurimetria-usp.github.io/livro/capitulos/P4C01-introducao-estatistica.html) | [Slides](https://jurimetria-usp.github.io/livro/slides/descricao-fenomeno/introducao-estatistica/index.html) |
| P4C02 | [Análise descritiva de dados jurídicos](https://jurimetria-usp.github.io/livro/capitulos/P4C02-analise-descritiva.html) | [Slides](https://jurimetria-usp.github.io/livro/slides/descricao-fenomeno/analise-descritiva/index.html) |

### 6. Tarde · Modelo linear · 1h30

**Pergunta** — Como varia o valor médio da indenização entre grupos? Retomar a aplicação do Livro. Definir a amostra e a categoria de referência, ajustar uma regressão simples e acrescentar controles. Interpretar um coeficiente em reais e examinar os resíduos.

**Entrega proposta** — Comparação entre a diferença de médias observada e a diferença ajustada, com uma ressalva sobre causalidade.

| Código | Capítulo do Livro | Apresentação |
| --- | --- | --- |
| P5C01 | [Modelos Lineares](https://jurimetria-usp.github.io/livro/capitulos/P5C01-modelos-lineares.html) | [Slides](https://jurimetria-usp.github.io/livro/slides/explicacao-fenomeno/modelos-lineares/index.html) |

### 7. Tarde · Modelo logístico · 1h15

**Pergunta** — Como varia a probabilidade de procedência entre dois perfis de processos? Em um exemplo didático da Esmat, definir os desfechos incluídos, codificar a resposta binária e estimar um logit. Distinguir razão de chances e probabilidade prevista.

**Entrega proposta** — Duas probabilidades previstas e a diferença em pontos percentuais, com indicação dos atributos mantidos constantes.

| Código | Capítulo do Livro | Apresentação |
| --- | --- | --- |
| P5C02 | [Modelos Avançados](https://jurimetria-usp.github.io/livro/capitulos/P5C02-modelos-avancados.html) | [Slides](https://jurimetria-usp.github.io/livro/slides/explicacao-fenomeno/modelos-avancados/index.html) |

### 8. Tarde · Modelo de contagem · 1h15

**Pergunta** — Como varia o número esperado de processos novos por unidade e mês? Retomar a estrutura da tabela do item 5 em uma série didática com períodos comparáveis. Ajustar uma regressão de Poisson, interpretar a razão entre contagens esperadas e verificar sinais de sobredispersão.

**Entrega proposta** — Comparação de contagens previstas entre duas unidades ou períodos e explicação do papel do tempo de exposição.

| Código | Capítulo do Livro | Apresentação |
| --- | --- | --- |
| P5C02 | [Modelos Avançados](https://jurimetria-usp.github.io/livro/capitulos/P5C02-modelos-avancados.html) | [Slides](https://jurimetria-usp.github.io/livro/slides/explicacao-fenomeno/modelos-avancados/index.html) |

## Dia 3 — Tempo do processo e aplicação prática

### 9. Manhã · Análise de sobrevivência · 2h

**Pergunta** — Qual a probabilidade de um processo continuar pendente após 12 meses? Usar a base simulada do Livro. Definir distribuição como início, primeiro desfecho terminal como evento e fim da observação como censura para os pendentes. Construir curvas de Kaplan–Meier por faixa de valor da causa. Discutir o que muda se o interesse passar a ser apenas o acordo, diante de desfechos concorrentes.

**Entrega proposta** — Curvas com a estimativa de pendência aos 12 meses e uma explicação do problema de analisar apenas processos encerrados.

| Código | Capítulo do Livro | Apresentação |
| --- | --- | --- |
| P4C03 | [O tempo do processo: análise de duração](https://jurimetria-usp.github.io/livro/capitulos/P4C03-analise-sobrevivencia.html) | [Slides](https://jurimetria-usp.github.io/livro/slides/descricao-fenomeno/analise-sobrevivencia/index.html) |

### 10. Manhã · Modelo de Cox · 2h

**Pergunta** — Processos de maior valor terminam em outro ritmo? Manter a definição de evento do item 9. Ajustar o modelo de Cox por faixa de valor da causa e verificar a proporcionalidade das taxas com `cox.zph()`. Interpretar a razão de taxas entre os processos ainda pendentes e discutir por que ela não mede diretamente a redução do prazo em dias.

**Entrega proposta** — Interpretação de uma razão de taxas, acompanhada do diagnóstico e de uma limitação.

| Código | Capítulo do Livro | Apresentação |
| --- | --- | --- |
| P5C03 | [Modelos para o tempo do processo](https://jurimetria-usp.github.io/livro/capitulos/P5C03-modelos-duracao.html) | [Slides](https://jurimetria-usp.github.io/livro/slides/explicacao-fenomeno/modelos-duracao/index.html) |

### 11. Tarde · Oficina prática em grupos · 4h

Cada grupo escolhe uma pergunta dos itens 6 a 10 e trabalha com uma base didática adequada. A pequena amostra de anotações serve para discutir a qualidade da mensuração. Para estimar os modelos, usar bases previamente preparadas.

| Tempo | Trabalho do grupo |
| --- | --- |
| 30 min | Formular a pergunta e definir população, unidade de análise e desfecho. |
| 45 min | Conferir o dicionário, as exclusões, os valores ausentes e o número de processos. |
| 1h15 | Descrever os dados, justificar o método e gerar uma tabela ou figura. |
| 45 min | Produzir uma nota técnica em Quarto. Pedir a outro grupo que confira a interpretação. |
| 45 min | Apresentar os resultados e discutir o que os dados permitem concluir. |

**Entrega proposta** — Arquivo Quarto e relatório HTML com pergunta, fonte, critérios de seleção, código, resultado e limitações. Na revisão, conferir se o método responde à pergunta e se a conclusão pode ser reproduzida.

**Referências** — Usar o capítulo do método escolhido nos itens 6 a 10 e os dois apoios abaixo.

| Código | Capítulo do Livro | Apresentação |
| --- | --- | --- |
| P1C02 | [Da pergunta à conclusão](https://jurimetria-usp.github.io/livro/capitulos/P1C02-pergunta-dados-evidencia.html) | [Slides](https://jurimetria-usp.github.io/livro/slides/fundamentos/pergunta-dados-evidencia/index.html) |
| P2C06 | [Um exemplo integrado do ecossistema](https://jurimetria-usp.github.io/livro/capitulos/P2C06-exemplo-integrado-ecossistema.html) | [Slides](https://jurimetria-usp.github.io/livro/slides/ambiente-trabalho/exemplo-integrado/index.html) |

## Materiais específicos a preparar após a revisão

- Recapitulação de Jurimetria I e lista de verificação do ambiente.
- Decisões autorizadas para uso didático, formulário de anotação e livro de códigos.
- Bases, dicionários e scripts para os exemplos jurídicos de logit e Poisson. O capítulo de modelos avançados fornece o método. Os exemplos propostos para a Esmat precisam ser preparados.
- Roteiro da oficina final e modelo de nota técnica.
