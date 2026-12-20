extends RefCounted

const Geometry = preload("res://src/effects/armor_geometry.gd")
const Frame = preload("res://src/core/airframe.gd")
const CARAPACE = Geometry.Finish.PAINT
const RIB = Geometry.Finish.METAL
const EYE = Geometry.Finish.GLASS
const FIRE = Geometry.Finish.LIGHT
const BONE = Color("a695d3")
const VOID = Color("271631")
const LAVA = Color("ff3825")
var material = ShaderMaterial.new()

func _init():
	material.shader = preload("res://src/effects/plating.gdshader")
	material.set_shader_parameter("plating",preload("res://assets/carapace.png"))
	material.set_shader_parameter("organic",true)

# Placa articulada com nervura central, fio luminoso e chanfro escuro.
func _blade(g, side: int, from: Vector3, to: Vector3, z1, z2, paint):
	var a = Vector3(side*from.x,from.y,z1)
	var b = Vector3(side*to.x,to.y,z2)
	var tangent = (b-a).normalized()
	var normal = Vector3(-tangent.y,tangent.x,0).normalized()
	var left = normal*from.z
	var right = normal*to.z
	var p = a+Vector3.BACK*from.z*.68
	var q = b+Vector3.BACK*to.z*.68
	g.quad(a-left,b-right,q,p,paint,CARAPACE)
	g.quad(p,q,b+right,a+left,paint.darkened(.24),CARAPACE)
	g.quad(a+left,b+right,b+right*.77,a+left*.77,BONE,RIB)
	var lift = Vector3.BACK*.35
	g.quad(p+lift,p+lift-left*.16,q+lift-right*.16,q+lift,LAVA,FIRE)

func mesh(model: int, body: int, tint: Color, frame) -> ArrayMesh:
	var g = Geometry.new(model,body)
	var boss = frame.boss
	var paint = tint.lightened(0.20)
	for side in [-1,1]:
		for arm in frame.arms:
			_blade(g,side,arm[0],arm[1],5,11,paint)
			_blade(g,side,arm[1],arm[2],11,3,paint)
			var joint = arm[1]
			var r = joint.z
			var y = joint.y
			g.shell(joint.x*side,13,[[y+r,.5,1],[y,r,r*.79],[y-r,.5,1]],VOID,RIB)
			g.strip(joint.x*side,y,14+r*.79,r*.55,r,Color("ff784c"),FIRE)
		var x = Frame.engine_x(body)*side
		g.shell(x,5,[[24,0.4,0],[4,9,13],[-12,10,14],[-27,8,7],[-42,1,1]],paint,CARAPACE)
		g.shell(x,15,[[12,1,1],[0,6,6],[-14,5,6],[-25,0.4,1]],VOID,RIB)
		for k in range(3):
			g.strip(x,1-6*k,22,6-k,2,LAVA,FIRE,side*1.6)
		g.shell(side*8,6,[[48+model,0.4,0],[24,4,8],[4,5,7]],BONE,RIB)
		if boss:
			g.shell(side*32,7,[[36,0.25,1],[10,7,11],[-12,5,5],[-29,1,2]],paint,CARAPACE)
			g.strip(side*32,10,19,3,11,Color("ffba41"),FIRE)
	g.shell(0,4,[[46,1,1],[13,15,15],[-7,18,17],[-28,11,8],[-44,1,0]],paint,CARAPACE)
	g.shell(0,16,[[20,1,1],[4,13,9],[-14,9,8],[-28,1,1]],VOID,RIB)
	g.shell(0,22,[[15,1,0],[3,10,6],[-9,7,6],[-19,0.5,1]],LAVA,EYE)
	g.shell(0,28,[[12,0.3,1],[1,4,4],[-14,0.2,1]],LAVA,FIRE)
	g.strip(0,0,33,1.8,10,Color("ffda78"),FIRE)
	# As duas cabeças adicionais marcam as origens das rajadas do Cérbero.
	if frame.cerberus:
		for side in [-1,1]:
			var x = frame.head_x*side
			g.shell(x,18,[[29,0.4,1],[10,14,9],[-11,12,8],[-24,2,0.4]],tint,CARAPACE)
			g.shell(x,24,[[19,0.4,1],[5,10,6],[-9,7,4],[-16,2,1]],VOID,RIB)
			g.shell(x,29,[[16,0.4,0.5],[4,6,5],[-10,1,1]],LAVA,EYE)
			g.strip(x,3,34.2,2.4,14,Color("ffaf53"),FIRE)
	else:
		match body:
			0: g.shell(0,6,[[54,0.2,0.5],[27,6,7],[12,4,2]],tint,CARAPACE)
			1, 2:
				for side in [-1,1]:
					g.shell(15*side,6,[[34,0.3,0.4],[14,6,11],[3,5,10]],BONE,RIB)
					g.strip(15*side,13,18,2,9,LAVA,FIRE)
			3, 4:
				for side in [-1,1]:
					g.shell(24*side,6,[[15,1,1],[-16,7,12],[-36,4,6],[-48,0.3,1]],tint,CARAPACE)
					g.strip(24*side,-16,19,3,9,LAVA,FIRE)
	return g.bake(material)
