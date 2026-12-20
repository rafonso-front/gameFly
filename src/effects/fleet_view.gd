extends SubViewportContainer

const Frame = preload("res://src/core/airframe.gd")
var world = SubViewport.new()
var builder = preload("res://src/effects/hulls.gd").new()
var models = {}

func _ready():
	size = Vector2(720,1560)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	world.size = Vector2i(720,1560)
	world.transparent_bg = true
	hide()
	world.own_world_3d = true
	world.msaa_3d = Viewport.MSAA_2X
	add_child(world)
	var camera = Camera3D.new()
	camera.projection = Camera3D.PROJECTION_ORTHOGONAL
	camera.size = 1560
	camera.position = Vector3(360,-780,1100)
	var env = Environment.new()
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color(.55,.65,.95)
	env.ambient_light_energy = .95
	camera.environment = env
	world.add_child(camera)
	for side in [-1,1]:
		var lamp = DirectionalLight3D.new()
		lamp.rotation_degrees = Vector3(35*side,-37*side,0)
		lamp.light_color = Color("ffddae") if side < 0 else Color("9eefff")
		lamp.light_energy = 1.65
		world.add_child(lamp)

func spawn(id, model, body, paint, alien=null):
	show()
	var item = MeshInstance3D.new()
	item.mesh = builder.mesh(int(model),int(body),Color(paint),alien)
	world.add_child(item)
	models[id] = item

func pose(id, pos:Vector2, factor:float, bank:float=0.0, turn:float=0.0):
	var item = models[id]
	item.position = Vector3(pos.x,-pos.y,0)
	item.rotation = Vector3(Frame.PITCH,bank,turn)
	item.scale = Vector3.ONE*factor

func flash(id,intensity: float):
	models[id].set_instance_shader_parameter(&"impact",intensity)

func drop(id):
	models[id].hide()
	models[id].queue_free()
	models.erase(id)
	if models.is_empty():
		hide()

func clear():
	for id in models.keys():
		drop(id)
