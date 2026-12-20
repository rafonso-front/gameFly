extends RefCounted

const Frame = preload("res://src/core/airframe.gd")
const Signature = preload("res://src/effects/signature_wings.gd")
const Geometry = preload("res://src/effects/armor_geometry.gd")
const PAINT = Geometry.Finish.PAINT
const METAL = Geometry.Finish.METAL
const GLASS = Geometry.Finish.GLASS
const LIGHT = Geometry.Finish.LIGHT
const GRAPHITE = Color("192538")
const STEEL = Color("627994")
const SILVER = Color("dae7f0")
const AMBER = Color("ff7732")
var cache = {}
var invaders = preload("res://src/effects/invaders.gd").new()
var material = ShaderMaterial.new()

func _init():
	material.shader = preload("res://src/effects/plating.gdshader")
	material.set_shader_parameter("plating",preload("res://assets/hull_plating.png"))

func mesh(model: int, body: int, paint: Color, alien=null) -> ArrayMesh:
	var key = [model, body, paint, alien.family if alien != null else -1]
	if cache.has(key):
		return cache[key]
	if alien != null:
		cache[key] = invaders.mesh(model,body,paint,alien)
		return cache[key]
	var geo = Geometry.new(model,body)
	var glow = Color("96ff46") if model == 0 and body == 1 else Color("11daff")
	for side in [-1,1]:
		if model == 0 and body == 0:
			Signature.swallow(geo,side,paint,glow)
		elif model == 0 and body == 1:
			Signature.lynx(geo,side,paint,glow)
		else:
			_wing(geo,model,body,side,paint,glow)
		_engine(geo,body,side,paint,glow)
		if model != 0 or body != 1:
			_cannon(geo,side,glow)
	if model == 0 and body == 1:
		geo.shell(0,8,[[54,2,2],[48,4,4],[32,5,5]],GRAPHITE,METAL)
		geo.strip(0,51,13,4,5,glow,LIGHT)
	_fuselage(geo,model,body,paint,glow)
	cache[key] = geo.bake(material)
	return cache[key]

func _wing(g, model, body, side, paint, glow):
	var span = Frame.SPANS[body]
	var sweep = Frame.SWEEPS[model]
	var root = Vector3(6*side,26,1)
	var heel = Vector3(12*side,-34,1)
	var tip = Vector3(span*side,sweep+9,3)
	var back = Vector3((span-3)*side,sweep-11,2)
	var shoulder = Vector3(29*side,7+sweep*0.36,6)
	var hinge = Vector3(26*side,-20+sweep*0.25,4)
	g.quad(root,tip,back,heel,GRAPHITE,METAL)
	g.triangle(root,shoulder,tip,SILVER,PAINT)
	g.triangle(shoulder,hinge,root,STEEL,METAL)
	g.triangle(heel,hinge,root,paint,PAINT)
	g.quad(shoulder,tip,back,hinge,paint,PAINT)
	g.triangle(heel,hinge,back,STEEL,METAL)
	# Filete de metal, faixa de identificação e luz de navegação.
	var lift = Vector3(0,0,0.48)
	for stripe in [[0.08,0.15,STEEL],[0.59,0.72,AMBER],[0.76,0.80,SILVER]]:
		var a = shoulder.lerp(tip,stripe[0])+lift
		var b = shoulder.lerp(tip,stripe[1])+lift
		var c = hinge.lerp(back,stripe[1])+lift
		var d = hinge.lerp(back,stripe[0])+lift
		g.quad(a,b,c,d,stripe[2],METAL)
	for j in range(Frame.FINS[model]):
		var x = side*(span-j*7-3)
		var y = sweep-j*4
		var length = 13+body*2+j*2
		g.shell(x,3,[[y+length,0.55,0.5],[y+2,5.3,6],[y-length*0.75,4,4],[y-length,1.3,1]],GRAPHITE,METAL)
		g.shell(x,6,[[y+length-2,0.4,1],[y+1,4,4],[y-length*0.7,2,2]],paint,PAINT)
		g.strip(x,y-1,10.3,1.6,10,glow,LIGHT)
		g.strip(x,y-6,10.4,2.4,1.4,SILVER,LIGHT)

func _engine(g, body, side, paint, glow):
	var x = Frame.engine_x(body)*side
	var tail = Frame.NOZZLE_Y
	g.shell(x,4,[[25,1,1],[13,7.6,6],[-8,10,9],[-30,8,7],[tail,5.8,4]],GRAPHITE,METAL)
	g.shell(x,7,[[22,1,2],[8,7.6,7],[-6,9,10],[-24,7.6,8],[-29,6,4]],paint,PAINT)
	# Entrada de ar e aletas sobrepostas.
	g.shell(x,15,[[3,3.8,1],[-1,5,3],[-16,4.7,2],[-19,2,0.5]],GRAPHITE,METAL)
	for j in range(4):
		g.strip(x,-1-j*4,18.3,8.4,1.6,STEEL,METAL,side*0.6)
	g.strip(x+side*6.4,-9,16.7,1.3,16,AMBER,METAL)
	g.strip(x,-26,15,12,2.6,SILVER,METAL)
	g.strip(x,-30,13,12.5,2.0,STEEL,METAL)
	g.strip(x,-33,12,11,2.0,GRAPHITE,METAL)
	g.strip(x,tail+4,11,11,4,glow,LIGHT)
	g.strip(x,tail+3,11.3,8,1.6,Color.WHITE,LIGHT)

func _cannon(g, side, glow):
	var x = 9.5 * side
	var tip = Frame.MUZZLE_Y
	g.shell(x,7,[[tip,2,3],[tip-12,2.7,5],[11,4,8],[-9,3,8]],STEEL,METAL)
	g.strip(x,tip-3,12,4.6,4,GRAPHITE,METAL)
	g.strip(x,tip-0.8,12.5,3.7,1.8,glow,LIGHT)
	g.strip(x,tip-12,13,1.2,10,SILVER,METAL)

func _fuselage(g, model, body, paint, glow):
	var nose = 54 + model
	var waist = 13 + body
	g.shell(0,3,[[nose,0.4,1],[28,8,9],[3,waist+2,13],[-22,waist,12],[-40,7,5],[-45,3,2]],GRAPHITE,METAL)
	g.shell(0,7,[[nose-2,0.7,1],[30,6.6,6],[12,10,11],[-8,waist,13],[-24,10,10],[-36,4,5]],paint,PAINT)
	g.shell(0,10,[[nose-4,0.3,1],[37,2.4,3],[30,3,4]],STEEL,METAL)
	g.shell(0,14,[[32,1,1],[16,8,8],[1,9.3,10],[-12,6,6],[-16,2,2]],SILVER,METAL)
	g.shell(0,17,[[30,0.5,0.5],[18,6.5,7],[6,8.2,10],[-8,6.6,7],[-13,2,2]],GRAPHITE,METAL)
	g.shell(0,19,[[27,0.6,1],[18,5.8,6],[8,7.6,11],[0,7,10],[-9,4,3]],glow,GLASS)
	g.strip(0,-16,20,11,2,STEEL,METAL)
	for j in range(3):
		g.strip(0,-20-j*4,19-j,10-2*j,1.7,glow,LIGHT)
