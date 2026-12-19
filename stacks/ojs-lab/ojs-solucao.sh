#!/usr/bin/env bash
# O orquestrador usa Python 3 e psql; as credenciais são lidas como dados.
set -euo pipefail
export OJS_SOLUCAO_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
exec python3 - "$@" <<'PY'
import argparse
import datetime as dt
import json
import os
from pathlib import Path
import re
import shlex
import subprocess
import sys
import tempfile


AUDITORIA_SQL = r"""
WITH emails AS (
    SELECT array_agg(user_id ORDER BY user_id) AS ids
    FROM public.users GROUP BY lower(email) HAVING count(*) > 1
), usernames AS (
    SELECT array_agg(user_id ORDER BY user_id) AS ids
    FROM public.users GROUP BY lower(username) HAVING count(*) > 1
), indices AS (
    SELECT idx.relname AS nome, pg_get_indexdef(idx.oid) AS definicao,
           ix.indisunique AS unico, ix.indisvalid AS valido,
           (ix.indisunique AND ix.indisvalid AND ix.indisready
            AND ix.indnatts = 1 AND ix.indnkeyatts = 1
            AND ix.indkey[0] = a.attnum AND ix.indoption[0] = 0
            AND ix.indcollation[0] = a.attcollation AND opc.opcdefault
            AND ix.indexprs IS NULL AND ix.indpred IS NULL AND am.amname = 'btree') AS compativel,
           con.conname AS constraint_nome, con.contype AS constraint_tipo,
           con.condeferrable AS constraint_diferivel
    FROM pg_index ix
    JOIN pg_class tab ON tab.oid = ix.indrelid
    JOIN pg_namespace ns ON ns.oid = tab.relnamespace
    JOIN pg_class idx ON idx.oid = ix.indexrelid
    JOIN pg_am am ON am.oid = idx.relam
    JOIN pg_opclass opc ON opc.oid = ix.indclass[0]
    LEFT JOIN pg_attribute a ON a.attrelid = tab.oid
        AND a.attname = CASE idx.relname WHEN 'users_username' THEN 'username' ELSE 'email' END
        AND NOT a.attisdropped
    LEFT JOIN pg_constraint con ON con.conindid = idx.oid
        AND con.conrelid = tab.oid AND con.contype IN ('u', 'p', 'x')
    WHERE ns.nspname = 'public' AND tab.relname = 'users'
      AND idx.relname IN ('users_username', 'users_email')
), notas_orfas AS (
    SELECT n.note_id, n.assoc_id, n.title, n.contents
    FROM public.notes n
    WHERE n.assoc_type = 1048586
      AND NOT EXISTS (SELECT 1 FROM public.queries q WHERE q.query_id = n.assoc_id)
), detalhes AS (
    SELECT n.note_id, n.assoc_id, sf.submission_id, sf.submission_file_id,
           sf.file_id, f.path, f.mimetype,
           (SELECT string_agg(DISTINCT sfs.setting_value, ' | ' ORDER BY sfs.setting_value)
            FROM public.submission_file_settings sfs
            WHERE sfs.submission_file_id = sf.submission_file_id AND sfs.setting_name = 'name') AS nome_ojs
    FROM notas_orfas n
    LEFT JOIN public.submission_files sf ON sf.assoc_type = 520 AND sf.assoc_id = n.note_id
    LEFT JOIN public.files f ON f.file_id = sf.file_id
    ORDER BY (sf.submission_file_id IS NULL), sf.submission_id NULLS LAST, n.note_id, sf.submission_file_id
    LIMIT 500
)
SELECT jsonb_build_object(
    'banco', current_database(),
    'usuario', current_user,
    'postgres', current_setting('server_version'),
    'versoes', COALESCE((SELECT jsonb_agg(jsonb_build_object(
        'major', major, 'minor', minor, 'revision', revision, 'build', build))
        FROM public.versions WHERE product_type = 'core' AND product = 'ojs2' AND current = 1), '[]'::jsonb),
    'grupos_email', (SELECT count(*) FROM emails),
    'grupos_email_ids', COALESCE((SELECT jsonb_agg(ids) FROM (SELECT ids FROM emails ORDER BY ids LIMIT 500) x), '[]'::jsonb),
    'grupos_username', (SELECT count(*) FROM usernames),
    'grupos_username_ids', COALESCE((SELECT jsonb_agg(ids) FROM (SELECT ids FROM usernames ORDER BY ids LIMIT 500) x), '[]'::jsonb),
    'notas_usuario_zero', (SELECT count(*) FROM public.notes WHERE user_id = 0 AND assoc_type = 1048586),
    'usuarios_id_zero', (SELECT count(*) FROM public.users WHERE user_id = 0),
    'notas_sem_usuario', (SELECT count(*) FROM public.notes n
        WHERE NOT EXISTS (SELECT 1 FROM public.users u WHERE u.user_id = n.user_id)),
    'arquivos_notas_sem_usuario', (SELECT count(*) FROM public.submission_files sf
        JOIN public.notes n ON sf.assoc_type = 520 AND sf.assoc_id = n.note_id
        WHERE NOT EXISTS (SELECT 1 FROM public.users u WHERE u.user_id = n.user_id)),
    'notas_sem_discussao', (SELECT count(*) FROM notas_orfas),
    'notas_sem_discussao_com_titulo', (SELECT count(*) FROM notas_orfas WHERE nullif(btrim(title), '') IS NOT NULL),
    'notas_sem_discussao_com_conteudo', (SELECT count(*) FROM notas_orfas WHERE nullif(btrim(contents), '') IS NOT NULL),
    'arquivos_notas_sem_discussao', (SELECT count(*) FROM public.submission_files sf
        JOIN notas_orfas n ON sf.assoc_type = 520 AND sf.assoc_id = n.note_id),
    'notas_sem_discussao_com_arquivos', (SELECT count(DISTINCT n.note_id) FROM public.submission_files sf
        JOIN notas_orfas n ON sf.assoc_type = 520 AND sf.assoc_id = n.note_id),
    'submissoes_com_arquivos_sem_discussao', (SELECT count(DISTINCT sf.submission_id) FROM public.submission_files sf
        JOIN notas_orfas n ON sf.assoc_type = 520 AND sf.assoc_id = n.note_id),
    'detalhes_notas_sem_discussao', COALESCE((SELECT jsonb_agg(to_jsonb(d)) FROM detalhes d), '[]'::jsonb),
    'indices', COALESCE((SELECT jsonb_agg(to_jsonb(i) ORDER BY i.nome) FROM indices i), '[]'::jsonb),
    'dependencias_indices', COALESCE((SELECT jsonb_agg(jsonb_build_object(
        'constraint', c.conname, 'tabela', c.conrelid::regclass::text))
        FROM pg_constraint c WHERE c.contype = 'f' AND c.conindid IN (
            to_regclass('public.users_username'), to_regclass('public.users_email'))), '[]'::jsonb)
)::text;
"""


