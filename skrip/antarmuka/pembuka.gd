extends ColorRect

const MENU := "res://adegan/antarmuka/menu_utama.tscn"
var selesai := false
var waktu := 0.

func _ready() -> void:
	var config := ConfigFile.new()
	if config.load("user://menu.cfg")==OK and config.get_value("menu","bahasa","id")=="en":
		$Lewati.text = "SKIP  >>"
	$Lewati.pressed.connect(lanjut)
	$Layar/Film.finished.connect(lanjut)
	$Layar/Film.play()

func _process(dt: float) -> void:
	waktu += dt
	# Hindari layar kosong jika dekoder perangkat tidak dapat berjalan.
	if waktu>10. or (waktu>.25 and not $Layar/Film.is_playing()): lanjut()

func _unhandled_input(e: InputEvent) -> void:
	if e.is_action_pressed("ui_accept") or e.is_action_pressed("ui_cancel") or (e is InputEventScreenTouch and e.pressed) or (e is InputEventMouseButton and e.pressed):
		get_viewport().set_input_as_handled()
		lanjut()

func lanjut() -> void:
	if selesai: return
	selesai = true
	$Layar/Film.stop()
	get_tree().change_scene_to_file(MENU)
