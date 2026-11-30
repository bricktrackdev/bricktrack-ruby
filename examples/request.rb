# frozen_string_literal: true

require "bricktrack"

client = BrickTrack::Client.new # reads BRICKTRACK_API_KEY
begin
  response = client.request("GET", "/account")
  puts response.data if response.json?
rescue BrickTrack::APIError => e
  warn "HTTP #{e.status}: #{e.message}"
end
