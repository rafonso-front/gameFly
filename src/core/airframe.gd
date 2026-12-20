extends RefCounted

# Medidas dos cascos antes de aplicar a escala da câmera ortográfica.
const SPANS = [48, 55, 61, 65, 58]
const SWEEPS = [-30, -5, 18, -22, 35, 3, -39, 12, 25, -12]
const FINS = [1, 2, 2, 3, 1, 3, 2, 3, 2, 4]
const PITCH = -0.14
const NOZZLE_Y = -42.0
const MUZZLE_Y = 37.0

static func engine_x(body: int) -> float:
	return 17.0 + 2.0 * body

# Mesma rotação YXZ usada pelo Node3D. A tela cresce para baixo.
static func mount(x: float, y: float, z: float, bank: float) -> Vector2:
	var tilted = Vector3(x,y,z).rotated(Vector3.RIGHT,PITCH).rotated(Vector3.UP,bank)
	return Vector2(tilted.x,-tilted.y)

static func exhaust(body: int, side: int, bank: float, turn: float) -> Vector2:
	var point = Vector2(side * engine_x(body),NOZZLE_Y).rotated(turn)
	return mount(point.x,point.y,9.0,bank)

static func gun(lane: float, bank: float, ship_id: String) -> Vector2:
	if ship_id == "v02":
		if is_zero_approx(lane):
			return mount(0,51,10,bank)
		return mount(lane*45,32,18,bank)
	return mount(lane * 19.0, MUZZLE_Y, 11.0, bank)
