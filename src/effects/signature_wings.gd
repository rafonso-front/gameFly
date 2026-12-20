extends RefCounted

const Geometry = preload("res://src/effects/armor_geometry.gd")
const PAINT = Geometry.Finish.PAINT
const METAL = Geometry.Finish.METAL
const LIGHT = Geometry.Finish.LIGHT
const GLASS = Geometry.Finish.GLASS
const BLACK = Color("101e34")
const ORANGE = Color("ff641d")
const CERAMIC = Color("f1f7fc")
const BRASS = Color("e9ab4d")

# Perfil com duas retrizes longas e uma asa de ataque recortada.
static func swallow(g, side: int, paint: Color, glow: Color):
	var a = Vector3(7*side,31,3)
	var b = Vector3(53*side,-26,4)
	var c = Vector3(39*side,-24,3)
	var d = Vector3(20*side,-38,3)
	var k = Vector3(26*side,0,9)
	g.triangle(a,b,k,CERAMIC,PAINT)
	g.triangle(k,b,c,BLACK,METAL)
	g.triangle(k,c,d,paint,PAINT)
	g.triangle(a,k,d,paint,PAINT)
	var x = 35*side
	g.shell(x,4,[[4,0.5,1],[-13,8,7],[-24,7,9],[-52,1,1]],BLACK,METAL)
	g.shell(x,6,[[2,0.4,1],[-12,6,6],[-25,6,10],[-47,0.55,1]],CERAMIC,PAINT)
	g.strip(x,-20,16.3,11,5,ORANGE,METAL,-3*side)
	g.strip(x,-25,16.6,10,1.7,BLACK,METAL,-3*side)
	g.strip(x,-30,15,7,2.1,glow,LIGHT,-2*side)
	var blade = 49*side
	g.shell(blade,4,[[-16,0.3,1],[-25,5,4],[-39,4,5],[-57,0.2,0.5]],ORANGE,PAINT)
	g.shell(blade,6,[[-21,0.3,1],[-28,2.8,5],[-48,1,2]],BLACK,METAL)
	g.strip(blade,-33,11.3,1.5,12,glow,LIGHT)
	g.quad(Vector3(22*side,7,9.5),Vector3(26*side,2,10),
		Vector3(34*side,-4,9),Vector3(34*side,-7,9),ORANGE,METAL)

# Arco de blindagem frontal, emissores de plasma e câmaras de contenção.
static func lynx(g, side: int, paint: Color, glow: Color):
	var root = Vector3(10*side,17,5)
	var outer = Vector3(59*side,10,3)
	var rear = Vector3(46*side,-24,5)
	var base = Vector3(17*side,-30,6)
	var yoke = Vector3(37*side,-5,13)
	g.triangle(root,outer,yoke,paint,PAINT)
	g.triangle(root,yoke,base,BLACK,METAL)
	g.triangle(outer,rear,yoke,BRASS,METAL)
	g.triangle(rear,yoke,base,paint,PAINT)
	var x = 45*side
	g.shell(x,6,[[40,0.7,1],[14,9,10],[-4,13,12],[-19,10,8],[-31,1,1]],BLACK,METAL)
	g.shell(x,9,[[37,0.8,1],[12,7,10],[-5,11,12],[-23,4,5]],paint,PAINT)
	g.shell(x,14,[[33,0.5,1],[21,3,4],[12,2,7]],BRASS,METAL)
	g.strip(x,19,21,2.2,10,glow,LIGHT)
	for j in range(3):
		g.strip(x,-13-j*3,20-j,12-j*2,1.6,BRASS,METAL,side*1.6)
	var core = Vector3(x,0,22)
	for j in range(12):
		var angle = j*TAU/12
		var u = Vector3(cos(angle),sin(angle),0)
		var v = Vector3(cos(angle+TAU/12),sin(angle+TAU/12),0)
		g.quad(core+u*9,core+v*9,core+v*6,core+u*6,BRASS if j%3 else BLACK,METAL)
		g.triangle(core+u*6,core+v*6,core+Vector3(0,0,4),glow,GLASS)
		g.triangle(core+u*3,core+v*3,core+Vector3(0,0,6),glow,LIGHT)
	g.shell(30*side,8,[[28,0.3,1],[4,3,6],[-11,3,5],[-27,0.6,0.8]],CERAMIC,PAINT)