APLICACAO_SQL = r"""
BEGIN;
SET LOCAL lock_timeout = '10s';
LOCK TABLE public.users IN ACCESS EXCLUSIVE MODE;
CREATE TEMP TABLE ojs_opcoes (usuario_legado text) ON COMMIT DROP;
INSERT INTO ojs_opcoes VALUES (:'usuario_legado');

DO $ojs$
DECLARE
    item record;
    indice record;
    usuario_tecnico bigint;
    nome_tecnico text;
    atualizadas bigint;
BEGIN
    IF (SELECT count(*) FROM public.versions
        WHERE product_type = 'core' AND product = 'ojs2' AND current = 1) <> 1
       OR NOT EXISTS (SELECT 1 FROM public.versions WHERE product_type = 'core'
            AND product = 'ojs2' AND current = 1 AND major = 3 AND minor = 3 AND revision = 0) THEN
        RAISE EXCEPTION 'A correção de constraints é destinada ao banco OJS 3.3.0.x';
    END IF;

    IF EXISTS (SELECT 1 FROM public.users GROUP BY lower(email) HAVING count(*) > 1)
       OR EXISTS (SELECT 1 FROM public.users GROUP BY lower(username) HAVING count(*) > 1) THEN
        RAISE EXCEPTION 'Há e-mails ou usernames duplicados sem diferenciar maiúsculas e minúsculas';
    END IF;

    SELECT usuario_legado INTO nome_tecnico FROM ojs_opcoes;
    IF nome_tecnico <> '' THEN
        LOCK TABLE public.notes IN SHARE ROW EXCLUSIVE MODE;
        LOCK TABLE public.queries IN SHARE MODE;
        IF EXISTS (SELECT 1 FROM public.users WHERE user_id = 0) THEN
            RAISE EXCEPTION 'Existe um usuário de ID zero; a atribuição das notas requer análise';
        END IF;
        SELECT user_id INTO usuario_tecnico FROM public.users
        WHERE username = nome_tecnico AND disabled = 1 AND user_id <> 0;
        IF NOT FOUND THEN
            RAISE EXCEPTION 'Conta técnica não encontrada ou não desativada';
        END IF;
        UPDATE public.notes n SET user_id = usuario_tecnico
        WHERE n.user_id = 0 AND n.assoc_type = 1048586
          AND EXISTS (SELECT 1 FROM public.queries q WHERE q.query_id = n.assoc_id);
        GET DIAGNOSTICS atualizadas = ROW_COUNT;
        RAISE NOTICE 'Notas atribuídas à conta técnica: %', atualizadas;
    END IF;

    FOR item IN SELECT * FROM (VALUES
        ('users_username', 'username'), ('users_email', 'email')) AS v(nome_indice, coluna)
    LOOP
        SELECT ix.indexrelid, ix.indisunique, ix.indisvalid, ix.indisready,
               ix.indnatts, ix.indnkeyatts, ix.indkey[0] AS coluna_indice,
               ix.indoption[0] AS ordenacao, ix.indexprs IS NULL AS simples,
               ix.indpred IS NULL AS completo, am.amname, a.attnum AS coluna_esperada,
               ix.indcollation[0] = a.attcollation AS collation_padrao, opc.opcdefault
        INTO indice
        FROM pg_index ix
        JOIN pg_class idx ON idx.oid = ix.indexrelid
        JOIN pg_class tab ON tab.oid = ix.indrelid
        JOIN pg_am am ON am.oid = idx.relam
        JOIN pg_opclass opc ON opc.oid = ix.indclass[0]
        JOIN pg_attribute a ON a.attrelid = tab.oid AND a.attname = item.coluna AND NOT a.attisdropped
        WHERE tab.oid = 'public.users'::regclass
          AND idx.oid = to_regclass('public.' || quote_ident(item.nome_indice));

        IF NOT FOUND THEN
            RAISE EXCEPTION 'Índice % não encontrado na tabela public.users', item.nome_indice;
        END IF;
        IF NOT indice.indisunique OR NOT indice.indisvalid OR NOT indice.indisready
           OR indice.indnatts <> 1 OR indice.indnkeyatts <> 1
           OR indice.coluna_indice <> indice.coluna_esperada OR indice.ordenacao <> 0
           OR NOT indice.simples OR NOT indice.completo OR indice.amname <> 'btree'
           OR NOT indice.collation_padrao OR NOT indice.opcdefault THEN
            RAISE EXCEPTION 'Índice % não corresponde ao índice único simples esperado', item.nome_indice;
        END IF;
        IF EXISTS (SELECT 1 FROM pg_constraint c WHERE c.contype = 'f' AND c.conindid = indice.indexrelid) THEN
            RAISE EXCEPTION 'Índice % é usado por uma chave estrangeira', item.nome_indice;
        END IF;
        IF EXISTS (SELECT 1 FROM pg_constraint c WHERE c.conindid = indice.indexrelid
            AND c.conrelid = 'public.users'::regclass AND c.contype IN ('u', 'p', 'x')
            AND (c.conname <> item.nome_indice OR c.contype <> 'u' OR c.condeferrable)) THEN
            RAISE EXCEPTION 'Índice % está associado a uma constraint incompatível', item.nome_indice;
        END IF;
        IF EXISTS (SELECT 1 FROM pg_constraint c WHERE c.conname = item.nome_indice
            AND c.conrelid = 'public.users'::regclass AND c.conindid <> indice.indexrelid) THEN
            RAISE EXCEPTION 'Já existe outra constraint com o nome %', item.nome_indice;
        END IF;
        IF EXISTS (SELECT 1 FROM pg_constraint c WHERE c.conname = item.nome_indice
            AND c.conrelid = 'public.users'::regclass AND c.contype = 'u'
            AND c.conindid = indice.indexrelid AND NOT c.condeferrable) THEN
            RAISE NOTICE 'Constraint % já está associada ao índice', item.nome_indice;
        ELSE
            EXECUTE format('ALTER TABLE public.users ADD CONSTRAINT %I UNIQUE USING INDEX %I',
                item.nome_indice, item.nome_indice);
            RAISE NOTICE 'Constraint % associada ao índice', item.nome_indice;
        END IF;
    END LOOP;
END
$ojs$;
COMMIT;
"""


