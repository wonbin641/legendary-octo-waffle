class_name Trust
extends RefCounted
## Whom the game takes for its own servers when it calls them: the accounts (Cloud) and a co-op room over the internet (CoopWire.Far). (1.119.1, C-41:
## "지금 윈도우버전 다운받았는데 로그인이 안돼. 서버에 연결하지 못했습니다. 인터넷 연결을 확인하고 다시 해 주세요. 라고 떠.")
## A safe line is worth what the list of authorities behind it is worth. Godot goes by the computer's own list, and Windows keeps that one short on
## purpose: it fetches an authority the first time one of its own programs meets it, and tells nobody else. The servers' certificate was renewed on
## 2026-11-26 by an authority (Let's Encrypt's newest) that leads to ISRG Root X1 or X2: on a PC that has never met those, the engine broke the line off
## (TLS handshake error -9984), and the game could only say that it had not reached the server. A browser has a list of its own; so has the game now
## (data/roots.crt: Mozilla's, made by tools/make_roots.sh). The computer's stays beside it, for the PCs whose security program stands in between with
## an authority of its own.
## The other half is in project.godot (network/limits/tcp/connect_timeout_seconds, 4): a server has several addresses, and where the first led nowhere
## (an IPv6 that is there but goes no further) the engine waited 30 s for it, longer than any of our requests; now it takes the next after 4.

const LIST := "res://data/roots.crt"
static var _how: TLSOptions = null
static var extra := ""   # (the checks: an authority of their own beside the two lists)

## how to open a safe line (null: the browser sees to it)
static func how() -> TLSOptions:
	if OS.has_feature("web"): return null
	if _how == null: _how = TLSOptions.client(joined([own(), OS.get_system_ca_certificates(), extra]))
	return _how
static func own() -> String: return FileAccess.get_file_as_string(LIST)
## several lists as one (each by itself: one that cannot be read leaves the others as they are)
static func joined(lists: Array) -> X509Certificate:
	var c := X509Certificate.new()
	for s: String in lists:
		if count(s) > 0: c.load_from_string(s)
	return c
static func count(list: String) -> int: return list.count("-----BEGIN CERTIFICATE-----")
## (the checks) the lists are read again at the next call
static func again(e := "") -> void: extra = e; _how = null
