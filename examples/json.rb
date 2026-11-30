# frozen_string_literal: true

require "json"
require "bricktrack"

client = BrickTrack::Client.new # reads BRICKTRACK_API_KEY
response = client.search_sets(query: "millennium falcon")
puts JSON.pretty_generate(response.data)