def ler_env(caminho):
    aceitas = {
        'DB_HOST', 'DB_PORT', 'DB_NAME', 'DB_USER', 'DB_PASSWORD', 'DB_SSLMODE',
        'OJS_DB_HOST', 'OJS_DB_PORT', 'OJS_DB_NAME', 'OJS_DB_USER', 'OJS_DB_PASSWORD',
        'PGHOST', 'PGPORT', 'PGDATABASE', 'PGUSER', 'PGPASSWORD', 'POSTGRES_PASSWORD',
    }
    valores = {}
    for numero, original in enumerate(caminho.read_text(encoding='utf-8').splitlines(), 1):
        linha = original.strip()
        if not linha or linha.startswith('#'):
            continue
        if linha.startswith('export '):
            linha = linha[7:].lstrip()
        match = re.fullmatch(r'([A-Za-z_][A-Za-z0-9_]*)\s*=\s*(.*)', linha)
        if not match:
            raise ValueError(f'Linha {numero} do .env inválida; use CHAVE=valor')
        chave, texto = match.groups()
        if chave not in aceitas:
            continue
        if chave in valores:
            raise ValueError(f'Chave {chave} repetida no .env')
        lexer = shlex.shlex(texto, posix=True)
        lexer.whitespace_split = True
        lexer.commenters = '#'
        try:
            partes = list(lexer)
        except ValueError:
            raise ValueError(f'Aspas inválidas na linha {numero} do .env') from None
        if len(partes) > 1:
            raise ValueError(f'Valor na linha {numero} do .env deve estar entre aspas')
        valor = partes[0] if partes else ''
        if '\x00' in valor or '\n' in valor or '\r' in valor:
            raise ValueError(f'Valor inválido na linha {numero} do .env')
        valores[chave] = valor
    return valores


