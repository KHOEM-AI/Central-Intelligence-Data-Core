# HTTP health checks (curl)

Checks a list of URLs and reports `OK`, `AUTH`, `FAIL` or `SKIP`. Needs `bash` and `curl`.

    bash check.sh targets.txt
    bash check.sh -t 5 -r 3 -q targets.txt     # 5 s timeout, 3 tries, failures only
    bash test.sh                                # starts a local test server on port 18999

`targets.txt` lines are `name url [bearer:ENV_VAR] [expect:CODE]`:

    khoem-ai  http://127.0.0.1:8787/api/status
    cidc-data http://127.0.0.1:8800/api/cidc/version  bearer:CIDC_TOKEN
    old-page  http://127.0.0.1:8080/gone              expect:404

- `OK` = the expected status (default any 2xx), `AUTH` = 401/403 (the service is
  up but wants credentials), `FAIL` = anything else, `SKIP` = the bearer
  variable is not set.
- With `bearer:`, the token comes from the environment
  (`CIDC_TOKEN=... bash check.sh targets.txt`). It is handed to curl through a
  pipe so it never appears in `ps` output or in the results.
- Exit codes: `0` no `FAIL`, `1` at least one `FAIL`, `2` bad usage. Use it in cron or CI.
