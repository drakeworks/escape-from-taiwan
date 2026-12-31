# Sourced by the scripts that start Godot: use_data_folder <folder> gives what is started next a user:// of its own.
# Linux reads XDG_DATA_HOME. Godot 4.2 on macOS does not: there user:// hangs on HOME, and without this a test
# would write among the player's own saves.
use_data_folder () {
  mkdir -p "$1" || return 1
  XDG_DATA_HOME="$(cd "$1" && pwd)"; export XDG_DATA_HOME
  if [ "$(uname)" = Darwin ]; then export HOME="$XDG_DATA_HOME"; fi
}
