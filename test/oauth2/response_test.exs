defmodule OAuth2.ResponseTest do
  use ExUnit.Case, async: false

  alias OAuth2.Response

  import ExUnit.CaptureLog

  test "debug response body" do
    Application.put_env(:oauth2, :debug, true)

    output =
      capture_log(fn ->
        Response.new(%OAuth2.Client{}, 200, [{"content-type", "text/plain"}], "hello")
      end)

    assert output =~ ~s(OAuth2 Provider Response)
    assert output =~ ~s(body: "hello")

    Application.put_env(:oauth2, :debug, false)
  end

  test "text/plain body passes through body" do
    response = Response.new(%OAuth2.Client{}, 200, [{"content-type", "text/plain"}], "hello")
    assert response.body == "hello"
  end

  test "always parse body by serializer if it exists" do
    client = OAuth2.Client.put_serializer(%OAuth2.Client{}, "text/plain", Jason)
    response = Response.new(client, 200, [{"content-type", "text/plain"}], ~S({"hello": "world"}))
    assert response.body == %{"hello" => "world"}
  end

  test "keeps the raw body when the serializer cannot decode it" do
    client = OAuth2.Client.put_serializer(%OAuth2.Client{}, "application/json", Jason)
    body = "<html>Bad Gateway</html>"
    response = Response.new(client, 502, [], body)
    assert response.body == body
  end
end
