extends RefCounted

const Patterns = preload("res://src/combat/patterns.gd")
const Alien = preload("res://src/core/alien_frame.gd")
const Hit = preload("res://src/combat/hit_geometry.gd")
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
	var frame = Alien.new(kind,variant)
	var boss = frame.boss
	var stats = data.enemies[kind%12]
	var hp = sector.boss_hp if boss else sector.armor*stats.hp*[.72,.52,.9][variant]
	var uid = kind+variant*100
	var model = frame.model
	var body = frame.body
	var size = 2.38 if boss else 0.65
	var spawn_point = Vector2([-100,820,anchor.x][entry],-160)
	var foe = {"pos":spawn_point,"slot":anchor,"age":-offset,
		"previous":spawn_point,"hull":Hit.new(model,body,size,frame),"scale":size,
		"kind":kind,"hp":hp,"max_hp":hp,"last_hp":hp,"flash":0.0,"rounds":0,"uid":uid,"entry":entry,
		"variant":variant,"laser":0.0,"beam_x":0.0,"frame":frame,"mouths":[Vector2.ZERO],
		"pattern":kind if boss else int(stats.pattern),
		"timer":1.5+offset,"radius":108 if boss else 32,
		"velocity":260+stage*16 if boss else stats.speed}
	foes.append(foe)
	view.spawn(uid,model,body,frame.paint,frame)
	view.pose(uid,foe.pos,size,0,PI)

func next_wave():
	if wave < plan.size():
		for unit in plan[wave]:
			spawn(unit.family,unit.point,unit.arrival,unit.variant,unit.entry)
	elif wave == plan.size():
		spawn(12+stage,Vector2(360,402),0)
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
		if foe.hp < foe.last_hp:
			foe.last_hp = foe.hp
			foe.flash = 1.0
		if foe.flash > 0.0:
			foe.flash = maxf(0.0,foe.flash-dt*10.0)
			view.flash(foe.uid,foe.flash*foe.flash)
		foe.age += dt
		if foe.age < 0:
			continue
		var t = foe.age
		var drift = Patterns.path(foe.pattern,t*(1+.11*foe.variant))
		var dest = foe.slot + drift*(1.0 if boss else .47)
		dest.x = clampf(dest.x,48,672)
		dest.y = clampf(dest.y,263,1040)
		foe.previous = foe.pos
		foe.pos = Director.approach(foe,t,dest)
		var bank = clampf((foe.pos.x-foe.previous.x)*0.04,-0.35,0.35)
		view.pose(foe.uid,foe.pos,foe.scale,bank,PI)
		if boss:
			foe.mouths = foe.frame.emitters(bank,foe.scale)
		if foe.laser > 0:
			var remaining = foe.laser
			foe.laser = maxf(0,remaining-dt)
			if foe.laser < Hit.BEAM_ACTIVE_TIME:
				var a = player.previous - Vector2(foe.beam_x,foe.previous.y)
				var b = player.pos - Vector2(foe.beam_x,foe.pos.y)
				var first = maxf(0.0,(remaining-Hit.BEAM_ACTIVE_TIME)/dt)
				var last = minf(1.0,remaining/dt)
				if Hit.beam_crossed(a.lerp(b,first),a.lerp(b,last)):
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
		if player.guard_time <= 0.0 and foe.hull.sweep(player.previous-foe.previous,player.pos-foe.pos,Hit.CORE) != Hit.MISS:
			player.hit(data.bosses.contact if boss else data.damage.contact)
