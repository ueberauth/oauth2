defmodule OAuth2.RequestTest do
  # Not async: swaps the global Tesla adapter.
  use ExUnit.Case, async: false

  alias OAuth2.{Client, Request, Response}

  test "status outside 200..599 returns an error response instead of raising" do
    old = Application.get_env(:oauth2, :adapter)
    Application.put_env(:oauth2, :adapter, fn env -> {:ok, %{env | status: 600, body: "x"}} end)

    on_exit(fn ->
      if old,
        do: Application.put_env(:oauth2, :adapter, old),
        else: Application.delete_env(:oauth2, :adapter)
    end)

    client = Client.new(site: "http://localhost")

    assert {:error, %Response{status_code: 600, body: "x"}} =
             Request.request(:get, client, "/x", "", [], [])
  end
end
