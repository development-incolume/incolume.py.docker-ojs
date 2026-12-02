# Resumo — Atualização do OJS da Revista da Presidência (RJP)

| Campo | Valor |
|-------|-------|
| **Data:** | 01/12/2026 |
| **Projeto:** | OJS - Revista da Presidência (RJP) |
| **Versão do projeto:** | OJS 3.3.0.23 → 3.4.x / 3.5.x |
| **Status:** | Em homologação / diagnóstico concluído |
| **Autor:** | Ricardo **Brito** do Nascimento <<ricardo.brito@presidencia.gov.br>> |
| **Coautor:** | Nemotron 3.5 Super VL Free (modelo de IA) |

**Pasta de origem:** `docs/analysis_artifacts/revista-saj/` (artefatos realocados para `versions/ojs-lab/`)

Este diretório documenta o **diagnóstico e procedimento de homologação para atualização do OJS** (Open Journal Systems) da Revista da Presidência, de um banco na versão **3.3.0.23** para as versões alvo **3.4.x e 3.5.x**. Inclui análises, scripts de automação, backup do banco, um laboratório Docker para testes isolados e um plano de rollback.

---

## Principais artefatos

| Arquivo | Descrição |
|---------|-----------|
| `ojs-solucao.md` | Documento principal (541 linhas): diagnóstico, auditoria, correções, procedimento de upgrade e plano de rollback. |
| `ojs-solucao.sh` | Script Bash + Python que audita o banco PostgreSQL, gera relatório TXT e, opcionalmente (`--aplicar`), aplica as constraints de índice em transação e/ou atribui notas órfãs a uma conta técnica desativada (`--atribuir-notas`). Não executa upgrade nem mescla contas. |
| `ojs-solucao.env.example` | Exemplo de variáveis de ambiente para conexão com o PostgreSQL do laboratório. |
| `ojs-notas-sem-discussao-email.txt` | Texto pronto para e-mail à editoria, detalhando as notas/discussões órfãs, os 12 arquivos Word em risco e o que pedir à editoria. |
| `ojs-notas-sem-discussao.xlsx` | Planilha relacionada ao envio de e-mail/análise das notas órfãs. |
| `assets/bkp/dbojssajhom-bkp.sql.zip` | Backup do banco (dump SQL gzipped) + TAR da instalação OJS 3.3 usada como referência. |
| `ojs-lab/` | Laboratório Docker isolado (PostgreSQL 16) com `compose.yaml`, `Dockerfile`, scripts de iniciar/restaurar e `README.md` para executar os ensaios no banco `ojs_homologacao`. |

---

## Problema diagnosticado

O erro que bloqueava o upgrade:

```text
SQLSTATE[42704]: Undefined object:
constraint "users_username" of relation "users" does not exist
```

No banco 3.3.0.23, `users_username` e `users_email` são **índices únicos independentes**, não *constraints*. A migration `I7249_UpdateUsersUniqueIndex` (usada tanto na passagem para 3.4 quanto para 3.5) espera encontrar *constraints* com esses nomes para removê-las e recriar os índices com `LOWER(username)` / `LOWER(email)`. O `DROP CONSTRAINT` falha quando o objeto existente é apenas um índice.

---

## O que foi encontrado e testado (no dump analisado)

| Verificação | Resultado |
|-------------|-----------|
| Versão ativa do banco | 3.3.0.23 |
| Grupos de e-mails iguais (`LOWER(email)`) | 4 grupos, 8 contas |
| Grupos de usernames iguais (`LOWER(username)`) | 0 |
| Notas com `user_id = 0` e discussão existente | 4.073 |
| Arquivos vinculados a essas notas | 58 |
| Notas sem discussão existente | 129 |
| Arquivos vinculados a essas 129 notas | 12 |

**Testes realizados em cópias isoladas:**

1. PostgreSQL 16 reproduziu o erro de constraint ausente.
2. Associando os índices existentes como *constraints*, a migration conseguiu substituí-los pelos índices com `LOWER(...)`.
3. Sem tratamento prévio, o OJS removeu as 4.073 notas com usuário inexistente (e os 58 vínculos de arquivo ficaram órfãos).
4. Atribuindo as notas a uma conta técnica desativada, o upgrade para **3.4.0-12** terminou mantendo as notas e vínculos.
5. No teste direto para **3.5.0-5**, a migration dos índices passou, mas o upgrade completo não terminou porque o ambiente isolado não acessava o Zenodo (dados ROR) — gerando falha de logging (não comprovada que ocorra em produção).

---

## Procedimentos documentados (`ojs-solucao.md`)

1. **Preparar homologação** — restaurar dump no banco `ojs_homologacao`, rodar `ojs-solucao.sh` para auditar.
2. **Resolver duplicidades** — consultas SQL para encontrar e-mails/usernames duplicados; resolver via merge de contas no OJS ou correção de endereços (resultado necessário: zero grupos em ambos os campos).
3. **Auditar notas e arquivos antes do upgrade** — consultas para notas com `user_id = 0` e notas sem discussão.
4. **Preservar anexos** — script bash para copiar os 12 arquivos Word do `files_dir` para um destino protegido antes do upgrade (o OJS pode apagá-los fisicamente durante a migração).
5. **Atribuir notas a conta técnica** — opcional: atribuir as 4.073 notas órfãs a uma conta desativada (ex.: `origem_nao_identificada`) para preservá-las no upgrade.
6. **Corrigir os índices** — `ALTER TABLE ... ADD CONSTRAINT ... USING INDEX` para associar os índices existentes como *constraints*, permitindo que a migration do OJS prossiga.
7. **Executar e validar upgrade** — `php tools/upgrade.php upgrade`, confirmar versão ativa e que os índices resultantes usam `lower(username)` / `lower(email)`.
8. **Plano de rollback** — como o OJS não reverte versões pelo instalador, o rollback é **restaurar um ponto de restauração** (dump do banco + tar do `files_dir` + tar da instalação + arquivo de versão) criado imediatamente antes do upgrade, com critérios claros para decidir pelo rollback e procedimento de execução.

---

## Arquivos sensíveis identificados (12 anexos Word em 7 submissões)

- **Submissão 3409 — RISCO ALTO**: arquivo da avaliadora com marcações do artigo, possivelmente sem outra cópia no OJS.
- **Submissões 3154 e 3453 — RISCO MÉDIO**: revisões enviadas pelos autores.
- **Submissões 3350, 3544, 3588, 3259 — RISCO BAIXO**: arquivos com duplicatas ou versões posteriores no OJS.

A recomendação é copiar esses 12 arquivos antes do upgrade; se a editoria quiser algum de volta no fluxo editorial, deverá reenviá-lo pela interface após a atualização.

---

## Observação importante

O número da versão registrada no banco **não comprova** que o esquema está intacto após uma tentativa de upgrade com falha — migrations podem ter alterado o banco mesmo com a versão ainda mostrando `3.3.0.23`. Por isso o procedimento enfatiza testar o ciclo completo (ponto → upgrade → rollback) em homologação antes da produção.

---

## Relatório adicional na pasta do laboratório

`ojs-lab/relatorios/duplicatas-username-mesmo-email.md` — levantamento de usernames diferentes associados ao mesmo e-mail (casos identificados: `lhbfranze@gmail.com`, `cermaria@hotmail.com`, `prof.rafaeldelazari@hotmail.com` e `malubarbosa1@yahoo.com.br`), com IDs, grafia no cadastro, datas e vínculos editoriais.
