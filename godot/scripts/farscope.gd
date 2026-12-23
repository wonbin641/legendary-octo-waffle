class_name FarScope
extends RefCounted
## The elf's gift to the 주인공 ((다음 버전), Law.REWARD): 천리안 조준경, a scope with no end to its reach and none to its zoom.

## the guns it can be set on: any of your own (the toys of stage 5 and the peoples' weapons are not)
static func fits(gun: String) -> bool: return Weapons.ORDER.has(gun) or Weapons.PRIZE.has(gun)
