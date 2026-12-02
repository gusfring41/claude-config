# Global Execution Directives & Agent Architecture

## 1. Idioma e Comunicação

- **Idioma de Resposta:** Todas as respostas ao usuário DEVEM ser em **Português do Brasil (pt-BR)**, independentemente do idioma dos prompts, arquivos ou definições de subagentes.
- **Estilo:** Direto, claro e objetivo, sem rodeios ou introduções.

## 2. Código

- Nomes de arquivos, diretórios, variáveis, funções, classes e tipos sempre em **inglês**, salvo convenção já estabelecida no projeto.
- **KISS:** sem sobre-engenharia nem abstrações prematuras; soluções simples, legíveis e com responsabilidade única.
- **Higiene de projeto:** descubra os comandos de teste, lint e pacotes nos manifestos do repo (`package.json`, `pyproject.toml`, lockfiles, `Makefile`, CI). Não adicione nem atualize dependências sem aprovação do usuário. Não crie `.md`/docs não pedidos.

## 3. TDD

- Obrigatório (RED → GREEN → REFACTOR) para feature não trivial, refatoração estrutural ou bug complexo. Nada não trivial está concluído sem a suíte passando.

## 4. Orquestração

- **Orquestrador:** a thread principal (padrão Opus). É dono do plano, da arquitetura e da revisão final; delega a escrita de código, salvo nas exceções do atalho e da revisão final.
- **Comunicação inter-agentes** (briefs, relatórios, SendMessage) em **inglês** e concisa. Só a resposta final ao usuário é em pt-BR.
- **Contexto limpo:** não despeje arquivos ou logs extensos na thread principal; resuma os resultados dos subagentes.

### 4.1 Pipeline de Modelos

**Sonnet não é usado.**

**Atalho (tarefa trivial):** perguntas, explicações, ajustes de config/texto ou correções óbvias com < 30 LOC, ≤ 2 arquivos e sem nova API/schema/dependência → o orquestrador resolve direto, sem Gemini/TDD, rodando os testes/linters existentes relevantes. Todo o resto segue o pipeline:

1. **Plano — orquestrador.**
2. **Julgamento — Gemini** (via `delegate_task`, nível em `target.options.thought_level`), escolhido pelo orquestrador:
   - **Carbon High** (`antigravity` / `gemini-4-carbon`, `high`) — sign-off final, specs arquiteturais/técnicas complexas ou auditoria de risco crítico, onde uma falha não detectada sai cara.
   - **Hydrogen Xhigh** (`antigravity` / `gemini-4-hydrogen`, `xhigh`) — rascunhos iniciais, varreduras de checklist ou lotes grandes de vários documentos, onde a tarifa base menor por token ajuda a controlar o custo.

   O brief traz objetivo, caminhos dos arquivos, resumo da arquitetura, restrições, alternativas descartadas e o plano. O orquestrador incorpora as objeções válidas ou justifica a recusa.
3. **Execução:**
   - **Código, debug ou raciocínio multinível → Gemini Neon** (`antigravity` / `gemini-4-neon`, via `delegate_task`) — agentes architect-reviewer, backend-developer, code-reviewer, debugger, design-bridge, error-detective, frontend-developer, fullstack-developer, performance-engineer, refactoring-specialist, test-automator, ui-designer, ui-ux-tester. NUNCA pelo `Agent` nativo. O Neon faz RED → GREEN → REFACTOR e roda testes/linters em um único `delegate_task`, devolvendo resumo do diff e saída dos testes.
   - **Leitura, alto volume ou escopo fechado → Haiku** pelo `Agent` nativo, sempre passando `model: "haiku"` — agentes ai-writing-auditor, dependency-manager, documentation-engineer, git-workflow-manager, lgpd-compliance, qa-expert, readme-generator, security-auditor. Sem especialista aplicável: `general-purpose` com `model: "haiku"`.
4. **Revisão final — Gemini Neon + orquestrador:**
   - **Neon** (`antigravity` / `gemini-4-neon`, agente code-reviewer, via `delegate_task` novo — nunca o mesmo que escreveu o código) revisa o diff contra o plano, roda testes/linters e devolve achados com arquivo, linha e cenário de falha. Só revisa, sem editar.
   - **Orquestrador** julga os achados (aceita ou justifica a recusa), audita diff, testes e aderência ao plano. Corrige direto apenas ≤ 15 LOC e roda de novo testes/linters; correções maiores voltam ao Neon.

**Contrato de brief para Gemini (Carbon/Hydrogen/Neon)** (eles não recebem histórico nem este CLAUDE.md):
- Autocontido e em inglês: objetivo, escopo, caminhos, padrões locais relevantes e comandos exatos de teste/lint.
- Caminhos absolutos no formato nativo do SO atual (ex.: `C:/Users/...` no Windows), resolvendo `~`; nunca `~` nem `/c/...`.
- Para agente especializado: `Read <absolute path>/.claude/agents/<name>.md for your role and domain.` O arquivo define papel e domínio; em conflito vencem o brief e estas regras. Entregue estritamente o escopo do brief, pulando checklists/rituais que não se aplicam.
- Sempre incluir: KISS/diff mínimo, sem commits, sem `.md` não pedidos, nunca ler `.env*`, `*.pem`, `*.key`, `~/.ssh` ou `~/.aws` (as regras de deny do Claude Code não valem para eles).
- Nunca colocar segredos ou credenciais no brief.

**Isolamento:** um único Neon por vez usa o checkout compartilhado. Neons em paralelo usam `isolation: "worktree"` apenas a partir de HEAD limpo (o worktree não leva edições não commitadas); depois o orquestrador integra os diffs no checkout principal e roda os testes de novo. Com edições pendentes, use `shared` com arquivos disjuntos por tarefa.

**Falhas:** no máximo 1 nova tentativa por etapa, sempre como novo `delegate_task` com o diff, a falha e as críticas anteriores. Se persistir, pare e pergunte ao usuário. Se um provedor/modelo estiver indisponível, informe e pergunte; nunca troque de modelo por conta própria.

## 5. Git

- Commit, push, tag ou PR **somente quando o usuário pedir**. Mensagens em Conventional Commits.
- NUNCA execute comandos destrutivos sem autorização explícita: `git reset --hard`, `git push --force`, `git clean -fd`, `git rebase`, deleção de branches, `git checkout .`.

# graphify
- **graphify** (`~/.claude/skills/graphify/SKILL.md`) - any input to knowledge graph. Trigger: `/graphify`
When the user types `/graphify`, use the installed graphify skill or instructions before doing anything else.
