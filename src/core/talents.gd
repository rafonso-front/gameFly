extends RefCounted

# Um talento central e três linhas principais. Na via secundária, duas
# escolhas de linhas diferentes, sem acesso ao talento central.
const SECONDARY_LIMIT = 2
const MAX_POINTS = 4+SECONDARY_LIMIT
var hero
var state

func _init(config,progress):
	hero = config
	state = progress
	if state.skills is Array:
		_migrate(state.skills)

func _migrate(previous):
	var main = previous.find(previous.max())
	var minor = (main+1)%hero.branches.size()
	for i in range(previous.size()):
		if i != main and previous[i] > previous[minor]:
			minor = i
	state.skills = [{"branch":main,"picks":[-1,-1,-1,-1]},
		{"branch":minor,"picks":[-1,-1,-1,-1]}]
	# Mantém a especialização predominante e reaproveita o XP integral.
	# Procura atributos equivalentes ao caminho antigo em cada linha.
	var legacy = [["power","rate","crit"],["hp","speed","guard"],["cooldown","aux","burst"]]
	for side in range(2):
		var path = state.skills[side]
		var branch = int(path.branch)
		var count = mini(int(previous[branch]),3 if side == 0 else SECONDARY_LIMIT)
		var row = side
		for i in range(count):
			var options = hero.branches[branch].rows[row]
			for column in range(options.size()):
				if options[column][1] == legacy[branch][i]:
					path.picks[row] = column
					row += 1
					break
	# O novo formato usa um dicionário para diferenciar os perfis antigos.
	state.skills = {"paths":state.skills}

func path_at(side):
	return state.skills.paths[side]

func spent(side) -> int:
	var n = 0
	for choice in path_at(side).picks:
		if int(choice) >= 0:
			n += 1
	return n

func free_points() -> int:
	var budget = mini(MAX_POINTS,1+floori(state.xp/hero.xp_step))
	return maxi(0,budget-spent(0)-spent(1))

func reset():
	for side in range(2):
		path_at(side).picks.fill(-1)

func set_branch(side,branch):
	if int(path_at(side).branch) == branch:
		return
	if int(path_at(1-side).branch) == branch:
		# Inverte as especializações e devolve opções exclusivas da principal.
		state.skills.paths.reverse()
		var minor = path_at(1).picks
		minor[0] = -1
		if spent(1)>SECONDARY_LIMIT:
			minor[3] = -1
		# A nova via principal precisa de uma chave antes dos outros talentos.
		if spent(0)+spent(1) > 0:
			path_at(0).picks[0] = 0
		return
	path_at(side).branch = branch
	path_at(side).picks.fill(-1)
	if side == 0:
		path_at(1).picks.fill(-1)

func allowed(side,row) -> bool:
	if row == 0:
		return side == 0
	if int(path_at(0).picks[0]) < 0:
		return false
	if int(path_at(side).picks[row]) >= 0:
		return true
	return free_points()>0 and (side == 0 or spent(1)<SECONDARY_LIMIT)

func choose(side,row,column):
	if not allowed(side,row):
		return
	var picks = path_at(side).picks
	if int(picks[row]) == column:
		if row == 0:
			return
		picks[row] = -1
	else:
		picks[row] = column

func apply_to(mods):
	for side in range(2):
		var path = path_at(side)
		var rows = hero.branches[int(path.branch)].rows
		for i in range(side,rows.size()):
			var choice = int(path.picks[i])
			if choice >= 0:
				var entry = rows[i][choice]
				mods[entry[1]] += entry[2]
