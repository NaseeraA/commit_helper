defmodule CommitHelper.Git do
  @moduledoc """
  Helper functions for interacting with Git.
  """

  @doc """
  Gets the staged changes (git diff --staged).
  Returns {:ok, diff} or {:error, reason}.
  """
  def get_staged_diff do
    case System.cmd("git", ["diff", "--staged"]) do
      {diff, 0} when diff != "" ->
        {:ok, diff}

      {"", 0} ->
        {:error, "No staged changes found. Use 'git add' to stage files first."}

      {error, _} ->
        {:error, "Git command failed: #{error}"}
    end
  end

  @doc """
  Gets recent commit messages to understand the project's commit style.
  Returns {:ok, log} or {:error, reason}.
  """
  def get_recent_commits(count \\ 10) do
    case System.cmd("git", ["log", "--oneline", "-n", "#{count}"], stderr_to_stdout: true) do
      {log, 0} when log != "" ->
        {:ok, log}

      {"", 0} ->
        {:ok, "No commit history available (new repository)"}

      {_error, 128} ->
        # Git returns 128 for "no commits yet" - this is OK for new repos
        {:ok, "No commit history available (new repository)"}

      {error, _} ->
        {:error, "Git command failed: #{error}"}
    end
  end

  @doc """
  Gets the current git status.
  """
  def get_status do
    case System.cmd("git", ["status", "--short"]) do
      {status, 0} ->
        {:ok, status}

      {error, _} ->
        {:error, "Git command failed: #{error}"}
    end
  end
end
