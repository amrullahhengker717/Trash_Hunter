extends Node2D

class_name PemainBelakangRig

signal action_finished(action_name: String)
signal impact_frame_reached(action_name: String)

@onready var anim_player: AnimationPlayer = $Animasi
@onready var torso_joint: Node2D = $TorsoJoint
@onready var kepala_joint: Node2D = $TorsoJoint/KepalaJoint
@onready var siku_kiri: Node2D = $TorsoJoint/BahuKiri/SikuKiri
@onready var siku_kanan: Node2D = $TorsoJoint/BahuKanan/SikuKanan

var current_action: String = "idle"
var is_blocking: bool = false

func _ready() -> void:
	if anim_player:
		anim_player.animation_finished.connect(_on_animation_finished)
		anim_player.play("idle")

func play_action(action_name: String) -> void:
	if not anim_player:
		return
		
	current_action = action_name
	if action_name == "block":
		is_blocking = true
		anim_player.play("block")
	else:
		is_blocking = false
		if anim_player.has_animation(action_name):
			anim_player.stop()
			anim_player.play(action_name)
		else:
			anim_player.play("idle")

func stop_block() -> void:
	if is_blocking:
		is_blocking = false
		current_action = "idle"
		if anim_player:
			anim_player.play("idle")

func _on_animation_finished(anim_name: StringName) -> void:
	action_finished.emit(String(anim_name))
	if anim_name != "idle" and anim_name != "block" and anim_name != "knockdown":
		current_action = "idle"
		if anim_player:
			anim_player.play("idle")

func get_current_anim() -> String:
	return current_action
