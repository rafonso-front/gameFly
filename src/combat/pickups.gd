extends Node2D

var config
var drops = []
var serial = 0
var time = 0.0
var feedback = ""
var notice = 0.0
var tint = Color.WHITE

func _init(settings):
	config = settings

func drop(point: Vector2):
	var item = config.items[serial%config.items.size()]
	serial += 1
	var start = point.clamp(Vector2(50,265),Vector2(670,1120))
	drops.append({"pos":start,"item":item,"remaining":config.life})
	feedback = item.name.to_upper()+"  ↓"
	tint = Color(item.color)
	notice = 2.0

func tick(dt,player,pool):
	time += dt
	notice = maxf(0,notice-dt)
	if serial == 0 and time >= config.first_at:
		drop(Vector2(player.pos.x,player.pos.y-config.lead))
	for i in range(drops.size()-1,-1,-1):
		var pickup = drops[i]
		pickup.remaining -= dt
		if config.life-pickup.remaining < config.reveal:
			continue
		if pickup.pos.distance_squared_to(player.pos) <= config.magnet*config.magnet:
			pickup.pos = pickup.pos.move_toward(player.pos,dt*710)
		else:
			pickup.pos.y = minf(1190,pickup.pos.y+dt*config.fall_speed)
		if pickup.pos.distance_squared_to(player.pos) <= 42*42:
			player.collect(pickup.item)
			tint = Color(pickup.item.color)
			feedback = pickup.item.name.to_upper()+"  +"
			notice = 1.0
			pool.blast(pickup.pos,86,tint)
			drops.remove_at(i)
		elif pickup.remaining <= 0:
			drops.remove_at(i)
	queue_redraw()

func _draw():
	for pickup in drops:
		var c = Color(pickup.item.color)
		var p = pickup.pos
		var intro = maxf(0.0,1.0-(config.life-pickup.remaining)/config.reveal)
		var r = 34.0+sin(time*6)*3+intro*32
		draw_circle(p,r+10,Color(c,0.14))
		draw_circle(p,30,Color("061525"))
		draw_arc(p,30,0,TAU,40,c,3,true)
		draw_arc(p,r+4,time*3,time*3+TAU*pickup.remaining/config.life,42,c,2,true)
		match pickup.item.stat:
			"rapid": draw_colored_polygon(PackedVector2Array([p+Vector2(-1,-18),p+Vector2(-13,3),p+Vector2(0,3),p+Vector2(-3,19),p+Vector2(14,-4),p+Vector2(3,-4),p+Vector2(9,-18)]),c)
			"shield": draw_polyline(PackedVector2Array([p+Vector2(0,-16),p+Vector2(14,-10),p+Vector2(11,7),p+Vector2(0,17),p+Vector2(-11,7),p+Vector2(-14,-10),p+Vector2(0,-16)]),c,4,true)
			"heal":
				draw_line(p-Vector2(14,0),p+Vector2(14,0),c,8)
				draw_line(p-Vector2(0,14),p+Vector2(0,14),c,8)
			"damage":
				for y in [-12,0,12]:
					draw_polyline(PackedVector2Array([p+Vector2(-12,y+5),p+Vector2(0,y-3),p+Vector2(12,y+5)]),c,4,true)
