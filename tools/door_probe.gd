































extends SceneTree

const STEP: = 1.0 / 120.0
const SECONDS: = 60.0

var _names: = ["SHUT", "OPENING", "HOLDING", "CLOSING"]


func _advance(n: Node, dt: float) -> void :
	if n.is_processing():
		n._process(dt)
	for c in n.get_children():
		_advance(c, dt)


func _init() -> void :
	var t: Control = load("res://tower.tscn").instantiate()
	root.add_child(t)
	await process_frame
	await process_frame



	var row: = -1
	for i in (t._floors as Array).size():
		var f: Dictionary = t._floors[i]
		if f.has("logic") and f["logic"] != null and (f["logic"].slots as Array).size() > 0:
			row = i
			break
	if row < 0:
		print("no shop floor in the fixture tower — nothing to measure")
		quit()
		return

	var f: Dictionary = t._floors[row]
	var lg = f["logic"]
	var door: FloorDoor = f["door"]
	var holder: Node2D = f["holder"]




	FloorLogic.TIME_SCALE = 1.0
	lg.popularity = 0.0
	for si in (lg.slots as Array).size():
		lg.slots[si]["state"] = FloorLogic.State.SELLING
		lg.slots[si]["units"] = 1000000
	lg.cust_boost = 100000
	for c in holder.get_children():
		if c is Visitor:
			holder.remove_child(c)
			c.queue_free()
	door._waiting.clear()

	print("floor row %d, TIME_SCALE %.1f, popularity %.1f, slots %d"
		%[row, FloorLogic.TIME_SCALE, lg.popularity, (lg.slots as Array).size()])
	print("door: OPEN_SECONDS %.2f  HOLD_SECONDS %.2f  (queue flushed in one frame)"
		%[FloorDoor.OPEN_SECONDS, FloorDoor.HOLD_SECONDS])
	print("arrivals: one per %.1fs (cust_boost, unrolled)" % lg.LOGIC_TICK)
	print("")

	var seen: = 0
	var fresh: = {}
	var live: = 0
	var state: int = door._state
	var cycle: = 0
	var in_cycle: = 0
	var asked: = {}
	var t_now: = 0.0
	var opened_at: = 0.0
	var emitted: = {"n": 0}
	lg.customer_arrived.connect( func() -> void :
		emitted["n"] += 1
		var k: String = _names[door._state]
		asked[k] = int(asked.get(k, 0)) + 1)

	while t_now < SECONDS:
		_advance(t, STEP)
		t_now += STEP




		live = 0
		for c in holder.get_children():
			if c is Visitor:
				live += 1
				var id: = c.get_instance_id()
				if not fresh.has(id):
					fresh[id] = true
					seen += 1
					in_cycle += 1

		if door._state != state:

			if door._state == FloorDoor.State.OPENING:
				cycle += 1
				in_cycle = 0
				opened_at = t_now
			if state == FloorDoor.State.HOLDING and door._state == FloorDoor.State.CLOSING:
				print("cycle %2d: %d through, hold ended at t=%.2f (%.2fs after opening), %d still queued"
					%[cycle, in_cycle, t_now, t_now - opened_at, door.queued()])
			state = door._state

	print("")
	print("door state when each arrival asked to come in:")
	for k in asked:
		print("   %-8s %d" % [k, int(asked[k])])
	print("")






	print("%d door cycles in %.0fs; %d got in altogether, %d still queued"
		%[cycle, SECONDS, seen, door.queued()])
	print("   (concurrency is not measurable here — see the note above)")
	print("arrivals the spawner emitted: %d" % emitted["n"])

















	print("")
	print("--- can the queue exceed 1? customer, then a rider inside the opening ramp ---")
	for c in holder.get_children():
		if c is Visitor:
			holder.remove_child(c)
			c.queue_free()
	door._waiting.clear()
	door._state = FloorDoor.State.SHUT
	door._t = 0.0
	lg.cust_boost = 1
	lg.popularity = 0.0
	t._on_customer(row)
	print("after the customer: door state %d, queued %d" % [door._state, door.queued()])

	var ramp: = 0.0
	while ramp < FloorDoor.OPEN_SECONDS * 0.5:
		_advance(t, STEP)
		ramp += STEP
	print("mid-ramp:            door state %d, queued %d" % [door._state, door.queued()])
	t._on_delivered({"to": row, "race": "human", "seed": 4242, "female": false})
	print("after the rider:     door state %d, queued %d  <- the answer" % [
		door._state, door.queued()])
	quit()
