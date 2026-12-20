extends Node2D

const Instances = preload("res://src/effects/instances.gd")
const Bolt = preload("res://src/effects/bolt.gdshader")
const Light = preload("res://src/effects/light.gdshader")
const Frame = preload("res://src/core/airframe.gd")
const Style = preload("res://src/combat/shot_style.gd")
const CAPACITY = 384

class Spark:
	var pos: Vector2
	var velocity: Vector2
	var color: Color
	var width: float
	var length: float
	var life: float
	var age: float
	var ring: bool

var motes: Array[Spark] = []
var used = 0
var serial = 0
var lights = Instances.new(Light,CAPACITY+4)
var allies
var threats

func _init(limit: int):
	allies = Instances.new(Bolt,limit)
	threats = Instances.new(Bolt,limit)
	for i in range(CAPACITY):
		motes.append(Spark.new())
	add_child(lights)
	add_child(allies)
	add_child(threats)

func spark(p: Vector2, v: Vector2, tint: Color, size: Vector2, life: float, ring=false):
	if used == CAPACITY:
		return
	var item = motes[used]
	used += 1
	item.pos = p
	item.velocity = v
	item.color = tint
	item.width = size.x
	item.length = size.y
	item.life = life
	item.age = 0.0
	item.ring = ring

func muzzle(p: Vector2, tint: Color):
	spark(p,Vector2.ZERO,tint,Vector2(45,28),0.085)
	spark(p,Vector2.UP,tint,Vector2(10,66),0.065)

func blast(p: Vector2, radius: float, tint: Color):
	var extent = minf(radius,215.0)
	var burst = clampf(extent,22,92)
	spark(p,Vector2.ZERO,tint,Vector2.ONE*burst*1.9,0.16)
	spark(p,Vector2.ZERO,tint,Vector2.ONE*extent*2.35,0.18+extent*0.0015,true)
	serial += 1
	for j in range(5+mini(16,int(extent*0.16))):
		var dir = Vector2.RIGHT.rotated(j*2.4+serial*0.86)
		var variation = 0.5+0.5*sin(j*12.7+serial)
		var speed = 105.0+burst*(1.9+variation*3.2)
		spark(p,dir*speed,tint.lightened(variation*0.35),Vector2(5,13+burst*0.23),0.12+variation*0.24)

func draw_frame(dt: float, slots: Array, count: int, pilot):
	var plasma = pilot.ship.id == "v02"
	var exhaust = Color("38e069") if plasma else Color("1baeff")
	var afterburner = Color("c9ff5b") if plasma else Color("51fbff")
	for side in [-1,1]:
		var start = pilot.pos + Frame.exhaust(int(pilot.ship.body),side,pilot.bank)
		var phase = pilot.flight_time*39.0+side
		var length = 57.0+6.0*sin(phase)+13.0*absf(pilot.bank)
		lights.put(start+Vector2.DOWN*length*0.5,Vector2.UP,28,length,exhaust,Color(2,1.0,phase,0))
		lights.put(start,Vector2.UP,40,25,afterburner,Color(0,0.85,0,0))
	for i in range(count):
		var shot = slots[i]
		var shape: Vector3 = Style.SHAPES[shot.kind]
		var axis: Vector2 = shot.velocity.normalized()
		var center = shot.pos-axis*((shape.y-shape.x)*0.5)
		var layer = allies if shot.ally else threats
		layer.put(center,axis,shape.x,shape.y,shot.color,Color(shot.kind,shot.age,shape.z/shape.x,shape.y/shape.x))
		if shot.ally and shot.age >= shot.next_spark and used < CAPACITY-80:
			shot.next_spark += 0.035 if shot.kind == Style.Kind.ROCKET else 0.079
			var drift = axis.orthogonal()*sin(shot.age*48.0+i*1.87)
			spark(shot.pos-axis*12,drift*93.0-axis*40,shot.color,Vector2(4,11),0.135)
	_advance_sparks(dt)
	allies.flush()
	threats.flush()
	lights.flush()

func _advance_sparks(dt: float):
	for i in range(used-1,-1,-1):
		var m = motes[i]
		m.age += dt
		if m.age >= m.life:
			used -= 1
			motes[i] = motes[used]
			motes[used] = m
			continue
		var fade = 1.0-m.age/m.life
		m.pos += m.velocity*dt
		m.velocity *= maxf(0.0,1.0-3.0*dt)
		var axis = m.velocity.normalized() if not m.velocity.is_zero_approx() else Vector2.UP
		var scale_factor = 1.0-fade*fade if m.ring else 0.46+0.54*fade
		lights.put(m.pos,axis,m.width*scale_factor,m.length*scale_factor,m.color,Color(1.0 if m.ring else 0.0,fade,0,0))
