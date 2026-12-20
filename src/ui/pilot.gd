extends RefCounted

signal close
var ui
var profile
var hero

func _init(hud,pilot):
	ui = hud
	profile = pilot
	hero = pilot.catalog.hero

func show_tree():
	ui.clear()
	var state = profile.state
	var points = profile.points()
	ui.label("P I L O T O",34,110,652,65,41,ui.TEXT,0)
	ui.portrait(36,219,264)
	ui.label(hero.name.to_upper(),334,237,360,61,43,ui.TEXT,0)
	ui.label("Nível %d    /    %d XP" % [1+floori(state.xp/hero.xp_step),state.xp],334,312,350,48,25,ui.MUTED,0)
	ui.bar(334,377,309,fmod(state.xp,hero.xp_step)/hero.xp_step,ui.ICE)
	ui.label("%d pontos livres" % points,334,398,335,48,28,ui.GOLD,0)
	ui.label("Toque para desbloquear a próxima habilidade",30,514,660,54,23,ui.MUTED)
	for b in range(hero.branches.size()):
		var x = 18+b*231
		var branch = hero.branches[b]
		var rank = int(state.skills[b])
		ui.label(branch.name.to_upper(),x,591,220,43,21,ui.ICE)
		for j in range(branch.nodes.size()):
			var y = 663+j*188
			if j > 0:
				ui.panel(x+107,y-42,4,42,ui.ICE if rank >= j else ui.MUTED)
			var skill = branch.nodes[j]
			var unlock = rank == j and points > 0
			var status = "ATIVA" if j < rank else ("+ 1 PONTO" if unlock else "BLOQUEADA")
			ui.button(skill[0]+"\n"+skill[1]+"\n\n"+status,learn.bind(b),x,y,220,146,unlock,unlock,18)
			if j < rank:
				ui.panel(x+17,y+137,186,4,ui.ICE)
	ui.button("REDISTRIBUIR PONTOS",reset,37,1260,646,84)
	ui.button("‹    HANGAR",close.emit,37,1375,646,86)

func learn(branch):
	profile.learn(branch)
	show_tree()

func reset():
	profile.state.skills = [0,0,0]
	profile.save()
	show_tree()
