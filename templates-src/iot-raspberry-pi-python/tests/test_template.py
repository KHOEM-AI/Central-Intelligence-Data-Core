import ast
from pathlib import Path

SOURCE = Path(__file__).resolve().parents[1] / "main.py"

def test_gpio_led_configuration_is_present():
    tree = ast.parse(SOURCE.read_text())
    source = SOURCE.read_text()
    assert "from gpiozero import LED" in source
    assert "LED(17)" in source
    assert "led.blink" in source
    assert "pause()" in source
    assert any(isinstance(n, ast.Call) and isinstance(n.func, ast.Name) and n.func.id == "LED" for n in ast.walk(tree))
