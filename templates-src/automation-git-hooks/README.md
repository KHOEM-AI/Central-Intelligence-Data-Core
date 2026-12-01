# Git pre-commit secret guard

A pre-commit hook that stops secrets from reaching your history. Needs `bash`
and `git`.

    bash install-hooks.sh /path/to/repo          # install (default: current directory)
    bash install-hooks.sh --uninstall /path/to/repo
    bash install-hooks.sh --force /path/to/repo  # replace a hook that is not ours
    bash test.sh                                  # run the tests

It blocks, with a message on stderr and a non-zero exit:
- file names: `.env`, `.env.*` (but not `.env.example`), `*.pem`, `*.key`, `*.p12`, `id_rsa`, `id_ed25519`
- added lines containing a private key header, an AWS access key id, a GitHub
  token, or a quoted `password`/`secret`/`token`/`api_key` assignment

Only lines you are adding are scanned. A deliberate false positive can carry the
word `allow-secret` on the same line; `git commit --no-verify` skips the hook once.

This is a safety net, not a guarantee: it will not catch every secret. If a
secret was ever pushed, rotate it. Removing it from the file is not enough,
because it stays in history.

The hook lives in `.git/hooks`, which git does not share. Each clone must run the
installer (or set `core.hooksPath` to a tracked directory).