def primeira(config, nomes, padrao=''):
    for nome in nomes:
        if nome in config:
            return config[nome]
    return padrao


def conectar(config):
    host = primeira(config, ('DB_HOST', 'OJS_DB_HOST', 'PGHOST'), '127.0.0.1')
    porta = primeira(config, ('DB_PORT', 'OJS_DB_PORT', 'PGPORT'), '55432')
    banco = primeira(config, ('DB_NAME', 'OJS_DB_NAME', 'PGDATABASE'), 'ojs_homologacao')
    usuario = primeira(config, ('DB_USER', 'OJS_DB_USER', 'PGUSER'), 'usojssajhom')
    senha = primeira(config, ('DB_PASSWORD', 'PGPASSWORD'))
    if not senha:
        senha = config.get('POSTGRES_PASSWORD', '') if usuario == 'postgres' else config.get('OJS_DB_PASSWORD', '')
    if not host or not banco or not usuario or not senha:
        raise ValueError('Informe host, banco, usuário e senha no .env')
    if not porta.isdigit() or not 1 <= int(porta) <= 65535:
        raise ValueError('A porta do banco no .env é inválida')
    ambiente = os.environ.copy()
    for chave in ('PGSERVICE', 'PGSERVICEFILE', 'PGHOSTADDR', 'PGOPTIONS'):
        ambiente.pop(chave, None)
    ambiente.update(PGHOST=host, PGPORT=porta, PGDATABASE=banco, PGUSER=usuario,
                    PGPASSWORD=senha, PGCONNECT_TIMEOUT='10', PGPASSFILE=os.devnull,
                    PGAPPNAME='ojs-solucao')
    ambiente['PGSSLMODE'] = config.get('DB_SSLMODE', 'prefer')
    return ambiente, {'host': host, 'porta': porta, 'banco': banco, 'usuario': usuario}


