extends Node2D

var distance = 0.0
var sector = 0
var traveling = false
var shade = Color("64f1fa")
var backdrop = Sprite2D.new()

func _ready():
	backdrop.texture = preload("res://assets/sky.png")
	backdrop.position = Vector2(360,780)
	backdrop.scale = Vector2(720,1560)/backdrop.texture.get_size()
	backdrop.material = ShaderMaterial.new()
	backdrop.material.shader = preload("res://src/effects/sky.gdshader")
	backdrop.z_index = -1
	add_child(backdrop)

func set_stage(index,data):
	sector = index
	distance = 0
	shade = Color(data.sky)
	backdrop.material.set_shader_parameter("tint",shade)
	backdrop.material.set_shader_parameter("phase",float(index))

func _process(dt):
	distance += dt*(115 if traveling else 12)
	queue_redraw()

func _draw():
	for i in range(90):
		var depth = (i%3+1)*.4
		var p = Vector2((i*379+sector*47)%720,fposmod(i*193+distance*depth,1560))
		draw_line(p,p+Vector2.DOWN*depth*(8 if traveling else 2),Color(.8,.96,1,.43*depth),depth*1.6)
	if traveling:
		var mid = Vector2(100+((sector*281)%560),fposmod(distance*.75,2240)-340)
		for j in range(4+sector):
			var a = j*1.44+distance*.0008
			draw_arc(mid,255+j*11,a,a+1.23,36,Color(shade,.21),5+j%3*3)
		for j in range(36):
			var dir = Vector2.RIGHT.rotated(j*TAU/36+distance*.0008)
			draw_line(mid+dir*218,mid+dir*241,Color(shade,.4),2)
