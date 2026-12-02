import importlib.util
from pathlib import Path

SOURCE = Path(__file__).resolve().parents[1] / "job.py"
SPEC = importlib.util.spec_from_file_location("scheduled_job", SOURCE)
job = importlib.util.module_from_spec(SPEC)
SPEC.loader.exec_module(job)

def test_run_logs_start_and_finish(caplog):
    with caplog.at_level("INFO", logger="job"):
        job.run()
    assert "job started" in caplog.text
    assert "job finished" in caplog.text

def test_main_returns_zero_when_job_succeeds(monkeypatch):
    monkeypatch.setattr(job, "run", lambda: None)
    assert job.main() == 0

def test_main_returns_one_when_job_fails(monkeypatch):
    def fail():
        raise RuntimeError("expected test failure")
    monkeypatch.setattr(job, "run", fail)
    assert job.main() == 1
