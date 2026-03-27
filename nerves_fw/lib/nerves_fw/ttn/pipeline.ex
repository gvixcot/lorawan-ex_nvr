defmodule ExNVR.TTN.Pipeline do             # ← ExNVR not MyApp
  require Logger

  def handle_reading(reading) do
    Logger.info("[Pipeline] #{reading.device_id} | #{inspect(reading.decoded_payload)}")
    :ok
  end
end