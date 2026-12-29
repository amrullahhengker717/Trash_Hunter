extends Node2D

var waktu := 0.0

func _process(delta: float) -> void:
	waktu += delta
	queue_redraw()

func _draw() -> void:
	# Percikan dari mangkuk air mancur, diikuti riak pada titik jatuh.
	for sisi in [-1, 1]:
		for i in 5:
			var t := fposmod(waktu * 1.55 + i * 0.2, 1.0)
			var titik := Vector2(575 + sisi * (18 + 40*t), 663 - 105*t + 155*t*t)
			draw_circle(titik, 2.6, Color("efffff"), true, -1.0, true)
		var riak := fposmod(waktu * 1.55, 1.0)
		draw_set_transform(Vector2(575 + sisi * 58,713), 0, Vector2(1,0.35))
		draw_arc(Vector2.ZERO, 4+12*riak, 0, TAU, 20, Color(1,1,1,1-riak), 3, true)
		draw_set_transform(Vector2.ZERO)
	# Kelopak yang jatuh di sepanjang jalan taman.
	for i in 32:
		var t := fposmod(waktu * 0.17 + i * 0.618, 1.0)
		var x := 100 + (i * 173 % 894) + 88*t + 18*sin(t*TAU*2+i)
		var y := 516 + 299*t
		draw_set_transform(Vector2(x,y), t*TAU*2 + i)
		draw_line(Vector2(-3,0), Vector2(3,0), Color(1,0.69,0.63,sin(t*PI)), 4, true)
