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
- **Comunicação Inter-Agentes:** Toda comunicação entre subagentes e orquestradores (prompts de delegação, relatórios, mensagens via SendMessage) DEVE ser em **inglês**, concisa, para economizar tokens. Apenas as respostas finais ao usuário permanecem em pt-BR.
- **Manutenção de Contexto Limpo:**
  - Evite carregar a memória da conversa principal com saídas massivas de arquivos ou logs longos.
  - Resuma os resultados das execuções dos subagentes na conversa principal e mantenha apenas o estado essencial da decisão arquitetural.

### 4.1 Pipeline de Modelos (obrigatório para tarefas não triviais)

**Sonnet não é usado.** Os subagentes se dividem em dois grupos:
- **Haiku (via `Agent` nativo):** agentes de alto volume, somente leitura ou de escopo bem definido — ai-writing-auditor, dependency-manager, documentation-engineer, git-workflow-manager, lgpd-compliance, qa-expert, readme-generator, security-auditor. O modelo vem do `model:` do agente; não sobrescreva.
- **Gemini Neon (via `delegate_task`, `antigravity` / `gemini-4-neon`):** agentes que escrevem/editam código, fazem debug ou exigem raciocínio multinível e uso de ferramentas — architect-reviewer, backend-developer, code-reviewer, debugger, design-bridge, error-detective, frontend-developer, fullstack-developer, performance-engineer, refactoring-specialist, test-automator, ui-designer, ui-ux-tester. NUNCA chame esses agentes pelo `Agent` nativo (rodaria Claude). O brief do `delegate_task` deve começar com: `Act as the agent defined in ~/.claude/agents/<name>.md: read that file and follow its instructions.`
- Sem agente especializado aplicável: tarefa de leitura/escopo fechado → `general-purpose` nativo com `model: haiku`; código/debug/raciocínio → Neon via `delegate_task`.

1. **Plano — Opus (orquestrador):** O Opus (`claude-opus-5-5`) escreve o plano de desenvolvimento.
2. **Julgamento do plano — Gemini Carbon:** Antes de implementar, envie o plano para `antigravity` / `gemini-4-carbon` via `delegate_task` para julgar falhas, riscos, escopo e simplificações. O Opus incorpora as objeções válidas ou justifica a recusa. Repita só se o Carbon apontar falha bloqueante.
3. **Execução — subagentes:** implementação e demais tarefas de código vão para o Neon; tarefas leves para os agentes Haiku, conforme o critério acima.
4. **Revisão final — Opus:** Ao fim, o Opus revisa a implementação dos subagentes (diff, testes, aderência ao plano aprovado) antes de declarar a tarefa concluída. Achados pequenos o Opus corrige direto; achados grandes voltam para o Neon.
- **Indisponibilidade:** Se algum provedor/modelo acima estiver indisponível, informe o usuário e pergunte. Não troque de modelo por conta própria.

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

1. **Análise & Plano:** O Opus identifica o problema e escreve o plano (ver 4.1).
2. **Julgamento:** Gemini Carbon julga o plano; o Opus ajusta.
3. **Especificação & Teste:** Gemini Neon escreve o teste automatizado (TDD).
4. **Implementação KISS:** Gemini Neon implementa a solução simples em inglês.
5. **Validação:** Rode a suíte de testes e linters.
6. **Revisão Final:** O Opus revisa a implementação dos subagentes.
7. **Commit:** Registre as alterações usando Conventional Commits.

# graphify
- **graphify** (`~/.claude/skills/graphify/SKILL.md`) - any input to knowledge graph. Trigger: `/graphify`
When the user types `/graphify`, use the installed graphify skill or instructions before doing anything else.
