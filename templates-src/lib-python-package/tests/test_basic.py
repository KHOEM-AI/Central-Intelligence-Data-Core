from mypkg import greet


def test_greet():
    assert greet("KHOEM") == "Hello, KHOEM!"
    assert greet() == "Hello, world!"
