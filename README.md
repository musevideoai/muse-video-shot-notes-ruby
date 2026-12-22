# Muse Video shot notes for Ruby

Estimate the cost of a video shoot from a CSV file. The gem groups planned takes by aspect ratio so you can budget vertical and widescreen versions separately. It reads your shot log locally.

## Estimate a batch

Clone the repository and run the bundled example with Ruby and the csv library.
If your Ruby installation omits csv, run `gem install csv` first.

```sh
git clone https://github.com/musevideoai/muse-video-shot-notes-ruby.git
cd muse-video-shot-notes-ruby
ruby -Ilib muse-shot-budget shots.csv
```

The included `shots.csv` contains three shots:

```csv
clip_id,status,aspect_ratio,requested_duration_s
intro,done,16:9,5
demo,planned,16:9,10
teaser,planned,9:16,5
```

The report separates the cost of the widescreen edit from the vertical teaser:

```text
16:9: 40 credits
9:16: 20 credits
Planned: 2 | Skipped: 1
Estimated: 15s = 60 credits
```

The completed intro is skipped. The remaining takes use the [Muse Video](https://muse-video.ai/) 2.0 rate of four credits per second with sound. Check the generator for current pricing.

## Use the Ruby API

```ruby
require "muse_video/shot_notes"

report = File.open("shots.csv", "r:bom|utf-8") do |file|
  MuseVideo::ShotNotes.estimate(file)
end
puts report[:credits_by_ratio]["9:16"] # 20
```

Each take needs a unique ID and a nonempty status. Only `planned` counts, regardless of case. Check the skipped count for typos. Extra columns in the [full shot log](https://github.com/musevideoai/muse-video-shot-notes/blob/main/shot-log.csv) are ignored.

Use a UTF-8 CSV. Planned takes accept whole seconds from 4 through 30 and ratios of 16:9, 9:16, 1:1, 4:3, 3:4 or 21:9. Invalid planned settings and duplicate IDs stop the calculation before it prints any totals.


## Test and install locally

```sh
ruby -Ilib test_shot_notes.rb
gem build muse-video-shot-notes.gemspec
gem install --local ./muse-video-shot-notes-0.1.0.gem
muse-shot-budget - < shots.csv
```

The CLI stops at the first invalid record. Fix the row and rerun the report
before using the estimate. No account, API key or video file is required.