def psql(ambiente, sql, variaveis=None):
    comando = ['psql', '-X', '-qAt', '-w', '-v', 'ON_ERROR_STOP=1', '-v', 'VERBOSITY=terse']
    for chave, valor in (variaveis or {}).items():
        comando.extend(['-v', f'{chave}={valor}'])
    try:
        resultado = subprocess.run(comando, input=sql, text=True, capture_output=True,
                                   env=ambiente, timeout=120, check=False)
    except FileNotFoundError:
        raise RuntimeError('O comando psql não foi encontrado no PATH') from None
    except subprocess.TimeoutExpired:
        raise RuntimeError('O PostgreSQL não respondeu dentro do prazo') from None
    if resultado.returncode:
        erro = resultado.stderr.strip().replace(ambiente.get('PGPASSWORD', ''), '[redigido]')
        raise RuntimeError(erro or 'Falha ao executar consulta PostgreSQL')
    return resultado.stdout.strip(), resultado.stderr.strip()


def auditar(ambiente):
    saida, _ = psql(ambiente, AUDITORIA_SQL)
    try:
        return json.loads(saida)
    except json.JSONDecodeError:
        raise RuntimeError('A consulta de auditoria retornou uma resposta inválida') from None


def escrever_auditoria(relatorio, dados, titulo):
    relatorio.write(f'\n{titulo}\n' + '=' * len(titulo) + '\n')
    versoes = dados['versoes']
    versao = ', '.join('.'.join(str(v[k]) for k in ('major', 'minor', 'revision', 'build'))
                       for v in versoes) or 'não identificada'
    relatorio.write(f"Banco: {dados['banco']} | Usuário: {dados['usuario']} | PostgreSQL: {dados['postgres']}\n")
    relatorio.write(f'Versão ativa do OJS: {versao}\n')
    relatorio.write(f"Grupos de e-mail duplicado: {dados['grupos_email']}\n")
    for grupo in dados['grupos_email_ids']:
        relatorio.write('  IDs: ' + ', '.join(map(str, grupo)) + '\n')
    relatorio.write(f"Grupos de username duplicado: {dados['grupos_username']}\n")
    for grupo in dados['grupos_username_ids']:
        relatorio.write('  IDs: ' + ', '.join(map(str, grupo)) + '\n')
    if dados['grupos_email'] > 500 or dados['grupos_username'] > 500:
        relatorio.write('  Listagem limitada aos primeiros 500 grupos por campo.\n')
    relatorio.write(f"Notas com usuário de ID zero: {dados['notas_usuario_zero']}\n")
    relatorio.write(f"Usuários existentes com ID zero: {dados['usuarios_id_zero']}\n")
    relatorio.write(f"Notas sem usuário existente: {dados['notas_sem_usuario']}\n")
    relatorio.write(f"Arquivos vinculados a notas sem usuário: {dados['arquivos_notas_sem_usuario']}\n")
    relatorio.write(f"Notas sem discussão existente: {dados['notas_sem_discussao']}\n")
    relatorio.write(f"  Dessas notas, com título preenchido: {dados['notas_sem_discussao_com_titulo']}\n")
    relatorio.write(f"  Dessas notas, com conteúdo preenchido: {dados['notas_sem_discussao_com_conteudo']}\n")
    relatorio.write(f"Arquivos vinculados a essas notas: {dados['arquivos_notas_sem_discussao']}\n")
    relatorio.write(f"  Notas com arquivos: {dados['notas_sem_discussao_com_arquivos']}\n")
    relatorio.write(f"  Submissões identificadas pelos arquivos: {dados['submissoes_com_arquivos_sem_discussao']}\n")
    relatorio.write('\nComo interpretar:\n')
    relatorio.write('  Uma discussão é uma conversa do fluxo editorial; uma nota é um registro de mensagem associado a ela.\n')
    relatorio.write('  Nota sem discussão: a nota aponta para uma discussão que não existe na tabela queries.\n')
    relatorio.write('  Arquivo associado: registro de anexo ligado à nota; a existência do arquivo físico não foi verificada.\n')
    relatorio.write('  Nota sem usuário: aponta para um usuário inexistente; é uma verificação separada.\n')
    relatorio.write('  Na atualização, o OJS pode remover notas órfãs e seus vínculos e, conforme o caso, arquivos físicos.\n')
    relatorio.write('  Confira os anexos pelas submissões, nomes e caminhos abaixo antes de decidir o tratamento.\n')
    relatorio.write('\nÍndices e constraints:\n')
    for indice in dados['indices']:
        relatorio.write(f"  {indice['nome']}: {indice['definicao']}\n")
        relatorio.write(f"    único={indice['unico']} válido={indice['valido']} compatível={indice['compativel']} "
                        f"constraint={indice['constraint_nome'] or 'ausente'}\n")
    for dependencia in dados['dependencias_indices']:
        relatorio.write(f"  Chave estrangeira dependente: {dependencia['tabela']}.{dependencia['constraint']}\n")
    relatorio.write('\nNotas sem discussão e arquivos associados (até 500 linhas; anexos primeiro):\n')
    for item in dados['detalhes_notas_sem_discussao']:
        relatorio.write('  submissão={submission_id} nota={note_id} discussão_ausente={assoc_id} '
                        'arquivo_submissão={submission_file_id} arquivo={file_id} nome={nome_ojs} '
                        'tipo={mimetype} caminho={path}\n'.format(**{
                            chave: str(valor).replace('\n', ' ').replace('\r', ' ') if valor is not None else '-'
                            for chave, valor in item.items()}))
    relatorio.flush()


