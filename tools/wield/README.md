# 조직원이 들고 입는 것 만들기 (1.107.0)

스테이지 1-2의 광선검 남자(`godot/scripts/saberart.gd`)가 광선검 말고 드는 무기와 입는 것, 그리고 스테이지 1-1의 헬멧을 만듭니다(`godot/scripts/wieldart.gd`의 `WieldArt`가 씀). 게임을 고치거나 내보낼 때는 필요 없습니다: 결과가 `godot/art/wield/`에 들어 있습니다(메시 열둘, 모두 1.4 MB). 모양을 고칠 때만 씁니다. 그림이나 다른 자료는 필요 없습니다.

## 돌리기

```bash
godot --headless --path godot -s ../tools/wield/pack.gd                # 모두(1분쯤)
godot --headless --path godot -s ../tools/wield/pack.gd -- bat knife   # 이것만
GODOT=godot ./tools/pack_res.sh                                       # 파일을 작게 묶기(내용은 그대로)
```

처음에 `Failed to compile depended scripts` 같은 줄이 나와도 뒤에 `… triangles, … | OK` 줄이 나오면 잘된 것입니다(`-s`로 돌리면 게임의 자동 로드가 늦게 준비됨).

## 무엇이 있나

| 이름 | 무엇 | 어디서 |
| --- | --- | --- |
| `rifle` `sniper` `lmg` `deagle` | 소총, 저격총, 보스의 M-200, 금색 D-50 | 플레이어의 총 모델 그대로(`M4Art`, `SniperArt`, `LmgArt`, `PistolArt`의 조각을 하나로 모음). 금색은 `WieldArt.mat("deagle")`이 칠합니다 |
| `bat` `knife` `grenade` `lance` | 알루미늄 방망이, 단검, 수류탄, 화염방사기의 총 | 새로 만듦(`ArtKit`) |
| `vest` `tanks` `pouch` | 자폭 조끼, 등의 연료통, 수류탄 주머니 | 새로 만듦. 그의 한텐(`art/saber/saber_0.res`) 위를 재서 옷에 얹으므로, 그의 몸이나 옷을 다시 만들면 이것도 다시 만듭니다 |
| `helmet` | 1-1의 풀페이스 헬멧 | 새로 만듦. 할아버지와 광선검 남자가 함께 씀 |

- 메시 하나에 거리마다의 거친 단계가 함께 들어 있어서 엔진이 화면에서의 크기를 보고 고릅니다.
- `lmg`의 드럼통에서는 안쪽을 보고 있는 두 곳을 바깥으로 돌려 넣습니다(`face_out()`; 플레이어의 총에는 그대로 있음: `godot/BUGS.md`의 "M-200 기관총을 들면 …").
- 어디를 쥐는지, 어떻게 서고 겨누고 달리는지는 메시가 아니라 `wieldart.gd`의 `HOLD`에 있습니다. 방망이 휘두르기와 찌르기와 던지기는 `tools/saber/moves.py`(`art/saber/moves.res`)입니다.
- 확인: `run.tscn -- --only=men,packs`와 `fight.tscn`의 `-- --one="fight 5"`·`"fight 6"`.
