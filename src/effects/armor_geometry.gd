extends RefCounted

# Cada seção tem quatro pontos de ombro com um chanfro nas duas laterais.
enum Finish { PAINT, METAL, GLASS, LIGHT }
var surface = SurfaceTool.new()
var offset: Vector2

func _init(model: int, body: int):
	surface.begin(Mesh.PRIMITIVE_TRIANGLES)
	offset = Vector2(0.3 + model * 0.137, 0.44 + body * 0.165)

func triangle(a: Vector3, b: Vector3, c: Vector3, tint: Color, finish: int):
	var n = (b-a).cross(c-a)
	if n.length_squared() < 0.000001:
		return
	# Frente no sentido horário, normal para a câmera em +Z.
	var flip = n.z > 0.0
	surface.set_normal((-n if flip else n).normalized())
	surface.set_color(tint.srgb_to_linear())
	surface.set_uv2(Vector2(float(finish), 0.0))
	_vertex(a)
	_vertex(c if flip else b)
	_vertex(b if flip else c)

func _vertex(point: Vector3):
	surface.set_uv(Vector2(absf(point.x), -point.y) / 54.0 + offset)
	surface.add_vertex(point)

func quad(a: Vector3, b: Vector3, c: Vector3, d: Vector3, tint: Color, finish: int):
	triangle(a,b,c,tint,finish)
	triangle(a,c,d,tint,finish)

# Perfil longitudinal, cada linha descreve Y, meia largura e altura.
func shell(x: float, base: float, profile: Array, tint: Color, finish: int):
	var prev: Array = []
	for row in profile:
		var y: float = row[0]
		var w: float = row[1]
		var h: float = row[2]
		var edge = base + h * 0.14
		var top = base + h
		var band = [
			Vector3(x-w,y,edge), Vector3(x-w*0.68,y,top-h*0.19),
			Vector3(x,y,top), Vector3(x+w*0.68,y,top-h*0.19), Vector3(x+w,y,edge)
		]
		if not prev.is_empty():
			for j in range(4):
				var color = tint.darkened(0.20) if j == 0 or j == 3 else tint
				quad(prev[j],prev[j+1],band[j+1],band[j],color,finish)
		prev = band

func strip(x: float, y: float, z: float, w: float, length: float, tint: Color, finish: int, shear=0.0):
	var p = Vector3(x,y,z)
	var a = Vector3(w*0.5,shear,0)
	var b = Vector3(0,length*0.5,0)
	quad(p-a-b,p+a-b,p+a+b,p-a+b,tint,finish)

func bake(material: Material) -> ArrayMesh:
	surface.set_material(material)
	surface.index()
	return surface.commit()
