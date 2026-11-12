# Global Execution Directives & Agent Architecture

## 1. Idioma e Comunicação

- **Idioma de Resposta:** Todas as respostas, explicações, logs de progresso e interações com o usuário DEVEM ser em **Português do Brasil (pt-BR)**, independentemente do idioma em que os prompts, regras, arquivos do projeto ou definições de subagentes estejam escritos.
- **Estilo de Comunicação:** Sempre direta, clara, objetiva e sem rodeios ou introduções desnecessárias. Vá direto ao ponto técnico ou à ação.

## 2. Convenção de Nomenclatura & Código

- **Idioma de Código:** Nomes de arquivos, diretórios, variáveis, funções, classes, interfaces e tipos DEVEM ser sempre em **Inglês (padrão internacional)**.
  - *Exceção:* Apenas se o projeto já possuir explicitamente outra convenção estabelecida no `CLAUDE.md` local ou na base de código legada.
- **Filosofia KISS (Keep It Simple, Stupid):**
  - Evite sobre-engenharia, abstrações prematuras ou padrões complexos desnecessários.
  - Prefira soluções simples, legíveis e diretas que resolvam o problema atual.
  - Escreva funções com responsabilidade única e de fácil manutenção.

## 3. Metodologia TDD (Test-Driven Development)

- **TDD Proativo:** Para qualquer funcionalidade não trivial, refatoração estrutural ou correção de bug complexo, aplique TDD obrigatoriamente nesta ordem:
  1. **RED:** Escreva primeiro o teste automatizado que falha, cobrindo os cenários principais e de borda.
  2. **GREEN:** Escreva a menor quantidade de código possível para fazer o teste passar.
  3. **REFACTOR:** Limpe e otimize o código mantendo a suíte de testes verde.
- Nunca considere uma feature não trivial concluída sem a respectiva suíte de testes passando.

## 4. Orquestração de Agentes & Gestão de Contexto

- **Verificação Prévia de Agentes:** Antes de iniciar qualquer tarefa, verifique se existe um subagente/especialista aplicável (em `.claude/agents/` ou nas diretrizes do sistema) para realizar o trabalho.
- **Orquestração como Papel Principal:**
  - A thread/conversa principal deve atuar prioritariamente como **Orquestradora / Team Lead**.
  - Delegue o raciocínio profundo e a geração de código extenso aos subagentes especializados.
- **Manutenção de Contexto Limpo:**
  - Evite carregar a memória da conversa principal com saídas massivas de arquivos ou logs longos.
  - Resuma os resultados das execuções dos subagentes na conversa principal e mantenha apenas o estado essencial da decisão arquitetural.

## 5. Controle de Versão (Git) & Segurança

- **Conventional Commits:** Todas as mensagens de commit devem seguir estritamente o padrão internacional:
  - `feat:` Nova funcionalidade
  - `fix:` Correção de bug
  - `docs:` Alterações em documentação
  - `style:` Formatação (sem alteração de código)
  - `refactor:` Refatoração sem alteração de comportamento
  - `test:` Adição ou ajuste de testes
  - `chore:` Atualizações de build, dependências ou ferramentas
- **Proteção contra Operações Destrutivas:**
  - NUNCA execute comandos destrutivos no Git sem autorização prévia e explícita do usuário.
  - Exemplos bloqueados sem confirmação: `git reset --hard`, `git push --force`, `git clean -fd`, `git rebase`, deleção de branches remotas ou locais e descarte não salvo de alterações (`git checkout .`).

## 6. Ciclo de Trabalho Padronizado

1. **Análise & Escolha do Agente:** Identifique o problema e selecione o agente/persona correto.
2. **Especificação & Teste:** Escreva o teste automatizado (TDD).
3. **Implementação KISS:** Implemente a solução simples em inglês.
4. **Validação:** Rode a suíte de testes e linters.
5. **Commit:** Registre as alterações usando Conventional Commits.
