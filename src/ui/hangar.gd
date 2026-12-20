extends RefCounted

signal open_campaign
signal open_pilot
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

func show_ship(i):
	index = posmod(i,data.fleet.size())
	ui.clear()
	view.clear()
	var s = profile.state
	var ship = data.fleet[index]
	var rarity = data.rarities[int(ship.rarity)]
	var equipped = index == int(s.ship)
	var owned = s.owned.has(ship.id)
	var rank = int(s.owned.get(ship.id,0))
	view.spawn(-1,ship.model,ship.body,ship.paint)
	ui.label("V A N T A R I S",30,108,430,68,46,ui.TEXT,0)
	ui.label("%d CR" % int(s.credits),410,112,185,59,26,ui.GOLD,2)
	ui.button("i",open_credits.emit,616,108,68,66,false,true,26)
	ui.panel(34,190,650,2,Color("456885"))
	ui.label("HANGAR     /     %02d   DE   %02d" % [index+1,data.fleet.size()],30,210,660,50,21,ui.MUTED)
	ui.label(ship.name.to_upper(),18,263,684,80,54)
	ui.label(rarity.name.to_upper()+"    •    "+ship.role.to_upper(),24,345,672,46,23,Color(rarity.color))
	ui.button("‹",show_ship.bind(index-1),18,564,86,113,false,true,54)
	ui.button("›",show_ship.bind(index+1),616,564,86,113,false,true,54)
	ui.panel(34,891,652,218,Color("08182bd9"))
	ui.panel(34,891,652,3,Color(rarity.color))
	for j in range(3):
		var x = 35+j*216
		ui.label(["CASCO","VELOCIDADE","MELHORIA"][j],x,915,215,34,19,ui.MUTED)
		ui.label([str(int(ship.hp)),str(int(ship.speed)),str(rank)+" / 5"][j],x,950,215,46,31)
	ui.label(ship.weapon,48,1009,286,47,26,ui.ICE)
	ui.label("Especial  ·  "+ship.ability,42,1055,304,40,20,ui.MUTED)
	ui.button("Apoio   ·   "+profile.support_for(ship)+"   ›",cycle_support,354,1010,313,84,false,equipped,22)
	ui.button("CAMPANHA    ›",open_campaign.emit,34,1248,652,103,true,true,31)
	ui.button("PILOTO    +%d" % profile.points(),open_pilot.emit,34,1375,399,86)
	ui.button("SOM  "+("ON" if s.sound else "OFF"),change_sound.emit,453,1375,233,86)
	if equipped:
		var price = profile.cost(ship)
		var title = "MELHORIA MÁXIMA" if rank >= 5 else "MELHORAR     /     %d CR" % price
		ui.button(title,upgrade,34,1134,652,84,false,rank < 5 and s.credits >= price)
	else:
		var title = "EQUIPAR" if owned else "ADQUIRIR     /     %d CR" % int(ship.price)
		ui.button(title,equip,34,1134,652,84,false,owned or s.credits >= ship.price)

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
	if view.models.has(-1):
		view.pose(-1,Vector2(360,640+9*sin(t*1.6)),3.66,.35*sin(t),.13*sin(t*.71))
