#!/bin/bash
# 모델 파일(.res)을 내용은 그대로 두고 더 작게 묶는다(1.102.0). 모델을 새로 만들거나 다른 세션의 모델을 합친 뒤에 한 번 돌린다.
#   GODOT=godot ./tools/pack_res.sh            godot/art 와 godot/data 의 모든 .res
#   GODOT=godot ./tools/pack_res.sh 파일...     그 파일만
# 이미 그렇게 묶은 파일은 건드리지 않으므로 몇 번을 돌려도 된다. 무엇을 하는지는 pack_res.gd 의 첫머리.
set -e; R="$(cd "$(dirname "$0")/.." && pwd)"; GODOT="${GODOT:-godot}"; T="$(mktemp -d)"; trap 'rm -rf "$T"' EXIT
printf 'config_version=5\n[application]\nconfig/name="pack"\n[compression]\nformats/zstd/compression_level=22\nformats/zstd/window_log_size=27\n' > "$T/project.godot"; cp "$R/tools/pack_res.gd" "$T/pack.gd"
if [ $# -gt 0 ]; then F=(); for f in "$@"; do F+=("$(realpath "$f")"); done; else mapfile -t F < <(find "$R/godot/art" "$R/godot/data" -name '*.res' | sort); fi
"$GODOT" --headless --path "$T" -s res://pack.gd -- "${F[@]}" | grep -v "^Godot Engine\|^$"
