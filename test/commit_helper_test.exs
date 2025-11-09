defmodule CommitHelperTest do
  use ExUnit.Case
  doctest CommitHelper

  test "greets the world" do
    assert CommitHelper.hello() == :world
  end
end
