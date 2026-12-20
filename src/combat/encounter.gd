extends RefCounted

const Patterns = preload("res://src/combat/patterns.gd")
const Director = preload("res://src/combat/director.gd")
signal defeated(pos, radius)
var plan
var wave = 0
var score = 0
var clock = 0.0
var foes = []
var stage
var sector
var data
var view
var player
var pool
var complete = false

func _init(catalog, index, models, pilot, bullets):
	data = catalog
	stage = index
	sector = data.campaign[stage]
	plan = Director.build(sector,stage)
	view = models
	player = pilot
	pool = bullets

func spawn(kind, anchor, offset, variant=0, entry=2):
	var boss = kind >= 12
	var stats = data.enemies[kind%12]
	var hp = sector.boss_hp if boss else sector.armor*stats.hp*[.72,.52,.9][variant]
	var uid = kind+variant*100
	var foe = {"pos":Vector2(anchor.x,-160),"slot":anchor,"age":-offset,
		"kind":kind,"hp":hp,"max_hp":hp,"rounds":0,"uid":uid,"entry":entry,
		"variant":variant,"laser":0.0,"beam_x":0.0,
		"pattern":kind if boss else int(stats.pattern),
		"timer":1.5+offset,"radius":108 if boss else 32,
		"velocity":260+stage*16 if boss else stats.speed}
	foes.append(foe)
	var paint = ["e34537","c474ff","fbb947","e85693","70cfab","aebee3"][kind%6]
	view.spawn(uid,(kind+3+variant*3)%10,(kind+variant)%5,paint,true)
	view.pose(uid,foe.pos,1,0,PI)

func next_wave():
	if wave < plan.size():
		for unit in plan[wave]:
			spawn(unit.family,unit.point,unit.arrival,unit.variant,unit.entry)
	elif wave == plan.size():
		spawn(12+stage,Vector2(360,328),0)
	else:
		complete = true
		return
	wave += 1

func tick(dt):
	if foes.is_empty():
		clock -= dt
		if clock <= 0:
			next_wave()
			clock = 1.05
		return
	for i in range(foes.size()-1,-1,-1):
		var foe = foes[i]
		var boss = foe.kind >= 12
		if foe.hp <= 0:
			score += 1500 if boss else 150
			defeated.emit(foe.pos,foe.radius)
			view.drop(foe.uid)
			foes.remove_at(i)
			if foes.is_empty():
				pool.purge()
			continue
		foe.age += dt
		if foe.age < 0:
			continue
		var t = foe.age
		var drift = Patterns.path(foe.pattern,t*(1+.11*foe.variant))
		var dest = foe.slot + drift*(1.0 if boss else .47)
		dest.x = clampf(dest.x,45,675)
		var prev = foe.pos
		foe.pos = Director.approach(foe,t,dest)
		view.pose(foe.uid,foe.pos,2.38 if boss else .65,clampf((foe.pos.x-prev.x)*.04,-.35,.35),PI)
		if foe.laser > 0:
			foe.laser = maxf(0,foe.laser-dt)
			if foe.laser < .55 and absf(foe.beam_x-player.pos.x) < 27 and player.pos.y > foe.pos.y:
				player.hit(data.bosses.laser[stage])
		foe.timer -= dt
		if foe.timer <= 0:
			var interval = data.enemies[foe.kind%12].interval
			if boss:
				interval = .58 if foe.hp < foe.max_hp*.55 else .89
				if foe.rounds%5 == 2:
					foe.beam_x = player.pos.x
					foe.laser = 1.65
			foe.timer += interval*sector.delay*(1.0+.12*foe.variant)
			Patterns.volley(pool,foe,player.pos,data.bosses.projectile[stage] if boss else data.damage.projectile[foe.kind])
		if foe.pos.distance_to(player.pos) < foe.radius+12:
			player.hit(data.bosses.contact if boss else data.damage.contact)
