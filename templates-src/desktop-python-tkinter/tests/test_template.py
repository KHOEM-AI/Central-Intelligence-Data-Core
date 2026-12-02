import ast
from pathlib import Path

SOURCE = Path(__file__).resolve().parents[1] / "main.py"

def test_app_defines_increment_handler():
    tree = ast.parse(SOURCE.read_text())
    app = next(n for n in tree.body if isinstance(n, ast.ClassDef) and n.name == "App")
    methods = {n.name: n for n in app.body if isinstance(n, ast.FunctionDef)}
    assert "increment" in methods
    assert "count" in ast.unparse(methods["increment"])
    assert "label" in ast.unparse(methods["increment"])

def test_gui_has_increment_button_and_main_guard():
    source = SOURCE.read_text()
    assert 'text="Increment"' in source
    assert 'if __name__ == "__main__"' in source
