class_name Roda
extends Control
## Roda dengan juring bebas: Lapor Pajak atau Berkah Paman.
var sudut := 0.0
var juring := [] # [tulisan, angka, warna, emas?]
var ikon := "i_pajak"

func _init(berkah := false) -> void:
	if berkah:
		ikon = "i_berkah"
		for k in Mesin.BERKAH.size():
			var j: Array = Mesin.BERKAH[k]
			var emas: bool = j[1] == 100 and j[0] == "ambil"
			var w: Color = Gaya.EMAS if emas else (Color("2f9e57") if k % 4 else Color("3bb56a")) if j[0] == "ambil" else (Color("d93636") if j[1] >= 100 else Color("e8624a"))
			juring.append([j[3], "%s%d%%" % ["-" if j[0] == "bayar" else "+", j[1]], w, emas])
	else:
		for k in Mesin.RODA.size():
			var j: Array = Mesin.RODA[k]
			var w: Color = {"lebih": Color("2f9e57") if k % 4 else Color("3bb56a"), "kurang": Color("d93636") if k % 4 == 1 else Color("e8624a"), "restitusi": Gaya.EMAS}[j[0]]
			juring.append([{"lebih": "LEBIH", "kurang": "KURANG", "restitusi": "RESTITUSI"}[j[0]], "%s%d%%" % ["-" if j[0] == "kurang" else "+", j[1]], w, j[0] == "restitusi"])
	custom_minimum_size = Vector2(720, 760)
	mouse_filter = Control.MOUSE_FILTER_IGNORE

func putar(k: int, laju: float) -> void:
	var n := juring.size()
	var tuju := TAU * 6 - (k + 0.5) * TAU / n + randf_range(-0.16, 0.16)
	var awal := fposmod(sudut, TAU)
	var lalu := [0]
	var tw := create_tween()
	tw.tween_method(func(x: float):
		sudut = lerpf(awal, tuju, x)
		var c := int(sudut / (TAU / n))
		if c != lalu[0]:
			lalu[0] = c
			Suara.main("putar", -12.0)
		queue_redraw(), 0.0, 1.0, 4.2 * laju).set_trans(Tween.TRANS_QUINT).set_ease(Tween.EASE_OUT)
	await tw.finished

func _draw() -> void:
	var c := size / 2 + Vector2(0, 16)
	var r := minf(size.x, size.y) / 2 - 34
	var n := juring.size()
	draw_circle(c + Vector2(0, 10), r + 18, Color(0, 0, 0, 0.35))
	draw_circle(c, r + 18, Gaya.TINTA)
	draw_circle(c, r + 11, Gaya.EMAS)
	for k in n:
		var j: Array = juring[k]
		var a0 := sudut + k * TAU / n - PI / 2
		var w: Color = j[2]
		var t := PackedVector2Array([c])
		for s in 13: t.append(c + Vector2.from_angle(a0 + TAU / n * s / 12.0) * r)
		draw_colored_polygon(t, w)
		draw_line(c, c + Vector2.from_angle(a0) * r, Gaya.TINTA, 5.0, true)
		draw_set_transform(c, a0 + TAU / n / 2)
		var tinta := Gaya.TINTA if j[3] else Color.WHITE
		draw_string(Gaya.judul(), Vector2(r * 0.30, -8), j[0], HORIZONTAL_ALIGNMENT_RIGHT, r * 0.65, 33, tinta)
		draw_string(Gaya.judul(), Vector2(r * 0.30, 34), j[1], HORIZONTAL_ALIGNMENT_RIGHT, r * 0.65, 44, tinta)
		draw_set_transform(Vector2.ZERO)
	draw_circle(c, 62, Gaya.TINTA)
	draw_circle(c, 54, Gaya.KRIM)
	draw_texture_rect(Gaya.gambar(ikon), Rect2(c - Vector2(38, 38), Vector2(76, 76)), false)
	var u := c - Vector2(0, r - 34)
	draw_colored_polygon(PackedVector2Array([u, u + Vector2(-34, -76), u + Vector2(34, -76)]), Gaya.TINTA)
	draw_colored_polygon(PackedVector2Array([u + Vector2(0, -12), u + Vector2(-23, -69), u + Vector2(23, -69)]), Gaya.KRIM)
