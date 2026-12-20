extends RefCounted

const PATH = "user://pilot.json"
var state = {"credits": 0, "xp": 0, "owned": {"v01": 0}, "ship": 0,
	"skills": [0,0,0], "stage": 0, "best": {}, "sound": true, "support": {}}
var catalog
var new_ship = -1

func _init(data):
	catalog = data
	for path in [PATH, PATH + ".bak"]:
		if FileAccess.file_exists(path):
			var saved = JSON.parse_string(FileAccess.get_file_as_string(path))
			if saved is Dictionary and saved.has("owned") and saved.has("skills"):
				state.merge(saved, true)
				break
	# O índice antigo identifica os setores anteriores já vencidos. O recorde
	# da última fase também pode ser de uma derrota e não comprova a vitória.
	state.cleared = clampi(int(state.get("cleared",state.stage)),0,catalog.campaign.size())
	for i in range(state.cleared):
		_grant(i)

func _grant(stage: int) -> int:
	var reward = catalog.campaign[stage].reward
	if state.owned.has(reward):
		return -1
	var index = catalog.reward_index(stage)
	if index >= 0:
		state.owned[reward] = 0
	return index

func save():
	var file = FileAccess.open(PATH + ".tmp", FileAccess.WRITE)
	if not file:
		push_error("Não foi possível salvar o progresso.")
		return
	file.store_string(JSON.stringify(state))
	file.close()
	var dir = DirAccess.open("user://")
	if dir.file_exists("pilot.json"):
		dir.rename("pilot.json", "pilot.json.bak")
	if dir.rename("pilot.json.tmp", "pilot.json") != OK:
		push_error("Falha ao atualizar o perfil.")

func points():
	return maxi(0, mini(9, 1 + floori(state.xp / catalog.hero.xp_step)) - int(state.skills[0]+state.skills[1]+state.skills[2]))

func learn(branch):
	if points() and state.skills[branch] < catalog.hero.branches[branch].nodes.size():
		state.skills[branch] += 1
		save()

func modifiers():
	var mods = {"power":0.0,"hp":0,"guard":0.0,"rate":0.0,"crit":0.0,"aux":0.0,
		"speed":0.0,"cooldown":0.0,"burst":0.0}
	for b in range(state.skills.size()):
		for i in range(int(state.skills[b])):
			var skill = catalog.hero.branches[b].nodes[i]
			mods[skill[2]] = skill[3]
	var ship = catalog.fleet[int(state.ship)]
	mods.power += ship.rarity * catalog.critical.rarity_bonus + state.owned[ship.id] * catalog.critical.upgrade_bonus
	return mods

func support_for(ship):
	return state.support.get(ship.id,ship.secondary)

func cycle_support():
	var ship = catalog.fleet[int(state.ship)]
	var types = catalog.secondary.keys()
	var current = types.find(support_for(ship))
	state.support[ship.id] = types[(current+1)%types.size()]
	save()

func cost(ship):
	return int(180 + 170 * state.owned.get(ship.id, 0))

func equip(index):
	var ship = catalog.fleet[index]
	if not state.owned.has(ship.id):
		if catalog.unlock_stage(ship) >= 0 or state.credits < ship.price:
			return
		state.credits -= ship.price
		state.owned[ship.id] = 0
	state.ship = index
	save()

func upgrade():
	var ship = catalog.fleet[int(state.ship)]
	if state.owned[ship.id] < 5 and state.credits >= cost(ship):
		state.credits -= cost(ship)
		state.owned[ship.id] += 1
		save()

func award(stage, score, victory):
	var reward = int(score / 5.0) + (350 if victory else 0)
	state.credits += reward
	state.xp += int(reward * 0.6)
	state.best[str(stage)] = maxi(int(state.best.get(str(stage),0)), score)
	new_ship = -1
	if victory:
		new_ship = _grant(stage)
		state.cleared = maxi(int(state.cleared),stage+1)
		state.stage = mini(catalog.campaign.size()-1, maxi(int(state.stage), stage+1))
	save()
	return reward
