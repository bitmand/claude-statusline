# claude-statusline

A [Claude Code](https://claude.com/claude-code) statusline in pure Crystal — no `jq`, no
subshells. Reads the status hook payload on stdin and prints the model, reasoning effort,
and context / 5h / 7d usage as colored progress bars.

```
Opus 5 | effort: high | ctx: ▰▰▰▰▱▱▱▱▱▱ 45% | 5h: ▰▰▰▰▰▰▰▱▱▱ 72% | 7d: ▰▰▰▰▰▰▰▰▰▱ 95%
```

The filled segments are green below 70%, yellow from 70%, red from 90%; the remaining
track is dim.

## Installation

Build the release binary:

```sh
shards build --release
```

Then point Claude Code at it in `~/.claude/settings.json`:

```json
{
  "statusLine": {
    "type": "command",
    "command": "/absolute/path/to/claude-statusline/bin/claude-statusline"
  }
}
```

Or copy the binary somewhere stable first:

```sh
cp bin/claude-statusline ~/.claude/claude-statusline
```

and use `"command": "~/.claude/claude-statusline"`.

## Usage

The binary reads the JSON payload on stdin and writes one line to stdout:

```sh
echo '{"model":{"display_name":"Opus 5"},"context_window":{"used_percentage":45}}' \
  | ./bin/claude-statusline
```

Every field is optional — missing or `null` values simply omit their section, and an
unparseable payload degrades to `unknown` rather than failing the hook.

## Development

```sh
crystal spec          # run the tests
crystal tool format   # format
```

`src/claude-statusline.cr` holds the rendering logic; `src/main.cr` is the stdin/stdout
wrapper. `statusline-command.sh` is the original bash implementation, kept as a reference.
The two agree on layout, thresholds and rounding; only the bar glyphs differ.

## Contributing

1. Fork it (<https://github.com/your-github-user/claude-statusline/fork>)
2. Create your feature branch (`git checkout -b my-new-feature`)
3. Commit your changes (`git commit -am 'Add some feature'`)
4. Push to the branch (`git push origin my-new-feature`)
5. Create a new Pull Request

## Contributors

- [Lasse Brandt Thomsen](https://github.com/your-github-user) - creator and maintainer
