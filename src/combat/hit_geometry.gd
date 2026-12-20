extends RefCounted

const Frame = preload("res://src/core/airframe.gd")
# Unidades da resolução lógica. Núcleo e raio do tiro também são usados pelo desenho.
const CORE = 5.0
const HOSTILE_SHOT = 5.0
const BEAM_HALF_WIDTH = 18.0
const BEAM_ACTIVE_TIME = 0.55
const MISS = 2.0

# O alvo se move durante o passo de física. Trabalhamos no referencial dele,
# em que basta calcular a primeira entrada do segmento no círculo.
static func enter(start: Vector2, delta: Vector2, radius: float) -> float:
	var outside = start.length_squared() - radius*radius
	if outside <= 0.0:
		return 0.0
	var b = start.dot(delta)
	if b >= 0.0:
		return MISS
	var a = delta.length_squared()
	var discriminant = b*b - a*outside
	if discriminant < 0.0:
		return MISS
	var t = outside / (-b + sqrt(discriminant))
	return t if t <= 1.0 else MISS

# Cada disco representa uma seção sólida. Os intervalos entre asas e nariz
# ficam livres. O modelo inimigo está virado 180 graus em relação ao jogador.
var discs: Array[Vector3] = []
var bound = 0.0

func _init(model: int, body: int, scale_factor: float, frame):
	_disc(0,0,14+body,scale_factor)
	_disc(0,17,10,scale_factor)
	_disc(0,32,7,scale_factor)
	_disc(0,43+model*0.65,4.0,scale_factor)
	_disc(0,-20,12,scale_factor)
	_disc(0,-32,7,scale_factor)
	for side in [-1,1]:
		var jet = side*Frame.engine_x(body)
		_disc(jet,6,8,scale_factor)
		_disc(jet,-10,10,scale_factor)
		_disc(jet,-26,8,scale_factor)
		_disc(jet,-36,5,scale_factor)
		_disc(side*8,36,4,scale_factor)
		_disc(side*8,44+model,3,scale_factor)
		if frame.cerberus:
			_disc(side*frame.head_x,7,13,scale_factor)
			_disc(side*frame.head_x,-10,11,scale_factor)
			_disc(side*frame.head_x,21,6,scale_factor)
		elif body in [1,2]:
			_disc(side*15,21,5,scale_factor)
		elif body >= 3:
			_disc(side*24,-32,5,scale_factor)
			_disc(side*24,-42,3,scale_factor)
		for arm in frame.arms:
			for i in range(2):
				var a: Vector3 = arm[i]
				var b: Vector3 = arm[i+1]
				for j in range(5):
					var p = a.lerp(b,j*.2)
					_disc(side*p.x,p.y,p.z,scale_factor)
			_disc(side*arm[2].x,arm[2].y,arm[2].z,scale_factor)

func _disc(x: float, y: float, r: float, factor: float):
	var disc = Vector3(x,y,r)*factor
	discs.append(disc)
	bound = maxf(bound,Vector2(disc.x,disc.y).length()+disc.z)

func sweep(start: Vector2, finish: Vector2, radius: float) -> float:
	var delta = finish-start
	if enter(start,delta,bound+radius) == MISS:
		return MISS
	var nearest = MISS
	for part in discs:
		var offset = start - Vector2(part.x,part.y)
		nearest = minf(nearest,enter(offset,delta,radius+part.z))
		if nearest == 0.0:
			break
	return nearest

# Testa a faixa sólida e as duas quinas arredondadas pela distância ao núcleo.
# O aviso e a conexão horizontal com o chefe ficam fora da área de dano.
static func beam_crossed(start: Vector2, finish: Vector2) -> bool:
	var delta = finish-start
	var limit = BEAM_HALF_WIDTH+CORE
	if maxf(start.y,finish.y) < -CORE or minf(start.x,finish.x) > limit or maxf(start.x,finish.x) < -limit:
		return false
	if absf(start.x) <= limit and start.y >= 0.0:
		return true
	if absf(start.x) <= BEAM_HALF_WIDTH and start.y >= -CORE:
		return true
	if absf(delta.x) > 0.00001:
		var t = (-signf(delta.x)*limit-start.x)/delta.x
		if t >= 0.0 and t <= 1.0 and start.y+t*delta.y >= 0.0:
			return true
	if delta.y > 0.0:
		var t = (-CORE-start.y)/delta.y
		if t >= 0.0 and t <= 1.0 and absf(start.x+t*delta.x) <= BEAM_HALF_WIDTH:
			return true
	var edge = Vector2(BEAM_HALF_WIDTH,0)
	return enter(start-edge,delta,CORE) != MISS or enter(start+edge,delta,CORE) != MISS
