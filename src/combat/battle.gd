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
const Hit = preload("res://src/combat/hit_geometry.gd")
var pickups
var sight = Node2D.new()
var specials = preload("res://src/effects/specials.gd").new()
var kills = 0

func setup(data,profile,index,fleet_view,sound):
	audio = sound
	view = fleet_view
	player = preload("res://src/combat/player.gd").new(data,profile,shots)
	player.sound.connect(audio.play)
	player.special.connect(specials.ignite)
	encounter = preload("res://src/combat/encounter.gd").new(data,index,view,player,shots)
	encounter.defeated.connect(explode)
	pickups = preload("res://src/combat/pickups.gd").new(data.powerups)
	var ship = player.ship
	view.spawn(-1,ship.model,ship.body,ship.paint)
	for id in [-2,-3]:
		view.spawn(id,5,0,ship.paint)
	# Efeitos e disparos aliados, itens, projéteis hostis, núcleo e interface.
	pickups.z_index = 1
	sight.z_index = 3
	add_child(specials)
	add_child(pickups)
	add_child(shots)
	sight.draw.connect(_draw_sight)
	add_child(sight)
	queue_redraw()

func explode(p, r):
	kills += 1
	shots.blast(p,r*2.7,Color("ff9347"))
	audio.play("boom")
	if kills%int(pickups.config.kills_per_drop) == 0 and r < 100 and pickups.serial > 0:
		pickups.drop(p)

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
	specials.tick(dt)
	view.pose(-1,player.pos,1,player.bank)
	for side in [-1,1]:
		view.pose(-2 if side < 0 else -3,player.support_position(side),.31,player.bank)
	encounter.tick(dt)
	shots.advance(dt,encounter.foes,player,player.slow())
	if player.hp > 0:
		pickups.tick(dt,player,shots)
	queue_redraw()
	sight.queue_redraw()
	if player.hp <= 0 or encounter.complete:
		frozen = true
		finished.emit(encounter.complete,encounter.score)

func _draw():
	for foe in encounter.foes:
		if foe.age < 0:
			continue
		if foe.timer <= .38 and foe.hp > 0:
			_charge(foe)
		if foe.laser > 0:
			var start = Vector2(foe.beam_x,foe.pos.y)
			var end = Vector2(foe.beam_x,1560)
			draw_line(foe.pos,start,Color("ff8751"),3)
			draw_line(start,end,Color(1,.22,.07,.45),52)
			draw_line(start,end,Color("ff7237"),4 if foe.laser > Hit.BEAM_ACTIVE_TIME else Hit.BEAM_HALF_WIDTH*2)
			if foe.laser <= Hit.BEAM_ACTIVE_TIME:
				draw_line(start,end,Color.WHITE,16)
		var width = foe.radius*1.65
		var p = foe.pos+Vector2(-width*.5,-foe.radius-16)
		draw_rect(Rect2(p,Vector2(width,5)),Color("402433"))
		draw_rect(Rect2(p,Vector2(width*maxf(0,foe.hp/foe.max_hp),5)),Color("ff876f"))
	var pos = player.pos
	if player.guard_time > 0:
		draw_circle(pos,64,Color(.1,.55,1,.16))
		draw_arc(pos,65,0,TAU,64,Color.AQUAMARINE,3)

# A contração no emissor antecipa a saraivada, sem ocupar a rota de fuga.
func _charge(foe):
	var heat = clampf(1.0-foe.timer/.38,0,1)
	var radius = (23.0-heat*15.0)*foe.scale
	var color = Color(1.0,.62,.22,.35+.65*heat)
	var start = foe.age*5
	for offset in foe.mouths:
		var point = foe.pos+offset
		for i in range(3):
			draw_arc(point,radius,start,start+1.6,10,color,2,true)
			start += TAU/3.0
		draw_circle(point,(2.0+4.0*heat)*foe.scale,color,true,-1,true)

func _draw_sight():
	var pos = player.pos
	# O núcleo fica acima dos efeitos, incluindo o rastro de projéteis.
	var ink = Color("57faff") if player.guard_time > 0 else Color.WHITE
	sight.draw_circle(pos,Hit.CORE+2.5,Color("071124"),true,-1.0,true)
	sight.draw_circle(pos,Hit.CORE,ink,true,-1.0,true)
	for j in range(4):
		var angle = j*PI/2.0
		sight.draw_arc(pos,Hit.CORE+5.0,angle+0.29,angle+1.28,8,Color("59ffe8"),1.45,true)
