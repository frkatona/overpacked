#!/bin/sh
# Loads every script by itself and says what is wrong with it. Names of autoloads are unknown here, so complaints about those don't count.
cd "$(dirname "$0")/.." && cat > .check.gd <<'G'
extends SceneTree
func _init() -> void:
	for d in ["scripts", "tools"]: for f in DirAccess.get_files_at("res://" + d): if f.ends_with(".gd"): load("res://%s/%s" % [d, f])
	quit()
G
"$HOME/bin/godot_console.cmd" --headless --path . --import > /dev/null 2>&1; "$HOME/bin/godot_console.cmd" --headless --path . -s .check.gd 2>&1 | grep -A1 -E "Parse Error|Compile Error" | grep -v "^--" | paste - - | grep -vE "depended scripts|global class|Could not resolve|Identifier not found: (Sfx|Net|HAuth|HPlatform|HLobbies|HP2P|EOSGRuntime)" | sort -u; rm -f .check.gd .check.gd.uid
