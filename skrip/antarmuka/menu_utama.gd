extends Control

const PREFERENSI := "user://menu.cfg"
const TEKS := {
	"id": {
		"mulai": "MULAI", "opsi": "Opsi", "bantuan": "Panduan", "kredit": "Kredit",
		"bahasa": "Bahasa menu", "kembali": "Kembali", "keluar": "Keluar", "konfirmasi": "Keluar dari game?",
		"panduan": "Gunakan analog kiri untuk bergerak. Dekati monster, lalu tekan Tantang.\n\nDi ring, ketuk untuk jab. Geser ke samping untuk hook atau ke atas untuk uppercut. Tahan analog ke bawah untuk mengisi energi.\n\nKumpulkan sampah dan tekan Pilah untuk menyortirnya. Buka Menu Kota untuk menyetor, membeli skin, dan berlatih.",
		"pembuat": "Ilustrasi menu dibuat dengan bantuan AI.\nHuruf judul oleh Jeremy Tribby (Barlow Condensed).\nDibuat dengan Godot Engine."
	},
	"en": {
		"mulai": "PLAY", "opsi": "Options", "bantuan": "How to Play", "kredit": "Credits",
		"bahasa": "Menu language", "kembali": "Back", "keluar": "Quit", "konfirmasi": "Quit the game?",
		"panduan": "Move with the left stick. Approach a monster and tap Tantang.\n\nTap to jab. Swipe sideways to hook or up for an uppercut. Hold the left stick down to charge.\n\nCollect the litter and tap Pilah to sort it. Open Menu Kota to deposit waste, buy skins and train.",
		"pembuat": "Menu illustration created with AI assistance.\nTitle lettering uses Barlow Condensed by Jeremy Tribby.\nMade with Godot Engine."
	}
}

var bahasa := "id"
var panel := ""
var pemicu: Button
var keluar_otomatis: bool

func _ready() -> void:
	$Sampul.menu = %Menu
	%Mulai.draw.connect(func():
		var c: Vector2 = %Mulai.size*.5+Vector2(102,-2)
		%Mulai.draw_colored_polygon(PackedVector2Array([c+Vector2(-8,-12),c+Vector2(11,0),c+Vector2(-8,12)]),Color("141931"))
	)
	for b: Button in [%Mulai,%Opsi,%Bantuan,%Kredit]:
		b.pivot_offset = b.size*.5
		b.button_down.connect(func(): b.scale = Vector2.ONE*.95)
		b.button_up.connect(func(): b.scale = Vector2.ONE)
		b.modulate.a = 0.
		create_tween().tween_property(b,"modulate:a",1.,.26).set_delay(.29+.07*b.get_index())
	$Ilustrasi.pivot_offset = $Ilustrasi.size*Vector2(.72,.57)
	create_tween().set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT).tween_property($Ilustrasi,"scale",Vector2.ONE,1.1).from(Vector2.ONE*1.125)
	var config := ConfigFile.new()
	if config.load(PREFERENSI) == OK:
		var pilihan = config.get_value("menu", "bahasa", "id")
		if pilihan in TEKS:
			bahasa = pilihan
	keluar_otomatis = get_tree().quit_on_go_back
	get_tree().quit_on_go_back = false
	%Mulai.pressed.connect(on_mulai)
	%Opsi.pressed.connect(_buka.bind("opsi", %Opsi))
	%Bantuan.pressed.connect(_buka.bind("bantuan", %Bantuan))
	%Kredit.pressed.connect(_buka.bind("kredit", %Kredit))
	%Tutup.pressed.connect(_tutup)
	%Keluar.pressed.connect(func(): get_tree().quit())
	%Indonesia.pressed.connect(_pilih_bahasa.bind("id"))
	%English.pressed.connect(_pilih_bahasa.bind("en"))
	resized.connect(_atur_tampilan)
	_atur_tampilan()
	_perbarui_teks()

func _exit_tree() -> void:
	get_tree().quit_on_go_back = keluar_otomatis

func _atur_tampilan() -> void:
	var ilustrasi: TextureRect = $Ilustrasi
	var rasio := ilustrasi.texture.get_size().aspect()
	var tinggi := maxf(minf(size.y,size.x/rasio),size.y*.96)
	ilustrasi.offset_left = size.x - tinggi * rasio
	ilustrasi.offset_top = (size.y - tinggi) * 0.5
	ilustrasi.offset_bottom = -ilustrasi.offset_top
	if OS.get_name() != "Android":
		return
	var aman := DisplayServer.get_display_safe_area()
	if not aman.has_area():
		return
	var layar_ke_menu := get_screen_transform().affine_inverse()
	var awal := (layar_ke_menu * Vector2(aman.position)).clamp(Vector2.ZERO, size)
	var akhir := (layar_ke_menu * Vector2(aman.end)).clamp(awal, size)
	for area: Control in [%SafeArea, %Pusat]:
		area.offset_left = awal.x
		area.offset_top = awal.y
		area.offset_right = akhir.x - size.x
		area.offset_bottom = akhir.y - size.y

func on_mulai() -> void:
	%Mulai.disabled = true
	GameManager.reset_game()
	get_tree().change_scene_to_file("res://adegan/antarmuka/intro_video.tscn")

func _pilih_bahasa(pilihan: String) -> void:
	bahasa = pilihan
	var config := ConfigFile.new()
	config.set_value("menu", "bahasa", bahasa)
	if config.save(PREFERENSI) != OK:
		push_warning("Preferensi bahasa menu gagal disimpan.")
	_perbarui_teks()

func _perbarui_teks() -> void:
	var teks: Dictionary = TEKS[bahasa]
	%Mulai.text = teks.mulai
	%Opsi.text = teks.opsi.to_upper()
	%Bantuan.text = teks.bantuan.to_upper()
	%Kredit.text = teks.kredit.to_upper()
	%Tutup.text = teks.kembali
	%Keluar.text = teks.keluar
	%Indonesia.set_pressed_no_signal(bahasa == "id")
	%English.set_pressed_no_signal(bahasa == "en")
	if panel.is_empty():
		return
	%Judul.text = teks[panel]
	%Bahasa.visible = panel == "opsi"
	%Keluar.visible = panel == "konfirmasi"
	%IsiPanel.visible = panel != "konfirmasi"
	match panel:
		"opsi": %IsiPanel.text = teks.bahasa
		"bantuan": %IsiPanel.text = teks.panduan
		"kredit": %IsiPanel.text = teks.pembuat

func _buka(jenis: String, tombol: Button) -> void:
	pemicu = tombol
	panel = jenis
	%Menu.focus_behavior_recursive = Control.FOCUS_BEHAVIOR_DISABLED
	%Modal.show()
	_perbarui_teks()
	%Tutup.grab_focus()

func _tutup() -> void:
	panel = ""
	%Modal.hide()
	%Menu.focus_behavior_recursive = Control.FOCUS_BEHAVIOR_INHERITED
	pemicu.grab_focus()

func _kembali() -> void:
	if %Modal.visible:
		_tutup()
	else:
		_buka("konfirmasi", %Mulai)

func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_cancel"):
		get_viewport().set_input_as_handled()
		_kembali()

func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_GO_BACK_REQUEST and is_node_ready():
		_kembali()
