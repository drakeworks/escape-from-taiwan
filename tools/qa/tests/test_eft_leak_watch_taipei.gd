extends "res://tools/qa/tests/test_eft_leak_watch.gd"
## QA_TIMEOUT: 2400
## The leak watch through Taipei (its cell streaming, Taipei 101, the night market): five round trips between the
## test yard and Taipei, the same counts on each return; see test_eft_leak_watch.


func run() -> void:
	region = &"taipei"
	region_scene = "TaipeiRegion"
	region_name = "Taipei"
	trips = 5
	await super()
