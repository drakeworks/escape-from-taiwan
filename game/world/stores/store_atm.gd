class_name StoreATM
extends RefCounted
## The ATM of a convenience store (WP-119, D-199). Each pays out once, in NT$100 notes (Money.CASH):
## - quietly: the store has power and the player carries a bank card (kept) -> WITHDRAW_NOTES;
## - loudly: with a pry tool (crowbar), with or without power -> FORCED_NOTES, and a loud noise that
##   infected hear (FORCE_NOISE_RADIUS).
## The state is global ("atm/<store id>": "withdrawn" or "forced"), so it is saved and stays across regions.

const KEY := "atm/"
const WITHDRAW_NOTES := 20
const FORCED_NOTES := 30
const FORCE_NOISE_RADIUS := 28.0


static func key(power: StorePower) -> String:
	return KEY + (power.store.layout.store_id if power.store and power.store.layout else String(power.store.name))


static func state(power: StorePower) -> String:
	return String(CogitoSceneManager.get_global(key(power), ""))


## The prompt: what using it would do now.
static func prompt(power: StorePower) -> String:
	if state(power) != "":
		return "ATM (empty)"
	return "ATM (card / force)"


## Uses the ATM; returns how it went: &"withdrawn", &"forced", &"empty" or &"refused".
static func use(power: StorePower, pic) -> StringName:
	var inv := StorePower._inv(pic)
	var holder := pic.get_parent() as Node3D if pic else null
	if state(power) != "":
		power._hint(pic, "The ATM is empty.")
		return &"empty"
	if power.store.power_on and Money.count(inv, Money.BANK_CARD) > 0:
		Money.give(inv, Money.CASH, WITHDRAW_NOTES, holder)
		CogitoSceneManager.set_global(key(power), "withdrawn")
		power._hint(pic, "The ATM counts out NT$%d. The card's limit is used up here." % (WITHDRAW_NOTES * Money.NOTE))
		power._update_texts()
		return &"withdrawn"
	if SurvivalDoor.pry_tool_of(inv):
		Money.give(inv, Money.CASH, FORCED_NOTES, holder)
		CogitoSceneManager.set_global(key(power), "forced")
		var a := power._appliance(&"atm")
		power._noise(a.global_position, FORCE_NOISE_RADIUS, 1.0, NoiseEvent.Type.IMPACT)
		power._hint(pic, "You wrench the cash drawer out: NT$%d. That was loud." % (FORCED_NOTES * Money.NOTE))
		power._update_texts()
		return &"forced"
	if power.store.power_on:
		power._hint(pic, "ATM: insert a bank card. A crowbar could force the cash drawer.")
	else:
		power._hint(pic, "ATM: no power. A crowbar could force the cash drawer.")
	return &"refused"
