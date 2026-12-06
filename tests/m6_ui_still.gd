extends SceneTree
## Evidence still: the inventory and crafting screen open over the island (Linux software render).
func _initialize() -> void:
	var island: Node3D = (load("res://scripts/world/m3_island.gd") as GDScript).new()
	island.persist_edits = false
	root.add_child(island)
	await create_timer(1.5).timeout
	var inv: Inventory = island.inventory
	inv.add(&"fiber", 5)
	inv.add(&"hide", 3)
	inv.add(&"wood", 12)
	inv.add(&"berries", 4)
	inv.add(&"bandage", 2)
	inv.add(&"torch", 1)
	island.survival.stats.start_bleeding()
	island.inventory_screen.toggle()
	island.inventory_screen._select(0)
	await create_timer(0.5).timeout
	var out: String = OS.get_cmdline_user_args()[0]
	root.get_viewport().get_texture().get_image().save_png(out)
	quit()
