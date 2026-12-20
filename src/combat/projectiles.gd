extends Node2D

const LIMIT = 640
const Hit = preload("res://src/combat/hit_geometry.gd")
const Style = preload("res://src/combat/shot_style.gd")
const Barrage = preload("res://src/effects/barrage.gd")
const BOUNDS = Rect2(-72,-180,864,1810)

class Shot:
	var pos: Vector2
	var velocity: Vector2
	var damage: float
	var ally: bool
	var color: Color
	var guided: bool
	var kind: int
	var age: float
	var next_spark: float
	var radius: float

var slots: Array[Shot] = []
var used = 0
var effects = Barrage.new(LIMIT)

func _init():
	for i in range(LIMIT):
		slots.append(Shot.new())
	add_child(effects)

func emit_shot(p,v,d,ally,tint,guided=false,kind=Style.Kind.HOSTILE):
	if used >= LIMIT:
		return
	var shot = slots[used]
	used += 1
	shot.pos = p
	shot.velocity = v
	shot.damage = d
	shot.ally = ally
	shot.color = tint
	shot.guided = guided
	shot.kind = kind
	shot.age = 0.0
	shot.next_spark = 0.04
	shot.radius = Style.SHAPES[kind].z
	if ally:
		effects.muzzle(p,tint)

func recycle(index):
	used -= 1
	var old = slots[index]
	slots[index] = slots[used]
	slots[used] = old

func blast(p, radius, color):
	effects.blast(p,radius,color)

func advance(dt, foes, player, slow):
	for i in range(used-1,-1,-1):
		var shot = slots[i]
		var start = shot.pos
		if shot.guided:
			_steer(shot,foes,dt)
		shot.pos += shot.velocity*dt*(1.0 if shot.ally else slow)
		var collided = _strike(shot,start,foes) if shot.ally else _incoming(shot,start,player)
		if collided or not BOUNDS.has_point(shot.pos):
			recycle(i)
		else:
			shot.age += dt
	effects.draw_frame(dt,slots,used,player)

func _steer(shot: Shot,foes,dt):
	var best = INF
	var target = null
	for foe in foes:
		if foe.hp <= 0 or foe.pos.y < 0:
			continue
		var distance = shot.pos.distance_squared_to(foe.pos)
		if distance < best:
			best = distance
			target = foe
	if target != null:
		var aim = shot.pos.direction_to(target.pos)
		shot.velocity = shot.velocity.lerp(aim*970.0,minf(dt*8,1))

func _strike(shot: Shot, start: Vector2, foes) -> bool:
	var closest = Hit.MISS
	var target = null
	for foe in foes:
		if foe.hp <= 0 or foe.pos.y < 0:
			continue
		var old = foe.pos if shot.age == 0.0 else foe.previous
		var t = foe.hull.sweep(start-old,shot.pos-foe.pos,shot.radius)
		if t < closest:
			target = foe
			closest = t
	if target == null:
		return false
	target.hp -= shot.damage
	blast(start.lerp(shot.pos,closest),shot.radius*3.8,shot.color)
	return true

func _incoming(shot: Shot, start: Vector2, player) -> bool:
	var origin = player.pos if shot.age == 0.0 else player.previous
	var offset = start-origin
	var delta = shot.pos-player.pos-offset
	var t = Hit.enter(offset,delta,Hit.CORE+shot.radius)
	if t == Hit.MISS:
		return false
	player.hit(shot.damage)
	return true

func purge():
	for i in range(used-1,-1,-1):
		if not slots[i].ally:
			recycle(i)
