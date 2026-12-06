extends SceneTree
## A column that finishes without collision while the player is already close must get a collision rebuild (Claude M5 review #1).
func _initialize() -> void:
	var tw: TerrainWorld = TerrainWorld.new()
	var focus: Node3D = Node3D.new()
	root.add_child(focus)
	tw.focus = focus
	root.add_child(tw)
	await process_frame
	await process_frame
	var near: Vector2i = TerrainWorld.chunk_of(focus.global_position) + Vector2i(1, 0)
	tw.chunks.erase(near)
	tw._requested[near] = true
	var data: Dictionary = ChunkMesher.build(near.x, near.y, false)
	data["key"] = near
	data["lod"] = false
	data["coll"] = false
	tw._add_mesh(data)
	var queued: bool = tw._has_rebuild(near) or tw._coll.get(near, false)
	var ok: bool = queued
	if ok:
		for i: int in 600:
			await create_timer(0.02).timeout
			if tw._coll.get(near, false):
				break
	ok = ok and tw._coll.get(near, false)
	print(("PASS" if ok else "FAIL") + " late-finishing near column gets collision")
	quit(0 if ok else 1)
