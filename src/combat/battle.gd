extends Node2D

signal finished(victory, score)
var shots = preload("res://src/combat/projectiles.gd").new()
var player
var encounter
var view
var frozen = false
var finger = -1
var elapsed = 0.0
var audio
var bonus = []
var kills = 0

func setup(data,profile,index,fleet_view,sound):
	audio = sound
	view = fleet_view
	player = preload("res://src/combat/player.gd").new(data,profile,shots)
	player.sound.connect(audio.play)
	encounter = preload("res://src/combat/encounter.gd").new(data,index,view,player,shots)
	encounter.defeated.connect(explode)
	var ship = player.ship
	view.spawn(-1,ship.model,ship.body,ship.paint)
	for id in [-2,-3]:
		view.spawn(id,5,0,ship.paint)
	add_child(shots)

func explode(p, r):
	kills += 1
	shots.blast(p,r*2.7,Color("ff9347"))
	audio.play("boom")
	if kills%4 == 0 and r < 100:
		bonus.append(p)

func pause(value):
	frozen = value
	finger = -1
	player.aim = player.pos

func _unhandled_input(event):
	if frozen:
		return
	if event is InputEventScreenTouch:
		if event.pressed and finger < 0:
			finger = event.index
		elif not event.pressed and event.index == finger:
			finger = -1
	elif event is InputEventScreenDrag and event.index == finger:
		player.aim += event.relative*1.35
	elif event is InputEventMouseMotion and event.device != -1 and (event.button_mask & MOUSE_BUTTON_MASK_LEFT):
		player.aim += event.relative*1.35
	elif event.is_action_pressed("ui_accept"):
		player.activate(encounter.foes)

func _physics_process(dt):
	if frozen:
		return
	elapsed += dt
	player.aim += Input.get_vector("ui_left","ui_right","ui_up","ui_down")*920*dt
	player.tick(dt)
	view.pose(-1,player.pos,1,player.bank)
	for side in [-1,1]:
		view.pose(-2 if side < 0 else -3,player.pos+Vector2(62*side,13+6*sin(elapsed*5)),.31,player.bank)
	encounter.tick(dt)
	shots.advance(dt,encounter.foes,player,player.slow())
	for i in range(bonus.size()-1,-1,-1):
		bonus[i].y += dt*236
		if bonus[i].distance_to(player.pos) < 70:
			player.hp = minf(player.max_hp,player.hp+25)
			shots.blast(player.pos,92,Color.AQUAMARINE)
			bonus.remove_at(i)
		elif bonus[i].y > 1560:
			bonus.remove_at(i)
	queue_redraw()
	if player.hp <= 0 or encounter.complete:
		frozen = true
		finished.emit(encounter.complete,encounter.score)

func _draw():
	for foe in encounter.foes:
		if foe.laser > 0:
			var start = Vector2(foe.beam_x,foe.pos.y)
			var end = Vector2(foe.beam_x,1560)
			draw_line(foe.pos,start,Color("ff8751"),3)
			draw_line(start,end,Color(1,.22,.07,.45),52)
			draw_line(start,end,Color("ff7237"),4 if foe.laser > .55 else 36)
			if foe.laser <= .55:
				draw_line(start,end,Color.WHITE,16)
		var width = foe.radius*1.65
		var p = foe.pos+Vector2(-width*.5,-foe.radius-16)
		draw_rect(Rect2(p,Vector2(width,5)),Color("402433"))
		draw_rect(Rect2(p,Vector2(width*maxf(0,foe.hp/foe.max_hp),5)),Color("ff876f"))
	for p in bonus:
		draw_circle(p,21,Color("133546"))
		draw_arc(p,22,0,TAU,24,Color.AQUAMARINE,3)
		draw_line(p-Vector2(12,0),p+Vector2(12,0),Color.AQUAMARINE,6)
		draw_line(p-Vector2(0,12),p+Vector2(0,12),Color.AQUAMARINE,6)
	var pos = player.pos
	for side in [-1,1]:
		var origin = pos+Vector2(side*(17+2*player.ship.body),39)
		var end = origin+Vector2(0,43+9*sin(elapsed*34))
		draw_line(origin,end,Color(.12,.72,1,.28),16)
		draw_line(origin,end,Color("3bcfff"),6)
		draw_line(origin,origin.lerp(end,.66),Color.WHITE,3)
	if player.guard_time > 0:
		draw_circle(pos,64,Color(.1,.55,1,.16))
		draw_arc(pos,65,0,TAU,64,Color.AQUAMARINE,3)
	if player.beam > 0:
		for foe in encounter.foes:
			draw_line(pos,foe.pos,Color(.35,.76,1,.4),38)
			draw_line(pos,foe.pos,Color.WHITE,9)
	draw_circle(pos,5,Color.WHITE)
