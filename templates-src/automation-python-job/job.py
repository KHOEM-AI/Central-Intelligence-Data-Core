"""__TITLE__ - scheduled job. Run by cron (see crontab.example)."""
import logging
import sys
from datetime import datetime, timezone

log = logging.getLogger("job")


def run() -> None:
    log.info("job started at %s", datetime.now(timezone.utc).isoformat())
    # TODO: put the real work here.
    log.info("job finished")


def main() -> int:
    logging.basicConfig(level=logging.INFO, format="%(asctime)s %(levelname)s %(message)s")
    try:
        run()
    except Exception:
        log.exception("job failed")
        return 1
    return 0


if __name__ == "__main__":
    sys.exit(main())
