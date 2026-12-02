import ast
from pathlib import Path

SOURCE = Path(__file__).resolve().parents[1] / "main.py"

def test_game_defines_expected_dimensions_and_speed():
    tree = ast.parse(SOURCE.read_text())
    source = SOURCE.read_text()
    assert "WIDTH, HEIGHT, FPS, SPEED = 640, 360, 60, 240" in source
    assert "pygame.Rect" in source
    assert "player.clamp_ip" in source
    assert "pygame.QUIT" in source

def test_game_has_entry_point_guard():
    source = SOURCE.read_text()
    assert 'if __name__ == "__main__":' in source
    assert "main()" in source
