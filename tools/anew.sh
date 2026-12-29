#!/bin/bash
# 새로 받은 저장소에서처럼: 게임의 파일을 모두 새로 들여오게 하고, 게임이 아는 제 버전을 내놓는 버전에 맞춥니다. build_windows.sh가 맨 먼저 부릅니다
# (1.119.0까지는 웹판을 만드는 build_godot.sh가 하던 일. 웹판은 1.119.0이 마지막입니다, C-41: "이제 웹 버전은 만들지마").
# 저장소를 새로 받은 GitHub의 컴퓨터가 같은 파일을 만들어야 릴리스가 나옵니다(tools/release/release.sh). 고도는 파일의 고유 번호(uid)를 처음 본 내용으로
# 정하고 그 뒤에 내용이 바뀌어도 그대로 두는데, GitHub의 컴퓨터는 바뀐 것을 처음 봅니다(1.101.0). 그래서 저장소에 없는 .import만 지웁니다: 저장소에 있는
# 것은 제 번호를 스스로 말합니다. 고도의 창고(godot/.godot, 스스로 다시 만듦)도 번호를 기억하니 함께 지웁니다.
ROOT=$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)
V=$(sed -n 's/^version\/name="\(.*\)"$/\1/p' "$ROOT/godot/export_presets.cfg" | head -1)
[ -z "$V" ] || sed -i "s/^config\/version=.*/config\/version=\"$V\"/" "$ROOT/godot/project.godot"   # (the error card's details, the co-op room's: 1.74.0)
(cd "$ROOT" && git ls-files -z -o -i --exclude-standard -- 'godot/*.import' 2> /dev/null | xargs -0 -r rm -f) || true
rm -rf "$ROOT/godot/.godot"
