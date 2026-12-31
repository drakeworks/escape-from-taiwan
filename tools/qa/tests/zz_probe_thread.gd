extends "res://tools/qa/test_case.gd"

var node : Node3D

func run() -> void:
	await open_scene("res://taipei101/scenes/taipei101.tscn")
	var streamer := get_tree().get_first_node_in_group(&"t101_streamer") as T101FloorStreamer
	await frames(10)
	for k in ["T:-1", "T:1", "T:2", "T:5", "T:6", "T:20", "T:35", "T:36", "T:60", "T:86", "T:88", "T:89", "T:90", "T:91", "T:92", "T:93", "T:101", "T:102", "P:-1", "P:1", "P:2", "P:3", "P:4", "P:5", "K:-2", "K:-3", "K:-5"]:
		var pre : String = k.get_slice(":", 0)
		var f := int(k.get_slice(":", 1))
		print("PROBE start ", k)
		var id := WorkerThreadPool.add_task(func(): node = streamer.builders[pre].call(f))
		WorkerThreadPool.wait_for_task_completion(id)
		print("PROBE done ", k, " shapes ", node.find_children("*", "CollisionShape3D", true, false).size())
		node.free()
	check(true, "probe")
