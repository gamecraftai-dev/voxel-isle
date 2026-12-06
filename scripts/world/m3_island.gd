extends Node3D
## Module 3 scene: the island terrain, ocean and the player on the west beach.

var player: Player
var rig: CameraRig
var controls: TouchControls
var input_state: InputState
var terrain: TerrainWorld
var underwater: UnderwaterFx
var smooth: SmoothTerrain ## smooth Surface Nets ground (CR-10 draft), enabled with VI_SMOOTH=1
var interaction: BlockInteraction
var survival: SurvivalController
## Tests and evidence runs set this to false so they neither read nor write saved edits.
var persist_edits: bool = true
var death_screen: DeathScreen
var lost_pack: LostPack
var inventory: Inventory = Inventory.new()
var crafting: CraftingQueue
var inventory_screen: InventoryScreen

func _ready() -> void:
	TerrainGen.setup()
	if persist_edits:
		BlockEdits.load_all() # edits from the last session
	_build_environment()
	terrain = TerrainWorld.new()
	if OS.get_environment("VI_SMOOTH") == "1" or OS.has_feature("smooth"):
		smooth = SmoothTerrain.new()
		add_child(smooth)
	else:
		add_child(terrain)
	var ocean: WaterZone = WaterZone.new()
	ocean.size_xz = Vector2(24000, 24000)
	ocean.depth = 80.0
	add_child(ocean)
	_spawn_player()
	terrain.focus = player
	if smooth != null:
		smooth.focus = player
		var trees: SmoothTrees = SmoothTrees.new()
		trees.focus = player
		add_child(trees)
		var grass: SmoothGrass = SmoothGrass.new()
		grass.focus = player
		add_child(grass)
		var seabed: SmoothSeabed = SmoothSeabed.new()
		seabed.focus = player
		add_child(seabed)
		var village: SmoothVillage = SmoothVillage.new()
		village.focus = player
		add_child(village)
		var props: SmoothProps = SmoothProps.new()
		props.focus = player
		add_child(props)
	if OS.get_environment("VI_SHADOWS") != "1":
		var blob: BlobShadow = BlobShadow.new()
		blob.target = player
		add_child(blob)
	var layer: CanvasLayer = CanvasLayer.new()
	add_child(layer)
	controls = TouchControls.new()
	layer.add_child(controls)
	controls.bind(input_state)
	interaction = BlockInteraction.new()
	interaction.terrain = terrain
	interaction.input = input_state
	interaction.player = player
	interaction.hotbar.fill_starter_kit()
	interaction.held = HeldTool.attach(player.get_node("Model") as Node3D)
	add_child(interaction)
	input_state.interact_pressed.connect(interaction.on_interact)
	interaction.block_broken.connect(_on_block_broken)
	var bar: HotbarUI = HotbarUI.new()
	layer.add_child(bar)
	bar.bind(interaction.hotbar, interaction)
	survival = SurvivalController.new()
	add_child(survival)
	survival.bind(player)
	if OS.get_environment("VI_CLEAN") == "1":
		layer.visible = false # clean-screen capture runs (promo footage)
	var hud: StatHud = StatHud.new()
	layer.add_child(hud)
	hud.bind(survival, player)
	crafting = CraftingQueue.new()
	crafting.inv = inventory
	crafting.bench_tier = 0 # hand recipes only until the Workbench structure exists (module 12)
	add_child(crafting)
	inventory_screen = InventoryScreen.new()
	layer.add_child(inventory_screen)
	inventory_screen.bind(inventory, survival.stats, player, crafting)
	var sea: SeaAudio = SeaAudio.new()
	sea.target = player
	add_child(sea)
	var amb: AmbientAudio = AmbientAudio.new()
	amb.target = player
	add_child(amb)
	if OS.has_feature("qa") or OS.get_environment("VI_QA") == "1":
		var qa: QaLog = QaLog.new()
		qa.player = player
		qa.survival = survival
		qa.input = input_state
		add_child(qa)
	if (OS.get_environment("VI_FLY") == "1" or OS.has_feature("fly")) and (OS.has_feature("qa") or OS.get_environment("VI_QA") == "1"):
		var fly: QaFlythrough = QaFlythrough.new()
		fly.player = player
		fly.terrain = smooth
		add_child(fly)
	death_screen = DeathScreen.new()
	layer.add_child(death_screen)
	survival.died.connect(_on_died)
	death_screen.respawn_pressed.connect(_on_respawn)

func _notification(what: int) -> void:
	if persist_edits and (what == NOTIFICATION_APPLICATION_PAUSED or what == NOTIFICATION_WM_CLOSE_REQUEST):
		BlockEdits.save_all()

## Crafting items from broken blocks (design decision D-11): log -> wood, leaves -> fiber (every second leaf), stone, clay.
func _on_block_broken(block: int, cell: Vector3i) -> void:
	var drop: StringName = ItemDB.drop_for_block(block, cell)
	if drop != &"":
		inventory.add(drop, 1)

