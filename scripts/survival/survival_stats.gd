class_name SurvivalStats
extends RefCounted
## Player survival stats (GDD 4.2, 5.9, 9.1-9.5). Pure logic, no nodes, so it is testable headless.

signal died(cause: String)

const MAX_HEALTH: float = 100.0
const HUNGER_REST_SEC: float = 25.0
const THIRST_REST_SEC: float = 18.0
const ACTIVE_DRAIN_MULT: float = 2.0
const STARVE_DPS: float = 2.0
const COLD_LIMIT: float = 30.0
const COLD_DPS: float = 1.0
const REGEN_LIMIT: float = 50.0
const REGEN_SEC: float = 10.0
const OXYGEN_DRAIN: float = 1.0
const OXYGEN_REFILL: float = 25.0
const DROWN_DPS: float = 5.0
const FEAR_RISE: float = 4.0
const FEAR_FALL: float = 3.0
const WARMTH_RATE: float = 1.0

const BLEED_SEC: float = 20.0 ## GDD 9.6 deep wound length

var health: float = MAX_HEALTH
var hunger: float = 100.0
var thirst: float = 100.0
var warmth: float = 100.0
var fear: float = 0.0
var oxygen: float = 100.0
var underwater: bool = false
var alive: bool = true
## Seconds of bleeding left (GDD 9.6): 1 health per second, no regeneration while bleeding.
var bleed_left: float = 0.0
## True while a limb is broken: movement 20 percent slower until splinted (GDD 9.6).
var limb_broken: bool = false
## Healing over time: points left and points per second (GDD 8.7 Cooked Meat, Healing Draught).
var heal_left: float = 0.0
var heal_rate: float = 0.0
## Calm Tea: seconds left on the -30 fear modifier (GDD 8.7).
var calm_left: float = 0.0
## Swim Charm: seconds of underwater breathing left (GDD 8.7).
var breath_left: float = 0.0
var cause: String = ""
var _hunger_acc: float = 0.0
var _thirst_acc: float = 0.0
var _regen_acc: float = 0.0

## Advances all stats by dt seconds. ctx keys (all optional): active, underwater, warmth_target, fear_target.
func tick(dt: float, ctx: Dictionary) -> void:
	if not alive:
		return
	var active: bool = ctx.get("active", false)
	var mult: float = ACTIVE_DRAIN_MULT if active else 1.0
	_hunger_acc += dt * mult
	_thirst_acc += dt * mult
	while _hunger_acc >= HUNGER_REST_SEC:
		_hunger_acc -= HUNGER_REST_SEC
		hunger = maxf(0.0, hunger - 1.0)
	while _thirst_acc >= THIRST_REST_SEC:
		_thirst_acc -= THIRST_REST_SEC
		thirst = maxf(0.0, thirst - 1.0)
	warmth = move_toward(warmth, float(ctx.get("warmth_target", 100.0)), WARMTH_RATE * dt)
	fear = move_toward(fear, float(ctx.get("fear_target", 0.0)), (FEAR_RISE if float(ctx.get("fear_target", 0.0)) > fear else FEAR_FALL) * dt)
	underwater = ctx.get("underwater", false)
	if underwater and breath_left > 0.0:
		pass # Swim Charm: oxygen does not drain
	elif underwater:
		oxygen = maxf(0.0, oxygen - OXYGEN_DRAIN * dt)
	else:
		oxygen = minf(100.0, oxygen + OXYGEN_REFILL * dt)
	_apply_timed_effects(dt)
	_apply_bleeding(dt)
	_apply_damage(dt)
	_regen(dt)

## Restores stats from a consumed item; amounts are clamped to 0..100.
func consume(food: float, water: float, fear_drop: float = 0.0) -> void:
	hunger = clampf(hunger + food, 0.0, 100.0)
	thirst = clampf(thirst + water, 0.0, 100.0)
	fear = clampf(fear - fear_drop, 0.0, 100.0)

## Applies direct damage with a cause label, used by combat and falls.
func hurt(amount: float, why: String) -> void:
	if not alive:
		return
	health = maxf(0.0, health - amount)
	if health <= 0.0:
		_die(why)

## True while stamina regeneration is blocked by fear (GDD 9.4, 80 and above).
func fear_blocks_stamina() -> bool:
	return fear_value() >= 80.0

## True when screen edges should darken (GDD 9.4, 50 and above).
func fear_vignette() -> bool:
	return fear_value() >= 50.0

## Starts bleeding, or refreshes it up to the given length (wounds do not add up). A deep wound uses BLEED_SEC (GDD 9.6).
func start_bleeding(seconds: float = BLEED_SEC) -> void:
	if alive:
		bleed_left = maxf(bleed_left, seconds)

## Bandage: stops bleeding immediately (GDD 9.6).
func bandage() -> void:
	bleed_left = 0.0

## Breaks a limb (GDD 9.6).
func break_limb() -> void:
	if alive:
		limb_broken = true

## Splint: heals the broken limb (GDD 9.6).
func splint() -> void:
	limb_broken = false

## Movement speed multiplier from injuries (GDD 9.6: 0.8 while a limb is broken).
func move_multiplier() -> float:
	return 0.8 if limb_broken else 1.0

## Fear as the player feels it: lowered by 30 while Calm Tea lasts.
func fear_value() -> float:
	return maxf(0.0, fear - 30.0) if calm_left > 0.0 else fear

## Heals amount points evenly over seconds (adds to any healing already running).
func heal_over(amount: float, seconds: float) -> void:
	if amount <= 0.0 or seconds <= 0.0 or not alive:
		return
	heal_left += amount
	heal_rate = maxf(heal_rate, amount / seconds)

func _apply_timed_effects(dt: float) -> void:
	if heal_left > 0.0:
		var h: float = minf(heal_left, heal_rate * dt)
		heal_left -= h
		health = minf(MAX_HEALTH, health + h)
		if heal_left <= 0.0:
			heal_rate = 0.0
	calm_left = maxf(0.0, calm_left - dt)
	breath_left = maxf(0.0, breath_left - dt)

func _apply_bleeding(dt: float) -> void:
	if bleed_left <= 0.0:
		return
	var used: float = minf(dt, bleed_left)
	bleed_left -= used
	hurt(used, "bleeding")

func _apply_damage(dt: float) -> void:
	if hunger <= 0.0:
		hurt(STARVE_DPS * dt, "starvation")
	if thirst <= 0.0:
		hurt(STARVE_DPS * dt, "thirst")
	if warmth < COLD_LIMIT:
		hurt(COLD_DPS * dt, "cold")
	if underwater and oxygen <= 0.0:
		hurt(DROWN_DPS * dt, "drowning")

func _regen(dt: float) -> void:
	if bleed_left <= 0.0 and hunger > REGEN_LIMIT and thirst > REGEN_LIMIT and warmth > REGEN_LIMIT and health < MAX_HEALTH:
		_regen_acc += dt
		while _regen_acc >= REGEN_SEC:
			_regen_acc -= REGEN_SEC
			health = minf(MAX_HEALTH, health + 1.0)
	else:
		_regen_acc = 0.0

func _die(why: String) -> void:
	alive = false
	cause = why
	died.emit(why)
