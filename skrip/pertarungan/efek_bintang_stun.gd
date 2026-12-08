extends Node2D

class_name EfekBintangStun

# Efek Bintang Pusing (Stun Dizzy Stars) gaya Punch Hero
# Bintang berputar secara elips 3D mengelilingi kepala monster saat VULNERABLE

@export var star_count: int = 4
@export var radius_x: float = 65.0
@export var radius_y: float = 20.0
@export var orbit_speed: float = 5.2

var stars: Array[Sprite2D] = []
var time_accum: float = 0.0
var is_spinning: bool = false

func _ready() -> void:
	visible = false
	var star_tex = load("res://aset/gambar/karakter/bintang_stun.svg")
	for i in range(star_count):
		var s = Sprite2D.new()
		s.texture = star_tex
		s.scale = Vector2(0.45, 0.45)
		add_child(s)
		stars.append(s)

func mulai_stun() -> void:
	is_spinning = true
	visible = true
	time_accum = 0.0

func hentikan_stun() -> void:
	is_spinning = false
	visible = false

func _process(delta: float) -> void:
	if not is_spinning or not visible:
		return
		
	time_accum += delta * orbit_speed
	
	for i in range(stars.size()):
		var angle = time_accum + (float(i) * (TAU / float(stars.size())))
		var s = stars[i]
		var px = cos(angle) * radius_x
		var py = sin(angle) * radius_y
		s.position = Vector2(px, py)
		
		# Efek kedalaman 3D (skala & z_index lebih besar saat di depan)
		var depth_factor = (sin(angle) + 1.0) * 0.5
		var sc = lerp(0.35, 0.55, depth_factor)
		s.scale = Vector2(sc, sc)
		s.z_index = 10 if sin(angle) > 0 else -1
		s.rotation += delta * 4.0
