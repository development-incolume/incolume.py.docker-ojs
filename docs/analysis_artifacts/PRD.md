# Product Requirements Document (PRD)

**Status:** Rascunho  
**Versão:** 1.0.0  
**Data:** 2026-12-19  
**Autor:** Ricardo **Brito** do Nascimento (Britodfbr)  
**Coautor:** Gru COO (OpenCode, nemotron-3.5-super-vl-free) <dev@incolume.com.br>  
**Issue:** #4 (centralizadora/discursiva)  
**ADR vinculado:** `docs/analysis_artifacts/ADR.md`

## Objetivo do produto

Containizar o OJS/PKP da Revista Jurídica da Presidência da República, com o objetivo de agilizar as atualizações e customizações do ambiente/projeto.

## Escopo

### Inclui
- Unificar builds de imagem, configurações de nginx, apache, scripts e artefatos em `docker/` (fonte única de verdade).
- Renomear `versions/` para `stacks/`, com uma pasta por variante de stack.
- Manter Dockerfiles unificados (`docker/ojs/Dockerfile`) com variações carregadas por variáveis (`ARG`, `build.args`, `.env`).
- Validar todas as stacks atuais via `docker compose -f compose.yml -f docker/compose/<stack>.yml config`.
- Manter código Python existente em `src/ojs` sem alterar sua função.

### Não inclui
- Alterar o código-fonte do OJS/PKP em si.
- Mudar a versão alvo do OJS ou PHP além do que já existe nas stacks atuais.
- Implantação em produção (escopo limitado à estrutura de containerização local/CI).

## Critérios de sucesso

- [ ] Todas as stacks atuais (`ojs-lab`, `rjp-ojs`, `ojs-3-2-1-4`, `rjp-0-1-0` … `rjp-0-9-0`) compilam com `docker compose config`.
- [ ] Nenhuma duplicação de Dockerfile, nginx, apache ou scripts entre stacks.
- [ ] `uv run ruff check .` verde na raiz.
- [ ] Nenhuma referência quebrada a `versions/` ou `dotenv` em `AGENTS.md`, `README.md`, `pyproject.toml` e compose.
- [ ] Nenhum segredo (senha) versionado em `.env.example`.

## Entregas

1. `docs/analysis_artifacts/ADR.md` — decisão de arquitetura.
2. `docs/analysis_artifacts/PRD.md` — este documento.
3. `docs/analysis_artifacts/SPEC.md` — especificação técnica da árvore-alvo e fluxo de build.
4. Estrutura de diretórios aplicada (`docker/`, `stacks/`, `compose.yml`, `.env.example`).
5. Sub-issues T-01 a T-11 criadas e vinculadas à #4.

## Stakeholders

- Brito (Britodfbr) — solicitante e autor.
- Gru COO — núcleo estratégico / orquestrador principal.
- Integrador designado — responsável pelo merge `--no-ff` em `develop`.

## Rastreabilidade

- Issue centralizadora: #4
- Plan-sprint: `docs/analysis_artifacts/plan-sprint-0001.md` (sub-issue #70)
