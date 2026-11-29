require "./spec_helper"

include Claude::Statusline

describe Claude::Statusline do
  describe "VERSION" do
    it "is pulled from shard.yml at compile time" do
      shard_version = File.read_lines("#{__DIR__}/../shard.yml")
        .find! { |line| line.starts_with?("version:") }
        .split(":")[1].strip

      Claude::Statusline::VERSION.should eq(shard_version)
    end
  end

  describe ".bar" do
    it "colors green below 70%" do
      Claude::Statusline.bar(30.0).should eq("#{GREEN}▰▰▰#{RESET}#{DIM}▱▱▱▱▱▱▱#{RESET} 30%")
    end

    it "colors yellow from 70%" do
      Claude::Statusline.bar(70.0).should eq("#{YELLOW}▰▰▰▰▰▰▰#{RESET}#{DIM}▱▱▱#{RESET} 70%")
    end

    it "colors red from 90%" do
      Claude::Statusline.bar(90.0).should eq("#{RED}▰▰▰▰▰▰▰▰▰#{RESET}#{DIM}▱#{RESET} 90%")
    end

    it "rounds the percentage" do
      Claude::Statusline.bar(42.6).should eq("#{GREEN}▰▰▰▰#{RESET}#{DIM}▱▱▱▱▱▱#{RESET} 43%")
    end

    it "omits the filled run at 0%" do
      Claude::Statusline.bar(0.0).should eq("#{DIM}▱▱▱▱▱▱▱▱▱▱#{RESET} 0%")
    end

    it "omits the empty run at 100%" do
      Claude::Statusline.bar(100.0).should eq("#{RED}▰▰▰▰▰▰▰▰▰▰#{RESET} 100%")
    end

    it "clamps the bar above 100%" do
      Claude::Statusline.bar(140.0).should eq("#{RED}▰▰▰▰▰▰▰▰▰▰#{RESET} 140%")
    end
  end

  describe ".render" do
    it "renders every section" do
      input = {
        model:          {display_name: "Opus 5"},
        effort:         {level: "high"},
        context_window: {used_percentage: 45},
        rate_limits:    {
          five_hour: {used_percentage: 72.4},
          seven_day: {used_percentage: 95},
        },
      }.to_json

      Claude::Statusline.render(input).should eq(
        "#{DIM}Opus 5#{RESET}#{SEPARATOR}" \
        "#{DIM}effort: high#{RESET}#{SEPARATOR}" \
        "#{DIM}ctx:#{RESET} #{GREEN}▰▰▰▰#{RESET}#{DIM}▱▱▱▱▱▱#{RESET} 45%#{SEPARATOR}" \
        "#{DIM}5h:#{RESET} #{YELLOW}▰▰▰▰▰▰▰#{RESET}#{DIM}▱▱▱#{RESET} 72%#{SEPARATOR}" \
        "#{DIM}7d:#{RESET} #{RED}▰▰▰▰▰▰▰▰▰#{RESET}#{DIM}▱#{RESET} 95%"
      )
    end

    it "omits missing sections" do
      input = {model: {display_name: "Haiku"}, context_window: {used_percentage: 10}}.to_json

      Claude::Statusline.render(input).should eq(
        "#{DIM}Haiku#{RESET}#{SEPARATOR}#{DIM}ctx:#{RESET} #{GREEN}▰#{RESET}#{DIM}▱▱▱▱▱▱▱▱▱#{RESET} 10%"
      )
    end

    it "treats null values as missing" do
      input = {model: {display_name: nil}, effort: {level: nil}}.to_json

      Claude::Statusline.render(input).should eq("#{DIM}unknown#{RESET}")
    end

    it "falls back to an empty payload on malformed input" do
      Claude::Statusline.render("not json").should eq("#{DIM}unknown#{RESET}")
    end
  end
end
