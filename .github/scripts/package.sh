#!/usr/bin/env bash
# Packages bin/claude-statusline as dist/claude-statusline-v<version>-<target>.tar.gz
# and smoke-tests the binary.
#
# Env: VERSION, TARGET
set -euo pipefail

name="claude-statusline-v${VERSION:?}-${TARGET:?}"

mkdir -p "dist/$name"
cp bin/claude-statusline LICENSE README.md "dist/$name/"
tar -czf "dist/${name}.tar.gz" -C dist "$name"
rm -rf "dist/$name"

./bin/claude-statusline <<< '{"model":{"display_name":"smoke test"}}'
