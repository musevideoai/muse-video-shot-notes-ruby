# frozen_string_literal: true

require "csv"

module MuseVideo
  # Estimates a planned batch from a CSV stream without sending the log anywhere.
  module ShotNotes
    RATIOS = %w[16:9 9:16 1:1 4:3 3:4 21:9].freeze
    REQUIRED = %w[clip_id status aspect_ratio requested_duration_s].freeze
    CREDITS_PER_SECOND = 4

    # Calculate the cost of planned shots. The example rate is four credits
    # per second for {https://muse-video.ai/ Muse Video} 2.0 with sound.
    # Check the current rate before committing to a batch.
    #
    # @example Compare planned vertical and widescreen shots
    #   report = File.open("shots.csv", "r:bom|utf-8") { |io| MuseVideo::ShotNotes.estimate(io) }
    #   report[:credits_by_ratio] # => {"16:9"=>40, "9:16"=>20}
    #
    # @param input [IO, String] UTF-8 CSV content or an open stream.
    # @return [Hash] Planned and skipped counts, seconds, and credit totals.
    # @raise [ArgumentError] If columns, clip IDs or planned settings are invalid.
    # @raise [CSV::MalformedCSVError] If CSV quoting is invalid.
    def self.estimate(input)
      csv = CSV.new(input, skip_blanks: true)
      header = Array(csv.shift).map { |name| name.to_s.delete_prefix("\uFEFF").strip }
      missing = REQUIRED - header
      raise ArgumentError, "Missing columns: #{missing.join(', ')}" unless missing.empty?
      raise ArgumentError, "Duplicate column name" unless header.uniq == header

      seen = {}
      credits_by_ratio = Hash.new(0)
      planned = 0
      seconds = 0
      csv.each do |fields|
        raise ArgumentError, "Record #{csv.lineno}: wrong field count" unless fields.size == header.size

        row = header.zip(fields.map { |value| value.to_s.strip }).to_h
        id = row.fetch("clip_id")
        status = row.fetch("status")
        raise ArgumentError, "Record #{csv.lineno}: missing ID or status" if id.empty? || status.empty?
        raise ArgumentError, "Duplicate clip_id: #{id}" if seen.key?(id)

        seen[id] = true
        next unless status.casecmp?("planned")

        ratio = row.fetch("aspect_ratio")
        duration = row.fetch("requested_duration_s")
        raise ArgumentError, "#{id}: unsupported ratio #{ratio}" unless RATIOS.include?(ratio)
        unless duration.match?(/\A\d+\z/) && duration.to_i.between?(4, 30)
          raise ArgumentError, "#{id}: expected 4 to 30 whole seconds"
        end

        seconds += duration.to_i
        planned += 1
        credits_by_ratio[ratio] += duration.to_i * CREDITS_PER_SECOND
      end
      {
        planned: planned, skipped: seen.size - planned, seconds: seconds,
        credits: seconds * CREDITS_PER_SECOND, credits_by_ratio: credits_by_ratio
      }
    end
  end
end