def pendencias(dados):
    itens = []
    if dados['grupos_email'] or dados['grupos_username']:
        itens.append('Resolver os grupos de e-mail e username duplicados; o script não mescla contas.')
    if dados['notas_sem_usuario']:
        itens.append('Decidir o tratamento das notas sem usuário existente antes do upgrade.')
    if dados['notas_sem_discussao']:
        itens.append('Investigar as notas sem discussão e seus arquivos antes do upgrade.')
    if dados['dependencias_indices']:
        itens.append('Investigar as chaves estrangeiras que dependem dos índices de usuários.')
    indices = {i['nome']: i for i in dados['indices']}
    if any(nome not in indices or not indices[nome]['compativel']
           or indices[nome]['constraint_nome'] != nome or indices[nome]['constraint_tipo'] != 'u'
           or indices[nome]['constraint_diferivel']
           for nome in ('users_username', 'users_email')):
        itens.append('Preparar as constraints dos índices de usuários para a migration do OJS 3.3.')
    versoes = dados['versoes']
    if len(versoes) != 1 or any(versoes[0][k] != v for k, v in (('major', 3), ('minor', 3), ('revision', 0))):
        itens.append('Confirmar a versão e o estado do banco; a correção automática destina-se ao OJS 3.3.0.x.')
    return itens


def criar_relatorio(caminho):
    if caminho:
        caminho = Path(caminho).expanduser().absolute()
        fd = os.open(caminho, os.O_WRONLY | os.O_CREAT | os.O_EXCL, 0o600)
    else:
        pasta = Path(os.environ['OJS_SOLUCAO_DIR']) / 'ojs-lab' / 'relatorios'
        pasta.mkdir(mode=0o700, parents=True, exist_ok=True)
        fd, nome = tempfile.mkstemp(prefix='ojs-relatorio-', suffix='.txt', dir=pasta)
        caminho = Path(nome)
    return caminho, os.fdopen(fd, 'w', encoding='utf-8')


