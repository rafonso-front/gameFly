extends Node

const Catalog = preload("res://src/core/catalog.gd")
const Profile = preload("res://src/core/profile.gd")
const Battle = preload("res://src/combat/battle.gd")
const Hud = preload("res://src/ui/hud.gd")
var data = Catalog.new()
var profile = Profile.new(data)
var audio = preload("res://src/effects/audio.gd").new()
var orbit = preload("res://src/effects/orbit.gd").new()
var view = preload("res://src/effects/fleet_view.gd").new()
var ui = preload("res://src/ui/console.gd").new()
var hangar = preload("res://src/ui/hangar.gd").new(ui,data,profile,view)
var pilot = preload("res://src/ui/pilot.gd").new(ui,profile)
var campaign = preload("res://src/ui/campaign.gd").new(ui,data,profile,view)
var stage = 0
var battle
var hud
var time = 0.0
var page = ""

func _ready():
	add_child(audio)
	audio.enabled = profile.state.sound
	add_child(orbit)
	add_child(ui.underlay)
	add_child(view)
	ui.audio = audio
	add_child(ui)
	ui.navigate.connect(navigate)
	campaign.launch.connect(launch_stage)
	hangar.mission.connect(inspect_sector)
	hangar.change_sound.connect(toggle_sound)
	hangar.open_credits.connect(credits)
	stage = int(profile.state.stage)
	home()

func switch(next):
	page = next
	orbit.set_process(true)
	ui.clear()
	view.clear()
	hud = null
	if battle:
		battle.queue_free()
		battle = null
	orbit.traveling = next == "battle"
	orbit.set_stage(stage,data.campaign[stage])

func navigate(next):
	match next:
		"hangar": home()
		"map": map()
		"tree": tree()

func home():
	switch("hangar")
	hangar.show_grid(hangar.page)

func _process(dt):
	time += dt
	if page == "hangar":
		hangar.animate(time)
	elif page == "map":
		campaign.animate(time)
	if hud:
		hud.update()

func toggle_sound():
	audio.enabled = not audio.enabled
	profile.state.sound = audio.enabled
	profile.save()
	home()

func tree():
	switch("tree")
	pilot.show_tree()

func credits():
	switch("credits")
	ui.label("VANTARIS    /    "+str(ProjectSettings.get_setting("application/config/version")),30,116,660,66,34)
	ui.label("Godot Engine e componentes de terceiros",30,201,660,53,24,ui.ICE)
	var notices = RichTextLabel.new()
	var parts = PackedStringArray([Engine.get_license_text()])
	for component in Engine.get_copyright_info():
		parts.append(component.name)
		for part in component.parts:
			parts.append("\n".join(part.copyright)+"\n"+part.license)
	var licenses = Engine.get_license_info()
	for key in licenses:
		parts.append(key+"\n"+licenses[key])
	notices.text = "\n\n".join(parts)
	notices.add_theme_font_size_override("normal_font_size",22)
	ui.panel(28,281,664,1050)
	ui.place(notices,48,300,624,1000)
	notices.mouse_filter = Control.MOUSE_FILTER_STOP
	back()

func map():
	inspect_sector(stage)

func inspect_sector(i):
	switch("map")
	campaign.show_map(i)

func back():
	ui.button("‹    HANGAR",home,34,1375,652,86)

func launch_stage(index):
	if index < 0 or index > profile.state.stage:
		return
	stage = index
	switch("battle")
	battle = Battle.new()
	battle.setup(data,profile,stage,view,audio)
	battle.finished.connect(finish)
	add_child(battle)
	move_child(ui,get_child_count()-1)
	resume()

func resume():
	ui.clear()
	page = "battle"
	orbit.set_process(true)
	battle.pause(false)
	orbit.traveling = true
	hud = Hud.new(ui,battle,pause_battle)

func pause_battle():
	if page != "battle":
		return
	page = "pause"
	orbit.set_process(false)
	battle.pause(true)
	hud = null
	ui.clear()
	ui.panel(0,0,720,1560,Color("040d1ee6"))
	ui.label("PAUSA",30,500,660,100,60)
	ui.button("CONTINUAR",resume,65,725,590,96,true)
	ui.button("SAIR DA MISSÃO",map,65,864,590,96)

func finish(victory,score):
	var reward = profile.award(stage,score,victory)
	switch("results")
	ui.label("SETOR  %02d" % (stage+1),32,352,656,64,28,ui.ICE)
	ui.label("VITÓRIA" if victory else "NAVE PERDIDA",26,453,668,107,60)
	ui.label("%07d PTS" % score,30,635,660,70,43)
	ui.label("+%d CR      +%d XP" % [reward,int(reward*.6)],35,736,650,65,30,ui.GOLD)
	if profile.new_ship >= 0:
		var name_unlocked = data.fleet[profile.new_ship].name
		ui.button("Nave liberada   ·   "+name_unlocked+"   ›",inspect_reward,62,847,596,90)
	if victory and stage < data.campaign.size()-1:
		stage += 1
		ui.button("PRÓXIMO SETOR",launch_stage.bind(stage),62,989,596,97,true)
	else:
		ui.button("JOGAR NOVAMENTE",launch_stage.bind(stage),62,989,596,97,true)
	ui.button("VER CAMPANHA",map,62,1120,596,97)
	ui.nav("")

func inspect_reward():
	switch("hangar")
	hangar.change_filter(2)
	hangar.show_ship(profile.new_ship)

func _notification(what):
	if what == NOTIFICATION_APPLICATION_FOCUS_OUT and page == "battle":
		pause_battle()

func _input(event):
	if event.is_action_pressed("ui_cancel"):
		match page:
			"battle": pause_battle()
			"pause": resume()
			"tree","map","credits","results": home()
			"hangar":
				if hangar.in_detail:
					hangar.back_to_grid()
