# Redis job queue (redis-cli)

A tiny FIFO queue on a Redis list, as a shell script. Needs `redis-cli`; the
tests also need `redis-server` (Termux: `pkg install redis`).

    bash queue.sh push "resize image 42"
    bash queue.sh len
    bash queue.sh peek
    bash queue.sh pop
    bash test.sh                      # starts a throwaway server on port 16379

Environment: `REDIS_HOST`, `REDIS_PORT`, `QUEUE` (list key, default `jobs`).
Exit codes: `0` ok, `1` cannot reach Redis, `2` bad usage, `3` queue empty.

`RPUSH` + `LPOP` give FIFO order and each job is delivered to one consumer.
This simple version loses a job if a worker crashes after `pop`; production
queues use `LMOVE`/`BLMOVE` into a "processing" list and acknowledge on success.
