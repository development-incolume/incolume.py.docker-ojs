# Laboratório PostgreSQL do OJS

Este laboratório restaura o dump da revista em um PostgreSQL 16 com a locale `pt_BR.utf8`. Ele mantém `dbojssajhom` como referência e `ojs_homologacao` como cópia para testes. O ZIP original permanece fora do container e não é modificado. A role `usojssajhom` não pode conectar à referência; o administrador `postgres` continua podendo acessá-la, inclusive para alterá-la.

O banco contém dados reais da revista. A porta é publicada apenas em `127.0.0.1`, há autenticação por senha para conexões TCP e o serviço usa uma rede Docker dedicada. O volume Docker persiste quando o container é parado.

## Iniciar e restaurar

Na primeira execução, `iniciar.sh` cria `.env` com senhas aleatórias e permissão restrita, e inicia o container:

```bash
cd ojs-lab
./iniciar.sh
./restaurar.sh
./clonar.sh
```

Por padrão, a restauração lê `../../../assets/bkp/dbojssajhom-bkp.sql.zip`. É possível passar outro caminho ao script, desde que o ZIP contenha `dbojssajhom-bkp.sql.gz` com o mesmo nome de banco e as mesmas roles:

```bash
./restaurar.sh /caminho/do/backup.zip
```

Os scripts se recusam a restaurar ou clonar sobre bancos existentes. Se uma restauração falhar, o banco de referência pode estar parcial: consulte o log protegido em `logs/` e resolva isso antes de clonar. Para criar a cópia, feche eventuais conexões abertas em `dbojssajhom`.

## Consultar e testar

O script na raiz do workspace lê os dados de conexão de um arquivo `.env` e gera um relatório TXT. Com o `.env` deste laboratório, execute inicialmente a auditoria:

```bash
cd ..
./ojs-solucao.sh ojs-lab/.env
```

Para solicitar a associação dos índices às constraints depois de resolver as duplicidades:

```bash
./ojs-solucao.sh ojs-lab/.env --aplicar
```

Caso a equipe tenha decidido atribuir as notas de usuário zero a uma conta técnica desativada e já tenha criado essa conta no OJS de homologação, informe seu username explicitamente:

```bash
./ojs-solucao.sh ojs-lab/.env --aplicar --atribuir-notas origem_nao_identificada
```

O modo de auditoria não modifica o banco. O modo `--aplicar` bloqueia todas as alterações enquanto houver e-mails ou usernames duplicados e executa as mudanças em uma transação. O script não mescla contas, não remove notas ou arquivos e não executa o upgrade do OJS. Ele registra as pendências para análise antes do upgrade. O relatório explica os vínculos ausentes e apresenta, quando disponíveis, o número da submissão, o nome e o caminho dos anexos; ele não verifica os arquivos físicos. Os relatórios são criados em `ojs-lab/relatorios/` com acesso restrito; também é possível indicar um arquivo ainda inexistente com `--relatorio /caminho/relatorio.txt`.

O `.env` existente já possui a senha e a porta do laboratório; o script usa por padrão o banco `ojs_homologacao` e o usuário `usojssajhom`. Para outra conexão, use as chaves `DB_HOST`, `DB_PORT`, `DB_NAME`, `DB_USER` e `DB_PASSWORD`, conforme [ojs-solucao.env.example](../ojs-solucao.env.example). O arquivo é lido como dados: comandos e referências a outras variáveis não são executados ou expandidos. Valores com espaços ou `#` devem estar entre aspas.

Os códigos de saída são `0` para verificações sem pendências, `1` para erro e `2` quando existem pendências. O relatório pode conter IDs e caminhos internos; trate-o como dado restrito.

Para os comandos abaixo, volte ao diretório `ojs-lab`:

```bash
cd ojs-lab
```

Execute o diagnóstico sem alterar os dados:

```bash
docker compose exec -T db psql -X -U postgres -d ojs_homologacao \
  -f /dev/stdin < diagnostico.sql
```

Para abrir o `psql` como administrador dentro do container:

```bash
docker compose exec db psql -U postgres -d ojs_homologacao
```

Também é possível conectar pela máquina local em `127.0.0.1:55432`, banco `ojs_homologacao`, usuário `usojssajhom`. A senha desse usuário está em `OJS_DB_PASSWORD` no arquivo local `.env`; a senha de administração está em `POSTGRES_PASSWORD`. Não envie esse arquivo nem os logs para locais públicos.

```bash
psql -h 127.0.0.1 -p 55432 -U usojssajhom -d ojs_homologacao -W
```

Os comandos de correção, os riscos de perda de registros e os resultados das verificações estão em [ojs-solucao.md](../ojs-solucao.md). Faça alterações somente na cópia de homologação e registre o que for modificado.

Este laboratório fornece o banco. Um teste completo do OJS também exige o código da versão adequada, uma cópia dos arquivos privados e públicos e configuração isolada para serviços externos.

## Parar e iniciar novamente

```bash
docker compose stop
docker compose start
```

O volume permanece nesses comandos. `docker compose down -v` exclui o volume e os bancos do laboratório; utilize-o somente se decidir descartar os dados restaurados.
