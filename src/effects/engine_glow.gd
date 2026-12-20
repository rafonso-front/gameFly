extends RefCounted

const Frame = preload("res://src/core/airframe.gd")

# Na vitrine a chama é mais curta e acompanha a rotação do modelo.
static func draw(batch, ship, point: Vector2, factor: float, bank: float, turn: float, time: float, power: float):
	var plasma = ship.id == "v02"
	var exhaust = Color("38e069") if plasma else Color("1baeff")
	var afterburner = Color("c9ff5b") if plasma else Color("51fbff")
	var axis = Vector2.UP.rotated(-turn)
	for side in [-1,1]:
		var start = point + Frame.exhaust(int(ship.body),side,bank,turn)*factor
		var phase = fmod(time*39.0+side,TAU)
		var length = (57.0+6.0*sin(phase)+13.0*absf(bank))*power*factor
		batch.put(start-axis*length*.5,axis,28*factor,length,exhaust,Color(2,1.0,phase,0))
		batch.put(start,axis,40*factor,25*factor,afterburner,Color(0,0.85,0,0))
