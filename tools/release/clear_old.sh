#!/bin/bash
# 한 번만 도는 일: 릴리스에 남은 마이작 ZIP 일곱 개와 옛 안드로이드 앱 두 개를 지웁니다.
# (이 판의 주인이 정함, 1.109.0 뒤(12월 26일), C-31: "깃허브 용량이 부족하다는데 웹버전,마이작,안드로이드 옛버전 다 삭제해", 지우는 법은 "GitHub 자동 작업으로")
# 클라우드 세션은 릴리스를 고칠 수 없어서 GitHub의 컴퓨터가 합니다. 이름과 해시가 모두 맞는 파일만 지우고, 설치 파일과 지금 버전의 앱은 아래에 없습니다.
# DRY=1 이면 무엇을 지울지만 적습니다. 다 지운 것을 보면 이 파일과 release.yml의 그 단계를 뺍니다.
set -euo pipefail
REPO=${GITHUB_REPOSITORY:-wonbin641/legendary-octo-waffle}
while read -r t n h; do
	id=$(gh api "repos/$REPO/releases/tags/$t" --jq ".assets[] | select(.name == \"$n\" and .digest == \"sha256:$h\") | .id" < /dev/null)
	if [ -z "$id" ]; then echo "not there: $t $n"
	elif [ -n "${DRY:-}" ]; then echo "would take away: $t $n ($id)"
	else gh api -X DELETE "repos/$REPO/releases/assets/$id" < /dev/null; echo "taken away: $t $n ($id)"; fi
done <<L
v1.100.0 Yarr07-myzak.zip 2aa72dd8bbec0eac3ed572c6a180581ed5c81f000d08d26e3f2e390258eec65d
v1.100.1 Yarr07-myzak.zip ff9cd7bacac6bfd2d68bc0dd714a17b143bd8cc38e540f7ab2ffc2f2eff5e993
v1.101.0 Yarr07-myzak.zip 605f274c001283c03a761baf6859a19030729f137a8ef411e42eeea30ad065d1
v1.102.0 Yarr07-myzak.zip a3d8ac4e3fbd2933fbc8a7836c2daa1097101a974833446cda3e9a6c5cf14c72
v1.103.0 Yarr07-myzak.zip 53fe18058d0f2b1e774a622e103002104923e1b61988b1b954d4607c6b9c02d2
v1.104.0 Yarr07-myzak.zip 5fcfb0d77a22b86830cebb04094299d0fc23b0b97879536d78a845ccf83f57c8
v1.104.1 Yarr07-myzak.zip 0cfb5a92767ec78bd118ce8a67a68cbf51a44c58d270b1bb724fd32cb169d2a2
v1.107.0 Yarr07.apk 4058ace34bc2c11fa75ca6f3e7eb8dbdb1c94bc2bc210c0ba670bafde5a6869d
v1.108.0 Yarr07.apk 46eb86b3f6d560ec69d3e1e10cef6026ea46069236d46a6427214a02311ab8ec
L
