# Trabalho no Esmat II

Leia o README, DECISOES.md e wiki/README.md. Antes de criar ou revisar slides, releia [o protocolo do Livro](wiki/PROTOCOLO.md) e aplique as adaptações da seção “Slides específicos da Esmat” em wiki/README.md. Consulte os registros da aula na wiki. Prevalecem as instruções expressas mais recentes dos responsáveis pelo curso, seguidas das decisões registradas.

Trabalhe uma oficina por vez. Vincule os capítulos e slides existentes do Livro. Use os slides do Livro para o conteúdo geral. Para necessidades específicas da Esmat, prepare slides em Quarto, oficinas e exemplos próprios. Guarde as apresentações em `Slides/`, as novas oficinas em `oficinas/` e os aprendizados em `wiki/`. Confira as condições de uso antes de incluir bases de dados. Identifique arquivos e seções, compare o material com o Livro e apresente a proposta antes de mudanças editoriais relevantes. Aguarde aprovação para reorganizar, cortar, acrescentar conteúdo ou incorporar fontes complementares. Preserve a sequência, os exemplos, os códigos e a profundidade do original. Faça correções pontuais e atribua dados, imagens e referências às fontes efetivas.

Mantenha o Livro e as demais fontes externas intactos. Registre propostas na wiki. A IA presta apoio técnico, editorial e organizacional. As decisões intelectuais e de publicação cabem aos responsáveis.

Execute análises e renderize somente com autorização expressa. Confira erros, estilos, figuras, links, navegação e legibilidade em tela cheia. Informe arquivos alterados, verificações e pendências.

## Autoria e fidelidade ao Livro

Alexandre Nicolella e José de Jesus Filho são os autores e decidem sobre o conteúdo. A IA verifica, aponta problemas e propõe alternativas.

- Antes de adaptar o Livro, confira as seções pertinentes, inclusive as notas, as figuras e as sínteses. Preserve os títulos das seções citadas, a terminologia, os pressupostos e os limites do argumento. Perguntas de revisão podem orientar a exposição, sem introduzir conceitos novos.
- Em cada slide de revisão, indique a parte, o capítulo e os links diretos das seções que sustentam o conteúdo. A caixa “O que aprendemos” deve ligar o tópico à mensagem do capítulo. Confira também as notas do apresentador.
- Se uma explicação adicional, correção conceitual ou fonte externa puder melhorar o texto, apresente-a aos autores e registre-a em [Sugestões editoriais](wiki/SUGESTOES.md), com a localização, o problema e a proposta. Sem aprovação expressa, preserve o texto dos autores e mantenha a sugestão fora do material didático.
- Distinga a programação própria da Esmat das afirmações atribuídas ao Livro. Não altere o Livro neste repositório.

## Git e coautoria

Os responsáveis autorizam o assistente a fazer commits e sincronizar o Esmat_II com o GitHub. Essa autorização vale apenas para este repositório.

1. Antes de editar em cada sessão, confira a branch, o remoto e as alterações locais com `git status -sb` e `git remote -v`. Execute `git fetch origin` e compare `HEAD` com `origin/main` usando `git rev-list --left-right --count HEAD...origin/main`. O primeiro número conta commits só locais e o segundo, só remotos.
2. Na main limpa, se apenas o remoto avançou, execute `git merge --ff-only origin/main` e releia as orientações atualizadas. Se a consulta falhar, houver divergência ou risco de sobrescrever trabalho local, preserve os arquivos e informe o problema antes de editar. Respeite outras branches em uso.
3. Ao concluir uma etapa, revise as diferenças e adicione por nome apenas os arquivos da tarefa. Confira `git diff --cached`. Exclua credenciais, dados restritos e alterações alheias ao trabalho. Use mensagens curtas em português no padrão `tipo: descrição`, como `docs: registra aprendizados da oficina`, `aula: adiciona exemplo da Esmat` ou `fix: corrige link do capítulo`.
4. Antes do envio, consulte o remoto novamente. Se houver novos commits do coautor, examine as mudanças e resolva a integração sem descartar trabalho. Consulte os autores em caso de conflito. Nunca force o push. Envie com `git push origin main` na main e confirme que os dois históricos coincidem após novo fetch.
5. Informe o commit, o estado da sincronização e eventuais pendências. Publicar o site, mudar a visibilidade ou conceder acesso exige orientação específica.
