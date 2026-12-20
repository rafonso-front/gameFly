extends Node2D

const LIMIT = 640
class Shot:
	var pos:Vector2
	var velocity:Vector2
	var damage:float
	var ally:bool
	var color:Color
	var guided:bool

var slots = []
var used = 0
var sparks = []
var flash = 0.0

func _init():
	for i in range(LIMIT):
		slots.append(Shot.new())

func emit_shot(p,v,d,ally,tint,guided=false):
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

func recycle(index):
	used -= 1
	var old = slots[index]
	slots[index] = slots[used]
	slots[used] = old

func blast(p, radius, color):
	if sparks.size() < 60:
		sparks.append({"pos":p,"r":radius,"color":color,"t":0.0})

func advance(dt, foes, player, slow):
	flash = maxf(0,flash-dt)
	for i in range(sparks.size()-1,-1,-1):
		sparks[i].t += dt*2.7
		if sparks[i].t >= 1:
			sparks.remove_at(i)
	for i in range(used-1,-1,-1):
		var shot = slots[i]
		var start = shot.pos
		if shot.guided and not foes.is_empty():
			var aim = start.direction_to(foes[0].pos)
			shot.velocity = shot.velocity.lerp(aim*970.0,minf(dt*8,1))
		shot.pos += shot.velocity*dt*(1.0 if shot.ally else slow)
		if not Rect2(-48,-65,816,1670).has_point(shot.pos):
			recycle(i)
			continue
		if shot.ally:
			for foe in foes:
				if foe.hp > 0 and intersects(foe.pos,foe.radius,start,shot.pos):
					foe.hp -= shot.damage
					blast(shot.pos,12,shot.color)
					recycle(i)
					break
		elif intersects(player.pos,18,start,shot.pos):
			player.hit(shot.damage)
			recycle(i)
	queue_redraw()

func intersects(point:Vector2, radius:float, start:Vector2, finish:Vector2):
	var closest = Geometry2D.get_closest_point_to_segment(point,start,finish)
	return closest.distance_squared_to(point) <= radius*radius

func purge():
	for i in range(used-1,-1,-1):
		if not slots[i].ally:
			recycle(i)
	flash = .28

func _draw():
	for i in range(used):
		var s = slots[i]
		var end = s.pos-s.velocity.normalized()*(31 if s.ally else 12)
		var c = s.color
		draw_line(s.pos,end,Color(c,.17),19)
		draw_line(s.pos,end,c,7 if s.ally else 11)
		draw_line(s.pos,end,Color.WHITE if s.ally else Color("ffdf73"),3)
		if not s.ally:
			draw_circle(s.pos,6,c)
			draw_circle(s.pos,3,Color("fff1a7"))
	for a in sparks:
		var r = a.r*a.t
		var tint = Color(a.color,1.0-a.t)
		draw_circle(a.pos,r*.7,Color(tint,tint.a*.36))
		draw_arc(a.pos,r,0,TAU,24,tint,2)
		for j in range(9):
			var d = Vector2.RIGHT.rotated(j*2.79)
			draw_line(a.pos+d*r,a.pos+d*r*(1.3+.3*sin(j)),tint,2)
	if flash > 0:
		draw_rect(Rect2(0,0,720,1560),Color(.25,.85,1,flash))
