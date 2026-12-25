class_name Dadu
extends Control
## Sepasang dadu.
var nilai := [1, 1]
var _putar := 0.0
var _skala := 1.0

func _init() -> void:
	custom_minimum_size = Vector2(250, 124)
	mouse_filter = Control.MOUSE_FILTER_IGNORE

func lempar(d: Array, laju: float) -> void:
	Suara.main("dadu")
	var tw := create_tween()
	tw.tween_method(func(x: float):
		_putar = (1.0 - x) * 9.0
		_skala = 1.0 + 0.22 * sin(x * PI)
		if x < 0.86: nilai = [randi_range(1, 6), randi_range(1, 6)]
		else: nilai = d
		queue_redraw(), 0.0, 1.0, 0.75 * laju).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_QUAD)
	await tw.finished
	nilai = d
	queue_redraw()

func _draw() -> void:
	for k in 2:
		draw_set_transform(size / 2 + Vector2((k - 0.5) * 124.0, 0), _putar * (1 if k else -1) + (0.09 if k else -0.09), Vector2.ONE * _skala)
		draw_style_box(Gaya.kotak(Color("fffdf6"), 22, 6, Gaya.TINTA, 7), Rect2(-48, -48, 96, 96))
		var n: int = nilai[k]
		var t := []
		if n % 2 == 1: t.append(Vector2.ZERO)
		if n >= 2: t += [Vector2(-1, -1), Vector2(1, 1)]
		if n >= 4: t += [Vector2(1, -1), Vector2(-1, 1)]
		if n == 6: t += [Vector2(-1, 0), Vector2(1, 0)]
		for v in t: draw_circle(v * 25.0, 9.5, Gaya.MERAH if n == 1 else Gaya.TINTA)
	draw_set_transform(Vector2.ZERO)
