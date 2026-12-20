extends MultiMeshInstance2D

var count = 0

func _init(effect: Shader, capacity: int):
	var quad = QuadMesh.new()
	quad.size = Vector2.ONE
	var batch = MultiMesh.new()
	batch.transform_format = MultiMesh.TRANSFORM_2D
	batch.mesh = quad
	batch.use_colors = true
	batch.use_custom_data = true
	batch.instance_count = capacity
	batch.visible_instance_count = 0
	batch.custom_aabb = AABB(Vector3(-600,-600,-1),Vector3(1920,2760,2))
	multimesh = batch
	var shader_material = ShaderMaterial.new()
	shader_material.shader = effect
	material = shader_material

func put(center: Vector2, axis: Vector2, width: float, length: float, tint: Color, params: Color):
	if count >= multimesh.instance_count:
		return
	var pose = Transform2D(Vector2(-axis.y,axis.x)*width,-axis*length,center)
	multimesh.set_instance_transform_2d(count,pose)
	multimesh.set_instance_color(count,tint)
	multimesh.set_instance_custom_data(count,params)
	count += 1

func flush():
	multimesh.visible_instance_count = count
	count = 0
