# Oficina — Tráfico ou porte? Anotação de sentenças e validação

**Proposta para os itens 3 (dia 1, tarde, 2h) e 4 (dia 2, manhã, 2h) do [programa](../PROGRAMA.md).** Situação em 13/12/2026: rascunho para aprovação dos responsáveis. A proposta substitui o exemplo de pronúncias por um projeto próprio da Esmat. O programa e o registro de decisões só mudam depois do aval.

## Pergunta de trabalho

Que elementos da sentença acompanham a decisão de condenar por tráfico (art. 33 da Lei nº 11.343/2006) ou de desclassificar a conduta para porte para consumo (art. 28)?

Ao final, a turma deverá conseguir:

- transformar sentenças em dados por meio de um livro de códigos;
- medir a concordância entre leitores independentes e diagnosticar as divergências;
- produzir um padrão-ouro por adjudicação;
- avaliar se um modelo de linguagem anota como as pessoas.

A pergunta se inspira na apresentação "Árvore de decisão aplicada ao direito", de José de Jesus Filho, feita com 279 acórdãos do TJSP sobre o pedido de desclassificação. Aqui, construímos a base do zero, com sentenças de primeira instância e já depois do Tema 506 do STF.

## Preparação

**Livro**

| Código | Capítulo | Apresentação |
| --- | --- | --- |
| P3C02 | [Análise de conteúdo de textos jurídicos](https://jurimetria-usp.github.io/livro/capitulos/P3C02-analise-conteudo.html) | [Slides](https://jurimetria-usp.github.io/livro/slides/construcao-dados/analise-conteudo/index.html) |

**Materiais da Esmat nesta pasta**

- [Livro de códigos](livro-de-codigos.md): 15 perguntas em 5 seções. A versão 0.1 foi usada na oficina; a versão 2.1, de 15/12/2026, é a definitiva, com critérios reescritos a partir das divergências observadas e testados com a LLM.
- [questionario.json](questionario.json): o mesmo questionário (versão 2.1), para importar no validador.
- [Prompt da LLM](prompt/README.md): prompt v2.1, versão definitiva para aplicar às demais sentenças.
- [Base completa](base-completa.md): coleta de todos os julgados de novembro de 2026 na CJPG, anotação pela LLM e base para análise (scripts `baixar_base_cjpg.R`, `anotar_llm.py` e `estruturar_base.R`). Análise da base no [relatório](relatorio/relatorio.pdf) (estatísticas descritivas, regressão logística e LightGBM).
- [Guia da plataforma](guia-plataforma.md): uma página para os participantes.
- [anotacao.qmd](anotacao.qmd): slides complementares (o caso, o livro de códigos e as regras da anotação).
- [scripts/coletar_cjpg_tjsp.R](scripts/coletar_cjpg_tjsp.R): coleta as sentenças e sorteia a amostra.
- [scripts/montar_amostra.R](scripts/montar_amostra.R): organiza os PDFs e separa o pré-teste.

**Dados.** Sentenças de tráfico do Banco de Sentenças (CJPG) do TJSP, com assunto "Tráfico de Drogas e Condutas Afins" (código 3608). São ações por tráfico (procedimento da Lei Antitóxicos ou ordinário) disponibilizadas entre 1º e 7/11/2026. A amostra tem 59 sentenças de mérito, uma por processo, com 8 a 35 mil caracteres, o que permite lê-las em 12 a 15 minutos. O sorteio é estratificado pelo desfecho apontado numa triagem automática do dispositivo: 36 condenações, 12 absolvições e todas as 11 desclassificações elegíveis (a cota era 14). Duas sentenças vão para o pré-teste e 57 para a anotação. O script [coletar_cjpg_tjsp.R](scripts/coletar_cjpg_tjsp.R) refaz a coleta e registra os critérios.

- **Por que não o TJTO.** O [portal de jurisprudência do TJTO](https://jurisprudencia.tjto.jus.br/consulta) bloqueia o acesso automatizado e passou a exigir CAPTCHA durante os testes de 13/12/2026, por isso não houve coleta. Para uma base do TJTO, o caminho é o pedido institucional por meio da Esmat.
- **Recortes da amostra.** O recorte por tamanho e a exclusão do juizado servem à oficina e devem ser declarados em qualquer análise.
- **Estratificação e pesos.** A desclassificação é rara (cerca de 2,5% das sentenças com texto na busca) e quase não apareceria num sorteio simples. A amostra a sobrerrepresenta. Proporções e modelos (itens 5 e 7) devem usar o peso gravado em `dados/tjsp/coleta.csv`.
- **Texto ausente na busca.** Quase metade dos documentos aparece na busca sem texto. Para não restringir a amostra às que têm texto (P3C02), baixamos o PDF desses documentos antes do sorteio. Eram certidões de trânsito em julgado, de uma página, e não sentenças.
- **Guarda dos arquivos.** Os PDFs e as bases ficam em `dados/`, fora do git, porque trazem nomes de réus. As decisões judiciais são atos oficiais (Lei nº 9.610/1998, art. 8º, IV), mas não exibimos nomes nos slides.

**Plataforma.** Validador (LegalAnno), em <https://labped.direitorp.usp.br>, com contas criadas pelos professores. O validador lê o PDF ao lado do questionário, calcula o alfa de Krippendorff por pergunta, monta a fila de adjudicação e avalia prompts com separação entre desenvolvimento e teste.

### Lista de preparação dos professores

1. A partir da raiz do projeto, rodar `Rscript wiki/anotacao/scripts/coletar_cjpg_tjsp.R 01/11/2026 07/11/2026` e depois `Rscript wiki/anotacao/scripts/montar_amostra.R`.
2. Criar o projeto no validador: estilo IAA, atribuição aleatória.
3. Importar `questionario.json` na aba Questionário. Depois:
   - marcar a pergunta 15 como fora da avaliação, porque o importador não lê esse campo;
   - conferir as condições das perguntas 4, 5 e 7 e da seção Pena.
4. Enviar os PDFs de `dados/upload/`. Os 2 do pré-teste ficam de fora e vão para a projeção. Envie só o número de sentenças que a turma consegue ler, cerca de 1,5 por participante (cada uma com 2 leitores, ou seja, 3 por pessoa). A atribuição aleatória distribui todos os documentos do projeto e sorteia os leitores de cada um de forma independente, então confira a carga por pessoa e equilibre à mão, se preciso. As demais sentenças ficam para uma segunda rodada. A LLM só pode ser avaliada nas sentenças com padrão-ouro.
5. Separar 70% para desenvolvimento e 30% para teste (aba Documentos).
6. Criar as contas e incluir todos como anotadores e adjudicadores.
7. Fazer uma anotação de prática completa e conferir a exportação CSV.
8. Cadastrar a chave da LLM na aba Modelos LLM e testar.

## Prática orientada

### Item 3 · dia 1 · 2h

| Tempo | Atividade |
| --- | --- |
| 15 min | A pergunta do projeto: "de onde vêm os dados de uma árvore de decisão?" Unidade de análise, livro de códigos e confiabilidade, com os slides do P3C02 e o complemento da Esmat |
| 25 min | Pré-teste em grupo com as 2 sentenças projetadas: cada pessoa responde sozinha, depois a turma compara e propõe ajustes. As sentenças do pré-teste não entram na concordância |
| 10 min | Ajustar o livro de códigos (versão 1.0), atualizar e travar o questionário, distribuir os acessos |
| 60 min | Anotação independente: 2 leitores por sentença, 3 a 4 sentenças por pessoa (5 a 15 páginas cada), sem conversa sobre os casos |
| 10 min | Registrar dúvidas na pergunta 15; guardar as respostas para o dia seguinte |

**O que conferir antes de avançar:** todas as pessoas abriram uma sentença, viram as seções condicionais aparecerem e salvaram uma resposta.

### Item 4 · dia 2 · 2h

| Tempo | Atividade |
| --- | --- |
| 20 min | Concluir as anotações pendentes |
| 30 min | Painel de concordância do validador. Exportar o CSV e calcular, em R, a concordância observada e o alfa com `alfa_por_pergunta()` (P3C02, "Dos dados da plataforma ao coeficiente"). Quais perguntas têm alfa baixo? Quais têm concordância alta e alfa baixo? |
| 30 min | Diagnóstico: escolher uma pergunta com alfa baixo (provavelmente a 7) e examinar as sentenças divergentes. É desatenção, regra ambígua, categoria inadequada ou ambiguidade do texto? Cada pessoa adjudica sentenças que não anotou e registra a justificativa |
| 40 min | LLM como codificador: prompt a partir do livro de códigos, rodada no conjunto de desenvolvimento, exame dos erros, congelamento e teste único. Comparar com a concordância humana e separar consensos de casos adjudicados (P3C02, "O modelo de linguagem como codificador") |

## Trabalho prático

- **Grupos:** trabalho individual na anotação; turma inteira no diagnóstico e na adjudicação.
- **Produtos:**
  - anotações completas no validador;
  - um quadro com a pergunta examinada: respostas originais, decisão adjudicada e justificativa;
  - o registro de alterações do livro de códigos.
- **Critérios:** independência da anotação, justificativa da adjudicação com base no texto e leitura do alfa com o número efetivo de casos.

## Discussão

- O padrão-ouro registra a leitura correta ou a leitura que prevaleceu (Aroyo e Welty, no P3C02)?
- A divergência na pergunta sobre o depoimento policial é falha do instrumento ou característica do conceito?
- Uma base de sentenças responde a perguntas sobre o tempo do processo? Não: só contém casos encerrados (P4C03). Para o tempo, precisamos da coorte de processos distribuídos, tema do dia 3.

## Continuidade possível (depende de aprovação)

- **Item 5:** distinguir sentença, processo e réu na base anotada.
- **Item 7:** logit da probabilidade de desclassificação por gramas, droga e reincidência.
- **Oficina do dia 3:** árvore de decisão com a mesma base (P5C04).
- **Itens 9 e 10:** tempo até a sentença numa coorte de ações penais por tráfico distribuídas no TJTO, obtida no DataJud.

## Pendências

- Aval dos responsáveis para substituir o exemplo de pronúncias.
- Lista de participantes para a criação das contas.
- Renderização dos slides complementares, só com autorização.
