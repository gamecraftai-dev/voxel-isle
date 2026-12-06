class_name InventoryScreen
extends Control
## Inventory and crafting overlay (GDD 14.5, 10.1): tabs, 6-column grid, recipes below (stacked for portrait), use / split / drop, recipe list with craft times.
## A small bag button at the top right opens it. The game keeps running while it is open.

signal dropped(id: StringName, count: int)

var inv: Inventory
var stats: SurvivalStats
var player: Player
var queue: CraftingQueue
var tab: String = "all"
var selected: int = -1
var _panel: Control
var _grid: GridContainer
var _detail: Label
var _recipes: VBoxContainer
var _progress: Label
var _bag: Button
var _buttons: Dictionary = {}

## Connects the screen to its data.
func bind(i: Inventory, s: SurvivalStats, p: Player, q: CraftingQueue) -> void:
	inv = i
	stats = s
	player = p
	queue = q
	inv.changed.connect(_refresh)
	queue.finished.connect(func(_id: StringName) -> void: _refresh())

## Points the screen at a fresh stats object after respawn.
func set_stats(s: SurvivalStats) -> void:
	stats = s

func _fit() -> void:
	size = get_viewport_rect().size
	if _bag != null:
		_bag.position = Vector2(size.x - 136.0, 12.0)

func _ready() -> void:
	position = Vector2.ZERO
	get_viewport().size_changed.connect(_fit)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	_bag = Button.new()
	_bag.text = tr("BTN_INVENTORY")
	_bag.custom_minimum_size = Vector2(120, 52)
	_bag.pressed.connect(toggle)
	add_child(_bag)
	_panel = Control.new()
	_panel.set_anchors_preset(Control.PRESET_FULL_RECT)
	_panel.mouse_filter = Control.MOUSE_FILTER_STOP
	_panel.visible = false
	add_child(_panel)
	var shade: ColorRect = ColorRect.new()
	shade.color = Color(0, 0, 0, 0.8)
	shade.set_anchors_preset(Control.PRESET_FULL_RECT)
	_panel.add_child(shade)
	var root: VBoxContainer = VBoxContainer.new() # stacked: portrait phones have no room for two columns
	root.set_anchors_preset(Control.PRESET_FULL_RECT)
	root.offset_left = 24
	root.offset_right = -24
	root.offset_top = 150
	root.offset_bottom = -90
	root.add_theme_constant_override("separation", 12)
	_panel.add_child(root)
	root.add_child(_build_left())
	root.add_child(_build_right())
	_fit()
	_refresh()

func _build_left() -> Control:
	var col: VBoxContainer = VBoxContainer.new()
	col.size_flags_vertical = Control.SIZE_EXPAND_FILL
	col.size_flags_stretch_ratio = 1.3
	var tabs: HFlowContainer = HFlowContainer.new()
	var names: Array[String] = ["all"]
	names.append_array(ItemDB.TABS)
	for t: String in names:
		var b: Button = Button.new()
		b.text = tr("TAB_" + t.to_upper())
		b.custom_minimum_size = Vector2(0, 44)
		b.pressed.connect(_set_tab.bind(t))
		tabs.add_child(b)
	col.add_child(tabs)
	_grid = GridContainer.new()
	_grid.columns = Inventory.COLUMNS
	var gscroll: ScrollContainer = ScrollContainer.new()
	gscroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	gscroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	gscroll.add_child(_grid)
	col.add_child(gscroll)
	_detail = Label.new()
	_detail.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	col.add_child(_detail)
	var row: HBoxContainer = HBoxContainer.new()
	for k: String in ["BTN_USE", "BTN_SPLIT", "BTN_DROP", "BTN_CLOSE"]:
		var b2: Button = Button.new()
		b2.text = tr(k)
		b2.custom_minimum_size = Vector2(96, 52)
		b2.pressed.connect(_on_action.bind(k))
		row.add_child(b2)
	col.add_child(row)
	return col

func _build_right() -> Control:
	var col: VBoxContainer = VBoxContainer.new()
	col.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	col.size_flags_vertical = Control.SIZE_EXPAND_FILL
	var title: Label = Label.new()
	title.text = tr("LABEL_CRAFTING")
	col.add_child(title)
	_progress = Label.new()
	col.add_child(_progress)
	_recipes = VBoxContainer.new()
	_recipes.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var rscroll: ScrollContainer = ScrollContainer.new() # long recipe lists scroll
	rscroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	rscroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	rscroll.add_child(_recipes)
	col.add_child(rscroll)
	return col

## Opens or closes the overlay.
func toggle() -> void:
	_panel.visible = not _panel.visible
	_refresh()

## True while the overlay is open.
func is_open() -> bool:
	return _panel != null and _panel.visible

func _set_tab(t: String) -> void:
	tab = t
	selected = -1
	_refresh()

func _select(i: int) -> void:
	selected = i
	_refresh()

func _refresh() -> void:
	if _grid == null or inv == null or not is_open():
		return # rebuilt on open, so pickups while closed cost nothing
	for c: Node in _grid.get_children():
		c.queue_free()
	for i: int in inv.indices_for_tab(tab):
		var s: Dictionary = inv.slots[i]
		var b: Button = Button.new()
		b.text = "%s\nx%d" % [tr(ItemDB.name_key(s["id"])), s["count"]]
		b.custom_minimum_size = Vector2(88, 64)
		b.toggle_mode = true
		b.button_pressed = i == selected
		b.pressed.connect(_select.bind(i))
		_grid.add_child(b)
	_detail.text = ""
	if selected >= 0 and inv.slots[selected]["id"] != &"":
		_detail.text = tr(ItemDB.name_key(inv.slots[selected]["id"]))
	else:
		selected = -1
	_rebuild_recipes()

func _rebuild_recipes() -> void:
	for c: Node in _recipes.get_children():
		c.queue_free()
	for r: Dictionary in Recipes.LIST:
		if r["station"] != queue.station or (r["bench"] as int) > queue.bench_tier:
			continue
		var b: Button = Button.new()
		var needs: PackedStringArray = []
		for k: Variant in (r["in"] as Dictionary).keys():
			needs.append("%s x%d" % [tr(ItemDB.name_key(k as StringName)), (r["in"] as Dictionary)[k]])
		b.text = "%s %s (%ds)\n%s: %s" % [tr("BTN_CRAFT"), tr(ItemDB.name_key(r["out"] as StringName)), int(r["time"] as float), tr("LABEL_NEEDS"), ", ".join(needs)]
		b.custom_minimum_size = Vector2(0, 60)
		b.disabled = not Recipes.can_craft(inv, r, queue.station, queue.bench_tier)
		b.pressed.connect(func() -> void:
			queue.start(r["id"] as StringName)
			_refresh())
		_recipes.add_child(b)

func _on_action(key: String) -> void:
	if key == "BTN_CLOSE":
		toggle()
		return
	if selected < 0:
		return
	var id: StringName = inv.slots[selected]["id"]
	if key == "BTN_USE":
		Consumables.use(inv, id, stats, player, selected)
	elif key == "BTN_SPLIT":
		inv.split(selected)
	elif key == "BTN_DROP":
		var d: Dictionary = inv.drop_slot(selected)
		dropped.emit(d["id"] as StringName, d["count"] as int)
	_refresh()

func _process(_d: float) -> void:
	if _progress == null or not is_open():
		return
	if queue.jobs.is_empty():
		_progress.text = ""
	else:
		_progress.text = "%s: %.0f s" % [tr(ItemDB.name_key(queue.jobs[0]["out"] as StringName)), maxf(0.0, queue.jobs[0]["left"] as float)]
