extends Node2D

# O especial deixa uma imagem residual no ponto atingido mesmo quando o
# inimigo é destruído no mesmo passo de física.
const LIFETIME = .44
var age = LIFETIME
var beams = []
var origin = Vector2.ZERO
var reach = 0.0
var plasma = false

func ignite(ability,point,foes):
	if ability != "Ruptura" and ability != "Pulso":
		return
	age = 0.0
	origin = point
	plasma = ability == "Pulso"
	beams.clear()
	reach = 0.0
	for foe in foes:
		if foe.pos.y < 0:
			continue
		beams.append(foe.pos)
		reach = maxf(reach,point.distance_to(foe.pos))

func tick(dt):
	if age < LIFETIME:
		age = minf(LIFETIME,age+dt)
		queue_redraw()

func _draw():
	if age >= LIFETIME:
		return
	var t = age/LIFETIME
	var fade = 1.0-t
	if plasma:
		var outer = maxf(460,reach)*(1.0-fade*fade)
		for j in range(3):
			var radius = maxf(2,outer-j*57)
			draw_arc(origin,radius,0,TAU,104,Color(.27,1,.54,.11*fade),35,true)
			draw_arc(origin,radius,0,TAU,104,Color(.65,1,.34,fade),6*fade+.6,true)
			for k in range(6):
				var angle = k*TAU/6+t*(1.4+j)
				draw_arc(origin,radius-1,angle,angle+.36,12,Color(.9,1,.88,fade),3,true)
		return
	for p in beams:
		var axis = origin.direction_to(p)
		var normal = axis.orthogonal()
		var start = origin+axis*24
		var length = origin.distance_to(p)
		draw_line(start,p,Color(.05,.51,1.0,.13*fade),34*fade+1,true)
		draw_line(start,p,Color(.16,.88,1.0,.65*fade),11*fade+1,true)
		draw_line(start,p,Color(1,1,1,fade),5*fade+.5,true)
		for side in [-1,1]:
			var points = PackedVector2Array()
			for i in range(17):
				var u = i/16.0
				var offset = sin(u*PI)*sin(u*length*.014-t*11)
				points.append(start.lerp(p,u)+normal*side*offset*12)
			draw_polyline(points,Color(.42,.93,1.0,fade),1.8,true)
