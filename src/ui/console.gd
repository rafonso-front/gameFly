extends Control

const ICE = Color("76f8eb")
const TEXT = Color("eaf7ff")
const MUTED = Color("a8c0db")
const GOLD = Color("ffc377")
const INK = Color("031521")
const PANEL = Color("0d2036f5")
signal navigate(page)
var underlay = Node2D.new()
var audio

func _ready():
	size = Vector2(720,1560)
	z_index = 4
	mouse_filter = Control.MOUSE_FILTER_IGNORE

func clear():
	for layer in [self,underlay]:
		for widget in layer.get_children():
			layer.remove_child(widget)
			widget.queue_free()

func nav(selected):
	for i in range(3):
		var page = ["hangar","map","tree"][i]
		var title = ["Hangar","Campanha","Piloto"][i]
		button(title,navigate.emit.bind(page),26+226*i,1374,216,88,page == selected,true,24)

func hotspot(action,x,y,w,h,caption):
	var b = button("",action,x,y,w,h)
	b.accessibility_name = caption
	b.add_theme_stylebox_override("normal",StyleBoxEmpty.new())
	b.add_theme_stylebox_override("hover",style(Color(ICE,.035),Color(ICE,.50)))
	b.add_theme_stylebox_override("pressed",style(Color(ICE,.13),ICE))
	return b

func place(item,x,y,w,h):
	item.position = Vector2(x,y)
	item.size = Vector2(w,h)
	item.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(item)
	return item

func panel(x,y,w,h,tint=PANEL):
	var block = ColorRect.new()
	block.color = tint
	return place(block,x,y,w,h)

func label(value,x,y,w,h,sz=26,tint=TEXT,align=HORIZONTAL_ALIGNMENT_CENTER):
	var item = Label.new()
	item.text = str(value)
	item.horizontal_alignment = align
	item.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	item.add_theme_font_size_override("font_size",sz)
	item.add_theme_color_override("font_color",tint)
	item.add_theme_color_override("font_shadow_color",Color("020814bf"))
	item.add_theme_constant_override("shadow_offset_y",2)
	return place(item,x,y,w,h)

func style(tint,border):
	var box = StyleBoxFlat.new()
	box.bg_color = tint
	box.border_color = border
	box.set_border_width_all(2)
	box.set_corner_radius_all(14)
	return box

func button(title,action,x,y,w,h,primary=false,enabled=true,sz=25):
	var b = Button.new()
	place(b,x,y,w,h)
	b.text = title
	b.disabled = not enabled
	b.mouse_filter = Control.MOUSE_FILTER_STOP
	b.focus_mode = Control.FOCUS_NONE
	b.add_theme_font_size_override("font_size",sz)
	b.add_theme_stylebox_override("normal",style(ICE if primary else PANEL,ICE if primary else Color("30506e")))
	b.add_theme_stylebox_override("hover",style(Color("b4ffed") if primary else Color("1d4152"),ICE))
	b.add_theme_stylebox_override("pressed",style(GOLD,GOLD))
	b.add_theme_stylebox_override("disabled",style(Color("091826e6"),Color("213449")))
	for state in ["font_color","font_hover_color"]:
		b.add_theme_color_override(state,INK if primary else TEXT)
	b.add_theme_color_override("font_pressed_color",INK)
	b.add_theme_color_override("font_disabled_color",MUTED)
	b.pressed.connect(func():
		audio.play("select")
		action.call())
	return b

func portrait(x,y,side):
	var frame = TextureRect.new()
	frame.texture = preload("res://assets/pilot.png")
	frame.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	place(frame,x,y,side,side)

func bar(x,y,w,ratio,tint):
	panel(x,y,w,8,Color("19394b"))
	return panel(x,y,w*clampf(ratio,0,1),8,tint)
