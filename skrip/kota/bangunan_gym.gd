extends StaticBody2D

class_name BangunanGym

# Gedung Gym Superhero & Dojo Latihan Tinju
# Menyediakan fasilitas interaksi pemain untuk melatih dan meningkatkan
# kemampuan pukulan Jab, Hook, Uppercut, serta daya tahan Stamina/HP.

@onready var visual_sprite: Sprite2D = $Visual
@onready var prompt_label: Label = $PromptLabel
@onready var area_pintu: Area2D = $AreaPintu

var is_player_near: bool = false
var target_player: CharacterBody2D = null

func _ready() -> void:
	add_to_group("gym")
	if prompt_label:
		prompt_label.visible = false
		prompt_label.text = "Ketuk GYM" if KendaliSentuh.aktif() else "[E] Masuk Gym Superhero"
		
	if area_pintu:
		area_pintu.body_entered.connect(_on_body_entered)
		area_pintu.body_exited.connect(_on_body_exited)

func _on_body_entered(body: Node2D) -> void:
	if body.is_in_group("pemain"):
		is_player_near = true
		target_player = body as CharacterBody2D
		if prompt_label:
			prompt_label.visible = true
			
		var hud = get_tree().get_first_node_in_group("hud")
		if hud and hud.has_method("set_interact_target"):
			hud.set_interact_target(self)

func _on_body_exited(body: Node2D) -> void:
	if body.is_in_group("pemain"):
		is_player_near = false
		target_player = null
		if prompt_label:
			prompt_label.visible = false
			
		var hud = get_tree().get_first_node_in_group("hud")
		if hud and hud.has_method("set_interact_target"):
			hud.set_interact_target(null)

func _unhandled_input(event: InputEvent) -> void:
	if not is_player_near:
		return
		
	# Jangan buka jika arena tinju, arena pemilahan, atau dialog lain sedang aktif
	var arena_tinju = get_tree().get_first_node_in_group("arena_tinju")
	if arena_tinju and (arena_tinju.get("is_active") or arena_tinju.get("is_in_combat") or arena_tinju.visible):
		return
		
	var arena_pemilahan = get_tree().get_first_node_in_group("arena_pemilahan")
	if arena_pemilahan and arena_pemilahan.visible:
		return
		
	if event is InputEventKey and event.pressed and not event.echo:
		if event.keycode == KEY_E or event.keycode == KEY_ENTER:
			buka_gym()

func buka_gym() -> void:
	var popup = get_tree().get_first_node_in_group("gym_popup")
	if popup and popup.has_method("buka_popup"):
		popup.buka_popup()
		if prompt_label:
			prompt_label.visible = false
