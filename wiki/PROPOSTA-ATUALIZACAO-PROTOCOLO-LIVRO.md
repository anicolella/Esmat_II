# Proposta de atualização das regras de slides do Livro de Jurimetria

**Registrada em 14 de dezembro de 2026 · Aguardando avaliação dos autores após o curso.**

Este registro preserva os aprendizados da Esmat II. As regras vigentes continuam valendo. Não executar esta proposta ao ler a wiki. Após o curso, Alexandre Nicolella e José de Jesus Filho poderão incorporar novas observações e decidir quais itens levar ao Livro.

## Instrução para uso futuro no projeto Livro

Aplicar somente após solicitação expressa dos autores, limitada aos itens aprovados.

### 1. Escopo da atualização documental

Leia integralmente `AGENTS.md`, `DECISOES.md`, `slides/PROTOCOLO.md`, `REGRAS-DE-TRABALHO.md`, `PROJETO.md` e `FONTES.md` do Livro. Compare as orientações vigentes com a proposta. Preserve as regras pertinentes e consolide as redundâncias. Se houver conflito que exija decisão editorial, indique a passagem aos autores e deixe o ponto em aberto.

Altere exclusivamente estes três arquivos existentes no Livro.

| Arquivo | Finalidade |
| --- | --- |
| `AGENTS.md` | Delimitar a atuação crítica e propositiva da IA e a autoridade dos autores. |
| `slides/PROTOCOLO.md` | Integrar os critérios pedagógicos, visuais e técnicos e a lista de verificação. |
| `DECISOES.md` | Registrar cada decisão aprovada e sua justificativa. |

Não altere capítulos, slides, arquivos Quarto, configurações, temas, estilos, scripts, códigos, bases, figuras, imagens, HTML ou o diretório `docs/`. Não crie arquivos ou diretórios. Não execute análises, renderizações, operações Git ou publicações. A implementação técnica e a revisão das apresentações existentes ficam para etapas futuras, com autorização própria.

### 2. Orientações para AGENTS.md

#### 2.1. Autoria e atuação crítica

A autoria intelectual e as decisões editoriais pertencem a Alexandre Nicolella e José de Jesus Filho. A IA presta apoio técnico, organizacional, editorial e científico.

Identifique inconsistências conceituais, imprecisões terminológicas, lacunas, dificuldades de compreensão, problemas de sequência e oportunidades de aprofundamento ou integração entre capítulos. Confira a correspondência entre texto, fórmulas, figuras, códigos e resultados.

Para cada sugestão, informe capítulo, seção, trecho ou elemento, problema, justificativa, solução ou redação possível e eventual necessidade de fundamentação adicional. Apresente as propostas separadamente. Aguarde decisão expressa antes de incorporar complementações, interpretações ou mudanças editoriais relevantes.

#### 2.2. Fidelidade ao original

Preserve a terminologia, as definições, as hipóteses, os pressupostos, o encadeamento dos argumentos, os exemplos, as fórmulas, os resultados e os limites das conclusões. Se a explicação exigir um conceito ausente, proponha aos autores uma melhoria no capítulo antes de incluí-la em materiais derivados.

#### 2.3. Leitura prévia

Antes de elaborar ou revisar slides, releia integralmente o protocolo e o capítulo correspondente. Repita a leitura a cada capítulo, inclusive em revisões sequenciais.

### 3. Orientações para slides/PROTOCOLO.md

Preserve as orientações vigentes sobre autoria, capa, elaboração de tópicos, reprodução das análises, códigos, tabelas, figuras, identidade visual e validação. Integre os itens aprovados às seções correspondentes.

#### 3.1. Aderência conceitual

Siga o percurso intelectual e pedagógico do capítulo. Preserve títulos e subtítulos pertinentes, termos, definições, argumentos, hipóteses, fórmulas, exemplos, diagramas, resultados, interpretações e ressalvas. Perguntas orientadoras devem remeter a conceitos efetivamente tratados no texto. Confira também as notas do apresentador.

#### 3.2. Referências localizáveis

