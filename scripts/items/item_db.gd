class_name ItemDB
extends RefCounted
## Item definitions for Part 1 (GDD 8.1-8.9). Names are translation keys "ITEM_<ID>" in uppercase.
## Fields: cat (inventory tab), stack (GDD 8.9), use (consumable effects, see Consumables).

const TABS: Array[String] = ["materials", "blocks", "tools", "weapons", "armor", "food", "potions", "keys", "relics", "lore", "charms"]

const ITEMS: Dictionary = {
	# Materials (stack 64)
	&"wood": {"cat": "materials", "stack": 64},
	&"stone": {"cat": "materials", "stack": 64},
	&"hide": {"cat": "materials", "stack": 64},
	&"bone": {"cat": "materials", "stack": 64},
	&"fiber": {"cat": "materials", "stack": 64},
	&"scrap": {"cat": "materials", "stack": 64},
	&"iron": {"cat": "materials", "stack": 64},
	&"clay": {"cat": "materials", "stack": 64},
	&"raw_meat": {"cat": "materials", "stack": 64},
	&"raw_fish": {"cat": "materials", "stack": 64},
	# Food (stack 16), GDD 8.7
	&"berries": {"cat": "food", "stack": 16, "use": {"hunger": 10.0}},
	&"cooked_meat": {"cat": "food", "stack": 16, "use": {"hunger": 40.0, "heal": 10.0, "heal_sec": 10.0}},
	&"fish": {"cat": "food", "stack": 16, "use": {"hunger": 25.0}},
	# Potions (stack 8)
	&"water_bottle": {"cat": "potions", "stack": 8, "use": {"thirst": 40.0}},
	&"healing_draught": {"cat": "potions", "stack": 8, "use": {"heal": 50.0, "heal_sec": 5.0}},
	&"stamina_tonic": {"cat": "potions", "stack": 8, "use": {"stamina_full": true}},
	&"calm_tea": {"cat": "potions", "stack": 8, "use": {"calm": 30.0, "calm_sec": 180.0}},
	&"bandage": {"cat": "potions", "stack": 8, "use": {"stop_bleeding": true}},
	&"splint": {"cat": "potions", "stack": 8, "use": {"splint": true}},
	# Tools and weapons do not stack (GDD 8.9)
	&"torch": {"cat": "tools", "stack": 1},
	&"stone_axe": {"cat": "tools", "stack": 1},
	&"stone_hatchet": {"cat": "weapons", "stack": 1},
	&"bone_club": {"cat": "weapons", "stack": 1},
	# Charms
	&"swim_charm": {"cat": "charms", "stack": 1, "use": {"breath_sec": 90.0}},
}

## True when the id is a known item.
static func has(id: StringName) -> bool:
	return ITEMS.has(id)

## Largest stack size for the item (GDD 8.9).
static func stack_of(id: StringName) -> int:
	return (ITEMS[id] as Dictionary)["stack"] as int

## Inventory tab for the item.
static func category_of(id: StringName) -> String:
	return (ITEMS[id] as Dictionary)["cat"] as String

## Translation key for the item name.
static func name_key(id: StringName) -> String:
	return "ITEM_" + String(id).to_upper()

## Use effects of a consumable, empty when the item cannot be used.
static func use_of(id: StringName) -> Dictionary:
	return (ITEMS[id] as Dictionary).get("use", {}) as Dictionary

## Crafting item given when a block is broken (design decision D-11), or &"" for none.
static func drop_for_block(block: int, cell: Vector3i) -> StringName:
	match block:
		TerrainGen.Block.LOG:
			return &"wood"
		TerrainGen.Block.LEAVES:
			return &"fiber" if ((cell.x * 73856093) ^ (cell.y * 19349663) ^ (cell.z * 83492791)) & 1 == 0 else &""
		TerrainGen.Block.STONE:
			return &"stone"
		TerrainGen.Block.CLAY:
			return &"clay"
	return &""
