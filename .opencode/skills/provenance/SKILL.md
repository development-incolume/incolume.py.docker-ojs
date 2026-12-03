---
name: provenance
description: Publica e verifica provenance no PyPI com Trusted Publishing e attestations. Use ao preparar release, revisar o workflow de publish ou auditar um arquivo publicado.
license: proprietary
metadata:
  source: https://docs.pypi.org/using-pypi/package-security/provenance/
---

# Provenance no PyPI

## Gatilho

Preparar release, revisar o workflow de publicação ou auditar um arquivo já
publicado no PyPI.

## Entrada

Versão/tag a publicar e o repositório de origem.

## Pré-condições

- Trusted Publisher cadastrado no PyPI para este projeto.
- Workflow de publish **não reutilizável** (`workflow_call` não é suportado
  pelo Trusted Publishing).
- Permissão `id-token: write` no job que publica.

## Passos

1. Cadastrar o publisher em **PyPI → projeto → Publishing → Add a new
   publisher → GitHub**:
   - Owner: `development-incolume`
   - Repository: `incolume.py.utils`
   - Workflow: `release.yml`
   - Environment: `pypi`
2. Garantir um único workflow publicador (`.github/workflows/release.yml`),
   com `environment: pypi` e `permissions.id-token: write`.
3. Publicar por tag (`[0-9]*`) ou por `workflow_dispatch` informando a tag.
   O upload usa `pypa/gh-action-pypi-publish` sem token; a publish attestation
   é gerada por padrão (`attestations: true`).
4. Confirmar a attestation na aba **Security** do release e na página do
   arquivo no PyPI.
5. Verificar manualmente pela Integrity API:
   ```bash
   curl -s -H "Accept: application/vnd.pypi.integrity.v1+json" \
     "https://pypi.org/integrity/incolumepy.utils/<versao>/<arquivo>/provenance" | jq .
   ```
   `200` confirma provenance; `404` indica arquivo sem attestation.
6. Verificar criptograficamente com `pypi-attestations`:
   ```bash
   pypi-attestations verify pypi \
     --repository https://github.com/development-incolume/incolume.py.utils \
     <URL-direta-do-arquivo>
   ```
7. Se o PyPI exibir aviso, classificar e tratar:
   - **Incomplete provenance:** parte dos arquivos sem attestation.
   - **Inconsistent provenance:** arquivos do mesmo release com origens
     diferentes.
   - **Change of provenance:** pipeline/origem diferente do release anterior
     (comparação de 14 dias).
   - **Loss of provenance:** publicação passou a não gerar attestation.

## Saída

Release publicado com attestation verificável e publisher único documentado.

## Falhas

- `404` na Integrity API: arquivo sem attestation; revisar o upload.
- Erro de OIDC/401: publisher do PyPI não corresponde a owner, repositório,
  workflow ou environment.
- Publicação dentro de reusable workflow: não suportado; mover o job para o
  workflow chamador.

## Não faz

- Não gera SLSA build provenance.
- Não cadastra o Trusted Publisher na UI do PyPI.
- Não usa `PYPI_API_TOKEN` como fallback.
- Não garante segurança do código: provenance só prova a origem do arquivo.
