extends Node

var enabled = true
var channels = {}
func _ready():
	for sound in ["fire","plasma","boom","hit","burst","select"]:
		var player = AudioStreamPlayer.new()
		player.max_polyphony = 3
		var stream = AudioStreamWAV.new()
		var wave = PackedByteArray()
		var length = {"fire":.077,"plasma":.18,"boom":.42,"burst":.66,"hit":.19,"select":.11}[sound]
		var pitch = {"fire":880,"plasma":490,"boom":116,"burst":370,"hit":200,"select":1300}[sound]
		var phase = 0.0
		for i in range(int(22050*length)):
			var t = i/(22050.0*length)
			phase += TAU*pitch*(1-.79*t)/22050.0
			var sample = sin(phase)+.23*sin(phase*2.01)
			if sound == "plasma":
				sample = sin(phase+.85*sin(phase*.47))+.27*sin(phase*1.51)
			if sound == "boom" or sound == "hit":
				sample += sin(phase*157)*.68
			var value = int(12500.0*sample*minf(1,80*t)*pow(1-t,2))
			wave.append(value & 255)
			wave.append((value>>8) & 255)
		stream.format = AudioStreamWAV.FORMAT_16_BITS
		stream.mix_rate = 22050
		stream.data = wave
		player.stream = stream
		player.volume_db = -20 if sound in ["fire","plasma"] else -9
		add_child(player)
		channels[sound] = player

func play(sound):
	if enabled:
		channels[sound].play()
