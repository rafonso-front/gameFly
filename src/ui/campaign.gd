extends RefCounted

const Alien = preload("res://src/core/alien_frame.gd")
signal launch(index)
var ui
var data
var profile
var view
var selected = 0

func _init(hud,db,pilot,models):
	ui = hud
	data = db
	profile = pilot
	view = models

func show_map(index):
	selected = index
	ui.clear()
	view.clear()
	var s = profile.state
	ui.label("CAMPANHA",30,99,410,73,42,ui.TEXT,0)
	ui.label("%d / %d setores" % [s.cleared,data.campaign.size()],424,108,264,60,24,ui.GOLD,2)
	ui.label("Nave   ·   "+data.fleet[int(s.ship)].name,32,175,655,49,24,ui.ICE,0)
	ui.bar(32,233,656,s.cleared/float(data.campaign.size()),ui.ICE)
	var route = Node2D.new()
	route.draw.connect(_route.bind(route))
	ui.underlay.add_child(route)
	for i in range(data.campaign.size()):
		_marker(i)
	_mission()
	ui.nav("map")

func _point(i):
	return Vector2(135+70*sin(i*1.27),317+i*112)

func _route(layer):
	for i in range(1,data.campaign.size()):
		var a = _point(i-1)
		var b = _point(i)
		var color = ui.ICE if i <= profile.state.stage else ui.MUTED
		layer.draw_line(a,b,Color(color,.20),7,true)
		for j in range(2,10):
			layer.draw_circle(a.lerp(b,j*.09),2.6,color)
	for i in range(data.campaign.size()):
		var center = _point(i)
		var tint = Color(data.campaign[i].sky).lightened(.35)
		if i > profile.state.stage:
			tint = Color("65708e")
		if i == selected:
			layer.draw_circle(center,52,Color(tint,.21))
			layer.draw_arc(center,46,0,TAU,64,ui.ICE,3,true)
		layer.draw_circle(center,37,ui.INK,true,-1,true)
		layer.draw_arc(center,36,0,TAU,64,tint,3,true)
		layer.draw_arc(center,31,PI,PI*1.75,22,Color(tint,.6),3,true)

func _marker(i):
	var sector = data.campaign[i]
	var p = _point(i)
	var status = "Bloqueado"
	if i < profile.state.cleared:
		status = "Concluído   ·   %07d pts" % int(profile.state.best.get(str(i),0))
	elif i <= profile.state.stage:
		status = "Disponível"
	if i == selected:
		ui.panel(266,p.y-45,420,90,Color("082538df"))
		ui.panel(266,p.y-45,4,90,ui.ICE)
	ui.label("%02d" % (i+1),p.x-34,p.y-30,68,60,24)
	ui.label(sector.name,286,p.y-41,394,45,26,ui.ICE if i == selected else ui.TEXT,0)
	ui.label(status,286,p.y+4,394,36,20,ui.MUTED,0)
	ui.hotspot(show_map.bind(i),23,p.y-50,674,100,sector.name+" · "+status)

func _mission():
	var sector = data.campaign[selected]
	var available = selected <= profile.state.stage
	var reward = data.fleet[data.reward_index(selected)]
	var owned = profile.state.owned.has(reward.id)
	var title = "REPETIR SETOR" if selected < profile.state.cleared else "INICIAR MISSÃO"
	var kind = Alien.PAINT.size()+selected
	var boss = Alien.new(kind,0)
	view.spawn(-4,boss.model,boss.body,boss.paint,boss)
	animate(0.0)
	var panel = ColorRect.new()
	panel.position = Vector2(26,951)
	panel.size = Vector2(668,276)
	panel.color = Color("071829f5")
	panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	ui.underlay.add_child(panel)
	ui.panel(26,951,668,3,Color(sector.sky).lightened(.3))
	ui.label("CHEFE   /   "+sector.boss.to_upper(),46,969,397,56,28,ui.TEXT,0)
	ui.label("%d ondas    ·    Recorde %07d" % [sector.sizes.size(),int(profile.state.best.get(str(selected),0))],46,1032,407,46,21,ui.MUTED,0)
	ui.label("NAVE OBTIDA" if owned else "RECOMPENSA POR VITÓRIA",46,1101,410,36,18,ui.GOLD,0)
	ui.label(reward.name,46,1135,393,65,35,ui.ICE,0)
	if not available:
		title = "Vença o setor %02d para liberar" % selected
	ui.button(title,launch.emit.bind(selected),26,1250,668,94,true,available,26)

func animate(t):
	view.pose(-4,Vector2(552,1088+5*sin(t)),1.78,.22*sin(t*1.3),PI+.07*cos(t))
