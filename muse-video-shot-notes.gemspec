# frozen_string_literal: true

Gem::Specification.new do |spec|
  spec.name = "muse-video-shot-notes"
  spec.version = "0.1.0"
  spec.authors = ["Muse Video"]
  spec.homepage = "https://muse-video.ai/"
  spec.license = "MIT"
  spec.summary = "Check video shot logs and estimate Muse Video 2.0 credits from CSV."
  spec.description = "Read a UTF-8 shot log, validate planned takes, and summarize requested duration and credits by aspect ratio."
  spec.required_ruby_version = ">= 2.6"
  spec.files = %w[lib/muse_video/shot_notes.rb muse-shot-budget README.md LICENSE shots.csv]
  spec.bindir = "."
  spec.executables = ["muse-shot-budget"]
  spec.add_runtime_dependency "csv", "~> 3.0"
end
