# Atualização do OJS: e-mails duplicados e constraints de usuários

O procedimento considera que a equipe já dispõe dos backups do banco, dos arquivos e da instalação. Além disso, a seção 8 descreve o ponto de restauração a criar imediatamente antes do upgrade e o procedimento de rollback. Para executar as consultas em homologação, consulte o [laboratório PostgreSQL](ojs-lab/README.md). Os testes e as alterações devem usar o banco `ojs_homologacao`.

Este documento registra o diagnóstico e um procedimento de homologação para a atualização do OJS da Revista da Presidência. A base examinada está na versão **3.3.0.23**; a tentativa relatada utilizou código OJS **3.5.0-5** e também apresentou o problema ao tentar uma versão 3.4.x. A correção das constraints proposta aqui foi testada na cópia do banco fornecida.

Os testes também identificaram notas e arquivos que o OJS pode remover durante a atualização. 
O tratamento desses registros precisa ser definido e validado com a equipe da revista.

## 1. Diagnóstico

O erro apresentado é:

```text
SQLSTATE[42704]: Undefined object:
constraint "users_username" of relation "users" does not exist
```

No dump fornecido, `users_username` e `users_email` são **índices únicos independentes**:

```sql
CREATE UNIQUE INDEX users_username ON public.users USING btree (username);
CREATE UNIQUE INDEX users_email ON public.users USING btree (email);
```

