require "json"

# Claude Code statusline: model, effort, context/5h/7d usage as progress bars.
module Claude::Statusline
  # Pulled from `version` in shard.yml at compile time.
  VERSION = {{ read_file("#{__DIR__}/../shard.yml").lines.select { |line| line.starts_with?("version:") }.first.split(":")[1].strip }}

  DIM    = "\e[2m"
  GREEN  = "\e[32m"
  YELLOW = "\e[33m"
  RED    = "\e[31m"
  RESET  = "\e[0m"

  BAR_WIDTH    = 10
  FILLED_BLOCK = "▰"
  EMPTY_BLOCK  = "▱"

  SEPARATOR = " #{DIM}|#{RESET} "

  # Renders the statusline for one Claude Code status hook payload.
  def self.render(input : String) : String
    json = parse(input)

    parts = [] of String
    parts << "#{DIM}#{string_at(json, "model", "display_name") || "unknown"}#{RESET}"

    if effort = string_at(json, "effort", "level")
      parts << "#{DIM}effort: #{effort}#{RESET}"
    end

    {
      {"ctx:", {"context_window", "used_percentage"}},
      {"5h:", {"rate_limits", "five_hour", "used_percentage"}},
      {"7d:", {"rate_limits", "seven_day", "used_percentage"}},
    }.each do |label, path|
      if pct = float_at(json, path)
        parts << "#{DIM}#{label}#{RESET} #{bar(pct)}"
      end
    end

    parts.join(SEPARATOR)
  end

  # Builds a colored progress bar for a given percentage.
  def self.bar(percentage : Float64) : String
    pct = percentage.round.to_i

    color = case
            when pct >= 90 then RED
            when pct >= 70 then YELLOW
            else                GREEN
            end

    filled = (pct * BAR_WIDTH // 100).clamp(0, BAR_WIDTH)
    empty = BAR_WIDTH - filled

    bar = String.build do |io|
      io << color << FILLED_BLOCK * filled << RESET if filled > 0
      io << DIM << EMPTY_BLOCK * empty << RESET if empty > 0
    end

    "#{bar} #{pct}%"
  end

  # Malformed input degrades to an empty payload rather than failing the hook.
  private def self.parse(input : String) : JSON::Any
    JSON.parse(input)
  rescue JSON::ParseException
    JSON::Any.new(nil)
  end

  private def self.dig(json : JSON::Any, keys : Tuple) : JSON::Any?
    current = json
    keys.each do |key|
      value = current.as_h?.try &.[key]?
      return nil unless value
      current = value
    end
    current
  end

  private def self.string_at(json : JSON::Any, *keys : String) : String?
    dig(json, keys).try &.as_s?
  end

  private def self.float_at(json : JSON::Any, keys : Tuple) : Float64?
    case raw = dig(json, keys).try &.raw
    when Int    then raw.to_f64
    when Float  then raw.to_f64
    when String then raw.to_f64?
    else             nil
    end
  end
end
