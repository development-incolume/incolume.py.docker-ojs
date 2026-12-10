# AGENTS.md — incolume.py.docker-ojs

Fonte única de regras deste repositório. Regras comuns do perfil (idioma,
identidade, TDD, segurança, forma de trabalho) estão no AGENTS global do perfil
do usuário; este arquivo registra as regras específicas do repo e prevalece no
que for específico daqui.

## Estrutura

- Raiz: pacote/workspace Python `ojs` (`pyproject.toml`) e orquestração do
  monorrepo.
- `versions/`: subprojetos Docker/OJS. Membros do workspace uv:
  - `versions/rjp-ojs` (pacote `rjp-ojs`)
  - `versions/ojs-lab` (pacote `ojs-lab`)
- Demais diretórios em `versions/` (ex.: `ojs-3-2-1-4`, `rjp-0-*`) são
  legados/históricos; só seguem versionamento unificado quando tiverem manifesto
  versionado e forem incluídos na política abaixo.
- `docs/`: documentação. Artefatos de análise em
  `docs/analysis_artifacts/` e `versions/<subprojeto>/docs/analysis_artifacts/`.
- `wt/`: worktrees locais de tarefa (`./wt/<issue>-<slug>`).

## Stack

- Python `>=3.12,<4` + `uv` (workspace).
- Docker / Docker Compose nos subprojetos.
- Qualidade: `ruff` e `ty` (dev deps na raiz). `incolume-py-changelog` para
  changelog.

## Comandos

Executar na raiz (salvo indicação):

- Lint: `uv run ruff check .`
- Tipagem (quando aplicável): `uv run ty check`
- Build: `uv build`
- Versão: `uv version` (nunca editar versão manualmente)

Lacuna: não há suíte `pytest`/`mypy` configurada no estado atual. Antes de
commitar, rodar pelo menos `uv run ruff check .` e registrar o que não foi
verificado.

## Git e entrega

- Branch de integração: `develop`.
- Branch de tarefa: `<tipo>/<issue>-<slug>` (ex.: `docs/17-agents-raiz`), criada
  a partir de `develop`.
- Worktree: `./wt/<issue>-<slug>`.
- Fluxo: issue antes do trabalho; 1 tarefa = 1 issue; commit atômico.
- Merge em `develop`: local, `--no-ff`, após rebase da branch sobre `develop`,
  QA verde. Sem PR para `develop`.
- PR somente para `main`/`master`, com testes verdes e revisão aprovada.
- Remover worktree após merge e rodar `git worktree prune`.

## Versionamento e release (unificado)

Política de unificação (fonte única):

- A versão oficial do repositório é a do `pyproject.toml` da **raiz** (pacote
  `ojs`).
- Todos os subprojetos versionados **devem manter o mesmo número de versão** da
  raiz. Mínimo obrigatório: membros do workspace uv (`versions/rjp-ojs`,
  `versions/ojs-lab`). Subprojeto com manifesto versionado incluído no
  versionamento do repo deve ser alinhado no mesmo bump.
- Bump: usar `uv version` (ferramenta), nunca edição manual.
  - Bump da raiz: `uv version --bump alpha` (ou valor explícito aprovado).
  - Replicar o mesmo número nos membros do workspace: `uv version <versão>` em
    `versions/rjp-ojs` e `versions/ojs-lab` (e em qualquer outro subprojeto
    versionado coberto pela release).
- Uma tarefa = um bump de versão (alpha). O commit de versão fica na branch de
  integração (`develop`), após o merge da tarefa, salvo decisão explícita
  registrada.
- Tag e changelog são gerados na raiz. Changelog via `incolume-py-changelog`
  (`uv run gcl ...`), nunca escrito à mão.
- Release/CI: a publicação/release do repositório é unificada pela raiz; artefatos
  de subprojeto não devem divergir da versão oficial.

## Lacunas conhecidas

- Suíte de testes automatizados (pytest) não configurada no repo.
- `ojs-lab` pode estar em versão divergente histórica; alinhar no próximo ciclo
  de bump/release conforme esta política.
- Subprojetos legados em `versions/` sem manifesto versionado não possuem
  controle semver unificado.
