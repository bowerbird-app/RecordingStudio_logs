# frozen_string_literal: true

source "https://rubygems.org"

# Specify your gem's dependencies in recording_studio_logs.gemspec
gemspec

# recording_studio is not published to RubyGems; resolve the gemspec pin from GitHub.
gem "recording_studio", "~> 7.17", github: "bowerbird-app/RecordingStudio", tag: "v7.17.0"

gem "devise"
gem "puma"
gem "sprockets-rails"

group :development, :test do
  gem "debug"
  gem "flat_pack", "~> 0.5", github: "bowerbird-app/flatpack", tag: "v0.5.42", require: false
  gem "minitest-mock"
  gem "pg", "~> 1.1"
  gem "recording_studio_accessible", "~> 0.71",
      github: "bowerbird-app/RecordingStudio_accessible", tag: "v0.71.0", require: false
  gem "recording_studio_admin", "~> 2.34", github: "bowerbird-app/RecordingStudio_admin", tag: "v2.34.1", require: false
  gem "recording_studio_metrics", "~> 0.12",
      github: "bowerbird-app/RecordingStudio_metrics", tag: "v0.12.0", require: false
  # Admin 2.34 requires Orderable; GitHub-only, not on RubyGems.
  gem "recording_studio_orderable", "~> 0.12",
      github: "bowerbird-app/RecordingStudio_orderable", tag: "v0.12.4", require: false
  gem "recording_studio_trashable", "~> 1.3",
      github: "bowerbird-app/RecordingStudio_trashable", tag: "v1.3.4", require: false
  gem "simplecov", require: false
end

group :development do
  gem "rubocop", require: false
  gem "rubocop-rails", require: false
end
