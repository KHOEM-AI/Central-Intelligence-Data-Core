defmodule Wcl do
  @moduledoc """
  Counts lines, words and bytes. Works on chunks, so large inputs are never
  loaded into memory at once: feed chunks to `scan/2`, then read `result/1`.
  """

  @doc "Initial state: lines, words, bytes, and whether the last byte was inside a word."
  def new, do: {0, 0, 0, false}

  @doc "Returns `{lines, words, bytes}` from a state."
  def result({lines, words, bytes, _in_word}), do: {lines, words, bytes}

  @doc "Counts a whole binary."
  def count(data) when is_binary(data), do: data |> scan(new()) |> result()

  @doc "Adds one chunk of bytes to the state."
  def scan(<<>>, state), do: state

  def scan(<<byte, rest::binary>>, {lines, words, bytes, in_word}) do
    lines = if byte == 10, do: lines + 1, else: lines
    space = byte == 32 or byte in 9..13

    {words, in_word} =
      cond do
        space -> {words, false}
        in_word -> {words, true}
        true -> {words + 1, true}
      end

    scan(rest, {lines, words, bytes + 1, in_word})
  end
end