func _on_died(cause: String) -> void:
	var dropped: Array[Dictionary] = LostPack.take_half(interaction.hotbar, inventory)
	if not dropped.is_empty():
		lost_pack = LostPack.spawn(self, player.global_position, dropped, player, interaction.hotbar)
		lost_pack.inventory = inventory
	player.play_death()
	player.set_physics_process(false)
	death_screen.show_death(cause)

func _on_respawn() -> void:
	survival.reset()
	survival.bind(player)
	inventory_screen.set_stats(survival.stats)
	player.global_position = TerrainGen.find_water_spawn() if OS.has_feature("qa") else TerrainGen.find_spawn()
	player.velocity = Vector3.ZERO
	player.stamina = Player.MAX_STAMINA
	player.revive()
	player.set_physics_process(true)
	death_screen.hide_death()

func _build_environment() -> void:
	var env: Environment = Environment.new()
	var sky_mat: ShaderMaterial = ShaderMaterial.new()
	sky_mat.shader = load("res://assets/shaders/sky.gdshader") as Shader
	var sky: Sky = Sky.new()
	sky.sky_material = sky_mat
	sky.radiance_size = Sky.RADIANCE_SIZE_32 # ambient is a flat colour, so the reflection cube stays tiny
	sky.process_mode = Sky.PROCESS_MODE_INCREMENTAL
	env.background_mode = Environment.BG_SKY
	env.sky = sky
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color(0.78, 0.82, 0.90)
	env.ambient_light_energy = 0.54
	env.fog_enabled = true
	env.fog_light_color = Color(0.62, 0.80, 0.95)
	env.fog_density = 0.0012
	env.tonemap_mode = Environment.TONE_MAPPER_FILMIC # cheap grade, glow stays off
	env.adjustment_enabled = true
	env.adjustment_saturation = 1.12
	env.adjustment_contrast = 1.06
	env.fog_sky_affect = 0.0 # keep the sky shader (clouds, sun) visible through the fog
	var fx: UnderwaterFx = UnderwaterFx.new()
	fx.env = env
	underwater = fx
	add_child(fx)
	var we: WorldEnvironment = WorldEnvironment.new()
	we.environment = env
	add_child(we)
	var sun: DirectionalLight3D = DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-42, 30, 0)
	sun.light_energy = 1.4
	sun.light_color = Color(1.0, 0.94, 0.84)
	# GDD 16.2: directional shadows belong to High/Ultra. No tier setting exists yet, so they are opt-in for capture runs only.
	if OS.get_environment("VI_SHADOWS") == "1":
		sun.shadow_enabled = true
		sun.directional_shadow_max_distance = 90.0
	add_child(sun)

func _spawn_player() -> void:
	input_state = InputState.new()
	add_child(input_state)
	player = Player.new()
	player.position = TerrainGen.find_water_spawn() if OS.has_feature("qa") else TerrainGen.find_spawn()
	player.set_physics_process(false)
	add_child(player)
	player.set_input(input_state)
	for ch: Node in get_children():
		if ch is WorldEnvironment:
			var fz: FogZone = FogZone.new()
			fz.env = (ch as WorldEnvironment).environment
			fz.focus = player
			fz.fx = underwater
			add_child(fz)
	rig = CameraRig.new()
	rig.target = player
	add_child(rig)
	player.camera_rig = rig
	# Physics starts once the ground under the player exists.
	get_tree().create_timer(0.1).timeout.connect(_try_start)

func _try_start() -> void:
	var c: Vector2i = TerrainWorld.chunk_of(player.global_position)
	if smooth != null:
		if smooth.has_ground(player.global_position):
			player.set_physics_process(true)
			_watch_stuck()
		else:
			get_tree().create_timer(0.1).timeout.connect(_try_start)
		return
	if terrain.chunks.has(c) and terrain.has_ground(player.global_position):
		player.set_physics_process(true)
		_watch_stuck()
	else:
		get_tree().create_timer(0.1).timeout.connect(_try_start)

## Safety net: if the player hangs in the air without moving for 2 s, put them back on the surface (logs the event).
func _watch_stuck() -> void:
	var last: Vector3 = player.global_position
	while is_inside_tree():
		await get_tree().create_timer(2.0).timeout
		var p: Vector3 = player.global_position
		if player.is_physics_processing() and player.mode == Player.Mode.GROUND and not player.is_on_floor() and p.distance_to(last) < 0.05 and survival.stats.health > 0.0:
			var top: float = float(TerrainGen.height_at(int(floor(p.x)), int(floor(p.z)))) + 1.2
			print("VI_STUCK recovered from ", p, " to y=", top)
			player.global_position = Vector3(p.x, top, p.z)
			player.velocity = Vector3.ZERO
		last = p
