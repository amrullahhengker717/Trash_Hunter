extends Control

const TARGET_SCENE := "res://adegan/kota/distrik_tahap_awal.tscn"
# Waktu takarir mengikuti trek suara di intro_cerita.ogv.
const TAKARIR := [
	[1.24, "Bu Guru", "Coba tebak, kulit pisang ini masuk tong yang mana?"],
	[5.1, "", ""],
	[5.94, "Bu Guru", "Iya, yang hijau. Kulit pisang bisa kita olah jadi kompos."],
	[10.95, "", ""],
	[11.30, "Bu Guru", "Nah, kalau botol plastik, kosongin dulu."],
	[14.77, "Bu Guru", "Terus masukin ke tong biru."],
	[17.13, "Bu Guru", "Biar nanti bisa didaur ulang."],
	[20.13, "", ""],
	[21.25, "Bu Guru", "Eh… kok gelap?"],
	[22.97, "Bu Guru", "Anak-anak, menjauh dari jendela!"],
	[25.36, "", ""],
	[26.32, "Warga", "Eh, itu apa? Coba lihat ke atas!"],
	[29.08, "", ""],
	[35.87, "Master Bottle", "Kok pada lari?"],
	[37.51, "Master Bottle", "Yang buang aku di sini kan kalian."],
	[41.72, "", ""],
	[41.98, "Bu Guru", "Awas! Mundur dulu!"],
	[44.61, "Bu Guru", "Gerbangnya ketutup sampah!"],
	[47.30, GameManager.TOKOH, "Aku nggak bisa biarin mereka terjebak di sana."],
	[50.21, "", ""],
	[51.45, GameManager.TOKOH, "Master Bottle!"],
	[52.85, GameManager.TOKOH, "Buka gerbangnya!"],
	[54.49, GameManager.TOKOH, "Biar mereka keluar."],
	[56.14, GameManager.TOKOH, "Lawan aku aja."],
	[57.62, GameManager.TOKOH, "Aku sendirian."],
	[59.26, "", ""],
	[59.51, "Master Bottle", "Hah? Sendirian?"],
	[61.87, "Master Bottle", "Coba lihat dulu siapa aja yang kubawa."],
	[65.76, "", ""],
]

@onready var film: VideoStreamPlayer = $Bingkai/Film
@onready var pembicara: Label = $Takarir/Pembicara
@onready var ucapan: Label = $Takarir/Ucapan
var takarir_berikut := 0
var selesai := false
var panel: StyleBoxFlat
var babak := preload("res://skrip/antarmuka/babak.gd").new()

func _ready() -> void:
	$Takarir.hide()
	panel = $Takarir.get_theme_stylebox("panel").duplicate()
	$Takarir.add_theme_stylebox_override("panel",panel)
	$TopBar/BtnLewati.pressed.connect(selesaikan_intro)
	film.finished.connect(selesaikan_intro)
	suasana()
	babak.film = film
	add_child(babak)
	move_child(babak,$Takarir.get_index())
	film.play()

func _process(_delta: float) -> void:
	var t := film.stream_position
	babak.waktu = t
	babak.queue_redraw()
	if t < 26:
		var gelap := smoothstep(19.6,22.0,t)*(1.0-smoothstep(23.0,25.5,t))
		kilat.color = Color(0.04,0.09,0.24,gelap*0.23)
	else:
		var getar := smoothstep(32.84,33.0,t)*(1.0-smoothstep(33.0,33.73,t))
		film.pivot_offset = film.size/2
		film.scale = Vector2.ONE * (1.0+0.04*getar)
		film.rotation = sin(t*48.0)*0.014*getar
		kilat.color = Color(1.0,0.81,0.53,getar*getar*0.19)
	while takarir_berikut < TAKARIR.size() and film.stream_position >= TAKARIR[takarir_berikut][0]:
		pembicara.text = TAKARIR[takarir_berikut][1]
		ucapan.text = TAKARIR[takarir_berikut][2]
		var warna := Color("ffcd58")
		if pembicara.text=="Master Bottle": warna = Color("ff6956")
		if pembicara.text==GameManager.TOKOH: warna = Color("44f4d3")
		panel.border_color = warna
		pembicara.add_theme_color_override("font_color",warna)
		$Takarir.visible = not ucapan.text.is_empty()
		if $Takarir.visible:
			$Takarir.modulate.a = .15
			var muncul := create_tween().set_parallel()
			muncul.tween_property($Takarir,"modulate:a",1.,.12)
			var seru := pembicara.text==GameManager.TOKOH
			$Takarir.pivot_offset = $Takarir.size*.5
			$Takarir.scale = Vector2.ONE*(.91 if seru else 1.)
			muncul.tween_property($Takarir,"scale",Vector2.ONE,.18).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		takarir_berikut += 1

func _unhandled_key_input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_cancel") or event.is_action_pressed("ui_accept"):
		get_viewport().set_input_as_handled()
		selesaikan_intro()

func selesaikan_intro() -> void:
	if selesai:
		return
	selesai = true
	film.stop()
	GameManager.reset_game()
	get_tree().change_scene_to_file(TARGET_SCENE)

var kilat: ColorRect

func suasana() -> void:
	kilat = ColorRect.new()
	add_child(kilat)
	move_child(kilat,$Takarir.get_index())
	kilat.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	kilat.mouse_filter = Control.MOUSE_FILTER_IGNORE
	kilat.color = Color.TRANSPARENT
