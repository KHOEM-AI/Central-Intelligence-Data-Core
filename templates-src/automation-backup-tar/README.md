# Backup and restore (tar + SHA-256)

Two small bash scripts. Needs `bash`, `tar` (GNU) and `sha256sum` (Termux: coreutils).

    bash backup.sh ~/projects ~/backups              # keep the newest 5
    bash backup.sh -k 10 -x node_modules -x '*.log' ~/projects ~/backups
    bash backup.sh -n ~/projects ~/backups           # dry run
    bash restore.sh ~/backups/backup-20261130-120000-123456789.tar.gz ~/restored
    bash test.sh                                      # run the tests

What `backup.sh` does: creates `backup-<timestamp>.tar.gz`, reads it back to
prove it is valid, writes `<archive>.sha256`, then deletes archives beyond the
newest `-k`. `restore.sh` checks the checksum first and refuses to restore on a
mismatch.

Exit codes: `0` ok, `1` failed (missing source, tar error, bad checksum), `2` bad usage.

Run it from cron or `termux-job-scheduler` for scheduled backups. Keep a copy
on a second device: backups on the same disk do not survive a lost phone.
