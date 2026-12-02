\set ON_ERROR_STOP on

SELECT current_database() AS banco, version() AS postgres;

SELECT major, minor, revision, build
FROM public.versions
WHERE product_type = 'core' AND product = 'ojs2' AND current = 1;

SELECT 'email' AS campo, count(*) AS grupos_duplicados
FROM (SELECT lower(email) FROM public.users GROUP BY lower(email) HAVING count(*) > 1) d
UNION ALL
SELECT 'username', count(*)
FROM (SELECT lower(username) FROM public.users GROUP BY lower(username) HAVING count(*) > 1) d;

SELECT indexname, indexdef
FROM pg_indexes
WHERE schemaname = 'public' AND tablename = 'users'
  AND indexname IN ('users_email', 'users_username')
ORDER BY indexname;

SELECT conname, pg_get_constraintdef(oid) AS definicao
FROM pg_constraint
WHERE conrelid = 'public.users'::regclass
  AND conname IN ('users_email', 'users_username')
ORDER BY conname;

SELECT
    (SELECT count(*) FROM public.notes n
     WHERE n.user_id = 0 AND n.assoc_type = 1048586) AS notas_usuario_zero,
    (SELECT count(*) FROM public.submission_files sf
     JOIN public.notes n ON sf.assoc_type = 520 AND sf.assoc_id = n.note_id
     WHERE n.user_id = 0 AND n.assoc_type = 1048586) AS arquivos_dessas_notas,
    (SELECT count(*) FROM public.notes n
     WHERE n.assoc_type = 1048586
       AND NOT EXISTS (SELECT 1 FROM public.queries q WHERE q.query_id = n.assoc_id)) AS notas_sem_discussao,
    (SELECT count(*) FROM public.submission_files sf
     JOIN public.notes n ON sf.assoc_type = 520 AND sf.assoc_id = n.note_id
     WHERE n.assoc_type = 1048586
       AND NOT EXISTS (SELECT 1 FROM public.queries q WHERE q.query_id = n.assoc_id)) AS arquivos_de_notas_sem_discussao;
