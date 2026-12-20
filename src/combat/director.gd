extends RefCounted

# A ordem depende apenas da fase e das famílias disponíveis no catálogo.
# Percorremos uma permutação por ciclo e alternamos a variante da família.
static func build(sector,stage):
	var plan = []
	var cursor = 0
	var families = sector.roster.size()
	for wave in range(sector.sizes.size()):
		var formation = int(sector.formations[wave%sector.formations.size()])
		var amount = int(sector.sizes[wave])
		var group = []
		for slot in range(amount):
			var family = int(sector.roster[(cursor+stage)%families])
			var variant = floori(float(cursor)/families)
			var pos = placement(formation,slot,amount)
			group.append({"family":family, "variant":variant,"point":pos,
				"arrival":.09*slot,"entry":(stage+wave)%3})
			cursor += 1
		plan.append(group)
	return plan

static func placement(shape,index,amount):
	var row = 0
	var col = index
	var width = mini(5,amount)
	var remaining = amount
	if shape == 0 or shape == 2:
		width = ceili((sqrt(1+8*amount)-1)*.5)
	while col >= width:
		col -= width
		remaining -= width
		row += 1
		width = mini(remaining,maxi(1,width-1)) if shape%2 == 0 else mini(remaining,5)
	var x = (col-(width-1)*.5)*minf(158,540.0/maxi(1,width-1))
	var y = 240.0 + row*118
	match shape:
		1: y += absf(x)*.44
		2: y = 630-y+120
		3: y += x*.29+75
	return Vector2(360+x,y)

static func approach(foe,t,destination):
	var edge = [-100,820,foe.slot.x][foe.entry]
	var from = Vector2(edge,-160)
	var weight = smoothstep(0,1.25,t)
	var bend = (foe.slot.x-360)*sin(PI*weight)*.36
	return from.lerp(destination,weight)+Vector2(bend,0)
