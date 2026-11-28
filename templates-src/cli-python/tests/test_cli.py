from mycli.cli import greet, main


def test_greet():
    assert greet("KHOEM") == "Hello, KHOEM!"
    assert greet("a", upper=True) == "HELLO, A!"


def test_main_returns_zero(capsys):
    assert main(["KHOEM"]) == 0
    assert "Hello, KHOEM!" in capsys.readouterr().out
