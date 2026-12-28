#!/bin/bash
# 한 번만 도는 일: 릴리스에 남은 과거의 Windows 설치 파일 스물한 개(1.100.0 ~ 1.116.1)를 지웁니다.
# (이 판의 주인이 정함, 1.116.1 뒤(12월 28일), C-39: "과거 윈도우 설치파일 다 삭제하고 stage8 합쳐 줘.")
# 클라우드 세션은 릴리스를 고칠 수 없어서 GitHub의 컴퓨터가 합니다(C-31에서 주인이 고른 "GitHub 자동 작업으로"와 같은 길). 이름과 해시가
# 모두 맞는 파일만 지웁니다. 가장 새 버전(1.117.0)의 설치 파일과 시험용 앱은 아래에 없습니다.
# DRY=1 이면 무엇을 지울지만 적습니다. 다 지운 것을 보면 이 파일과 release.yml의 그 단계를 뺍니다.
set -euo pipefail
REPO=${GITHUB_REPOSITORY:-wonbin641/legendary-octo-waffle}
while read -r t n h; do
	id=$(gh api "repos/$REPO/releases/tags/$t" --jq ".assets[] | select(.name == \"$n\" and .digest == \"sha256:$h\") | .id" < /dev/null)
	if [ -z "$id" ]; then echo "not there: $t $n"
	elif [ -n "${DRY:-}" ]; then echo "would take away: $t $n ($id)"
	else gh api -X DELETE "repos/$REPO/releases/assets/$id" < /dev/null; echo "taken away: $t $n ($id)"; fi
done <<L
v1.100.0 Yarr07-Setup.exe 03f02b47868c2bf5b083aef1b31188910e1eec42db07fecba8b540ea36e8a6e0
v1.100.1 Yarr07-Setup.exe d653cb271dc78c81c5696cccd026e44bb5cd66bd0532c24a066afb93aacd5450
v1.101.0 Yarr07-Setup.exe 007dfaf8e97d2820330583213860a3418a6724aeeb11c38c9d93db3c6dc855f2
v1.102.0 Yarr07-Setup.exe e6f27c832eaebbceb6ea5012487d06afc4e70c3a7fc7fcecff936980de4ce794
v1.103.0 Yarr07-Setup.exe f18e1f9846e5787e2c847956edbf682941645002af904e221f1c702a013a673a
v1.104.0 Yarr07-Setup.exe 8fc4bd7b36d6c0f09734de36b99be3220e13b2f1f5f31e6b1aeb6fe70a9b27f3
v1.104.1 Yarr07-Setup.exe 5978fa4b5d00b532066119fb04cc67c396e5395ca539e951627dc9e07f7decb3
v1.105.0 Yarr07-Setup.exe 20686943ce59f6779a250a7cedf1610478fbf792fde43dc1fcfdb8f79958e010
v1.106.0 Yarr07-Setup.exe 6ea8cc754e1643dc33d4c049349bdff417c67a0dc0936091c513ee0e8392d30b
v1.107.0 Yarr07-Setup.exe 9f426dd054ebb9dd67c56db15056bef9a7c3b9c5e89206894bdc3d012e61f75a
v1.108.0 Yarr07-Setup.exe 493916b42ad3a73fa4397676d56d3ebe1a865c132511a999290b24fd6dffca82
v1.109.0 Yarr07-Setup.exe 43a5cf2081cd03e525cdb89353e774f2b3b26390f11104bf37c2d58b1c7a552d
v1.109.1 Yarr07-Setup.exe 58af7febaf8856b9b272feedd7baffa0d470c03b7808e52f3c740cfd89c95e52
v1.110.0 Yarr07-Setup.exe c5ad95494d26f2b66a9f2f41b0a68256afcacf5dc563083d7d30e550d8efa29e
v1.111.0 Yarr07-Setup.exe 6973fef35d63a0e3be74f1bbc1b88022f07b8de58b5948dc420d1a6294c0b72a
v1.112.0 Yarr07-Setup.exe d5ae7754ce4255464afa74b371b7195d9c4fd9dc4365c7b6dd2465595220ed11
v1.113.0 Yarr07-Setup.exe a5c1f34ebbc46d3ea2f76936a6d86ae43dd475fb59c7405af47e561e391c73d6
v1.114.0 Yarr07-Setup.exe 83b8288959a14cf26752cf4ff02b8eec3ce8dd18c72adc77592ddd79901ac563
v1.115.0 Yarr07-Setup.exe 85ba6e75c68f93fe4ddc917c9c6806d146658cd6cf409fc2161e1a508feb55d0
v1.116.0 Yarr07-Setup.exe f5f7ac955b840231045b7cf64d2be2061f93c9459324964e2276e031962d6dc6
v1.116.1 Yarr07-Setup.exe 4ba108dea288dfaa4b4edcec1a14516bb88140b55b41e55d745f0429543ffada
L
