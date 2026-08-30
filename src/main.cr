require "./claude-statusline"

puts Claude::Statusline.render(STDIN.gets_to_end)
