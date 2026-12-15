# Livro de códigos · tráfico ou porte?

**Versão 2.1, de 15/12/2026, definitiva para a aplicação às demais sentenças.** A versão 0.1 foi usada na oficina de 14 e 15/12/2026 (24 sentenças com duas leituras e adjudicação). A versão 2.0 trocou os critérios que geraram divergência por regras operacionais: onde procurar, que palavras contam e o que fazer nos casos de fronteira. A versão 2.1 fecha as brechas que apareceram quando o prompt v2 foi testado nas 24 sentenças. As alterações estão no [registro de alterações](#registro-de-alterações) e não valem para as anotações já feitas.

O mesmo texto alimenta o [questionário do validador](questionario.json) e o [prompt da LLM](prompt/README.md). Se mudar uma regra aqui, mude também a orientação da pergunta no questionário e gere o prompt de novo.

## Pergunta de pesquisa

Que elementos da sentença acompanham a decisão de condenar por tráfico (art. 33 da Lei nº 11.343/2006) ou de desclassificar a conduta para porte para consumo pessoal (art. 28)? O art. 28, § 2º, manda o juiz considerar a natureza e a quantidade da droga, o local e as condições da ação, as circunstâncias sociais e pessoais, a conduta e os antecedentes. Desde o julgamento do RE 635.659 (Tema 506 do STF, 2024), presume-se usuário quem traz consigo até 40 gramas de maconha, salvo prova de comercialização.

A ideia vem de uma apresentação de árvore de decisão com acórdãos do TJSP sobre o pedido de desclassificação. Aqui, partimos da sentença de primeira instância e construímos a base do zero.

## Unidade de análise

- **A sentença, em relação a um réu.** Cada documento é uma sentença.
- **Mais de um réu:** anote apenas o primeiro réu nomeado no dispositivo. Drogas, quantidades, prisão e pena referem-se a esse réu. Se a sentença não separa a apreensão por réu, use a apreensão total.
- **Mais de uma sentença no mesmo PDF** (por exemplo, a sentença e uma decisão de embargos): anote a primeira sentença de mérito e registre a situação na pergunta 15.

## Como ler a sentença

A sentença criminal do TJSP tem quatro partes. Saber onde cada uma começa resolve boa parte das dúvidas.

| Parte | Como reconhecer | O que se tira dela |
| --- | --- | --- |
| Relatório | Do início até "É o relatório", "Relatei" ou "Fundamento e decido" | Denúncia, prisão, pedidos das partes, alegações finais |
| Fundamentação | De "Fundamento e decido" até a dosimetria ou o dispositivo | Provas, depoimentos, indícios, tese acolhida ou rejeitada |
| Dosimetria | "Passo à dosimetria", "primeira fase", "segunda fase", "terceira fase" | Antecedentes, reincidência, § 4º, pena |
| Dispositivo | "Ante o exposto", "Posto isso", "Diante do exposto", "julgo procedente" | Desfecho, pena final, regime, prisão, recurso em liberdade |

Ordem de prioridade quando as partes divergem: dispositivo, depois dosimetria, depois fundamentação, depois relatório. Uma alegação no relatório nunca prevalece sobre o que o juiz decide.

## Regras gerais

1. **Responda pelo que a sentença diz.** Não presuma o que "normalmente" acontece nem complete com conhecimento do processo. Se a informação não está escrita, a resposta é "Não informado" ou o campo fica em branco.
2. **"Não" é diferente de "Não informado".** "Não" exige uma afirmação da sentença (réu primário, réu solto, nenhuma prisão). "Não informado" vale quando ela nada diz.
3. **Relatar não é reconhecer.** A acusação alega, a defesa pede, o juiz decide. Salvo indicação contrária, as perguntas tratam do que o juiz decide.
4. **Números em gramas e em meses, sem separador de milhar.** 11,101 kg = 11101 g. 2,47 g = 2.47 (use ponto, ou a vírgula que o campo aceitar). 5 anos e 10 meses = 70 meses. Confira a conversão antes de salvar; a maior parte das divergências numéricas da oficina foi de unidade.
5. **Leia de forma independente.** Não converse sobre os casos durante a anotação. Dúvidas vão para a pergunta 15.

## Perguntas

### Seção 1 · Desfecho e pedido

**1. Qual foi o desfecho quanto ao crime de tráfico (art. 33)?** · escolha única

Leia o dispositivo e procure o nome do réu selecionado.

| Opção | Quando usar | Exemplos de redação |
| --- | --- | --- |
| Condenação por tráfico | O dispositivo condena pelo art. 33 (caput ou § 1º), com ou sem § 4º, com ou sem causas de aumento do art. 40, isolado ou com outros crimes | "julgo procedente… para condenar… como incurso no art. 33"; "julgo parcialmente procedente… e condeno… no art. 33, caput e § 4º" |
| Desclassificação para o art. 28 | O dispositivo desclassifica a imputação de tráfico para o art. 28, mesmo que em seguida declare extinta a punibilidade, aplique as medidas do art. 28 ou remeta os autos ao Juizado | "desclassifico a conduta para a prevista no art. 28"; "operada a desclassificação, determino a remessa ao JECRIM" |
| Absolvição | O dispositivo absolve o réu da imputação do art. 33 (art. 386 do CPP), ainda que o condene por outro crime | "absolvo… da imputação do art. 33, com fundamento no art. 386, VII" |
| Outro | Qualquer outro desfecho quanto ao art. 33 | Art. 33, § 3º (uso compartilhado); desclassificação para crime diferente do art. 28; extinção da punibilidade sem exame do mérito; nulidade; declínio de competência; condenação só pelo art. 35 sem imputação do art. 33 |

Casos de fronteira:
- "Parcialmente procedente" com condenação pelo art. 33 é condenação. A procedência parcial costuma vir de uma causa de aumento afastada ou de outro crime absolvido.
- "Condeno… como incurso no art. 28", quando a denúncia imputava o art. 33, é desclassificação, mesmo sem a palavra "desclassifico".
- O pedido de desclassificação feito pela defesa não é desfecho. Só conta a desclassificação que o juiz declara no dispositivo.

**2. A sentença registra pedido da defesa de desclassificação para o art. 28?** · sim ou não

- **Sim** quando a sentença atribui ao defensor (alegações finais, memoriais, debates orais, resposta à acusação) o pedido de desclassificação para o art. 28 ou para "uso próprio" ou "consumo pessoal", como pedido principal ou subsidiário. Também conta quando o juiz responde à tese ("não há falar em desclassificação para o art. 28, como pretende a defesa").
- **Não** quando a defesa só pede absolvição, redução de pena ou outra desclassificação (por exemplo, para o § 3º), ou quando a sentença não menciona pedido algum.

Casos de fronteira:
- A versão do réu no interrogatório ("a droga era para meu consumo") não é pedido da defesa. Só conta se o defensor transforma essa versão em pedido.
- A desclassificação feita de ofício pelo juiz, sem pedido, é "Não".
- O pedido do Ministério Público de desclassificação é "Não" nesta pergunta; registre na pergunta 15.

### Seção 2 · Apreensão e prova

**3. Quais drogas foram apreendidas?** · múltipla escolha: Maconha, Cocaína, Crack, Outra, Não informado

Marque todas as drogas que a sentença atribui ao réu selecionado, inclusive as encontradas na casa ou no veículo dele.

| Opção | Inclui | Não inclui |
| --- | --- | --- |
| Maconha | Maconha, *Cannabis sativa*, skunk, flor de maconha, maconha prensada | Haxixe, "dry", "ice" e outros extratos, que vão em Outra |
| Cocaína | Cocaína em pó, pinos ou eppendorfs de cocaína, pasta base | Pedras |
| Crack | Crack, "pedras", cocaína em pedra, cocaína na forma de crack | Cocaína em pó |
| Outra | Ecstasy (MDMA), LSD, lança-perfume, K (cetamina), haxixe, dry, ice, drogas sintéticas, medicamentos controlados | Substâncias de corte (lidocaína, cafeína) |
| Não informado | A sentença não diz qual droga foi apreendida | Só pode ser marcado sozinho |

Use o laudo toxicológico quando ele contradiz a denúncia ou os depoimentos. Se a sentença diz "cocaína e crack" sem detalhar, marque os dois.

**4. Quantos gramas de maconha?** · número; aparece só se "Maconha" foi marcada

Escolha o peso nesta ordem e pare no primeiro que encontrar:
1. Massa líquida do laudo definitivo (exame químico-toxicológico).
2. Massa líquida do laudo de constatação provisória.
3. Massa bruta, de qualquer laudo ou do auto de apreensão.

Regras:
- Some todas as porções e formas de maconha da pergunta 3 (por exemplo, 71 g de maconha mais 11 g de flor de maconha = 82). Não some haxixe nem extratos.
- Converta quilos em gramas sem separador de milhar: 11,101 kg = 11101.
- Se a sentença dá o peso de parte das porções, some o que estiver pesado e registre na pergunta 15.
- Deixe em branco se a sentença não informa o peso, mesmo que informe o número de porções.

**5. Quantos gramas de cocaína e crack, somados?** · número; aparece se "Cocaína" ou "Crack" foi marcada

As mesmas regras da pergunta 4, somando cocaína em pó e crack. Não some outras drogas.

**6. Que indícios de comércio a sentença menciona?** · múltipla escolha

Esta foi a pergunta com mais divergência na oficina. A regra agora depende do lugar do texto, não da importância que o leitor atribui ao indício.

- **Onde procurar:** só na fundamentação e na dosimetria, isto é, depois de "Fundamento e decido" (ou equivalente). Contam a voz do juiz e os depoimentos que ele transcreve ou resume na fundamentação.
- **Não marque** o que aparece só na denúncia, no relatório ou nas alegações das partes.
- **Marque mesmo que o juiz conclua pelo uso próprio.** A pergunta registra o que a sentença menciona, não o que a convenceu.

| Opção | Marque quando a fundamentação menciona | Não basta |
| --- | --- | --- |
| Droga fracionada ou embalada | Porções, invólucros, eppendorfs, pinos, trouxinhas, papelotes, pedras individualizadas, tijolos, "embalada para venda" | Uma única embalagem com toda a droga |
| Dinheiro apreendido | Qualquer quantia em dinheiro apreendida com o réu, em notas miúdas ou não | Dinheiro mencionado só como renda do réu |
| Balança ou outros petrechos | Balança de precisão, embalagens vazias (pinos, eppendorfs, saquinhos), plástico filme, máquina seladora, tesoura, faca ou lâmina com resíduo, rádio comunicador, caderno ou anotações de contabilidade do tráfico | Celular sem referência a conversas de venda |
| Local conhecido de venda | "Ponto de venda", "biqueira", "local conhecido pelo tráfico", "ponto de tráfico", "área dominada pelo tráfico" | Bairro pobre ou periferia, sem referência ao tráfico |
| Denúncia anônima ou investigação prévia | Denúncia anônima, informação recebida pela polícia, reclamações de moradores, investigação, campana, monitoramento, interceptação ou mandado de busca, desde que anteriores à abordagem | Patrulhamento de rotina; "atitude suspeita" sem informação prévia; inquérito, perícia de celulares ou investigação feitos depois da apreensão |
| Nenhum mencionado | Nenhum dos anteriores aparece na fundamentação | Só pode ser marcado sozinho |

**7. A prova da autoria se resume aos depoimentos de policiais?** · sim ou não; aparece se houve condenação ou desclassificação

Na versão 0.1, a pergunta falava em "apoiar-se principalmente", e o peso de cada prova ficava ao juízo de quem lia. A versão 2.0 troca o peso por uma lista de verificação. Na parte da fundamentação que trata da autoria, veja se o juiz cita alguma destas provas para atribuir a droga ao réu:

| Prova independente da palavra policial | Exemplos |
| --- | --- |
| Confissão do réu, em juízo ou na delegacia | "O réu confessou a posse"; "admitiu que a droga era sua, mas para consumo" (a confissão qualificada também conta) |
| Testemunha que não é policial | Vizinho, usuário que comprou do réu, corréu que o incrimina |
| Prova técnica ou documental de autoria | Interceptação telefônica, mensagens de celular, imagens ou vídeo, relatório de investigação com campana documentada |

- **Sim** quando o juiz não cita nenhuma prova da lista. A autoria repousa nos depoimentos de policiais (militares, civis, guardas municipais, federais).
- **Não** quando o juiz cita pelo menos uma prova da lista para a autoria.

Casos de fronteira:
- A apreensão da droga, o laudo toxicológico e o auto de exibição provam a materialidade, não a autoria. Não contam como prova independente.
- A "confissão informal" que só os policiais relatam ("o réu admitiu aos policiais que vendia") é palavra policial. Não conta.
- A negativa do réu e a versão da defesa não mudam a resposta.
- Na desclassificação, a pergunta trata da autoria da posse.

**8. Houve prisão em flagrante?** · Sim, Não, Não informado

- **Sim** quando a sentença diz que o réu foi preso em flagrante, recebeu voz de prisão, foi autuado em flagrante ou conduzido preso à delegacia no momento da apreensão. Também quando menciona o auto de prisão em flagrante (APF), a conversão do flagrante em preventiva ou a liberdade provisória concedida na audiência de custódia após o flagrante.
- **Não** quando a sentença afirma que não houve prisão no momento da apreensão. Por exemplo: a droga foi achada em busca sem a presença do réu, ou o réu foi denunciado depois de investigação, sem prisão.
- **Não informado** quando a sentença narra a abordagem e a apreensão sem dizer que o réu foi preso.

A prisão no momento da apreensão é flagrante, ainda que o réu tenha sido solto depois. O que acontece depois é assunto da pergunta 11.

### Seção 3 · Réu e fundamentos

**9. A sentença reconhece reincidência ou maus antecedentes?** · Sim, Não, Não informado

Procure na dosimetria (primeira e segunda fases) e na discussão do § 4º.

- **Sim** quando o juiz reconhece reincidência ou maus antecedentes do réu: agrava a pena pela reincidência, aumenta a pena-base por maus antecedentes ou nega o § 4º por esse motivo.
- **Não** quando a sentença afirma que o réu é primário ou de bons antecedentes, ou quando reconhece o § 4º, que exige primariedade e bons antecedentes.
- **Não informado** quando a sentença não trata do tema. É a resposta comum nas absolvições e desclassificações.

Casos de fronteira:
- Processos em andamento, inquéritos e atos infracionais não são reincidência nem maus antecedentes (Súmula 444 do STJ). Se o juiz os usa para negar o § 4º por "dedicação a atividades criminosas", a resposta aqui continua sendo "Não" (se o réu é declarado primário) ou "Não informado".
- "Pena-base no mínimo legal" sem menção a antecedentes é "Não informado".
- "Tecnicamente primário, mas com maus antecedentes" é "Sim".
- Condenação anterior só conta quando a sentença a chama de reincidência ou de maus antecedentes, ou informa o trânsito em julgado. Condenação anterior sem essas indicações, usada para negar o § 4º ("não se trata de traficante iniciante"), segue a regra dos processos em andamento.

**10. A sentença menciona o Tema 506 do STF ou o RE 635.659?** · sim ou não

- **Sim** com qualquer menção ao Tema 506, ao RE 635.659, ao critério dos 40 gramas ou das seis plantas fêmeas, ou ao julgamento do STF sobre o porte de maconha para consumo, em qualquer parte da sentença, para aplicar ou para afastar.
- **Não** sem nenhuma dessas menções.

**11. O réu estava preso quando a sentença foi proferida?** · Sim, Não, Não informado

A pergunta trata da situação do réu antes de a sentença decidir sobre a prisão. Vale a custódia por este processo.

| Resposta | Sinais na sentença |
| --- | --- |
| Sim | "Réu preso"; "encontra-se recolhido"; "permaneceu preso durante a instrução"; "mantenho a prisão preventiva"; "recomende-se o réu na prisão em que se encontra"; "expeça-se alvará de soltura" ou "revogo a preventiva" (só se solta quem está preso); "expeça-se guia de recolhimento provisória"; prisão domiciliar em substituição à preventiva |
| Não | "Respondeu ao processo em liberdade"; "liberdade provisória concedida"; "poderá recorrer em liberdade, como respondeu ao processo"; "expeça-se mandado de prisão" (só se manda prender quem está solto); só medidas cautelares diversas da prisão, como monitoramento eletrônico |
| Não informado | Nenhum dos sinais acima |

Casos de fronteira:
- "Concedo o direito de recorrer em liberdade", sem alvará de soltura e sem outra menção à prisão, é "Não informado".
- Preso em flagrante e solto na audiência de custódia é "Não" se a sentença registra a soltura. A prisão em flagrante vai na pergunta 8.
- Se a sentença diz apenas que o réu está preso por outro processo, a resposta é "Não", e o caso vai para a pergunta 15.
- A menção ao tempo de prisão provisória para a detração mostra que o réu esteve preso, não que continua preso. Sozinha, não basta para "Sim".
- A revogação de medidas cautelares diversas da prisão ("revogadas as medidas cautelares então fixadas") indica réu solto: "Não".

### Seção 4 · Pena (aparece só se a resposta à pergunta 1 foi condenação por tráfico)

**12. Tráfico privilegiado (art. 33, § 4º)?** · Reconhecido, Afastado, Não discutido

Procure na terceira fase da dosimetria e no dispositivo. Contam as expressões "§ 4º", "redutor", "tráfico privilegiado", "privilégio" e "causa de diminuição do art. 33".

- **Reconhecido** quando o juiz aplica a redução, em qualquer fração de 1/6 a 2/3. Também quando o dispositivo condena no "art. 33, caput e § 4º".
- **Afastado** quando o juiz examina o § 4º e o nega, mesmo em uma frase: por reincidência, maus antecedentes, dedicação a atividades criminosas, integração a organização criminosa, quantidade ou natureza da droga.
- **Não discutido** quando nenhuma das expressões aparece na dosimetria nem no dispositivo.

Casos de fronteira:
- Atenuantes da segunda fase (confissão, menoridade relativa) não são o § 4º.
- "Ausentes causas de aumento ou de diminuição", sem menção ao § 4º ou ao redutor, é "Não discutido".
- O pedido da defesa que o juiz deixa sem resposta é "Não discutido".

**13. Qual a pena privativa de liberdade definitiva pelo tráfico, em meses?** · número

- Use a pena do art. 33 ao fim da terceira fase ("pena definitiva", "tornando-a definitiva"), antes da soma com outros crimes e sem detração. Não use a pena-base (primeira fase) nem a intermediária (segunda fase), salvo quando a sentença diz que a pena se torna definitiva nesse patamar.
- Converta para meses: anos × 12 + meses; ignore os dias e a multa. Exemplos: 5 anos = 60; 1 ano e 8 meses = 20; 6 anos, 5 meses e 15 dias = 77.
- A substituição por penas restritivas de direitos não muda a resposta: registre a pena privativa fixada.
- Se a sentença só informa a pena total de vários crimes, use a total e registre na pergunta 15.

Confira: a pena do tráfico vai de 1 ano e 8 meses (20 meses, com o redutor máximo) a 15 anos (180 meses), salvo causas de aumento. Um número abaixo de 20 quase sempre indica pena digitada em anos.

### Seção 5 · Registro

**14. Data da sentença** · data

Escolha a data nesta ordem:
1. Sentença proferida em audiência: a data da audiência ("Aos 29 de outubro de 2026…", "Data da audiência: 29/10/2026").
2. Data no fecho da sentença, antes da assinatura ("São Paulo, 4 de novembro de 2026").
3. Data da assinatura digital no rodapé ("assinado digitalmente… liberado nos autos em 04/11/2026").

Não use a data de disponibilização no diário nem a data em que o PDF foi baixado. Confira o mês e o ano; na oficina, as divergências foram de mês trocado.

**15. Trecho e dúvidas** · texto livre, opcional, fora da concordância

Copie o trecho que sustenta a resposta mais difícil, indicando o número da pergunta, e registre dúvidas de classificação e os casos que as regras mandam anotar aqui.

## Tipos de pergunta e medida de concordância

| Perguntas | Tipo | Medida no validador |
| --- | --- | --- |
| 1, 8, 9, 11, 12 | Escolha única | Alfa nominal e kappa |
| 2, 7, 10 | Sim ou não | Alfa nominal e kappa |
| 3, 6 | Múltipla escolha | Alfa com distância MASI |
| 4, 5, 13 | Número | ICC |
| 14 | Data | Alfa nominal |
| 15 | Texto livre | Não medida |

As perguntas condicionais (4, 5, 7, 12 e 13) têm menos casos para a concordância. Ao interpretar o alfa, informe o número efetivo de sentenças (P3C02).

## O que a oficina mostrou

Concordância entre as anotadoras nas 24 sentenças com duas leituras (versão 0.1), e acerto da LLM (prompt v1) contra o padrão-ouro:

| Pergunta | Alfa humano | Acerto da LLM (v1) | Origem das divergências | Mudança nas versões 2.0 e 2.1 |
| --- | --- | --- | --- | --- |
| 1. Desfecho | 0,86 | 96% | "Parcialmente procedente" lido como outro desfecho | Exemplos de redação e casos de fronteira |
| 2. Pedido de desclassificação | 0,61 | 88% | Versão do réu confundida com pedido da defesa | Só conta o pedido do defensor |
| 4 e 5. Gramas | — | 17/17 e 14/18 | Quilos digitados como gramas; bruto contra líquido; porções esquecidas | Ordem dos pesos e regra de conversão |
| 6. Indícios de comércio | −0,01 | 50% | Indícios tirados do relatório e da denúncia | Só a fundamentação conta; lista do que basta e do que não basta |
| 7. Depoimento de policiais | 0,15 | 38% | Critério "principalmente" | Lista de provas independentes |
| 8. Flagrante | 0,40 | 71% | Narrativa da abordagem lida como flagrante | Palavras que contam; narrativa sem prisão é "Não informado" |
| 9. Reincidência | 0,37 | 67% | "Não" contra "Não informado" | Quando o silêncio vale "Não informado" |
| 11. Réu preso | 0,43 | 79% | Situação antes ou depois da sentença | Situação antes da decisão, com sinais de cada resposta |
| 12. § 4º | 0,05 | 38% | Atenuantes confundidas com o redutor; silêncio contra recusa | Expressões que contam; casos de fronteira |
| 13. Pena | — | 12/13 | Pena digitada em anos | Exemplos e faixa de conferência |
| 14. Data | 0,84 | 96% | Mês trocado; data da audiência contra liberação | Ordem das datas |

O padrão-ouro da oficina também tem erros que estas regras corrigem. Por exemplo, em uma das sentenças o § 4º foi reconhecido, e a adjudicação registrou "Não discutido". Por isso, o acerto da LLM nas perguntas adjudicadas mede o modelo e a adjudicação ao mesmo tempo.

## Teste do prompt com as versões 2.0 e 2.1

Em 15/12/2026, os prompts v2 (livro 2.0) e v2.1 (livro 2.1) foram rodados nas mesmas 24 sentenças, num projeto de teste do validador (OpenRouter, `gpt-6-luna`, US$ 0,08 por rodada).

- Contra o padrão-ouro da oficina, o acerto ficou em 76%, contra 75% do v1. O número engana, porque esse padrão-ouro seguiu a versão 0.1.
- Revisadas uma a uma com o trecho citado pelo modelo, cerca de 63 das 71 divergências do v2 eram respostas certas pelas regras 2.0. O padrão-ouro estava errado, por exemplo, nas 8 divergências do § 4º e nas confissões em juízo da pergunta 7. O acerto estimado pelas regras novas fica perto de 97%. É uma estimativa de revisão, não uma adjudicação formal.
- Os erros reais do v2 deram origem às mudanças da versão 2.1 (registro abaixo). No v2.1, os cinco casos que motivaram as mudanças saíram corretos.
- Entre duas rodadas, 21 das 336 respostas mudaram, a maioria na pergunta 6. Esse é o ruído do próprio modelo; a pergunta 6 continua a menos estável.

## Registro de alterações

| Data | Versão | Pergunta | Alteração | Motivo |
| --- | --- | --- | --- | --- |
| 13/12/2026 | 0.1 | Todas | Versão inicial para o pré-teste | — |
| 15/12/2026 | 2.0 | Geral | Seção "Como ler a sentença", com a ordem de prioridade entre as partes; regra de números | Divergências de leitura e de unidade na oficina |
| 15/12/2026 | 2.0 | 1 | Absolvição do art. 33 com condenação por outro crime passa a ser "Absolvição" (antes, "Outro") | Coerência com a pergunta, que trata só do art. 33 |
| 15/12/2026 | 2.0 | 3 | Haxixe e extratos (dry, ice) passam para "Outra" | Pergunta 4 trata de maconha em folha ou flor |
| 15/12/2026 | 2.0 | 6 | Só conta a fundamentação; a opção "Dinheiro em notas trocadas" vira "Dinheiro apreendido" | Alfa de −0,01; a LLM marcava indícios do relatório |
| 15/12/2026 | 2.0 | 7 | Rótulo e critério trocados por lista de provas independentes | Alfa de 0,15; "principalmente" dependia do juízo de quem lia |
| 15/12/2026 | 2.0 | 11 | Rótulo passa a "quando a sentença foi proferida"; sinais de cada resposta | Dúvida entre a situação antes e depois da sentença |
| 15/12/2026 | 2.0 | 8, 9, 12, 13, 14 | Critérios operacionais e casos de fronteira | Divergências da oficina |
| 15/12/2026 | 2.1 | 1 | Condenação "no art. 28" é desclassificação | Teste do prompt v2 |
| 15/12/2026 | 2.1 | 6 | Investigação só conta se anterior à abordagem; rádio, seladora e lâmina entram como petrechos | Teste do prompt v2 |
| 15/12/2026 | 2.1 | 9 | Condenação anterior só conta como reincidência ou maus antecedentes se a sentença a qualifica assim | Teste do prompt v2 |
| 15/12/2026 | 2.1 | 11 | Detração sozinha não indica réu preso; revogação de cautelares diversas indica réu solto | Teste do prompt v2 |
| 15/12/2026 | 2.1 | 13 | Pena definitiva, não a pena-base nem a intermediária | Teste do prompt v2 |
