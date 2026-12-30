extends Node

const Emblem := preload("res://skrip/pertarungan/emblem.gd")
const SUARA := {
	"ayun":preload("res://aset/suara/ring/ayun.wav"),
	"hantam":preload("res://aset/suara/ring/hantam.wav"),
	"blok":preload("res://aset/suara/ring/blok.wav"),
	"isi":preload("res://aset/suara/ring/isi.wav"),
	"siap":preload("res://aset/suara/ring/siap.wav"),
	"naga":preload("res://aset/suara/ring/naga.wav"),
	"pistol":preload("res://aset/suara/ring/pistol.wav"),
	"petir":preload("res://aset/suara/ring/petir.wav"),
	"es":preload("res://aset/suara/ring/es.wav"),
	"topan":preload("res://aset/suara/ring/topan.wav")
}
var arena
var fx := preload("res://skrip/pertarungan/kilau.gd").new()
var energi := 0.0
var lawan := 0.0
var kuat := false
var isi := AudioStreamPlayer.new()
var bar := ProgressBar.new()
var bar_lawan := ProgressBar.new()
var jurus := Button.new()
var ganti := Button.new()
var suara: Array[AudioStreamPlayer] = []
var kanal := 0
var aktif := -1
var kombo := preload("res://skrip/pertarungan/kombo.gd").new()

func _ready() -> void:
	arena = get_parent()
	var ui: Control = arena.get_node("UI")
	ui.z_index = 4
	ui.add_child(fx)
	fx.pasang(arena.pemain_tinju)
	ui.move_child(fx,0)
	kombo.pasang(self,ui)
	for i in 8:
		var audio := AudioStreamPlayer.new()
		add_child(audio)
		suara.append(audio)
	add_child(isi)
	isi.stream = SUARA.isi
	isi.volume_db = -8
	isi.pitch_scale = 1.0
	for b in [bar,bar_lawan]:
		ui.add_child(b)
		b.show_percentage = false
		b.mouse_filter = Control.MOUSE_FILTER_IGNORE
		if b == bar_lawan:
			b.set_anchors_preset(Control.PRESET_TOP_RIGHT)
			b.fill_mode = ProgressBar.FILL_END_TO_BEGIN
		b.position = Vector2(28 if b == bar else ui.size.x-391,80)
		b.size = Vector2(363,13)
		b.add_theme_stylebox_override("background",kotak(Color("142238")))
		b.add_theme_stylebox_override("fill",kotak(Color("4df2ff") if b==bar else Color("ffad4b")))
	arena.cooldown_bar.position.y = 96
	arena.cooldown_bar.size.y = 4
	arena.isyarat.position.y = 108
	for b in [ganti,jurus]:
		ui.add_child(b)
		b.set_anchors_preset(Control.PRESET_CENTER_BOTTOM)
		b.position = Vector2(ui.size.x*.5+(-144 if b==ganti else -65),ui.size.y-110)
		b.size = Vector2(72 if b==ganti else 188,80)
		b.focus_mode = Control.FOCUS_NONE
		b.add_theme_font_override("font",preload("res://aset/font/barlow_condensed/BarlowCondensed-BlackItalic.ttf"))
		b.add_theme_font_size_override("font_size",21)
		b.add_theme_stylebox_override("normal",kotak(Color("16263e")))
		b.add_theme_stylebox_override("disabled",kotak(Color("13213bf0")))
		b.add_theme_color_override("font_disabled_color",Color("cad9ed"))
		b.add_theme_color_override("font_color",Color("102139"))
	ganti.tooltip_text = "Ganti emblem [Q]" if OS.get_name() != "Android" else ""
	ganti.expand_icon = true
	ganti.icon_alignment = HORIZONTAL_ALIGNMENT_CENTER
	ganti.pressed.connect(ganti_emblem)
	jurus.action_mode = BaseButton.ACTION_MODE_BUTTON_PRESS
	jurus.pressed.connect(lepas)
	arena.btn_block.text = "BLOK\nISI" if OS.get_name()=="Android" else "BLOK / ISI\n[SPASI / B]"
	atur_emblem()

