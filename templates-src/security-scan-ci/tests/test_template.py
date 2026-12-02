from pathlib import Path

WORKFLOW = Path(__file__).resolve().parents[1] / ".github/workflows/security.yml"

def test_security_workflow_has_expected_triggers_and_permissions():
    text = WORKFLOW.read_text()
    assert "push:" in text
    assert "pull_request:" in text
    assert 'cron: "0 3 * * 1"' in text
    assert "contents: read" in text

def test_security_workflow_runs_semgrep_and_trivy():
    text = WORKFLOW.read_text()
    assert "semgrep/semgrep" in text
    assert "semgrep scan --config auto --error" in text
    assert "aquasecurity/trivy-action" in text
    assert "severity: HIGH,CRITICAL" in text
    assert 'exit-code: "1"' in text
