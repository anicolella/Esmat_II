# Prompt da LLM · tráfico ou porte?

**Prompt v2.1, de 15/12/2026: versão definitiva para aplicar às demais sentenças.** Foi escrito a partir do [livro de códigos 2.1](../livro-de-codigos.md) e substitui o prompt v1 da oficina, que teve 86% de acerto nas perguntas em que as anotadoras concordaram e 56% nas adjudicadas. Os erros do v1 se concentraram nas perguntas 6, 7, 8, 9, 11 e 12, cujos critérios a versão 2.0 reescreveu; a versão 2.1 fechou as brechas que o teste do v2 mostrou.

Use estes arquivos juntos e sem alteração: o [questionário](../questionario.json) e os três textos abaixo formam uma só versão.

## Arquivos

| Arquivo | Para que serve |
| --- | --- |
| [sistema.txt](sistema.txt) | Instrução de sistema |
| [raciocinio.txt](raciocinio.txt) | Primeira etapa: o modelo lê a sentença e analisa cada pergunta com trecho, parte da sentença e raciocínio |
| [resposta.txt](resposta.txt) | Segunda etapa: o modelo converte a análise em JSON |
| [validador.json](validador.json) | Os três textos no formato da API do validador, para criar o prompt em lote |
| [prompt-completo.txt](prompt-completo.txt) | As duas etapas em uma chamada só, com as perguntas embutidas, para usar fora do validador |

As orientações de cada pergunta ficam no [questionário](../questionario.json). No validador, elas entram no prompt pelo marcador `{{questions_block}}`. Por isso, o questionário 2.1 precisa estar importado no projeto; com o questionário da oficina, o prompt usa os critérios antigos.

Depois de mudar o questionário ou um dos três textos, gere de novo os dois últimos arquivos:

```bash
uv run --no-project python wiki/anotacao/scripts/gerar_prompt.py
```

## Como aplicar no validador

1. Crie o projeto e importe [questionario.json](../questionario.json) na aba Questionário.
2. Envie os PDFs das sentenças.
3. Cadastre a configuração de LLM do projeto (provedor, modelo e chave). Na oficina, usamos OpenRouter com `gpt-6-luna`, a US$ 0,07 por 24 sentenças.
4. Na tela de prompts, escolha "Lote (todas as perguntas)" e cole os três textos: [sistema.txt](sistema.txt) em "System Prompt", [raciocinio.txt](raciocinio.txt) em "Cot Prompt" e [resposta.txt](resposta.txt) em "Structured Prompt". Pela API, use o corpo de [validador.json](validador.json) depois de preencher provedor, modelo e configuração.
5. Na página de documentos, aloque as sentenças em um conjunto (desenvolvimento ou teste) e rode a avaliação nesse conjunto. A avaliação só processa documentos alocados.

O validador grava a resposta da LLM em todas as sentenças do conjunto. As métricas de acerto usam só as que têm padrão-ouro (adjudicação ou consenso de duas leituras). As respostas saem pela API, em `/evaluation-runs/{id}/results`; a interface não exporta essa tabela.

## Teste

O v2 e o v2.1 foram rodados nas 24 sentenças adjudicadas da oficina. Os resultados e a revisão das divergências estão no [livro de códigos](../livro-de-codigos.md#teste-do-prompt-com-as-versões-20-e-21). Em resumo, pelas regras novas o acerto estimado fica perto de 97%; a pergunta 6 (indícios de comércio) é a menos estável entre rodadas.

## Antes de confiar nas respostas

- Valide o prompt em uma amostra anotada com o livro de códigos 2.1. O padrão-ouro da oficina seguiu a versão 0.1 e tem erros que as regras novas corrigem, como o § 4º reconhecido e registrado como "Não discutido". Comparar o v2.1 com esse padrão-ouro mede as duas versões ao mesmo tempo.
- Na pergunta 6, a opção "Dinheiro em notas trocadas" passou a se chamar "Dinheiro apreendido", e os rótulos das perguntas 7 e 11 mudaram. As respostas da versão 0.1 não são comparáveis às da versão 2.1 nessas perguntas.
- Mantenha separados o conjunto em que se ajusta o prompt e o conjunto de teste, e congele o prompt antes do teste (P3C02, "O modelo de linguagem como codificador").