func kotak(warna: Color) -> StyleBoxFlat:
	var gaya := StyleBoxFlat.new()
	gaya.bg_color = warna
	gaya.set_corner_radius_all(7)
	return gaya

func suara_aksi(id: String,db := -6.0,nada := 1.0) -> void:
	var a := suara[kanal]
	kanal = (kanal+1)%suara.size()
	a.stream = SUARA[id]
	a.volume_db = db
	a.pitch_scale = nada
	a.play()

func reset() -> void:
	kombo.reset()
	cairkan()
	energi = 0
	lawan = 0
	kuat = false
	aktif = -1
	fx.isi = -1
	fx.lawan = -1
	fx.padam()
	isi.stop()
	for a in suara:
		a.stop()
	atur_emblem()

func ganti_emblem() -> void:
	if aktif >= 0 or not arena.is_active or arena.combat_resolved:
		return
	GameManager.emblem = (GameManager.emblem+1)%Emblem.NAMA.size()
	GameManager.simpan()
	atur_emblem()

func atur_emblem() -> void:
	var i := GameManager.emblem
	ganti.icon = Emblem.IKON[i]
	fx.warna = Emblem.WARNA[i]
	jurus.add_theme_stylebox_override("normal",kotak(fx.warna))
	tampilkan()

func tampilkan() -> void:
	bar.value = energi
	bar_lawan.value = lawan
	jurus.disabled = energi < 100 or aktif>=0 or arena.attack_cooldown>0
	var tanda := "JURUS" if OS.get_name()=="Android" else "JURUS [F]"
	jurus.text = Emblem.JURUS[GameManager.emblem].to_upper()+"\n"+(tanda if energi>=100 else "ENERGI  %d%%" % int(energi))

func tambah(n: float) -> void:
	var lama := energi
	energi = minf(100.0,energi+n)
	if energi>=100 and lama<100:
		isi.stop()
		suara_aksi("siap",-7,1.09)
		fx.pancar(fx.pusat,fx.warna,-1,1.6)

func perbarui(delta: float, blok: bool) -> void:
	if aktif >= 0:
		kombo.perbarui(delta)
	fx.pusat = fx.to_local(arena.pemain_tinju.to_global(Vector2(0,-510)))
	fx.musuh = fx.to_local(arena.animasi_botol.to_global(Vector2(0,-415)))
	if blok and energi < 100:
		if not isi.playing: isi.play()
		tambah(42.0*delta)
	elif isi.playing:
		isi.stop()
	fx.isi = energi/100.0 if blok or energi>=100 or fx.persiapan>0 else -1.0
	if aktif>=0 and fx.persiapan>0:
		fx.isi = 1.0
	fx.lawan = 1.0 if kuat else -1.0
	tampilkan()

func lepas() -> void:
	if energi<100 or aktif>=0 or arena.attack_cooldown>0 or not arena.is_active or arena.combat_resolved:
		return
	if arena.is_player_busy:
		return
	arena.lepas_block()
	aktif = GameManager.emblem
	energi = 0
	isi.stop()
	kombo.mulai(aktif)
	tampilkan()

func cairkan() -> void:
	fx.beku = false
	var rig = arena.animasi_botol.get_node_or_null("Rangka")
	if rig:
		rig.set_process(true)
	arena.visual_monster.modulate = Color.WHITE

# Terapkan ketika animasi reaksi selesai, sebelum AI memilih serangan berikutnya.
func efek_lanjutan(id: int) -> void:
	if id==Emblem.PETIR:
		arena.monster_state = arena.MonsterState.VULNERABLE
		arena.monster_timer = 1.5
		arena.efek_stun.mulai_stun()
		arena.tampilkan_feedback("Serang balik!",Color.CYAN)
	elif id==Emblem.ES:
		arena.monster_state = arena.MonsterState.BEKU
		arena.monster_timer = 1.0
		fx.beku = true
		arena.animasi_botol.get_node("Rangka").set_process(false)
		arena.visual_monster.modulate = Color("76dfff")
		arena.tampilkan_feedback("Beku",Emblem.WARNA[id])
