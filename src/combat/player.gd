extends RefCounted

const Style = preload("res://src/combat/shot_style.gd")
const Frame = preload("res://src/core/airframe.gd")
signal sound(cue)
signal special(ability_name,point,foes)
var pos = Vector2(360,1200)
var aim = pos
var previous = pos
var primary_kind: int
var support_kind: int
var primary_color: Color
var flight_time = 0.0
var bank = 0.0
var hp:float
var max_hp:float
var guard_time = 0.0
var cooldown = 0.0
var duration = 0.0
var primary_clock = 0.0
var support_clock = 0.0
var rounds = 0
var ship
var mods
var weapon
var support
var ability
var crit
var pool
var boost = {}
var boost_time = 0.0

func collect(item):
	sound.emit("select")
	match item.stat:
		"heal":
			if hp == max_hp:
				guard_time = maxf(guard_time,2.0)
			else:
				hp = minf(max_hp,hp+item.value)
		"shield":
			guard_time = maxf(guard_time,item.duration)
		_:
			boost = item
			boost_time = item.duration

func _init(data,profile,shots):
	ship = data.fleet[int(profile.state.ship)].duplicate()
	ship.secondary = profile.support_for(ship)
	mods = profile.modifiers()
	weapon = data.weapons[ship.weapon]
	support = data.secondary[ship.secondary]
	primary_kind = Style.for_weapon(ship.weapon)
	support_kind = Style.for_weapon(ship.secondary)
	primary_color = Color(weapon.color)
	ability = data.abilities[ship.ability]
	crit = data.critical
	pool = shots
	max_hp = ship.hp+mods.hp
	hp = max_hp

func hit(value):
	if guard_time <= 0:
		hp = maxf(0,hp-value*(1.0-mods.guard))
		guard_time = .68
		pool.blast(pos,70,Color("ff693f"))
		sound.emit("hit")
		if OS.has_feature("ios"):
			Input.vibrate_handheld(32)

func can_activate(foes):
	if cooldown <= 0:
		for foe in foes:
			if foe.pos.y >= 0 and foe.hp > 0:
				return true
	return false

func activate(foes):
	if not can_activate(foes):
		return
	cooldown = ability.cooldown*(1-mods.cooldown)
	duration = ability.duration
	sound.emit("burst")
	special.emit(ship.ability,pos,foes)
	for enemy in foes:
		if enemy.pos.y < 0 or enemy.hp <= 0:
			continue
		enemy.hp -= ability.hit*(1+mods.burst)
		pool.blast(enemy.pos,enemy.radius*1.6,primary_color)
	match ship.ability:
		"Égide": guard_time = duration
		"Pulso","Singularidade": pool.purge()
	pool.blast(pos,320,primary_color)

func slow():
	return ability.slow if ship.ability == "Singularidade" and duration > 0 else 1.0

func support_position(side: int) -> Vector2:
	return pos + Vector2(62*side,13+6*sin(flight_time*5))

func tick(dt):
	flight_time += dt
	previous = pos
	aim = aim.clamp(Vector2(50,285),Vector2(670,1320))
	pos = pos.move_toward(aim,ship.speed*dt*(1.0+mods.speed))
	bank = lerpf(bank,(pos.x-previous.x)*.028,.24)
	guard_time = maxf(0,guard_time-dt)
	duration = maxf(0,duration-dt)
	cooldown = maxf(0,cooldown-dt)
	boost_time = maxf(0.0,boost_time-dt)
	primary_clock -= dt
	support_clock -= dt
	if primary_clock <= 0:
		var factor = ability.rate if ship.ability == "Frenesi" and duration > 0 else 1.0
		if boost_time > 0 and boost.stat == "rapid":
			factor *= boost.value
		primary_clock += weapon.interval / ((1+mods.rate)*factor)
		rounds += 1
		var critical = rounds % int(crit.every) == 0
		var hit_value = weapon.hit*(1+mods.power)*(crit.multiplier+mods.crit if critical else 1.0)
		if boost_time > 0 and boost.stat == "damage":
			hit_value *= boost.value
		for j in range(int(weapon.count)):
			var lane = j-(weapon.count-1)*.5
			var speed = Vector2.UP.rotated(lane*weapon.spread)*weapon.velocity
			var origin = pos + Frame.gun(lane,bank,ship.id)
			pool.emit_shot(origin,speed,hit_value,true,Color.GOLD if critical else primary_color,false,primary_kind)
		sound.emit("plasma" if ship.id == "v02" else "fire")
	if support_clock <= 0:
		support_clock += support.interval
		for side in [-1,1]:
			var arc = ship.secondary == "Arco"
			for j in range(3 if arc else 1):
				var speed = Vector2.UP.rotated(side*(.15*j if arc else .025))*900
				var from = support_position(side) + Vector2.UP*13.0
				pool.emit_shot(from,speed,support.hit*(1+mods.aux),true,Color("6d9cff"),ship.secondary == "Míssil",support_kind)
