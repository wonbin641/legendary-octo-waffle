#!/bin/bash
# 한 번만 도는 일: 릴리스에 남은 과거의 Windows 설치 파일 가운데 마지막 하나(1.117.0)를, 1.118.0의 릴리스가 나온 바로 뒤에 지웁니다.
# (이 판의 주인이 정함, 1.116.1 뒤(12월 28일), C-39: "과거 윈도우 설치파일 다 삭제하고 stage8 합쳐 줘." 1.100.0 ~ 1.116.1의 스물한 개는
# 1.117.0이 나온 뒤에 같은 스크립트가 지웠습니다.) 클라우드 세션은 릴리스를 고칠 수 없어서 GitHub의 컴퓨터가 합니다(C-31에서 주인이 고른
# "GitHub 자동 작업으로"와 같은 길). 이름과 해시가 모두 맞는 파일만 지웁니다. 가장 새 릴리스가 1.118.0이고 거기에 설치 파일이 있을 때만
# 지워서, 받는 주소가 비는 때가 없습니다. DRY=1 이면 무엇을 지울지만 적습니다. 다 지운 것을 보면 이 파일과 release.yml의 그 단계를 뺍니다.
set -euo pipefail
REPO=${GITHUB_REPOSITORY:-wonbin641/legendary-octo-waffle}
new=$(gh api "repos/$REPO/releases/latest" --jq '.tag_name + " " + ([.assets[].name] | join(" "))' < /dev/null)
case "$new" in
	"v1.118.0 "*Yarr07-Setup.exe*) echo "the newest release: $new" ;;
	*) echo "nothing taken away: the newest release is not 1.118.0 with its installer ($new)"; exit 0 ;;
esac
while read -r t n h; do
	id=$(gh api "repos/$REPO/releases/tags/$t" --jq ".assets[] | select(.name == \"$n\" and .digest == \"sha256:$h\") | .id" < /dev/null)
	if [ -z "$id" ]; then echo "not there: $t $n"
	elif [ -n "${DRY:-}" ]; then echo "would take away: $t $n ($id)"
	else gh api -X DELETE "repos/$REPO/releases/assets/$id" < /dev/null; echo "taken away: $t $n ($id)"; fi
done <<L
v1.117.0 Yarr07-Setup.exe 95f79817ba9eb246920e06f96d98e745bc91c7b8b2c78b85317a7e9ce93b29aa
L
