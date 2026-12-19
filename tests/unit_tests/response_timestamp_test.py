import json

from flare_bypasser import flare_bypass_server


def test_response_timestamps_are_integer_milliseconds():
  # FlareSolverrSharp 5.x (used by Jackett) reads these as 64-bit integers and fails on fractions.
  start = flare_bypass_server.current_timestamp_msec()
  end = flare_bypass_server.current_timestamp_msec()
  response = flare_bypass_server.HandleCommandResponse(
    status = 'ok', message = 'Challenge solved!', startTimestamp = start, endTimestamp = end, version = 'test'
  )

  data = json.loads(response.model_dump_json() if hasattr(response, 'model_dump_json') else response.json())
  assert isinstance(data['startTimestamp'], int)
  assert isinstance(data['endTimestamp'], int)
  assert data['startTimestamp'] > 10 ** 12  # milliseconds, not seconds
  assert data['startTimestamp'] <= data['endTimestamp']
