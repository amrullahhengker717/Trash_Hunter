extends Node2D

const WAJAH := preload("res://aset/gambar/karakter/justin_ekspresi.png")
var orbit: Node2D
var penutup := false
var tangan := 1.
var potret := false
var id := 0

func mulai(pilihan: int, pemain: AnimatedSprite2D) -> void:
	if not orbit:
		orbit = preload("res://skrip/pertarungan/orbit.gd").new()
		add_child(orbit)
	orbit.justin.pasang(pemain)
	id = pilihan
	penutup = false
	show()
	pose(0)

func pose(t: float) -> void:
	orbit.pose(id,t,tangan if penutup else 0.)
	modulate.a = 1.-smoothstep(.82 if penutup else .91,1.,t)

func _draw() -> void:
	if potret:
		var sel := WAJAH.get_size()*.5
		draw_texture_rect_region(WAJAH,Rect2(-245,-257,490,490),Rect2(sel.x,sel.y,sel.x,sel.y))
