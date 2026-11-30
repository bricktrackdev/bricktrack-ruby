# frozen_string_literal: true

require_relative "lib/bricktrack/version"

Gem::Specification.new do |spec|
  spec.name = "bricktrack"
  spec.version = BrickTrack::VERSION
  spec.authors = ["BrickTrack"]
  spec.email = ["contact@bricktrack.dev"]

  spec.summary = "Official Ruby SDK for the BrickTrack LEGO price tracking API."
  spec.description = "Track LEGO set prices with a scheduled watchlist, price history and alerts."
  spec.homepage = "https://www.bricktrack.dev"
  spec.license = "MIT"
  spec.required_ruby_version = ">= 3.1"

  spec.metadata = {
    "bug_tracker_uri" => "https://github.com/bricktrackdev/bricktrack-ruby/issues",
    "documentation_uri" => "https://www.bricktrack.dev/docs",
    "homepage_uri" => spec.homepage,
    "rubygems_mfa_required" => "true",
    "source_code_uri" => "https://github.com/bricktrackdev/bricktrack-ruby"
  }

  spec.files = Dir["LICENSE", "README.md", "examples/**/*", "lib/**/*.rb", "sig/**/*.rbs"]
  spec.require_paths = ["lib"]
end
