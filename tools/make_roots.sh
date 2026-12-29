#!/bin/bash
# 게임이 믿는 인증 기관의 목록(godot/data/roots.crt)을 새로 만듭니다(1.119.1, C-41). 모질라의 목록을 담은 파이썬 꾸러미 certifi에서 가져옵니다.
# 왜 들고 다니는지는 godot/scripts/trust.gd의 첫머리에. 필요한 것: 인터넷, python3(pip), openssl
#   ./tools/make_roots.sh          새로 받아 만들고, 기한이 지난 것과 우리 서버에 필요한 것이 있는지 봅니다
#   ./tools/make_roots.sh check    지금 있는 파일만 봅니다
# 새로 만든 뒤: run.tscn -- --only=trust. 한 해에 한 번쯤이면 됩니다(기관의 뿌리 인증서는 보통 10년 넘게 갑니다).
set -e
ROOT=$(cd "$(dirname "$0")/.." && pwd); F=$ROOT/godot/data/roots.crt
if [ "${1:-}" != check ]; then
  D=$(mktemp -d); trap 'rm -rf "$D"' EXIT
  python3 -m pip download certifi --no-deps -q -d "$D"; W=$(ls "$D"/certifi-*.whl); V=$(basename "$W" | cut -d- -f2)
  python3 -I - "$W" "$V" "$F" <<'P'
import re, sys, zipfile
z, v, f = sys.argv[1:]; s = zipfile.ZipFile(z).read('certifi/cacert.pem').decode('ascii')
head = f"""# The authorities the game trusts when it calls its own servers (scripts/trust.gd). Mozilla's list, as the Python package certifi {v}
# has it (https://pypi.org/project/certifi/, https://wiki.mozilla.org/CA), unchanged below this head; made by tools/make_roots.sh.
# This file is subject to the terms of the Mozilla Public License, v. 2.0: https://mozilla.org/MPL/2.0/
"""
open(f, 'w', newline='\n').write(head + s.replace('\r\n', '\n').rstrip('\n') + '\n')
P
fi
python3 -I - "$F" <<'P'
import datetime, re, subprocess, sys
s = open(sys.argv[1]).read(); all_ = re.findall(r'-----BEGIN CERTIFICATE-----.*?-----END CERTIFICATE-----\n', s, re.S); now = datetime.datetime.now(datetime.timezone.utc); names = []; soon = []
for c in all_:
    o = subprocess.run(['openssl', 'x509', '-noout', '-subject', '-enddate', '-nameopt', 'RFC2253'], input=c, capture_output=True, text=True, check=True).stdout
    n = o.split('\n')[0].split('=', 1)[1]; e = datetime.datetime.strptime(re.search(r'notAfter=(.*)', o)[1], '%b %d %H:%M:%S %Y %Z').replace(tzinfo=datetime.timezone.utc); names.append(n)
    if e < now + datetime.timedelta(days=365): soon.append(f'{e:%Y-%m-%d} {n}')
print(len(all_), 'authorities'); print('over within a year:', *(soon or ['none']), sep='\n  ')
need = ['CN=ISRG Root X1', 'CN=ISRG Root X2', 'CN=GTS Root R1', 'CN=GTS Root R4', 'CN=SSL.com TLS ECC Root CA 2022', 'CN=SSL.com TLS RSA Root CA 2022', 'CN=Sectigo Public Server Authentication Root E46', 'CN=USERTrust ECC Certification Authority']
gone = [n for n in need if not any(m.startswith(n) for m in names)]   # (whom Cloudflare, where our servers are, has its certificates from)
print('of those our servers may need, missing:', gone or 'none'); sys.exit(1 if gone else 0)
P
