extends RefCounted


static func path(kind:int, t:float) -> Vector2:
	match kind:
		0: return Vector2(66*sin(2*t),18*cos(2*t))
		1: return Vector2(62*cos(t),96*sin(t))
		2: return Vector2(0,100*sin(1.7*t))
		3: return Vector2(104*sin(t),220*pow(sin(t),8))
		4: return Vector2(78*sin(1.3*t),60*sin(2.6*t))
		5: return Vector2(72*cos(3*t),210*(1.0-cos(t*.42)))
		6: return Vector2(92*asin(sin(t*2))*.63,0)
		7: return Vector2(36*sin(4*t),64*cos(1.4*t))
		8: return Vector2(24*sin(t),480*pow(sin(t*.9),12))
		9: return Vector2(90*sin(3*t),20*sin(t))
		10: return Vector2(84*cos(t),50*cos(t))
		11: return Vector2(64*sin(t),110*abs(cos(2*t)))
		_: return Vector2(145*sin(t*(.45+.06*(kind-12))),54*cos(t*1.25))

static func volley(pool, foe, target, damage):
	var k = foe.pattern
	var n = foe.rounds
	foe.rounds += 1
	var angle = 0.0
	var count = 1
	var step = 0.0
	var speed = foe.velocity
	match k:
		0: pass
		1:
			count = 3
			step = .3
		2: angle = .62*sin(n*.81)
		3:
			count = 2
			step = .155
			speed *= 1.2
		4:
			count = 8
			step = TAU/count
			angle = .16*n
		5: angle = Vector2.DOWN.angle_to(foe.pos.direction_to(target))
		6:
			count = 5
			step = .19
		7:
			count = 10
			step = TAU/count
			angle = .31*n
			speed *= .64
		8: speed *= 1.55
		9: angle = .47 if n%2 else -.47
		10:
			count = 4
			step = .27
			angle = .3*cos(n)
		11:
			step = .12
			count = 7
			angle = .42*sin(n)
		_:
			var phase = int(foe.hp < foe.max_hp*.55)
			count = 7+2*phase+(k-12)%3
			angle = .44*sin(n*(.31+.09*(k-12)))
			step = .17+.02*(k-12)
			if n%4 == 3:
				count = 20+phase*6
				step = TAU/count
	if foe.variant == 1:
		angle += .18*sin(n+.5)
		speed *= .9
	elif foe.variant == 2:
		angle += .24*cos(n)
		step *= .81
	for j in range(count):
		var direction = Vector2.DOWN.rotated(angle+(j-(count-1)*.5)*step)
		var lane = floori(j*foe.mouths.size()/float(count))
		var source = foe.pos+foe.mouths[lane]
		pool.emit_shot(source,direction*speed,damage,false,Color("ff4259"))
