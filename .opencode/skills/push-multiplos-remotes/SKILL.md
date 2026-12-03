---
name: push-multiplos-remotes
description: Replica branches e tags para todos os remotes do repositório. Use ao publicar em origin + fork/espelho, garantindo que nenhum remote fique atrás nem receba force push.
license: proprietary
metadata:
  source: AGENTS.md#git-e-entrega
---

# Push em múltiplos remotes

## Gatilho

Publicar branches e tags em mais de um remote (origin, fork, espelho/backup).

## Entrada

Lista de remotes (`git remote`), branches locais, tags.

## Pré-condições

- Worktree limpo e commits já revisados (skill `fluxo-pr-vs-merge-local`).
- QA canônica verde (skill `qa-canonica`).
- Credencial válida em cada remote; conferir com `git remote -v`.
- Nenhum segredo no que será enviado (skill `seguranca`).

## Passos

1. Listar e conferir os remotes antes de enviar:

   ```sh
   git remote -v
   ```

2. Conferir o que vai subir (`--all` envia **todas** as branches locais):

   ```sh
   git branch -vv
   git tag --merged
   ```

3. Enviar branches e tags para cada remote com o script da skill (Python puro,
   roda em Windows/PowerShell, Linux e macOS):

   ```sh
   python scripts/push_remotes.py
   ```

   Opções: `--dry-run` mostra os comandos sem enviar; `--only origin mirror`
   restringe os remotes; `--no-branches` / `--no-tags` limitam o que sobe.
   Ele tenta todos os remotes, resume os pendentes e sai com código != 0 se
   algum falhar.

4. Verificar o resultado por remote (SHA tem que bater com o local):

   ```sh
   git ls-remote --heads --tags <remote>
   git rev-parse HEAD
   ```

5. Remote que falhou fica pendente: corrigir a causa e repetir só nele.

## Saída

Todas as branches e tags presentes em todos os remotes, com SHA conferido. Remotes com falha listados explicitamente.

## Falhas

- `non-fast-forward` / `rejected`: alguém publicou antes. Fazer fetch, rebase e enviar de novo. Não forçar.
- `permission denied` / `403`: credencial ou escopo errado. Corrigir o remote; não trocar para SSH no impulso.
- Tag já existe com outro SHA: não sobrescrever sem aprovação explícita.
- Remote inacessível: registrar como pendente; os demais seguem publicados.

## Não faz

- Não usa `--force` nem `--force-with-lease` sem aprovação.
- Não usa `--prune` nem `--mirror` (apaga branch/tag de quem não é dono).
- Não envia tags soltas: usa `--tags` (não existe `--tag`).
- Não substitui PR nem merge local.
