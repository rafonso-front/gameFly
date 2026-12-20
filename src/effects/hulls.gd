extends RefCounted

# Perfis simétricos no plano XY. Uma superfície por nave.
var cache = {}
var surface: SurfaceTool
var alloy = Color("52678b")
var dark = Color("142038")
var trim = Color("d0ecff")

func face(a, b, c, paint):
	var normal = (b-a).cross(c-a).normalized()
	if normal.z < 0:
		normal = -normal
	surface.set_normal(normal)
	surface.set_color(paint)
	for point in [a,b,c]:
		surface.add_vertex(point)

func plate(x, y, z, width, length, height, paint, rake=0.0):
	var nose = Vector3(x,y+length,z)
	var left = Vector3(x-width,y-rake,z)
	var right = Vector3(x+width,y+rake,z)
	var tail = Vector3(x,y-length,z)
	var ridge = Vector3(x,y-length*.14,z+height)
	face(nose,left,ridge,paint)
	face(ridge,left,tail,paint.darkened(.24))
	face(ridge,tail,right,paint.darkened(.38))
	face(nose,ridge,right,paint.lightened(.13))

func mesh(model:int, body:int, paint:Color, hostile=false):
	var key = [model,body,paint,hostile]
	if cache.has(key):
		return cache[key]
	surface = SurfaceTool.new()
	surface.begin(Mesh.PRIMITIVE_TRIANGLES)
	var glow = Color("ff5326") if hostile else Color("28ecff")
	var span = [48,55,61,65,58][body]
	var sweep = [-30,-5,18,-22,35,3,-39,12,25,-12][model]
	var fins = [1,2,2,3,1,3,2,3,2,4][model]
	for side in [-1,1]:
		var root = Vector3(6*side,22,0)
		var tip = Vector3(span*side,sweep,1)
		var tail = Vector3(14*side,-32,0)
		var spar = Vector3(28*side,sweep*.44,6)
		face(root,tip,spar,trim)
		face(tip,tail,spar,paint)
		face(spar,tail,root,alloy)
		for j in range(fins):
			var wing_x = side*(span-j*8-4)
			var wing_y = sweep-5*j
			plate(wing_x,wing_y,2,6,13+body*2+j*2,4,dark,side*4)
			plate(wing_x,wing_y+4,4,4,11+body*2,5,paint,side*3)
			plate(wing_x,wing_y+3,9,1,7,1,glow)
		var jet = (17+body*2)*side
		plate(jet,-14,5,10,31,9,dark)
		plate(jet,-11,8,8,25,10,paint)
		plate(jet,-32,13,6,6,3,trim)
		plate(jet,-36,14,5,4,3,glow)
		plate(10*side,8,9,4,25+model,6,trim)
		plate(10*side,13,15,1,15,2,glow)
		if hostile or body > 1:
			plate(side*33,3,8,5,30,6,alloy)
			plate(side*33,26,10,3,10,4,glow)
	plate(0,0,3,16+body,53+model,16,dark)
	plate(0,3,6,15+body,51+model,17,paint)
	plate(0,4,15,10,26,11,trim)
	plate(0,6,19,9,21,10,dark)
	plate(0,9,23,6,14,9,glow)
	plate(-1,13,31,2,6,2,Color.WHITE)
	plate(0,-21,18,4,9,3,glow)
	var mat = StandardMaterial3D.new()
	mat.vertex_color_use_as_albedo = true
	mat.vertex_color_is_srgb = true
	mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	mat.metallic = .35
	mat.roughness = .33
	surface.set_material(mat)
	cache[key] = surface.commit()
	return cache[key]
