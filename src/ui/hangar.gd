extends RefCounted

const Card = preload("res://src/ui/ship_card.gd")
const PAGE_SIZE = 6
const Instances = preload("res://src/effects/instances.gd")
const EngineGlow = preload("res://src/effects/engine_glow.gd")
const Light = preload("res://src/effects/light.gdshader")
var lights
var page = 0
var category = 0
var selection = []
var cards = {}
var in_detail = false
signal mission(index)
signal change_sound
signal open_credits
var ui
var data
var profile
var view
var index = 0

func _init(hud,db,pilot,models):
	ui = hud
	data = db
	profile = pilot
	view = models

func change_filter(which):
	category = which
	show_grid(0)

func show_grid(number):
	ui.clear()
	view.clear()
	cards.clear()
	in_detail = false
	selection.clear()
	var s = profile.state
	for i in range(data.fleet.size()):
		var ship = data.fleet[i]
		if category == 1 and not s.owned.has(ship.id):
			continue
		if category == 2 and data.unlock_stage(ship) < 0:
			continue
		selection.append(i)
	var total = maxi(1,ceili(selection.size()/float(PAGE_SIZE)))
	page = clampi(number,0,total-1)
	ui.label("HANGAR",30,99,290,74,45,ui.TEXT,0)
	ui.label("%d CR" % int(s.credits),280,110,195,52,24,ui.GOLD,2)
	ui.button("Som "+("on" if s.sound else "off"),change_sound.emit,493,103,127,69,false,true,21)
	ui.button("i",open_credits.emit,632,103,62,69)
	for j in range(3):
		var tab = ["Todas · %d" % data.fleet.size(),"Minhas · %d" % s.owned.size(),"Da campanha"][j]
		ui.button(tab,change_filter.bind(j),26+j*226,195,216,74,category == j,true,22)
	for j in range(PAGE_SIZE):
		var slot = page*PAGE_SIZE+j
		if slot >= selection.size():
			break
		_card(selection[slot],26+346*(j%2),291+301*floori(j/2.0))
	ui.button("‹",show_grid.bind(page-1),26,1206,127,84,false,page>0,42)
	ui.label("Página  %d  /  %d" % [page+1,total],159,1205,402,84,25)
	ui.button("›",show_grid.bind(page+1),567,1206,127,84,false,page+1<total,42)
	ui.label("Em uso   ·   "+data.fleet[int(s.ship)].name,26,1302,668,46,22,ui.ICE)
	ui.nav("hangar")
	_start_preview()

func _card(i,x,y):
	var ship = data.fleet[i]
	var rarity = data.rarities[int(ship.rarity)]
	var owned = profile.state.owned.has(ship.id)
	var current = i == int(profile.state.ship)
	var unlock = data.unlock_stage(ship)
	var color = Color(rarity.color)
	var edge = ui.ICE if current else Color(color,.46)
	var base = Color("06162af7").lerp(Color(color,.96),.07 if current else .025)
	var rect = ui.style(base,edge)
	var origin = Vector2(x,y)
	ui.underlay.add_child(Card.new(origin,edge,current,rect))
	cards[i] = origin+Card.CENTER
	view.spawn(i,ship.model,ship.body,ship.paint)
	ui.label(ship.name,x+16,y+7,187,42,23,ui.TEXT,0)
	ui.label(rarity.name,x+201,y+7,105,42,17,color,2)
	var status = "%d CR" % int(ship.price)
	if current:
		status = "EQUIPADA"
	elif owned:
		status = "Disponível"
	elif unlock >= 0:
		status = "Vença o setor %02d" % (unlock+1)
	ui.label(status,x+15,y+236,292,46,20,ui.ICE if current else (ui.MUTED if owned else ui.GOLD))
	ui.hotspot(show_ship.bind(i),x,y,Card.WIDTH,Card.HEIGHT,ship.name+" · "+status)

func back_to_grid():
	var slot = selection.find(index)
	show_grid(floori(slot/float(PAGE_SIZE)) if slot >= 0 else page)

