class_name Consumables
extends RefCounted
## Applies the use effects of an item (GDD 8.7, 9.6) to the survival stats and the player.

## Uses one item from the inventory. Returns false (nothing consumed) when it has no use effect, is not held, or would do nothing.
static func use(inv: Inventory, id: StringName, stats: SurvivalStats, player: Player) -> bool:
	var fx: Dictionary = ItemDB.use_of(id) if ItemDB.has(id) else {}
	if fx.is_empty() or not inv.has_items(id, 1) or not stats.alive:
		return false
	if fx.has("stop_bleeding") and stats.bleed_left <= 0.0:
		return false # a bandage is not wasted on an unhurt player
	if fx.has("splint") and not stats.limb_broken:
		return false
	inv.remove(id, 1)
	stats.consume(fx.get("hunger", 0.0) as float, fx.get("thirst", 0.0) as float)
	if fx.has("heal"):
		stats.heal_over(fx["heal"] as float, fx.get("heal_sec", 1.0) as float)
	if fx.has("stop_bleeding"):
		stats.bandage()
	if fx.has("splint"):
		stats.splint()
	if fx.has("calm"):
		stats.calm_left = fx["calm_sec"] as float
	if fx.has("breath_sec"):
		stats.breath_left = fx["breath_sec"] as float
	if fx.has("stamina_full") and player != null:
		player.stamina = Player.MAX_STAMINA
	return true
