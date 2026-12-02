import ast
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]

def test_boot_script_runs_garbage_collection():
    tree = ast.parse((ROOT / "boot.py").read_text())
    calls = [n for n in ast.walk(tree) if isinstance(n, ast.Call)]
    assert any(isinstance(n.func, ast.Attribute) and n.func.attr == "collect" for n in calls)

def test_main_configures_led_and_blink_loop():
    tree = ast.parse((ROOT / "main.py").read_text())
    source = (ROOT / "main.py").read_text()
    assert "from machine import Pin" in source
    assert "LED_PIN = 2" in source
    assert "Pin.OUT" in source
    assert "sleep_ms(500)" in source
    assert any(isinstance(n, ast.While) for n in ast.walk(tree))