A migration `I7249_UpdateUsersUniqueIndex` espera encontrar constraints com esses nomes. Ela remove as constraints e cria índices únicos sobre `LOWER(username)` e `LOWER(email)`. A operação `DROP CONSTRAINT` falha quando o objeto existente é apenas um índice. O mesmo trecho de migration é utilizado na passagem do banco 3.3 para as versões 3.4 e 3.5. [Código da migration](https://github.com/pkp/pkp-lib/blob/3_5_0-5/classes/migration/upgrade/v3_4_0/I7249_UpdateUsersUniqueIndex.php).

A mensagem de downgrade não suportado para `I7470_FixDeprecatedFileStage` aparece quando o instalador tenta reverter migrations depois da falha. Ela indica que a reversão não foi concluída. **A versão registrada no banco, sozinha, não comprova que o esquema voltou ao estado anterior:** no teste, ela continuou como `3.3.0.23` mesmo após várias migrations terem sido executadas.

O comando `php tools/upgrade.php check` informa versões e pode consultar a versão disponível na internet. Seu resultado não garante que todas as migrations e verificações de integridade serão bem-sucedidas.

## 2. O que foi encontrado e testado

Os números abaixo se referem exclusivamente ao dump contido em `assets/bkp/dbojssajhom-bkp.sql.zip`. A base atual pode ser diferente, especialmente se os merges já foram feitos depois da geração do backup.

| Verificação no dump | Resultado |
| --- | ---: |
| Versão ativa do banco OJS | 3.3.0.23 |
| Grupos de e-mails iguais ao aplicar `LOWER(email)` | 4 grupos, envolvendo 8 contas |
| Grupos de usernames iguais ao aplicar `LOWER(username)` | 0 |
| Notas com `user_id = 0` e discussão existente | 4.073 |
| Registros de arquivos vinculados a essas notas | 58 |
| Notas vinculadas a discussões inexistentes | 129 |
| Registros de arquivos vinculados a essas 129 notas | 12 |

As 4.073 notas com `user_id = 0` possuem título preenchido e conteúdo vazio no campo `contents`. Todas estão ligadas a discussões existentes; para 4.062 dessas discussões, eram as únicas notas encontradas no dump.

As 129 notas sem discussão possuem título e conteúdo vazios no banco. Dez delas têm 12 registros de anexos Word, vinculados a 7 submissões existentes. O banco informa os caminhos desses arquivos, mas os ensaios não verificaram sua existência ou conteúdo no diretório privado. Em 19/11/2026, uma conferência somente leitura no site da revista confirmou que essas discussões também não existem lá e que os anexos não aparecem na interface. Antes do upgrade, preserve os arquivos conforme a subseção *Preservar os anexos das notas sem discussão*, na seção 5.

Nos ensaios realizados em cópias isoladas:

1. O PostgreSQL 16 reproduziu o erro de constraint ausente.
2. Anexar os dois índices como constraints permitiu que a migration os substituísse pelos índices com `LOWER(...)`.
3. Sem tratamento prévio, a pré-verificação do OJS removeu as 4.073 notas com usuário inexistente. Os 58 registros de arquivos que apontavam para elas passaram a referenciar notas ausentes.
4. Em outro ensaio, as 4.073 notas foram atribuídas a uma conta técnica desativada criada para o teste. O upgrade para **OJS 3.4.0-12** terminou e manteve as notas e os 58 vínculos no banco.
5. Na atualização para 3.4, as 129 notas sem discussão e seus 12 registros de arquivos foram removidos. Os arquivos físicos da revista não foram restaurados nesse ensaio; a possibilidade de exclusão física decorre da lógica da migration quando o arquivo não possui outra referência.
6. No teste direto para **OJS 3.5.0-5**, a migration dos índices passou e as notas atribuídas à conta técnica permaneceram até uma etapa posterior. O upgrade completo não terminou porque o ambiente isolado não conseguia acessar o Zenodo para obter dados do ROR; o tratamento desse erro gerou uma falha de logging. Isso não demonstra que a mesma falha ocorrerá no servidor da revista.

Para permitir os ensaios, quatro endereços de e-mail foram trocados por valores fictícios **somente nas cópias de teste**. A operação não foi uma validação do merge de contas. A interface do OJS e os arquivos físicos originais também não foram validados nesses testes.

## 3. Preparar a homologação

Para automatizar a auditoria do banco e gerar um relatório TXT, execute o script na raiz do workspace:

```bash
./ojs-solucao.sh ojs-lab/.env
```

O script também permite aplicar a correção das constraints com `--aplicar` e, mediante indicação explícita de uma conta técnica desativada, atribuir as notas com `--atribuir-notas USUARIO`. Ele não mescla contas, não remove notas nem arquivos e não executa o upgrade do OJS. As opções e os códigos de saída estão no [README do laboratório](ojs-lab/README.md).

Use o banco `ojs_homologacao` do laboratório isolado para executar as consultas e os ajustes deste documento. Para abrir o `psql`:

```bash
cd /Users/mendes/dev/revista-saj/ojs-lab
docker compose exec db psql -U postgres -d ojs_homologacao
```

O laboratório já contém uma cópia do dump fornecido. Para testar a interface e os anexos, configure uma instalação OJS 3.3 compatível com o banco e os arquivos privados e públicos de homologação. A revisão das contas e o eventual merge devem ocorrer antes de executar o código da versão alvo.

Se uma tentativa de upgrade já falhou, retorne em homologação a um estado anterior à tentativa antes de repetir o procedimento. O número da versão, isoladamente, não comprova que o banco está intacto. Caso a restauração anteceda os merges, será necessário reaplicá-los na cópia usada para o novo ensaio.

O ZIP fornecido contém o dump `dbojssajhom-bkp.sql.gz` e um TAR chamado `ojs-3.3.0-15_hom.tar`. O nome do TAR indica uma versão diferente da versão `3.3.0.23` registrada no banco. Confirme o par de código e banco antes de usar o TAR para abrir a instalação antiga.

As instruções para iniciar o laboratório e restaurar o dump, quando necessário, estão no [README do laboratório](ojs-lab/README.md).

## 4. Resolver e conferir as duplicidades

Conecte-se ao banco restaurado com `psql` e execute:

```sql
SELECT 'email' AS campo, count(*) AS grupos_duplicados
FROM (
    SELECT lower(email)
    FROM public.users
    GROUP BY lower(email)
    HAVING count(*) > 1
) d
UNION ALL
SELECT 'username', count(*)
FROM (
    SELECT lower(username)
    FROM public.users
    GROUP BY lower(username)
    HAVING count(*) > 1
) d;
```

O resultado necessário para a migration é **zero grupos nos dois campos**. Para identificar os IDs dos grupos de e-mail, sem imprimir os endereços:

```sql
SELECT array_agg(user_id ORDER BY user_id) AS usuarios,
       count(*) AS quantidade
FROM public.users
GROUP BY lower(email)
HAVING count(*) > 1;
```

Analise cada grupo. Use o recurso de merge do OJS para contas que devam realmente ser unificadas; para contas distintas, corrija os endereços conforme a situação. Resolva também eventuais colisões de username. Repita a consulta até ambos os campos apresentarem zero grupos e registre as correções para que possam ser reaplicadas, se necessário.

## 5. Auditar notas e arquivos antes do upgrade

Execute as consultas abaixo no banco **anterior ao upgrade**:

```sql
SELECT
    (
        SELECT count(*)
        FROM public.notes n
        WHERE n.user_id = 0
          AND n.assoc_type = 1048586
    ) AS notas_usuario_zero,
    (
        SELECT count(*)
        FROM public.submission_files sf
        JOIN public.notes n
          ON sf.assoc_type = 520
         AND sf.assoc_id = n.note_id
        WHERE n.user_id = 0
          AND n.assoc_type = 1048586
    ) AS arquivos_dessas_notas,
    (
        SELECT count(*)
        FROM public.notes n
        WHERE n.assoc_type = 1048586
          AND NOT EXISTS (
              SELECT 1
              FROM public.queries q
              WHERE q.query_id = n.assoc_id
          )
    ) AS notas_sem_discussao,
    (
        SELECT count(*)
        FROM public.submission_files sf
        JOIN public.notes n
          ON sf.assoc_type = 520
         AND sf.assoc_id = n.note_id
        WHERE n.assoc_type = 1048586
          AND NOT EXISTS (
              SELECT 1
              FROM public.queries q
              WHERE q.query_id = n.assoc_id
          )
    ) AS arquivos_de_notas_sem_discussao;
```

No backup analisado, os resultados foram, respectivamente, **4.073, 58, 129 e 12**.

Para examinar as notas cujas discussões não existem e localizar os arquivos associados:

```sql
SELECT n.note_id,
       n.assoc_id AS discussao_inexistente,
       sf.submission_file_id,
       sf.file_id,
       f.path
FROM public.notes n
LEFT JOIN public.submission_files sf
  ON sf.assoc_type = 520
 AND sf.assoc_id = n.note_id
LEFT JOIN public.files f
  ON f.file_id = sf.file_id
WHERE n.assoc_type = 1048586
  AND NOT EXISTS (
      SELECT 1
      FROM public.queries q
      WHERE q.query_id = n.assoc_id
  )
ORDER BY n.note_id, sf.submission_file_id;
```

Compare os caminhos com os arquivos privados disponíveis. Para recuperar essas notas **dentro do OJS**, é necessário investigar as discussões ausentes e a relação correta dos registros; não há evidência suficiente para recriá-las automaticamente.

### Preservar os anexos das notas sem discussão

A conferência no site da revista confirmou que as 10 discussões indicadas não existem e que os 12 anexos não aparecem na interface. Na atualização para 3.4, o OJS remove essas notas e os registros dos anexos, e pode apagar os arquivos físicos que não tenham outra referência. Por isso, copie os arquivos **antes do upgrade**, no servidor que guarda os arquivos privados do OJS.

A cópia abrange os 12 arquivos. Os mais sensíveis são os das submissões 3409 (arquivo da avaliadora, provavelmente sem outra cópia no OJS), 3154 e 3453 (revisões enviadas pelos autores). Os demais têm duplicatas ou versões posteriores no OJS, mas o custo de copiá-los é mínimo.

Os comandos abaixo apenas leem o diretório de arquivos do OJS e gravam em um diretório de destino com acesso restrito. Ajuste `FILES_DIR` para o valor de `files_dir` no `config.inc.php` e `DESTINO` para um local protegido fora da instalação:

```bash
FILES_DIR=/caminho/do/files_dir          # valor de files_dir no config.inc.php
DESTINO=/caminho/seguro/ojs-anexos-notas-sem-discussao-$(date +%Y%m%d)
umask 077
mkdir -p "$DESTINO/legivel"
cd "$FILES_DIR" || exit 1

# caminho <TAB> submissão <TAB> nota <TAB> submission_file_id <TAB> nome original
cat > "$DESTINO/manifesto.tsv" <<'EOF'
journals/1/articles/3409/6a629bb324777.docx	3409	6559	8828	rjp-designação-de-avaliação-3409-Texto+do+artigo-8714 (2).docx
journals/1/articles/3154/669fd44eb1c0b.docx	3154	6160	7403	20240723 para revista da presidencia - revisado.docx
journals/1/articles/3154/669fd51310303.docx	3154	6163	7404	20240723 para revista da presidencia - revisado.docx
journals/1/articles/3453/6a90798b8dbda.docx	3453	6587	9044	Ritos_de_passagem_Xavante_e_o_ECA_REVISADO (2).docx
journals/1/articles/3453/6a907a860e34e.docx	3453	6588	9045	Ritos_de_passagem_Xavante_e_o_ECA_REVISADO (2).docx
journals/1/articles/3259/67d339c6a71db.docx	3259	6274	7752	Artigo.docx
journals/1/articles/3350/6a6a4b44499d0.docx	3350	6564	8865	CAPO ARTIGO FINAL AJUSTADO RJP - para autores.docx
journals/1/articles/3350/6a6a4b793177d.doc	3350	6564	8866	AUTORIZAÇÃO DE PUBLICAÇÃO - Margareth.doc
journals/1/articles/3350/6a6a4b8597dac.doc	3350	6564	8867	AUTORIZAÇÃO DE PUBLICAÇÃO - Rodrigo.doc
journals/1/articles/3588/6a9f2f89b61b2.docx	3588	6603	9086	RJP-governancaIA_anonimo.docx
journals/1/articles/3588/6a9f3016eaa57.docx	3588	6604	9087	RJP-governancaIA_anonimo.docx
journals/1/articles/3544/6ab56a9aae3b5.docx	3544	6624	9108	Os+dois+corpos+do+influenciador+digital+-+OJS v2.docx
EOF

# 1) Verifica a existência, lista os arquivos encontrados e cria cópias com o nome original
: > "$DESTINO/existentes.txt"
while IFS=$'\t' read -r caminho sub nota sfid nome; do
  if [ -f "$caminho" ]; then
    echo "OK      $caminho"
    printf '%s\n' "$caminho" >> "$DESTINO/existentes.txt"
    cp -p "$caminho" "$DESTINO/legivel/${sub}_nota${nota}_arquivo${sfid}_${nome}"
  else
    echo "AUSENTE $caminho"
  fi
done < "$DESTINO/manifesto.tsv" | tee "$DESTINO/verificacao.txt"

# 2) Empacota os originais preservando os caminhos relativos ao files_dir
tar -czf "$DESTINO/anexos-originais.tar.gz" -T "$DESTINO/existentes.txt"

# 3) Registra os hashes e lista o conteúdo do pacote
while IFS= read -r c; do sha256sum "$c"; done < "$DESTINO/existentes.txt" > "$DESTINO/sha256.txt"
tar -tzf "$DESTINO/anexos-originais.tar.gz"
```

Resultado esperado:

- `verificacao.txt` indica, para cada caminho, se o arquivo existe (`OK`) ou não (`AUSENTE`). Registre os ausentes no relato à revista.
- `anexos-originais.tar.gz` e `sha256.txt` guardam os originais com os caminhos internos do OJS. Para devolvê-los ao diretório, se necessário, extraia com `tar -xzf "$DESTINO/anexos-originais.tar.gz" -C "$FILES_DIR"` e confira com `(cd "$FILES_DIR" && sha256sum -c "$DESTINO/sha256.txt")`.
- `legivel/` contém cópias com o nome original, prefixadas por submissão, nota e ID do arquivo, para a editoria abrir. O arquivo da submissão 3409 foi enviado por uma avaliadora: antes de repassá-lo a autores, confira se ele preserva o anonimato da avaliação.

O procedimento preserva os arquivos, mas não recria as notas nem as discussões no OJS. Se a editoria decidir que algum arquivo deve voltar ao fluxo editorial, ele deverá ser enviado novamente pela interface, depois do upgrade.

### Opção de homologação para notas com usuário zero

Se a equipe responsável aceitar representar a autoria dessas notas como **origem não identificada**, é possível testar sua atribuição a uma conta técnica desativada. Isso altera a autoria registrada; não identifica o autor original.

Na interface do OJS 3.3, crie uma conta com esse propósito, por exemplo `origem_nao_identificada`, e desative-a. Confirme que existe um único usuário com esse username e `disabled = 1`:

```sql
SELECT user_id, username, disabled
FROM public.users
WHERE username = 'origem_nao_identificada';

SELECT count(*) AS usuarios_com_id_zero
FROM public.users
WHERE user_id = 0;
```

No dump analisado não existe usuário de ID zero. Se a consulta retornar um usuário com esse ID, investigue antes de prosseguir. Na cópia de homologação, execute:

```sql
BEGIN;

UPDATE public.notes n
SET user_id = u.user_id
FROM public.users u
WHERE u.username = 'origem_nao_identificada'
  AND u.disabled = 1
  AND n.user_id = 0
  AND n.assoc_type = 1048586
  AND EXISTS (
      SELECT 1
      FROM public.queries q
      WHERE q.query_id = n.assoc_id
  )
  AND NOT EXISTS (
      SELECT 1
      FROM public.users usuario_zero
      WHERE usuario_zero.user_id = 0
  );
```

Confira a quantidade informada pelo `UPDATE` contra a auditoria anterior. No dump fornecido, foram **4.073** notas no ensaio. Se estiver correta, conclua a transação:

```sql
COMMIT;
```

Se o resultado não corresponder ao esperado, desfaça a transação com `ROLLBACK;` e investigue. Depois da atualização, valide títulos, discussões, anexos e a apresentação da conta técnica na interface. Esse procedimento não resolve as 129 notas sem discussão.

## 6. Corrigir os índices esperados pela migration

Na cópia limpa e já preparada, inspecione os índices e as constraints associadas:

```sql
SELECT idx.relname AS indice,
       pg_get_indexdef(idx.oid) AS definicao,
       ix.indisunique AS unico,
       ix.indisvalid AS valido,
       c.conname AS constraint_associada
FROM pg_index ix
JOIN pg_class tab ON tab.oid = ix.indrelid
JOIN pg_namespace ns ON ns.oid = tab.relnamespace
JOIN pg_class idx ON idx.oid = ix.indexrelid
LEFT JOIN pg_constraint c
  ON c.conindid = idx.oid
 AND c.conrelid = tab.oid
 AND c.contype IN ('u', 'p', 'x')
WHERE ns.nspname = 'public'
  AND tab.relname = 'users'
  AND idx.relname IN ('users_username', 'users_email')
ORDER BY idx.relname;
```

Confira também se alguma chave estrangeira depende desses índices:

```sql
SELECT c.conname, c.conrelid::regclass AS tabela
FROM pg_constraint c
WHERE c.contype = 'f'
  AND c.conindid IN (
      to_regclass('public.users_username'),
      to_regclass('public.users_email')
  );
```

No dump fornecido, os dois índices são únicos, válidos, simples e independentes; não havia chave estrangeira usando esses índices. Se o estado da base atual for diferente, investigue antes de aplicar o comando.

Para o estado identificado no dump, com as duplicidades já resolvidas:

```sql
BEGIN;

ALTER TABLE public.users
  ADD CONSTRAINT users_username UNIQUE USING INDEX users_username;

ALTER TABLE public.users
  ADD CONSTRAINT users_email UNIQUE USING INDEX users_email;

COMMIT;
```

O PostgreSQL passa a associar os índices existentes às constraints. A migration do OJS poderá então removê-las e criar os índices que comparam os valores em minúsculas. [Documentação do PostgreSQL sobre `ADD CONSTRAINT ... USING INDEX`](https://www.postgresql.org/docs/16/sql-altertable.html).

Confirme as constraints antes de iniciar o upgrade:

```sql
SELECT conname, pg_get_constraintdef(oid)
FROM pg_constraint
WHERE conrelid = 'public.users'::regclass
  AND conname IN ('users_username', 'users_email')
ORDER BY conname;
```

## 7. Executar e validar o upgrade em homologação

Instale o código completo da versão alvo em uma cópia de homologação. Confira se o `config.inc.php` aponta para **o banco e os arquivos da homologação**. Compare a configuração com o template da versão alvo e siga as instruções de upgrade fornecidas com esse pacote.

Execute a partir do diretório do OJS alvo. Guarde o log em local protegido, pois ele pode conter informações do banco:

```bash
cd /caminho/da/instalacao/ojs
umask 077
set -o pipefail
php tools/upgrade.php check
php tools/upgrade.php upgrade 2>&1 | tee /caminho/seguro/upgrade-ojs.log
```

Se o upgrade falhar, guarde o log, identifique a causa e retorne à cópia anterior ao upgrade antes de repetir o ensaio; o procedimento está na seção 8. Migrations podem ter alterado o banco e os arquivos mesmo quando a versão registrada continua sendo `3.3.0.23`.

Após um upgrade concluído, confirme a versão ativa e os índices:

```sql
SELECT major, minor, revision, build
FROM public.versions
WHERE product_type = 'core'
  AND product = 'ojs2'
  AND current = 1;

SELECT indexname, indexdef
FROM pg_indexes
WHERE schemaname = 'public'
  AND tablename = 'users'
  AND indexname IN ('users_username', 'users_email')
ORDER BY indexname;
```

Os índices resultantes devem usar `lower(username)` e `lower(email)`. Repita as contagens de duplicidades e confira, na interface, acesso, edições publicadas, fluxo editorial, discussões, títulos e anexos. Compare o resultado com os registros e arquivos identificados na seção 5.

Depois de resolver o destino das notas e arquivos órfãos e concluir a homologação com os arquivos reais, repita o procedimento validado em produção durante uma janela de manutenção. O banco deve estar em um estado coerente anterior à tentativa de upgrade, com as correções de contas necessárias aplicadas. Antes de executar o upgrade em produção, crie o ponto de restauração e defina os critérios de rollback da seção 8.

## 8. Plano de rollback

O OJS não volta de versão pelo instalador: como visto na seção 1, as migrations não são revertidas de forma confiável. Por isso, o rollback consiste em **restaurar um ponto de restauração** criado imediatamente antes do upgrade, com banco, arquivos privados, arquivos públicos, código e configuração.

Antes de usar este procedimento em produção, ensaie o ciclo completo em homologação: criar o ponto, fazer o upgrade, executar o rollback e confirmar que o OJS 3.3 volta a funcionar. Meça o tempo de cada etapa para dimensionar a janela de manutenção.

### 8.1 Criar o ponto de restauração

Faça isto na janela de manutenção, com o site fechado ao público:

1. Bloqueie o acesso público no servidor web. Suspenda também as tarefas agendadas do OJS no cron (`tools/runScheduledTasks.php`). Até o fim da validação, nada deve gravar no banco nem nos arquivos.
2. Antes de aplicar as correções das seções 4 a 6, gere um dump do banco com o mesmo comando `pg_dump` abaixo, salvando-o como `banco-antes-das-correcoes.dump`. Esse dump permite voltar ao estado original caso as próprias correções causem problemas.
3. Aplique as correções e faça a cópia dos anexos da seção 5.
4. Imediatamente antes do upgrade, gere o ponto de restauração:

```bash
# Ajuste os valores ao servidor da revista
OJS_DIR=/caminho/da/instalacao/ojs          # instalação 3.3.0.23 em uso
FILES_DIR=/caminho/do/files_dir             # files_dir do config.inc.php
DB_HOST=localhost                           # [database] host do config.inc.php
DB_NAME=nome_do_banco                       # [database] name do config.inc.php
DB_ADMIN=postgres                           # role com permissão para criar e renomear bancos
PONTO=/caminho/seguro/ojs-ponto-restauracao-$(date +%Y%m%d-%H%M)

umask 077
set -o pipefail
mkdir -p "$PONTO"

pg_dump -h "$DB_HOST" -U "$DB_ADMIN" -d "$DB_NAME" -Fc -f "$PONTO/banco.dump"
pg_restore --list "$PONTO/banco.dump" > /dev/null && echo "dump legível"

tar -czpf "$PONTO/files_dir.tar.gz" -C "$(dirname "$FILES_DIR")" "$(basename "$FILES_DIR")"
tar -czpf "$PONTO/instalacao.tar.gz" -C "$(dirname "$OJS_DIR")" "$(basename "$OJS_DIR")"

psql -h "$DB_HOST" -U "$DB_ADMIN" -d "$DB_NAME" -At -c \
  "SELECT major||'.'||minor||'.'||revision||'.'||build FROM versions WHERE product_type = 'core' AND product = 'ojs2' AND current = 1" \
  > "$PONTO/versao.txt"

(cd "$PONTO" && sha256sum banco.dump files_dir.tar.gz instalacao.tar.gz > sha256.txt)
ls -lh "$PONTO"
cat "$PONTO/versao.txt"
```

Cuidados:

- **O que entra no ponto.** O `instalacao.tar.gz` inclui o `config.inc.php`, os plugins e o diretório `public` quando `public_files_dir` usa o valor padrão. Se `public_files_dir` apontar para fora da instalação, empacote-o também.
- **Permissões.** Execute os comandos com um usuário que leia todos os arquivos (em geral, `root`), para que donos e permissões sejam preservados.
- **Registro.** Anote a data e hora do ponto de restauração e confira se `versao.txt` mostra `3.3.0.23`.
- **Espaço em disco.** O rollback mantém o banco e os diretórios atualizados ao lado dos restaurados, para diagnóstico. Garanta espaço para os dois.
- **Código da versão alvo.** É recomendável instalar o código da versão alvo em um diretório novo e apontar o servidor web para ele. Assim, o código 3.3 permanece intacto e, para voltar o código, basta desfazer essa troca.
- **PHP.** Se a versão do PHP ou suas extensões forem alteradas para atender à versão alvo, registre a configuração anterior. O OJS 3.3.0.23 precisa voltar a funcionar com o PHP que estiver ativo depois do rollback.

### 8.2 Critérios para decidir pelo rollback

Antes da janela, defina quem decide e até que horário a decisão pode ser tomada. Faça o rollback se, dentro da janela, ocorrer qualquer uma destas situações:

- o upgrade termina com erro e a causa não pode ser resolvida com segurança na própria janela;
- a versão ativa não é a versão alvo, ou os índices `users_username` e `users_email` não usam `lower(...)`;
- alguma verificação da seção 7 falha: acesso de administrador, editor e autor; edições publicadas e seus arquivos; submissões em andamento, com discussões, títulos e anexos; envio de e-mail;
- as notas e os vínculos de arquivos que deveriam permanecer (seção 5) não estão no banco ou não aparecem na interface.

Só reabra o site ao público depois dessa validação. Enquanto o site estiver fechado, o rollback não perde nenhum dado.

### 8.3 Executar o rollback

Defina novamente as variáveis da seção 8.1. Em `PONTO`, informe o diretório criado naquele momento.

1. Feche o site ao público e suspenda o cron do OJS, inclusive o processamento de filas (jobs) da versão nova, se tiver sido configurado.
2. Guarde o estado com falha para diagnóstico: o log do upgrade e um dump do banco atualizado.
3. Pare o PHP e o servidor web, para encerrar as conexões com o banco.
4. Restaure o banco e os diretórios. O banco e os diretórios atualizados não são apagados: eles são renomeados.

```bash
PONTO=/caminho/seguro/ojs-ponto-restauracao-AAAAMMDD-HHMM
SUFIXO=falhou_$(date +%Y%m%d_%H%M)
set -o pipefail

# Guarda o banco atualizado para diagnóstico
pg_dump -h "$DB_HOST" -U "$DB_ADMIN" -d "$DB_NAME" -Fc -f "$PONTO/banco-apos-upgrade.dump"

# Confere a integridade do ponto de restauração
(cd "$PONTO" && sha256sum -c sha256.txt) || exit 1

# Banco: renomeia o banco atualizado e recria o original a partir do dump
psql -h "$DB_HOST" -U "$DB_ADMIN" -d postgres -v ON_ERROR_STOP=1 \
  -c "SELECT pg_terminate_backend(pid) FROM pg_stat_activity WHERE datname = '$DB_NAME' AND pid <> pg_backend_pid();" \
  -c "ALTER DATABASE \"$DB_NAME\" RENAME TO \"${DB_NAME}_$SUFIXO\";"
pg_restore -h "$DB_HOST" -U "$DB_ADMIN" -d postgres -C --exit-on-error "$PONTO/banco.dump"

# Arquivos privados
mv "$FILES_DIR" "${FILES_DIR}.$SUFIXO"
tar -xzpf "$PONTO/files_dir.tar.gz" -C "$(dirname "$FILES_DIR")"

# Código, configuração e arquivos públicos
# (se a versão alvo foi instalada em outro diretório, basta apontar o servidor web de volta para OJS_DIR)
mv "$OJS_DIR" "${OJS_DIR}.$SUFIXO"
tar -xzpf "$PONTO/instalacao.tar.gz" -C "$(dirname "$OJS_DIR")"

# Confere a versão restaurada (deve ser igual a versao.txt)
psql -h "$DB_HOST" -U "$DB_ADMIN" -d "$DB_NAME" -At -c \
  "SELECT major||'.'||minor||'.'||revision||'.'||build FROM versions WHERE product_type = 'core' AND product = 'ojs2' AND current = 1"
cat "$PONTO/versao.txt"
```

5. Se o PHP foi alterado, restaure a configuração anterior. Em seguida, religue o PHP e o servidor web, mantendo o site fechado ao público.
6. Confira na interface o acesso de administrador e editor, uma edição publicada e uma submissão em andamento, com discussões e anexos. Repita as contagens da seção 5: elas devem coincidir com os valores obtidos antes do upgrade.
7. Reative o cron, reabra o site e comunique a revista.
8. Mantenha o banco renomeado, os diretórios `.falhou_*` e o `banco-apos-upgrade.dump` até concluir o diagnóstico. Remova-os somente com aprovação da equipe.

O `pg_restore -C` recria o banco com o nome, a codificação e a locale registrados no dump. Se `DB_ADMIN` não for superusuário, a role precisa ter permissão para criar bancos e para atribuir o dono original.

### 8.4 Se o problema aparecer depois da reabertura

Depois que o site é reaberto, o rollback descarta tudo o que foi registrado desde o ponto de restauração: submissões, avaliações, discussões, cadastros e arquivos enviados. Além disso, e-mails enviados e depósitos externos (por exemplo, DOI) não são desfeitos. Por isso:

- registre a data e hora da reabertura;
- antes de restaurar, levante no banco atualizado o que mudou desde a reabertura, para avisar as pessoas envolvidas e refazer o que for necessário na versão restaurada;
- separe os arquivos enviados depois do ponto de restauração.

```sql
-- No banco atualizado; substitua a data e hora da reabertura.
-- Colunas existentes no OJS 3.3 e 3.4; confira na versão alvo.
SELECT assoc_type, assoc_id, count(*) AS eventos,
       min(date_logged) AS primeiro, max(date_logged) AS ultimo
FROM event_log
WHERE date_logged >= '2026-01-01 00:00:00'
GROUP BY assoc_type, assoc_id
ORDER BY primeiro;

SELECT user_id, username, date_registered
FROM users
WHERE date_registered >= '2026-01-01 00:00:00'
ORDER BY date_registered;
```

```bash
# Arquivos gravados depois do ponto de restauração
find "$FILES_DIR" -type f -newer "$PONTO/banco.dump" -print > "$PONTO/arquivos-apos-ponto.txt"
```

Quanto mais tempo passar desde a reabertura, maior é o custo do rollback. Nesse caso, avalie com a revista se é melhor corrigir o problema na versão nova.