Mostre a parte em algarismos romanos e o capítulo em algarismos arábicos, conforme o sumário publicado. Sempre que possível, indique a seção ou subseção com link direto. Use, por exemplo, **Parte I · Cap. 4 · 4.2.4.3**. Reserve códigos como `P1C04` para os arquivos internos. Confira o destino de cada link e a legibilidade das referências em projeção.

#### 3.3. Linearidade

Verifique a ordem das seções e subseções. Introduza conceitos antes de utilizá-los e pressupostos antes de apresentar resultados. Confira a sequência entre definições, fórmulas, códigos e interpretações. Preserve retornos pedagogicamente justificados. Considere colocar referências complementares nas notas quando interromperiam a sequência principal.

#### 3.4. Hierarquia visual

| Função | Padrão proposto |
| --- | --- |
| Capa | Azul profundo |
| Divisão principal | Azul-ardósia |
| Subdivisão temática | Azul mais claro |
| Exemplos e exercícios | Verde |
| Exposição do conteúdo | Fundo claro |
| Explicação e síntese | Caixa azul-clara |

Use divisórias para mudanças relevantes de assunto. Evite fragmentar uma exposição contínua. Mantenha a definição técnica das cores e dos estilos no tema compartilhado. Não modifique esse tema na etapa documental.

#### 3.5. Títulos e subtítulos

Quando adequado, organize cada slide com tema principal, referência, subtítulo ou pergunta orientadora, desenvolvimento e síntese. Quando um tema exigir vários slides, preserve o título principal e diferencie as etapas por subtítulos.

#### 3.6. Caixa “O que aprendemos”

Ao concluir uma unidade conceitual, escreva uma ou duas frases declarativas que relacionem o tópico à mensagem central do capítulo. Expresse o que o aluno deve reter e respeite os limites das evidências. Evite perguntas, repetição literal dos tópicos, observações periféricas, frases motivacionais e generalizações sem apoio no texto.

Não é preciso repetir a caixa em toda tela. Em uma demonstração que ocupe vários slides, reserve a síntese para o fechamento.

#### 3.7. Ampliação interativa de figuras

Permita ampliar, quando tecnicamente adequado, gráficos, diagramas, fluxogramas, esquemas, imagens, capturas de interfaces e tabelas em imagem quando justificadas.

1. Indique a possibilidade de ampliação pelo cursor e pelo foco do teclado.
2. Abra a figura por clique ou teclado na própria apresentação.
3. Preserve proporções, legibilidade, créditos, fontes, legendas e alternativas textuais. Permita examinar detalhes de figuras largas.
4. Ofereça um botão visível **× Fechar** e a tecla **Esc**.
5. Ao fechar, mantenha o slide e a posição da exposição e devolva o foco à figura de origem.
6. Confira o comportamento no HTML e na apresentação em tela cheia.

Em etapa técnica futura, avalie centralizar a funcionalidade na configuração e no tema compartilhados. Verifique antes as ampliações já existentes para evitar dois mecanismos respondendo ao mesmo clique. Nesta etapa, registre apenas a regra.

#### 3.8. Integração entre figura e conteúdo

Priorize figuras do capítulo. Posicione-as junto aos conceitos, fórmulas, códigos e resultados que explicam. Use colunas quando facilitarem a leitura e repita a figura enquanto ela for objeto da explicação. Preserve valores, escalas, legendas e autoria. Identifique dados sintéticos ou simulados e confira se a interpretação corresponde à figura. Evite imagens decorativas e não produza figuras adicionais sem autorização.

#### 3.9. Interpretação dos resultados

Conforme o capítulo, apresente a pergunta, a população ou o recorte analisado, a unidade de observação, a medida, a fórmula, o procedimento, o código, a saída, a interpretação estatística e jurídica e as limitações. Confira os números na fonte. Diferencie descrição, associação, explicação, previsão e causalidade de acordo com o método empregado.

#### 3.10. Notas do apresentador

Use notas para orientar a sequência, as transições, as perguntas para discussão, as referências ao próprio Livro e as ressalvas metodológicas. Aplique às notas os mesmos critérios de fidelidade do texto visível. Submeta complementações à aprovação.

#### 3.11. Arquivos temporários

