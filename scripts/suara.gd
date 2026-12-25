class_name Suara
extends Node
## Musik dan efek suara.

static var ini: Suara
var musik_nyala := true
var efek_nyala := true
var _musik: AudioStreamPlayer
var _kolam: Array = []
var _lagu := ""

func _ready() -> void:
	ini = self
	process_mode = Node.PROCESS_MODE_ALWAYS
	_musik = AudioStreamPlayer.new()
	add_child(_musik)
	for i in 6:
		var a := AudioStreamPlayer.new()
		add_child(a)
		_kolam.append(a)

static func main(n: String, keras := -4.0) -> void:
	if ini == null or not ini.efek_nyala:
		return
	for a in ini._kolam:
		if not a.playing:
			a.stream = load("res://aset/suara/%s.%s" % [n, "mp3" if n.begins_with("jingle") else "ogg"])
			a.volume_db = keras
			a.play()
			return

static func lagu(n: String) -> void:
	if ini == null:
		return
	if ini._lagu == n and ini._musik.playing:
		return
	ini._lagu = n
	ini._musik.stop()
	if not ini.musik_nyala or n == "":
		return
	var st: AudioStreamOggVorbis = load("res://aset/suara/%s.ogg" % n)
	st.loop = true
	ini._musik.stream = st
	ini._musik.volume_db = -30.0
	ini._musik.play()
	ini.create_tween().tween_property(ini._musik, "volume_db", -17.0, 1.2)

static func atur(musik: bool, efek: bool) -> void:
	ini.efek_nyala = efek
	ini.musik_nyala = musik
	if musik:
		if not ini._musik.playing:
			lagu(ini._lagu)
	else:
		ini._musik.stop()
