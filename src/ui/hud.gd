extends RefCounted

var ui
var health
var score
var ability
var title
var fight
var guide

func _init(hud,combat,pause_action):
	ui = hud
	fight = combat
	ui.panel(24,105,566,103,Color("031323bc"))
	score = ui.label("",42,113,224,45,26,ui.TEXT,0)
	title = ui.label("",230,113,340,45,23,ui.GOLD,2)
	health = ui.bar(42,172,522,1,ui.ICE)
	ui.button("Ⅱ",pause_action,600,108,94,94)
	ability = ui.button("",special,395,1376,296,88,true)
	guide = ui.label("Arraste para pilotar",20,1385,345,65,24,ui.MUTED)
	update()

func special():
	fight.player.activate(fight.encounter.foes)

func update():
	var pilot = fight.player
	var wave = fight.encounter
	health.size.x = 522*pilot.hp/pilot.max_hp
	health.color = ui.ICE if pilot.hp > pilot.max_hp*.3 else Color.CORAL
	score.text = "%07d" % wave.score
	title.text = wave.sector.boss if wave.wave > wave.plan.size() else "ONDA  %d / %d" % [maxi(1,wave.wave),wave.plan.size()]
	ability.disabled = pilot.cooldown > 0 or wave.foes.is_empty()
	ability.text = "%d s" % ceili(pilot.cooldown) if pilot.cooldown > 0 else pilot.ship.ability.to_upper()
	var drops = fight.pickups
	guide.visible = true
	guide.add_theme_color_override("font_color",ui.ICE)
	if drops.notice > 0:
		guide.text = drops.feedback
		guide.add_theme_color_override("font_color",drops.tint)
	elif pilot.boost_time > 0:
		guide.text = "%s  ·  %d s" % [pilot.boost.name,ceili(pilot.boost_time)]
	elif pilot.guard_time > 0.68:
		guide.text = "Escudo  ·  %d s" % ceili(pilot.guard_time)
	else:
		guide.text = "Arraste para pilotar"
		guide.visible = fight.elapsed < 6
