extends CharacterBody2D

class_name Pemain

@export var speed: float = 260.0
@export var attack_damage: int = 25

@onready var visual_sprite: AnimatedSprite2D = $Visual
@onready var efek_tinju: Sprite2D = $EfekTinju
@onready var area_serang: Area2D = $AreaSerang
@onready var col_serang: CollisionShape2D = $AreaSerang/CollisionShape2D

var is_attacking: bool = false
var attack_cooldown: float = 0.0
var facing_direction: int = 1 # 1 = Kanan, -1 = Kiri
var animasi_diam: StringName = &"diam_depan"
var invulnerable_timer: float = 0.0

# Virtual joystick input from mobile touch HUD
var virtual_input_vector: Vector2 = Vector2.ZERO

# Batas area bergerak (jalan & trotoar kota)
@export var min_x: float = 60.0
@export var max_x: float = 3140.0
@export var min_y: float = 230.0
@export var max_y: float = 3140.0

func _ready() -> void:
	add_to_group("pemain")
	GameManager.gaya(visual_sprite)
	var langkah := preload("res://skrip/karakter/langkah.gd").new()
	add_child(langkah)
	langkah.pasang(visual_sprite)
	if efek_tinju:
		efek_tinju.visible = false

func _physics_process(delta: float) -> void:
	if not GameManager.is_game_active:
		hentikan_gerak()
		return

	var arena_tinju = get_tree().get_first_node_in_group("arena_tinju")
	if arena_tinju and (arena_tinju.get("is_active") or arena_tinju.get("is_in_combat") or arena_tinju.visible):
		hentikan_gerak()
		return

	var arena_pemilahan = get_tree().get_first_node_in_group("arena_pemilahan")
	if arena_pemilahan and arena_pemilahan.visible:
		hentikan_gerak()
		return

	var hud = get_tree().get_first_node_in_group("hud")
	if hud and hud.has_method("is_dialog_open") and hud.is_dialog_open():
		hentikan_gerak()
		return

	if invulnerable_timer > 0.0:
		invulnerable_timer -= delta
		if invulnerable_timer <= 0.0:
			modulate = Color.WHITE

	if attack_cooldown > 0.0:
		attack_cooldown -= delta

	handle_movement(delta)
	handle_attack()

func hentikan_gerak() -> void:
	velocity = Vector2.ZERO
	visual_sprite.play(animasi_diam)
	move_and_slide()

func handle_movement(_delta: float) -> void:
	var input_vec = Vector2.ZERO
	
	# Dukungan Keyboard (WASD & Panah)
	if Input.is_key_pressed(KEY_A) or Input.is_key_pressed(KEY_LEFT) or Input.is_action_pressed("ui_left"):
		input_vec.x -= 1.0
	if Input.is_key_pressed(KEY_D) or Input.is_key_pressed(KEY_RIGHT) or Input.is_action_pressed("ui_right"):
		input_vec.x += 1.0
	if Input.is_key_pressed(KEY_W) or Input.is_key_pressed(KEY_UP) or Input.is_action_pressed("ui_up"):
		input_vec.y -= 1.0
	if Input.is_key_pressed(KEY_S) or Input.is_key_pressed(KEY_DOWN) or Input.is_action_pressed("ui_down"):
		input_vec.y += 1.0
	
	# Gabungkan dengan virtual joystick Android bila ada
	if virtual_input_vector != Vector2.ZERO:
		input_vec = virtual_input_vector

	if input_vec.length() > 0.0:
		input_vec = input_vec.limit_length(1.0)
		velocity = input_vec * speed
		
		# Update arah hadap
		if input_vec.x > 0.1:
			facing_direction = 1
			area_serang.position.x = 45.0
		elif input_vec.x < -0.1:
			facing_direction = -1
			area_serang.position.x = -45.0
			
		if absf(input_vec.x) >= absf(input_vec.y):
			visual_sprite.play(&"jalan_kanan" if input_vec.x > 0.0 else &"jalan_kiri")
			animasi_diam = &"diam_depan"
		elif input_vec.y < 0.0:
			visual_sprite.play(&"jalan_atas")
			animasi_diam = &"diam_belakang"
		else:
			visual_sprite.play(&"jalan_bawah")
			animasi_diam = &"diam_depan"
	else:
		velocity = Vector2.ZERO
		visual_sprite.play(animasi_diam)

	move_and_slide()

	# Batasi koordinat pemain agar tidak tembus batas kota
	global_position.x = clamp(global_position.x, min_x, max_x)
	global_position.y = clamp(global_position.y, min_y, max_y)

func handle_attack() -> void:
	if is_attacking or attack_cooldown > 0.0:
		return
		
	# Tombol Serang: Spasi, J, atau tombol serang mobile
	if Input.is_key_pressed(KEY_SPACE) or Input.is_key_pressed(KEY_J) or Input.is_action_just_pressed("ui_accept"):
		trigger_attack()

func trigger_attack() -> void:
	if is_attacking or attack_cooldown > 0.0:
		return
		
	is_attacking = true
	attack_cooldown = 0.35
	
	# Tampilkan efek visual pukulan
	if efek_tinju:
		efek_tinju.visible = true
		efek_tinju.position.x = 55.0 * facing_direction
		efek_tinju.scale = Vector2(1.2, 1.2)
		var tween = create_tween()
		tween.tween_property(efek_tinju, "scale", Vector2(0.8, 0.8), 0.15)
		tween.tween_callback(func(): efek_tinju.visible = false)

	# Animasi tinju di jalan (visual kosmetik, tidak memicu duel secara paksa)
	velocity.x += facing_direction * 120.0
	
	await get_tree().create_timer(0.2).timeout
	is_attacking = false

func take_damage(amount: int) -> void:
	if invulnerable_timer > 0.0 or not GameManager.is_game_active:
		return
		
	invulnerable_timer = 0.6
	modulate = Color(1.0, 0.3, 0.3, 0.8) # Flash merah
	GameManager.damage_player(amount)
	
	# Efek getar kecil saat kena hit
	var tween = create_tween()
	tween.tween_property(visual_sprite, "offset:x", 6.0, 0.05)
	tween.tween_property(visual_sprite, "offset:x", -6.0, 0.05)
	tween.tween_property(visual_sprite, "offset:x", 0.0, 0.05)
