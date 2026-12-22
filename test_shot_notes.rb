require "minitest/autorun"
require "muse_video/shot_notes"

class ShotNotesTest < Minitest::Test
  HEADER = "clip_id,status,aspect_ratio,requested_duration_s\n"

  def estimate(rows)
    MuseVideo::ShotNotes.estimate(HEADER + rows)
  end

  def test_report
    report = MuseVideo::ShotNotes.estimate(File.read(File.join(__dir__, "shots.csv")))
    assert_equal({planned: 2, skipped: 1, seconds: 15, credits: 60,
                  credits_by_ratio: {"16:9" => 40, "9:16" => 20}}, report)
  end

  def test_limits_and_case
    assert_equal 136, estimate("A,Planned,1:1,4\nB,planned,1:1,30")[:credits_by_ratio]["1:1"]
    assert_equal 0, estimate("A,approved,,")[:credits]
    assert_equal 0, estimate("")[:planned]
  end

  def test_invalid_rows
    ["A,planned,9:16,3", "A,planned,16:9,31", "A,planned,9:16,4.5",
     "A,planned,2:1,4", "A,done,,\nA,planned,16:9,5", "A,planned,9:16",
     ",planned,1:1,10", "A,,1:1,10"].each do |row|
      assert_raises(ArgumentError) { estimate(row) }
    end
  end
end
