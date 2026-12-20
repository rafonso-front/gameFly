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

func mesh(model: int, body: int, tint: Color, boss: bool) -> ArrayMesh:
	var g = Geometry.new(model,body)
	var claws = 2+model%3 if not boss else 5
	var sweep = Frame.SWEEPS[model]
	var span = Frame.SPANS[body]-3
	var paint = tint.lightened(0.20)
	for side in [-1,1]:
		var shoulder = Vector3(12*side,16,6)
		var rear = Vector3(11*side,-21,5)
		var wrist = Vector3(span*side,sweep,9)
		for j in range(claws):
			var t = j/float(claws-1)
			var joint = shoulder.lerp(rear,t)
			var bend = joint.lerp(wrist,0.66)
			bend.y += 14-29*t
			bend.z += 8
			var blade = wrist+Vector3(-t*side*15,14-36*t,0)
			var edge = Vector3(0,7.5,0)
			g.quad(joint+edge,bend+edge,bend-edge,joint-edge,paint,CARAPACE)
			g.triangle(bend+edge,bend-edge,blade,paint,CARAPACE)
			g.triangle(joint,bend,bend-edge*0.4,VOID,RIB)
			g.triangle(bend,bend+edge*0.28,blade,LAVA,FIRE)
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
	# Cabeças laterais do Cérbero e coroas específicas dos demais chefes.
	if boss:
		for side in [-1,1]:
			var x = (30+model%4)*side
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
