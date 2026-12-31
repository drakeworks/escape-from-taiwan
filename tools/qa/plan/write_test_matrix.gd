extends Node
## WP-097 stage 1 (D-170): writes documentation/development/TEST_MATRIX.md (the test plan's coverage matrix) from
## tools/qa/test_plan.json and the tests. test_eft_test_plan checks it is current. Run after adding a test, a
## mission, a region, a route or an autoload:
## godot --headless --path . res://tools/qa/plan/write_test_matrix.tscn
## (A scene, not --script: the plan loads game resources whose scripts name autoloads.)

func _ready() -> void:
	var f := FileAccess.open(TestPlan.MATRIX, FileAccess.WRITE)
	f.store_string(TestPlan.matrix_markdown())
	f.close()
	print("TEST_MATRIX.md written")
	get_tree().quit()
