# Claude Code Statusline

A [Claude Code](https://claude.com/claude-code) statusline in pure Crystal - no `jq`,
no subshells, no dependencies. Reads the status hook payload on stdin and prints:

```
Opus 5 | effort: high | ctx: ▰▰▰▰▱▱▱▱▱▱ 45% | 5h: ▰▰▰▰▰▰▰▱▱▱ 72% | 7d: ▰▰▰▰▰▰▰▰▰▱ 95%
```

The model and reasoning effort - context, 5h- and 7d usage as colored progress bars.
The filled segments are green below 70%, yellow from 70%, red from 90%; the remaining
track is dim.

## MacOS Installation

```sh
brew install bitmand/tap/claude-statusline
```

Point Claude Code at it in `~/.claude/settings.json`:

```json
{
  "statusLine": {
    "type": "command",
    "command": "/opt/homebrew/bin/claude-statusline"
  }
}
```

## Linux Installation

With [Homebrew on Linux](https://docs.brew.sh/Homebrew-on-Linux):

```sh
brew install bitmand/tap/claude-statusline
```

Or download a binary from [releases](https://github.com/bitmand/claude-statusline/releases) -
`x86_64` and `arm64` available and no runtime dependencies:

```sh
# pick the tarball for your arch, and grab the checksums alongside it
curl -fsSLO https://github.com/bitmand/claude-statusline/releases/download/v1.2.3/claude-statusline-v1.2.3-linux-x86_64.tar.gz
curl -fsSLO https://github.com/bitmand/claude-statusline/releases/download/v1.2.3/SHA256SUMS.txt

sha256sum --ignore-missing -c SHA256SUMS.txt

tar -xzf claude-statusline-v1.2.3-linux-x86_64.tar.gz
sudo install -m 755 claude-statusline-v1.2.3-linux-x86_64/claude-statusline /usr/local/bin/
```

Point Claude Code at it in `~/.claude/settings.json` - Homebrew installs it to
`/home/linuxbrew/.linuxbrew/bin/claude-statusline`:

```json
{
  "statusLine": {
    "type": "command",
    "command": "/usr/local/bin/claude-statusline"
  }
}
```

## Build

With [Crystal](https://crystal-lang.org) installed, build the binary:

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

## Usage

The binary reads the JSON payload on stdin and writes one line to stdout:

```sh
echo '{"model":{"display_name":"Opus 5"},"context_window":{"used_percentage":45}}' \
  | ./bin/claude-statusline
```

Every field is optional — missing or `null` values simply omit their section, and an
unparseable payload degrades to `unknown` rather than failing the hook.

`--version` (or `-v`) prints the version and exits without reading stdin:

```sh
claude-statusline --version
```

## Development

```sh
crystal spec          # run the tests
crystal tool format   # format
```

## Contributing

1. Fork it (<https://github.com/bitmand/claude-statusline/fork>)
2. Create your feature branch (`git checkout -b my-new-feature`)
3. Commit your changes (`git commit -am 'Add some feature'`)
4. Push to the branch (`git push origin my-new-feature`)
5. Create a new Pull Request

## Contributors

- [Lasse Brandt Thomsen](https://github.com/bitmand) - creator and maintainer
