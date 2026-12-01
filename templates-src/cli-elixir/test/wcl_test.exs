defmodule WclTest do
  use ExUnit.Case

  test "counts lines, words and bytes" do
    assert Wcl.count("a b\nc\n") == {2, 3, 6}
  end

  test "no trailing newline" do
    assert Wcl.count("a b") == {0, 2, 3}
  end

  test "empty input" do
    assert Wcl.count("") == {0, 0, 0}
  end

  test "tabs and blank lines" do
    assert Wcl.count("x\t\ny\n\n") == {3, 2, 6}
  end

  test "a word split across chunks is one word" do
    state = "ab" |> Wcl.scan(Wcl.new()) |> then(&Wcl.scan("cd e", &1))
    assert Wcl.result(state) == {0, 2, 6}
  end

  test "multibyte characters count as bytes" do
    assert Wcl.count("é") == {0, 1, 2}
  end
end