def main():
    parser = argparse.ArgumentParser(prog='ojs-solucao.sh', description='Audita e prepara o banco PostgreSQL para o upgrade do OJS.')
    parser.add_argument('env', help='Arquivo .env com os dados do banco; aceita o ojs-lab/.env existente')
    parser.add_argument('--aplicar', action='store_true', help='Aplica as constraints em transação, quando possível')
    parser.add_argument('--atribuir-notas', metavar='USUARIO', help='Com --aplicar, atribui notas de usuário zero a uma conta técnica desativada existente')
    parser.add_argument('--relatorio', metavar='ARQUIVO.txt', help='Caminho de um arquivo de relatório ainda inexistente')
    args = parser.parse_args()
    if args.atribuir_notas and not args.aplicar:
        parser.error('--atribuir-notas requer --aplicar')

    os.umask(0o077)
    try:
        caminho, relatorio = criar_relatorio(args.relatorio)
    except OSError as exc:
        print(f'Não foi possível criar o relatório: {exc.strerror}', file=sys.stderr)
        return 1

    resultado = 1
    with relatorio:
        relatorio.write('RELATÓRIO DE PREPARAÇÃO DO OJS\n')
        relatorio.write(f"Data: {dt.datetime.now().astimezone().isoformat(timespec='seconds')}\n")
        relatorio.write(f"Modo: {'aplicar' if args.aplicar else 'auditoria'}\n")
        relatorio.write('O relatório contém IDs e caminhos internos. A senha não é registrada.\n')
        ambiente = {}
        try:
            env_file = Path(args.env).expanduser()
            config = ler_env(env_file)
            ambiente, destino = conectar(config)
            relatorio.write(f"Destino configurado: {destino['host']}:{destino['porta']}/{destino['banco']}\n")
            anterior = auditar(ambiente)
            if anterior['banco'] != destino['banco']:
                raise RuntimeError('O banco conectado não corresponde ao banco configurado')
            escrever_auditoria(relatorio, anterior, 'Estado inicial')
            atual = anterior

            if args.aplicar:
                if destino['banco'] == 'dbojssajhom':
                    raise RuntimeError('dbojssajhom é a referência do laboratório; aplique somente na cópia de homologação')
                if anterior['grupos_email'] or anterior['grupos_username']:
                    relatorio.write('\nALTERAÇÕES NÃO APLICADAS: há duplicidades a resolver manualmente.\n')
                else:
                    saida, avisos = psql(ambiente, APLICACAO_SQL,
                                         {'usuario_legado': args.atribuir_notas or ''})
                    relatorio.write('\nALTERAÇÕES APLICADAS EM UMA TRANSAÇÃO.\n')
                    if avisos:
                        relatorio.write(avisos + '\n')
                    if saida:
                        relatorio.write(saida + '\n')
                    atual = auditar(ambiente)
                    escrever_auditoria(relatorio, atual, 'Estado após as alterações')
            else:
                relatorio.write('\nAUDITORIA: nenhuma alteração foi solicitada.\n')

            restantes = pendencias(atual)
            relatorio.write('\nRESULTADO\n=========\n')
            if restantes:
                relatorio.write('PENDENTE: o banco ainda requer as seguintes ações:\n')
                for item in restantes:
                    relatorio.write(f'- {item}\n')
                resultado = 2
            else:
                relatorio.write('As verificações automatizadas do banco não encontraram pendências.\n')
                resultado = 0
            relatorio.write('A versão registrada não comprova que o banco está intacto após um upgrade com falha.\n')
            relatorio.write('O script não executa o upgrade do OJS nem avalia arquivos físicos ou a interface.\n')
        except Exception as exc:
            mensagem = str(exc)
            if ambiente.get('PGPASSWORD'):
                mensagem = mensagem.replace(ambiente['PGPASSWORD'], '[redigido]')
            relatorio.write(f'\nERRO: {mensagem}\n')
            relatorio.write('Consulte o diagnóstico e o estado do banco antes de repetir a operação.\n')
            resultado = 1
    print(f'Relatório: {caminho}')
    print({0: 'Verificações concluídas.', 1: 'A execução apresentou erro.',
           2: 'Existem pendências; consulte o relatório.'}[resultado])
    return resultado


if __name__ == '__main__':
    sys.exit(main())
PY
