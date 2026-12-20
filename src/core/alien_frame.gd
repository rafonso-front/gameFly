extends RefCounted

# Cada cadeia liga ombro, articulação e ponta. O terceiro valor é o raio.
# Só a meia silhueta é descrita. A malha e o contato espelham o mesmo perfil.
const LIMBS = [
	[[[11,14,9],[29,-9,10],[48,-35,1]]], # Batedor
	[[[10,12,8],[32,20,10],[51,6,2]],[[13,-4,8],[37,-12,9],[55,-37,1]]], # Vespeiro
	[[[13,3,10],[39,4,12],[42,40,2]],[[15,-6,9],[37,-13,10],[42,-44,3]]], # Vigia
	[[[12,-8,10],[44,-11,11],[32,44,2]]], # Carrasco
	[[[14,10,7],[37,25,6],[52,42,1]],[[11,8,7],[41,14,6],[59,7,1]],[[14,-4,7],[43,-9,6],[57,-24,1]],[[14,-9,7],[35,-24,6],[39,-48,1]]], # Aranha
	[[[12,9,10],[26,18,8],[25,51,2]],[[14,2,9],[30,-15,11],[56,-29,2]]], # Caçador
	[[[13,9,12],[34,21,14],[57,8,6]],[[12,-9,10],[41,-6,11],[54,-23,4]]], # Falange
	[[[12,13,9],[27,14,12],[22,49,1]],[[12,3,11],[40,4,9],[44,36,1]],[[13,-11,10],[45,-15,9],[61,12,1]]], # Medusa
	[[[9,-3,11],[25,10,12],[13,50,3]],[[17,-1,10],[37,-17,9],[40,-42,2]]], # Aríete
	[[[14,-8,8],[36,9,7],[61,36,1]],[[12,6,9],[34,-6,6],[56,-34,1]]], # Lâmina
	[[[11,18,9],[38,27,9],[52,0,3]],[[11,-16,10],[38,-27,9],[52,0,3]]], # Oráculo
	[[[10,15,9],[32,23,11],[48,44,1]],[[13,0,9],[40,-1,12],[60,-3,1]],[[10,-8,9],[36,-22,9],[47,-45,1]]], # Nêmesis
	[[[12,14,10],[32,9,14],[41,38,2]],[[16,7,10],[44,6,10],[62,21,1]],[[14,-4,10],[42,-12,11],[64,-14,2]],[[16,-11,9],[37,-23,10],[52,-41,1]],[[11,-19,8],[22,-33,7],[29,-48,1]]] # Cérbero
]
const PAINT = ["e34537","b77aff","fbb947","e85693","70cfab","aebee3",
	"419def","c947cf","ff8238","8ce4df","9282ff","e93c60"]
const Airframe = preload("res://src/core/airframe.gd")
var arms: Array = []
var model: int
var body: int
var head_x: float
var paint: String
var family: int
var boss: bool
var cerberus: bool

func _init(kind: int, variant: int):
	family = kind
	boss = kind >= PAINT.size()
	cerberus = kind == PAINT.size()
	model = (kind+3+variant*3)%10
	body = (kind+variant)%5
	head_x = 30+model%4
	paint = PAINT[kind%PAINT.size()]
	var design = LIMBS[PAINT.size() if boss else kind]
	for chain in design:
		var arm: Array[Vector3] = []
		for row in chain:
			var p = Vector3(row[0],row[1],row[2])
			if variant > 0:
				p.y += (0.25 if variant == 1 else -0.3)*(p.x-12.0)
				p.x *= 0.94 if variant == 1 else 1.07
			arm.append(p)
		arms.append(arm)

func emitters(bank: float, factor: float):
	if not cerberus:
		return [Vector2.ZERO]
	var mouths = []
	for side in [-1,0,1]:
		mouths.append(Airframe.mount(-side*head_x,-3,33,bank)*factor)
	return mouths
