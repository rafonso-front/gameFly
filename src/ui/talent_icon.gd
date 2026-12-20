extends Node2D

var ink: Color
var stat: String
var active: bool

func _init(center: Vector2,attribute: String,color: Color,chosen: bool):
	position = center
	stat = attribute
	ink = color
	active = chosen

func _draw():
	if active:
		draw_circle(Vector2.ZERO,39,Color(ink,.19),true,-1,true)
		draw_arc(Vector2.ZERO,35,0,TAU,32,ink,2,true)
	draw_circle(Vector2.ZERO,30,Color("071220"),true,-1,true)
	draw_arc(Vector2.ZERO,29,0,TAU,32,ink,2.4,true)
	match stat:
		"power":
			_stroke([0,17,-2,2,-13,6,0,-18,13,6,2,2,0,17])
		"hp":
			_stroke([-14,0,14,0],7)
			_stroke([0,-14,0,14],7)
		"rate","speed":
			for j in [-7,5]:
				_stroke([-13,j+7,0,j-4,13,j+7])
			if stat == "rate":
				_stroke([0,-18,0,16],2)
		"guard":
			_stroke([0,-16,14,-10,11,6,0,17,-11,6,-14,-10,0,-16])
			_stroke([0,-9,0,8])
		"crit":
			draw_arc(Vector2.ZERO,12,0,TAU,24,ink,2,true)
			for i in range(4):
				var d = Vector2.RIGHT.rotated(i*PI*.5)
				draw_line(d*7,d*18,ink,3,true)
			draw_circle(Vector2.ZERO,3,ink)
		"aux":
			_stroke([-16,8,-11,-4,-6,8])
			_stroke([6,8,11,-4,16,8])
			_stroke([-6,-5,0,-16,6,-5])
		"cooldown":
			draw_arc(Vector2.ZERO,14,-.6,4.52,25,ink,3,true)
			_stroke([-7,-18,-2,-14,-7,-9])
			_stroke([0,-7,0,1,7,5])
		"burst":
			for j in range(8):
				var d = Vector2.UP.rotated(j*PI*.25)
				draw_line(d*6,d*(17 if j%2==0 else 13),ink,3,true)
			draw_circle(Vector2.ZERO,4,ink)

func _stroke(coords,weight=3.0):
	var points = PackedVector2Array()
	for i in range(0,coords.size(),2):
		points.append(Vector2(coords[i],coords[i+1]))
	draw_polyline(points,ink,weight,true)