Prefira verificações que não deixem arquivos permanentes. Guarde capturas temporárias em local apropriado e remova apenas os artefatos gerados para aquela verificação. Preserve os originais, as figuras didáticas e os recursos necessários à apresentação. Não exclua arquivos dos autores sem autorização.

#### 3.12. Lista de verificação para futuras revisões

Use esta lista quando os autores solicitarem a revisão de uma apresentação. Marque como **pendente de implementação** o que depender de infraestrutura ainda indisponível e como **não aplicável** o que estiver fora do escopo. Informe o que não pôde ser verificado.

**Conteúdo e referências**

- [ ] Reler o protocolo e o capítulo inteiro.
- [ ] Conferir terminologia, conceitos, pressupostos, sequência e limites das conclusões.
- [ ] Verificar se há complementações sem autorização, inclusive nas notas.
- [ ] Conferir se as caixas de aprendizado sintetizam o argumento central.
- [ ] Conferir parte, capítulo, seções, links, fontes e créditos.

**Apresentação visual**

- [ ] Conferir capa, hierarquia dos títulos e posição das divisórias.
- [ ] Verificar legibilidade, resolução das figuras e rótulos dos diagramas em projeção.
- [ ] Procurar cortes, sobreposições, slides vazios e duplicações acidentais.

**Interação**

- [ ] Ampliar as figuras por clique e teclado.
- [ ] Testar o botão de fechamento e Esc. Confirmar o retorno ao slide e ao foco de origem.
- [ ] Conferir navegação, cópia de código e rolagem de conteúdo extenso.

**Reprodução e interpretação**

- [ ] Identificar dados, arquivos necessários e materiais simulados.
- [ ] Conferir a sequência dos códigos e a correspondência com as saídas e os valores do capítulo.
- [ ] Verificar se a interpretação e as limitações respeitam as evidências.

**Validação técnica**

- [ ] Quando autorizada, concluir a renderização sem erros e conferir o HTML em tela cheia.
- [ ] Verificar recursos, estilos e acesso pelo botão do capítulo, quando aplicável.
- [ ] Remover os arquivos temporários da verificação.

### 4. Registro em DECISOES.md

Registre 14 de dezembro de 2026 como data da proposta. Quando os autores deliberarem, registre a data efetiva de aprovação e justifique cada decisão aceita no formato vigente. Mencione a Esmat II apenas no registro administrativo de origem dos aprendizados.

| Decisão para avaliação | Justificativa |
| --- | --- |
| Fidelidade conceitual | Permitir reconhecer no capítulo os termos e argumentos apresentados em aula. |
| Links para seções | Facilitar a conferência do conteúdo por alunos e autores. |
| Linearidade | Apresentar os fundamentos antes das aplicações. |
| Hierarquia das divisórias | Sinalizar mudanças de assunto sem interromper o raciocínio. |
| Caixa de síntese | Explicitar a ideia que o aluno deve reter. |
| Ampliação das figuras | Permitir examinar detalhes e retomar a exposição no mesmo slide. |
| Integração dos resultados | Relacionar as conclusões às evidências e aos limites do método. |
| Notas do apresentador | Apoiar a exposição com referências verificáveis. |
| Arquivos temporários | Evitar acúmulo de prévias e preservar os originais. |
| Lista de verificação | Tornar visíveis os testes realizados e as pendências. |
| Atuação crítica da IA | Oferecer alternativas aos autores e preservar sua autonomia editorial. |

### 5. Vigência e transição

Incluir no protocolo e no registro de decisões, se aprovado pelos autores.

> As novas orientações aplicam-se às apresentações criadas ou revisadas a partir de sua aprovação. As apresentações existentes serão adequadas progressivamente, mediante solicitação expressa dos autores. A aprovação destas regras não autoriza a revisão automática de materiais, a alteração da infraestrutura compartilhada, a execução de códigos, a renderização ou a publicação.

### 6. Entrega da etapa documental

Informe os arquivos modificados, as regras incorporadas, as orientações preservadas ou consolidadas e os conflitos pendentes. Liste separadamente as funcionalidades que exigirão implementação posterior. Confira e informe se a intervenção ficou restrita aos três documentos autorizados.

Encerre a tarefa com a atualização documental. Aguarde solicitações futuras para alterações técnicas e revisão de apresentações.
