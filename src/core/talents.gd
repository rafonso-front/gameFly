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
	state.skills = {"paths":[{"branch":main,"picks":[-1,-1,-1,-1]},
		{"branch":minor,"picks":[-1,-1,-1,-1]}]}
	# Mantém os dois ramos predominantes e procura o mesmo atributo em
	# linhas livres. O XP devolve pontos sem equivalência até o novo limite.
	var legacy = [["power","rate","crit"],["hp","speed","guard"],["cooldown","aux","burst"]]
	for side in range(2):
		var path = path_at(side)
		var branch = int(path.branch)
		for i in range(mini(3,int(previous[branch]))):
			if side == 1 and spent(side) == SECONDARY_LIMIT:
				break
			_assign_equivalent(path,side,legacy[branch][i])

func _assign_equivalent(path,side,attribute):
	var rows = hero.branches[int(path.branch)].rows
	for row in range(side,rows.size()):
		if int(path.picks[row]) >= 0:
			continue
		for i in range(rows[row].size()):
			if rows[row][i][1] == attribute:
				path.picks[row] = i
				return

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
		var other = path_at(1-side)
		other.branch = path_at(side).branch
		other.picks.fill(-1)
	path_at(side).branch = branch
	path_at(side).picks.fill(-1)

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
	if int(path_at(0).picks[0]) < 0:
		return
	for side in range(2):
		var path = path_at(side)
		var rows = hero.branches[int(path.branch)].rows
		for i in range(side,rows.size()):
			var choice = int(path.picks[i])
			if choice >= 0:
				var entry = rows[i][choice]
				mods[entry[1]] += entry[2]
