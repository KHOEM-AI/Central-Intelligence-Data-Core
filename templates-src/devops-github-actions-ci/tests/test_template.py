from pathlib import Path

WORKFLOW = Path(__file__).resolve().parents[1] / ".github/workflows/ci.yml"

def test_ci_workflow_has_push_and_pull_request_triggers():
    text = WORKFLOW.read_text()
    assert "push:" in text
    assert "pull_request:" in text
    assert "branches: [main]" in text

def test_ci_workflow_runs_supported_node_matrix_and_tests():
    text = WORKFLOW.read_text()
    assert "node: [18, 20, 22]" in text
    assert "actions/setup-node@v4" in text
    assert "npm ci" in text
    assert "npm test" in text
