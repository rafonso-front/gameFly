extends Node2D

const WIDTH = 322
const HEIGHT = 286
const CENTER = Vector2(WIDTH/2.0,137)
var frame: StyleBoxFlat
var ink: Color
var selected: bool

func _init(origin: Vector2,accent: Color,equipped: bool,box: StyleBoxFlat):
	position = origin
	ink = accent
	selected = equipped
	frame = box
	frame.shadow_color = Color(ink,.3) if selected else Color("01081599")
	frame.shadow_size = 8

func _draw():
	draw_style_box(frame,Rect2(0,0,WIDTH,HEIGHT))
	for i in range(9):
		draw_circle(CENTER,105-i*10,Color(ink,.021),true,-1,true)
	for j in range(4):
		var angle = j*PI*.5
		draw_arc(CENTER,87,angle+.18,angle+1.39,28,Color(ink,.23),1.5,true)
		draw_arc(CENTER,96,angle+.66,angle+.90,8,Color(ink,.54),2.0,true)
	for y in [-1,1]:
		var origin = CENTER+Vector2(y*125,0)
		draw_line(origin+Vector2(0,-38),origin+Vector2(0,38),Color(ink,.28),1)
		for j in range(-3,4):
			var a = origin+Vector2(0,j*12)
			draw_line(a,a-Vector2(y*(15 if j==0 else 6),0),Color(ink,.5),1.6)
	draw_line(Vector2(17,236),Vector2(WIDTH-17,236),Color(ink,.27),1)
	draw_line(Vector2(22,2),Vector2(87 if selected else 59,2),ink,4)
