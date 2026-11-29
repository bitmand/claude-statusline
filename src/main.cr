require "./claude-statusline"

if ARGV.includes?("--version") || ARGV.includes?("-v")
  puts "claude-statusline #{Claude::Statusline::VERSION}"
  exit
end

puts Claude::Statusline.render(STDIN.gets_to_end)
