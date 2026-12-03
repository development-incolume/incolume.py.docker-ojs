#!/usr/bin/env python3
"""Publica todas as branches e tags em todos os remotes do repositório.

Substitui, de forma multiplataforma (Windows/Linux/macOS):

    repo=`git remote`; for r in $repo; do git push $r --all; git push $r --tag; done

Diferenças em relação ao one-liner:

- usa ``--tags`` (``--tag`` não existe no git e faz o loop falhar);
- não depende de shell, portanto funciona no PowerShell/cmd sem WSL/Git Bash;
- tenta todos os remotes e só falha no final, listando o que ficou pendente;
- ``--dry-run`` mostra os comandos sem enviar nada.

Uso:
    python push_remotes.py
    python push_remotes.py --dry-run
    python push_remotes.py --only origin mirror
"""

from __future__ import annotations

import argparse
import shutil
import subprocess
import sys
from dataclasses import dataclass, field

GIT = "git"


@dataclass
class Result:
    remote: str
    failed: list[str] = field(default_factory=list)

    @property
    def ok(self) -> bool:
        return not self.failed


def _utf8_stdout() -> None:
    """Evita UnicodeEncodeError no console do Windows (cp1252)."""
    for stream in (sys.stdout, sys.stderr):
        reconfigure = getattr(stream, "reconfigure", None)
        if reconfigure is not None:
            try:
                reconfigure(encoding="utf-8", errors="replace")
            except (OSError, ValueError):
                pass


def _git(args: list[str], cwd: str, capture: bool = False) -> subprocess.CompletedProcess:
    return subprocess.run(
        [GIT, *args],
        cwd=cwd,
        check=False,
        shell=False,
        text=True,
        encoding="utf-8",
        errors="replace",
        capture_output=capture,
    )


def list_remotes(cwd: str) -> list[str]:
    proc = _git(["remote"], cwd, capture=True)
    if proc.returncode != 0:
        raise SystemExit(f"erro: 'git remote' falhou (código {proc.returncode})")
    return [line.strip() for line in proc.stdout.splitlines() if line.strip()]


def push_remote(remote: str, cwd: str, *, branches: bool, tags: bool,
                dry_run: bool) -> Result:
    result = Result(remote)
    steps: list[list[str]] = []
    if branches:
        steps.append(["push", remote, "--all"])
    if tags:
        steps.append(["push", remote, "--tags"])

    print(f"==> {remote}", flush=True)
    for step in steps:
        cmd = " ".join([GIT, *(f'"{part}"' if " " in part else part for part in step)])
        if dry_run:
            print(f"    [dry-run] {cmd}", flush=True)
            continue
        print(f"    {cmd}", flush=True)
        proc = _git(step, cwd)
        if proc.returncode != 0:
            result.failed.append(cmd)
            print(f"    falhou (código {proc.returncode})", flush=True)

    if result.ok:
        print(f"    ok", flush=True)
    return result


def parse_args(argv: list[str] | None) -> argparse.Namespace:
    parser = argparse.ArgumentParser(
        description="Envia todas as branches e tags para todos os remotes do git.",
    )
    parser.add_argument("--path", default=".", metavar="DIR",
                        help="repositório git (padrão: diretório atual)")
    parser.add_argument("--only", nargs="+", metavar="REMOTE",
                        help="restringe a estes remotes")
    parser.add_argument("--no-branches", action="store_true",
                        help="não envia branches (--all)")
    parser.add_argument("--no-tags", action="store_true",
                        help="não envia tags (--tags)")
    parser.add_argument("--dry-run", "-n", action="store_true",
                        help="mostra os comandos sem executar")
    args = parser.parse_args(argv)
    if args.no_branches and args.no_tags:
        parser.error("--no-branches e --no-tags juntos não fazem nada")
    return args


def main(argv: list[str] | None = None) -> int:
    _utf8_stdout()
    args = parse_args(argv)

    if shutil.which(GIT) is None:
        print("erro: git não encontrado no PATH", file=sys.stderr)
        return 2

    try:
        remotes = list_remotes(args.path)
    except SystemExit as exc:
        print(exc, file=sys.stderr)
        return 2

    if not remotes:
        print("erro: nenhum remote configurado (git remote add <nome> <url>)",
              file=sys.stderr)
        return 2

    if args.only:
        unknown = [name for name in args.only if name not in remotes]
        if unknown:
            print(f"erro: remote(s) inexistente(s): {', '.join(unknown)}",
                  file=sys.stderr)
            print(f"disponíveis: {', '.join(remotes)}", file=sys.stderr)
            return 2
        remotes = [name for name in remotes if name in args.only]

    print(f"remotes: {', '.join(remotes)}", flush=True)
    results = []
    try:
        for remote in remotes:
            results.append(push_remote(
                remote,
                args.path,
                branches=not args.no_branches,
                tags=not args.no_tags,
                dry_run=args.dry_run,
            ))
    except KeyboardInterrupt:
        print("\ninterrompido", file=sys.stderr)
        return 130

    failures = [res for res in results if not res.ok]
    print()
    if not failures:
        print("todos os remotes atualizados." if not args.dry_run else "dry-run concluído.")
        return 0

    print("pendentes:", file=sys.stderr)
    for res in failures:
        print(f"  {res.remote}: {', '.join(res.failed)}", file=sys.stderr)
    print("corrija a causa (fetch/rebase, credencial, tag divergente) e repita.",
          file=sys.stderr)
    return 1


if __name__ == "__main__":
    raise SystemExit(main())
