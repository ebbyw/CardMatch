#!/bin/zsh
set -eu
cd "$(dirname "$0")/../../Godot"
godot="${GODOT:-/Applications/Godot.app/Contents/MacOS/Godot}"
"$godot" --headless --import
exec "$godot" "$@"
