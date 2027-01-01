extends "res://tools/qa/test_case.gd"
## KI-097: Taipei 101's floors are built on a thread and add their materials to StreetKit's list while the weather goes through it.
## Here both at once, thousands of times. Without the lock the engine ends (the test then never says PASS).

var _made := 0


func run() -> void:
	var before : int = StreetKit._wall_mats.size()
	var task := WorkerThreadPool.add_task(_make)
	var rounds := 0
	while !WorkerThreadPool.is_task_completed(task):
		StreetKit.set_wet(float(rounds % 10) / 10.0)
		rounds += 1
		if rounds % 50 == 0:
			await get_tree().process_frame
	WorkerThreadPool.wait_for_task_completion(task)
	StreetKit.set_wet(0.0)
	check(_made == 3000 and StreetKit._wall_mats.size() == before + 3000, "3000 materials made on a thread are all there (%d)" % (StreetKit._wall_mats.size() - before))
	check(rounds > 20, "the rain went over them meanwhile (%d times)" % rounds)
	for k in StreetKit._wall_mats.keys():
		if String(k).begins_with("boards #0000") or String(k).begins_with("pavement #0000"):
			StreetKit._wall_mats.erase(k)


func _make() -> void:
	for i in 1500:
		StreetKit.boards(Color8(0, 0, i % 256, i / 256))
		_made += 2          # (the boards and the pavement they are made from)
		if i % 10 == 0:
			OS.delay_usec(300)      # (lets the other one in on a busy machine too: 15 rounds of the 20 beside three other tests)
