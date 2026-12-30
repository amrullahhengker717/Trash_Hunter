extends Area2D

class_name StasiunPemilahan

@onready var prompt_label: Label = $PromptLabel
var player_in_range: bool = false
var arena_ref: CanvasLayer = null

func _ready() -> void:
	if prompt_label:
		prompt_label.visible = false
		if KendaliSentuh.aktif():
			prompt_label.text = "Ketuk PILAH"
	body_entered.connect(_on_body_entered)
	body_exited.connect(_on_body_exited)

func _on_body_entered(body: Node2D) -> void:
	if body.is_in_group("pemain"):
		player_in_range = true
		if prompt_label:
			prompt_label.visible = true

func _on_body_exited(body: Node2D) -> void:
	if body.is_in_group("pemain"):
		player_in_range = false
		if prompt_label:
			prompt_label.visible = false

func _unhandled_input(event: InputEvent) -> void:
	if player_in_range and event is InputEventKey and event.pressed and (event.keycode == KEY_E or event.keycode == KEY_ENTER):
		buka_pemilahan()

func buka_pemilahan() -> void:
	if not arena_ref:
		arena_ref = get_tree().get_first_node_in_group("arena_pemilahan") as CanvasLayer
	if arena_ref:
		arena_ref.buka_arena()
