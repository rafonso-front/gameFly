extends RefCounted

const Icon = preload("res://src/ui/talent_icon.gd")
const LABELS = {"power":"dano","rate":"cadência","crit":"dano crítico","aux":"apoio",
	"guard":"dano sofrido","speed":"velocidade","cooldown":"recarga","burst":"especial"}
var ui
var profile
var hero
var talents
var side = 0

func _init(hud,pilot):
	ui = hud
	profile = pilot
	hero = pilot.catalog.hero
	talents = pilot.talents

func show_tree():
	ui.clear()
	var xp = profile.state.xp
	var free = talents.free_points()
	var branch = int(talents.path_at(side).branch)
	var tint = Color(hero.branches[branch].color)
	ui.portrait(29,102,148)
	ui.label(hero.name.to_upper(),200,104,475,58,39,ui.TEXT,0)
	ui.label("Nível %d   ·   %d XP" % [1+floori(xp/hero.xp_step),xp],203,166,455,39,23,ui.MUTED,0)
	ui.bar(203,226,465,fmod(xp,hero.xp_step)/hero.xp_step,tint)
	for i in range(2):
		var path = talents.path_at(i)
		var heading = "Principal" if i == 0 else "Secundária"
		var count = "%d/%d" % [talents.spent(i),4 if i==0 else 2]
		ui.button(heading+"   "+count+"\n"+hero.branches[int(path.branch)].name,tab.bind(i),26+338*i,277,330,95,i==side,true,22)
	for i in range(hero.branches.size()):
		var opposite = i == int(talents.path_at(1-side).branch)
		var title = hero.branches[i].name+("  ⇄" if opposite else "")
		var b = ui.button(title,specialize.bind(i),26+i*226,391,216,76,false,true,21)
		if branch == i:
			b.add_theme_stylebox_override("normal",ui.style(Color("132438"),tint))
	ui.label("Trocar de ramo devolve os pontos das vias alteradas",24,474,672,43,20,ui.MUTED)
	var hint = "%d pontos livres   ·   Uma escolha por linha" % free
	if int(talents.path_at(0).picks[0]) < 0:
		hint = "Escolha o talento central da via principal"
	elif side == 1 and talents.spent(1) == 2:
		hint = "Toque em um talento ativo para liberar a linha"
	elif free == 0:
		hint = "Troque na mesma linha ou toque para remover"
	ui.label(hint,20,520,680,54,23,ui.GOLD)
	var previous = null
	for row in range(side,4):
		var y = 588+(row-side)*(159 if side == 0 else 200)
		var chosen = int(talents.path_at(side).picks[row])
		var enabled = talents.allowed(side,row)
		if chosen >= 0:
			var center = Vector2(134+226*chosen,y+41)
			if previous != null:
				var link = Line2D.new()
				link.width = 3
				link.default_color = Color(tint,.6)
				link.points = PackedVector2Array([previous,center])
				ui.underlay.add_child(link)
			previous = center
		for i in range(3):
			var entry = hero.branches[branch].rows[row][i]
			_option(26+226*i,y,row,i,entry,tint,chosen==i,enabled)
	ui.button("Redistribuir pontos",reset,26,1258,668,85,false,talents.spent(0)+talents.spent(1)>0)
	ui.nav("tree")

func _option(x,y,row,column,entry,tint,chosen,enabled):
	var ink = tint if chosen else (ui.TEXT if enabled else Color("8291a9"))
	var box = Panel.new()
	box.add_theme_stylebox_override("panel",ui.style(Color("122c40f7") if chosen else Color("08192df2"),tint if chosen else Color("233954")))
	ui.place(box,x,y,216,144)
	ui.add_child(Icon.new(Vector2(x+108,y+41),entry[1],ink,chosen))
	ui.label(entry[0],x+4,y+79,208,32,21,ink)
	var desc = _effect(entry)
	ui.label(desc,x+3,y+108,210,29,17,ui.MUTED)
	if enabled:
		ui.hotspot(select_talent.bind(row,column),x,y,216,144,entry[0]+" · "+desc)

func _effect(entry):
	var key = entry[1]
	if key == "hp":
		return "+%d de casco" % entry[2]
	var sign_text = "−" if key in ["guard","cooldown"] else "+"
	return sign_text+str(snappedf(entry[2]*100,.1))+"% "+LABELS[key]

func tab(index):
	side = index
	show_tree()

func specialize(branch):
	talents.set_branch(side,branch)
	_refresh()

func select_talent(row,column):
	talents.choose(side,row,column)
	_refresh()

func reset():
	talents.reset()
	side = 0
	_refresh()

func _refresh():
	profile.save()
	show_tree()
