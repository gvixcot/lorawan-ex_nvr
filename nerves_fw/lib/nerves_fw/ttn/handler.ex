defmodule ExNVR.TTN.Handler do              # ← ExNVR not MyApp
  @moduledoc """
  Tortoise311 message handler for TTN uplink messages.
  """
  require Logger

  @behaviour Tortoise311.Handler

  @impl true
  def init(_opts), do: {:ok, %{}}

  @impl true
  def connection(:up, state) do
    Logger.info("[TTN] MQTT connection established")
    {:ok, state}
  end

  def connection(:down, state) do
    Logger.warning("[TTN] MQTT connection lost — will auto-reconnect")
    {:ok, state}
  end

  @impl true
  def subscription(:up, topic, state) do
    Logger.info("[TTN] Subscribed to #{topic}")
    {:ok, state}
  end

  def subscription(:down, topic, state) do
    Logger.warning("[TTN] Unsubscribed from #{topic}")
    {:ok, state}
  end

  @impl true
  def handle_message(topic, payload, state) do
    case topic do
      [_v3, _app, "devices", device_id, "up"] ->
        payload
        |> Jason.decode()
        |> case do
          {:ok, msg} -> dispatch(device_id, msg)
          {:error, reason} ->
            Logger.error("[TTN] Failed to decode payload: #{inspect(reason)}")
        end

      _ ->
        Logger.debug("[TTN] Unhandled topic: #{inspect(topic)}")
    end

    {:ok, state}
  end

  defp dispatch(device_id, %{"uplink_message" => uplink} = _msg) do
    reading = %{
      device_id: device_id,
      received_at: uplink["received_at"],
      decoded_payload: uplink["decoded_payload"],
      rssi: get_in(uplink, ["rx_metadata", Access.at(0), "rssi"]),
      snr:  get_in(uplink, ["rx_metadata", Access.at(0), "snr"]),
      frm_payload: uplink["frm_payload"]
    }

    Logger.debug("[TTN] #{device_id} → #{inspect(reading.decoded_payload)}")

    ExNVR.TTN.Pipeline.handle_reading(reading)  # ← ExNVR not MyApp
  end

  defp dispatch(device_id, msg) do
    Logger.warning("[TTN] #{device_id}: unexpected message shape — #{inspect(Map.keys(msg))}")
  end

  @impl true
  def terminate(reason, _state) do
    Logger.warning("[TTN] Handler terminating: #{inspect(reason)}")
    :ok
  end
end
