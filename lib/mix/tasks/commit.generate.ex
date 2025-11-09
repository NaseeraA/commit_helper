defmodule Mix.Tasks.Commit.Generate do
  @moduledoc """
  Generates a commit message based on staged changes.

  Usage:
      mix commit.generate

  Make sure to set ANTHROPIC_API_KEY environment variable first:
      export ANTHROPIC_API_KEY=your_key_here
  """

  use Mix.Task

  alias CommitHelper.{AnthropicClient, Git}

  @shortdoc "Generate a commit message from staged changes"

  @impl Mix.Task
  def run(_args) do
    # Start dependencies
    {:ok, _} = Application.ensure_all_started(:req)

    Mix.shell().info("🔍 Analyzing staged changes...")

    with {:ok, diff} <- Git.get_staged_diff(),
         {:ok, recent_commits} <- Git.get_recent_commits(5) do
      Mix.shell().info("✓ Found staged changes")
      Mix.shell().info("🤖 Asking Claude for commit message...\n")

      prompt = build_prompt(diff, recent_commits)

      case AnthropicClient.generate(prompt) do
        {:ok, commit_message} ->
          display_result(commit_message)

        {:error, reason} ->
          Mix.shell().error("❌ Error: #{reason}")
          exit({:shutdown, 1})
      end
    else
      {:error, reason} ->
        Mix.shell().error("❌ #{reason}")
        exit({:shutdown, 1})
    end
  end

  defp build_prompt(diff, recent_commits) do
    """
    You are a helpful assistant that writes concise, clear git commit messages.

    Here are the recent commits from this repository to understand the commit style:
    ```
    #{recent_commits}
    ```

    Here are the staged changes:
    ```diff
    #{diff}
    ```

    Based on the diff above, write a commit message following these rules:
    1. Use conventional commit format if the repo uses it (e.g., feat:, fix:, refactor:)
    2. First line should be 50 chars or less (imperative mood, no period)
    3. If needed, add a blank line then a detailed explanation
    4. Focus on WHY the change was made, not WHAT changed (the diff shows what)
    5. Match the style and tone of the recent commits shown above

    Return ONLY the commit message, nothing else. No markdown formatting, no explanations.
    """
  end

  defp display_result(commit_message) do
    Mix.shell().info("📝 Suggested commit message:\n")
    Mix.shell().info("━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━")
    Mix.shell().info(String.trim(commit_message))
    Mix.shell().info("━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━\n")
    Mix.shell().info("💡 To use this message, copy it and run:")
    Mix.shell().info("   git commit -m \"<your message>\"")
  end
end
