defmodule ExNVR.TTN.Client do
  @moduledoc """
  Builds the child_spec for the Tortoise311 MQTT connection to TTN.

  Added to the supervision tree as `ExNVR.TTN.Client` in
  `ExNVR.Nerves.Application`.

  To verify the connection is alive:
      Tortoise311.Connection.ping_sync("nerves_<app_id>")
  Note: Process.whereis(__MODULE__) always returns nil — Tortoise311
  uses its own internal registry, not global process registration.
  """
  require Logger

  def child_spec(_opts) do
    cfg = Application.fetch_env!(:ex_nvr, :ttn)
    app_id = cfg[:app_id]
    username = "#{app_id}@ttn"
    topic = "v3/#{app_id}@ttn/devices/+/up"

    # Tortoise311.Transport.Tcp requires host as a charlist, not a binary.
    %{
      Tortoise311.Connection.child_spec(
        client_id: "nerves_#{app_id}",
        server: {Tortoise311.Transport.Tcp, host: to_charlist(cfg[:host]), port: cfg[:port]},
        user_name: username,
        password: cfg[:api_key],
        handler: {ExNVR.TTN.Handler, []},
        subscriptions: [{topic, 0}]
      )
      | id: __MODULE__
    }
  end
end
