defmodule CommitHelper.AnthropicClient do
  @moduledoc """
  Client for interacting with Anthropic's Claude API.
  """

  @api_url "https://api.anthropic.com/v1/messages"
  @model "claude-sonnet-4-5"
  @max_tokens 1024

  @doc """
  Sends a prompt to Claude and returns the response.
  Requires ANTHROPIC_API_KEY environment variable to be set.
  """
  def generate(prompt) do
    case System.get_env("ANTHROPIC_API_KEY") do
      nil ->
        {:error, "ANTHROPIC_API_KEY environment variable not set"}

      api_key ->
        body = %{
          model: @model,
          max_tokens: @max_tokens,
          messages: [
            %{
              role: "user",
              content: prompt
            }
          ]
        }

        headers = [
          {"x-api-key", api_key},
          {"anthropic-version", "2023-06-01"},
          {"content-type", "application/json"}
        ]

        Req.post(@api_url, json: body, headers: headers)
        |> case do
          {:ok, %{status: 200, body: response}} ->
            extract_content(response)

          {:ok, %{status: status, body: body}} ->
            {:error, "HTTP #{status}: #{inspect(body)}"}

          {:error, error} ->
            {:error, "Request failed: #{inspect(error)}"}
        end
    end
  end

  defp extract_content(%{"content" => [%{"text" => text} | _]}), do: {:ok, text}
  defp extract_content(response), do: {:error, "Unexpected response format: #{inspect(response)}"}
end
