extends RefCounted

const Hit = preload("res://src/combat/hit_geometry.gd")
enum Kind { HOSTILE, PHOTON, PLASMA, ROCKET, ION, PRISM, DRONE, ARC }

# Tamanho da área de desenho (inclui o brilho), seguido do raio do núcleo.
const SHAPES = [
	Vector3(32,46,Hit.HOSTILE_SHOT),
	Vector3(36,94,4),
	Vector3(52,88,7),
	Vector3(44,100,6),
	Vector3(36,122,4),
	Vector3(36,78,4),
	Vector3(26,62,3),
	Vector3(28,66,3),
]

static func for_weapon(weapon: String) -> int:
	match weapon:
		"Plasma": return Kind.PLASMA
		"Torpedo", "Míssil": return Kind.ROCKET
		"Íon": return Kind.ION
		"Prisma": return Kind.PRISM
		"Drone": return Kind.DRONE
		"Arco": return Kind.ARC
		_: return Kind.PHOTON
