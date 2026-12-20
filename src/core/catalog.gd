extends RefCounted

var fleet = read("ships/fleet")
var rarities = read("rarities")
var campaign = read("campaign")
var hero = read("hero")
var enemies = read("enemies")
var powerups = read("powerups")
var weapons = read("damage/weapons")
var secondary = read("damage/secondary")
var abilities = read("damage/abilities")
var damage = read("damage/enemies")
var bosses = read("damage/bosses")
var critical = read("damage/critical")

func read(key: String):
	var path = "res://config/" + key + ".json"
	var data = JSON.parse_string(FileAccess.get_file_as_string(path))
	if data == null:
		push_error("Configuração ausente ou inválida em " + path)
	return data

func unlock_stage(ship) -> int:
	for i in range(campaign.size()):
		if campaign[i].reward == ship.id:
			return i
	return -1

func reward_index(stage: int) -> int:
	for i in range(fleet.size()):
		if fleet[i].id == campaign[stage].reward:
			return i
	return -1
