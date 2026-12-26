#!/usr/bin/env bash
# Draws the fifteen heroes from Iquitos and Kinshasa as they were first thought up (docs/cast/*.jpg); about a minute.   tools/make_cast.sh [key ...]
set -eu
cd "$(dirname "$0")/.."
uv run --quiet --isolated --no-project --with numpy --with opencv-python-headless python -I tools/make_cast.py docs/cast full "$@"