func show_ship(i):
	in_detail = true
	cards.clear()
	index = i
	ui.clear()
	view.clear()
	var s = profile.state
	var ship = data.fleet[index]
	var rarity = data.rarities[int(ship.rarity)]
	var equipped = index == int(s.ship)
	var owned = s.owned.has(ship.id)
	var rank = int(s.owned.get(ship.id,0))
	view.spawn(-1,ship.model,ship.body,ship.paint)
	var slot = selection.find(index)
	ui.button("‹  Hangar",back_to_grid,34,108,193,78)
	ui.label("%d CR" % int(s.credits),369,112,315,59,26,ui.GOLD,2)
	ui.label("VANTARIS     /     %02d   DE   %02d" % [index+1,data.fleet.size()],30,210,660,50,21,ui.MUTED)
	ui.label(ship.name.to_upper(),18,263,684,80,54)
	ui.label(rarity.name.to_upper()+"    •    "+ship.role.to_upper(),24,345,672,46,23,Color(rarity.color))
	if selection.size() > 1:
		for side in [-1,1]:
			var next = selection[posmod(slot+side,selection.size())]
			ui.button("‹" if side < 0 else "›",show_ship.bind(next),18 if side < 0 else 616,564,86,113,false,true,54)
	ui.panel(34,891,652,218,Color("08182bd9"))
	ui.panel(34,891,652,3,Color(rarity.color))
	for j in range(3):
		var x = 35+j*216
		ui.label(["CASCO","VELOCIDADE","MELHORIA"][j],x,915,215,34,19,ui.MUTED)
		ui.label([str(int(ship.hp)),str(int(ship.speed)),str(rank)+" / 5"][j],x,950,215,46,31)
	ui.label(ship.weapon,48,1009,286,47,26,ui.ICE)
	ui.label("Especial  ·  "+ship.ability,42,1055,304,40,20,ui.MUTED)
	ui.button("Apoio   ·   "+profile.support_for(ship)+"   ›",cycle_support,354,1010,313,84,false,equipped,22)
	var unlock = data.unlock_stage(ship)
	ui.nav("hangar")
	ui.label("Toque no apoio para alternar" if equipped else "Equipe a nave para alterar o apoio",30,1260,660,68,23,ui.MUTED)
	if equipped:
		var price = profile.cost(ship)
		var title = "MELHORIA MÁXIMA" if rank >= 5 else "MELHORAR     /     %d CR" % price
		ui.button(title,upgrade,34,1134,652,84,false,rank < 5 and s.credits >= price)
	elif not owned and unlock >= 0:
		ui.button("Vença o setor %02d    ·    %s" % [unlock+1,data.campaign[unlock].name],mission.emit.bind(unlock),34,1134,652,84,true,true,22)
	else:
		var title = "EQUIPAR" if owned else "ADQUIRIR     /     %d CR" % int(ship.price)
		ui.button(title,equip,34,1134,652,84,true,owned or s.credits >= ship.price)
	_start_preview()

func _start_preview():
	lights = Instances.new(Light,PAGE_SIZE*4)
	ui.underlay.add_child(lights)
	animate(0.0)

func cycle_support():
	profile.cycle_support()
	show_ship(index)

func equip():
	profile.equip(index)
	show_ship(index)

func upgrade():
	profile.upgrade()
	show_ship(index)

func animate(t):
	for i in cards:
		var phase = t*1.35+i*1.72
		var point = cards[i]+Vector2(0,4.0*sin(phase))
		_pose(i,data.fleet[i],point,1.39,.33*sin(phase*.82),.12*sin(phase*.57),t)
	if view.models.has(-1):
		_pose(-1,data.fleet[index],Vector2(360,635+9*sin(t*1.6)),3.66,.35*sin(t),.13*sin(t*.71),t)
	lights.flush()

func _pose(id,ship,point,factor,bank,turn,t):
	view.pose(id,point,factor,bank,turn)
	EngineGlow.draw(lights,ship,point,factor,bank,turn,t,.34)
