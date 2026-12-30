extends CanvasLayer

const JUDUL := ["Profil", "Prestasi", "Bank Sampah", "Toko", "Gym", "Emblem"]
const EMAS := Color("d4ff45")
const HIJAU := Color("55d6bb")
const GELAP := Color("101b2a")
const JUDUL_FONT := preload("res://aset/font/barlow_condensed/BarlowCondensed-BlackItalic.ttf")
const Emblem := preload("res://skrip/pertarungan/emblem.gd")
const KAUS := preload("res://aset/gambar/antarmuka/kaus.svg")
const SARUNG := preload("res://aset/gambar/antarmuka/sarung.svg")
const BIN := [preload("res://aset/gambar/tong_sampah/tong_organik.svg"),preload("res://aset/gambar/tong_sampah/tong_anorganik.svg"),preload("res://aset/gambar/tong_sampah/tong_residu.svg")]
const PUDAR := Color("b8ccda")
var isi: VBoxContainer
var tab := 0
var g := GameManager
var daftar: ScrollContainer
var catatan: Label

func kotak(warna: Color, tepi := 7) -> StyleBoxFlat:
	var gaya := StyleBoxFlat.new()
	gaya.bg_color = warna
	gaya.set_corner_radius_all(tepi)
	gaya.content_margin_left = 18
	gaya.content_margin_right = 18
	gaya.content_margin_top = 9
	gaya.content_margin_bottom = 9
	return gaya

func tombol(wadah: Control, teks: String, aksi: Callable, fokus := false) -> Button:
	var b := Button.new()
	b.text = teks.to_upper()
	b.add_theme_font_override("font",JUDUL_FONT)
	b.focus_mode = Control.FOCUS_NONE
	b.custom_minimum_size = Vector2(108, 50)
	b.add_theme_font_size_override("font_size", 23)
	for state in ["normal","hover","pressed","disabled"]:
		var warna := EMAS if fokus else Color("243549")
		b.add_theme_stylebox_override(state, kotak(warna.lightened(0.12) if state == "hover" else warna))
		b.add_theme_color_override("font_color" if state == "normal" else "font_"+state+"_color", GELAP if fokus else Color.WHITE)
	b.pressed.connect(aksi)
	wadah.add_child(b)
	return b

func teks(wadah: Control, label: String, ukuran := 18, warna := Color.WHITE) -> Label:
	var l := Label.new()
	l.text = label
	l.add_theme_font_size_override("font_size", ukuran)
	l.add_theme_color_override("font_color", warna)
	l.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	wadah.add_child(l)
	return l

func judul(wadah: Control, label: String, ukuran := 32, warna := Color.WHITE) -> Label:
	var l := teks(wadah,label.to_upper(),ukuran,warna)
	l.add_theme_font_override("font",JUDUL_FONT)
	return l

func ikon(wadah: Control, art: Texture2D, ukuran: Vector2) -> TextureRect:
	var gambar := TextureRect.new()
	gambar.texture = art
	gambar.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	gambar.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	gambar.custom_minimum_size = ukuran
	gambar.mouse_filter = Control.MOUSE_FILTER_IGNORE
	wadah.add_child(gambar)
	return gambar

func kartu(wadah: Control, warna := Color("203247")) -> PanelContainer:
	var panel := PanelContainer.new()
	panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	panel.add_theme_stylebox_override("panel",kotak(warna))
	wadah.add_child(panel)
	return panel

func meter(wadah: Control, nilai: int, target: int, warna := HIJAU) -> void:
	var bar := ProgressBar.new()
	bar.max_value = target
	bar.value = nilai
	bar.show_percentage = false
	bar.custom_minimum_size.y = 8
	for bagian in ["fill","background"]:
		var gaya := StyleBoxFlat.new()
		gaya.set_corner_radius_all(3)
		gaya.bg_color = warna if bagian=="fill" else Color("43556a")
		bar.add_theme_stylebox_override(bagian,gaya)
	wadah.add_child(bar)

func atlet(wadah: Control) -> void:
	var art := TextureRect.new()
	art.texture = preload("res://aset/gambar/antarmuka/kartu_atlet.svg")
	art.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	art.custom_minimum_size = Vector2(300,432)
	art.clip_contents = true
	wadah.add_child(art)
	var nomor := judul(art,"LV. %02d" % g.level(),32,Color.WHITE)
	nomor.position = Vector2(10,4)
	nomor.add_theme_constant_override("outline_size",6)
	nomor.add_theme_color_override("font_outline_color",GELAP)
	nomor.z_index = 1
	var hero := AnimatedSprite2D.new()
	hero.sprite_frames = preload("res://aset/gambar/karakter/animasi_jalan.tres")
	hero.play("diam_depan")
	hero.position = Vector2(168,223)
	hero.scale = Vector2.ONE*1.60
	art.add_child(hero)
	g.gaya(hero)
	var pita := Polygon2D.new()
	pita.color = GELAP
	pita.polygon = PackedVector2Array([Vector2(0,346),Vector2(300,302),Vector2(300,440),Vector2(0,440)])
	art.add_child(pita)
	var info := VBoxContainer.new()
	art.add_child(info)
	info.position = Vector2(12,348)
	info.size.x = 272
	judul(info,g.TOKOH,30)
	meter(info,g.xp()%100,100,EMAS)
	teks(info,"%d / 100 XP    •    Level berikutnya" % (g.xp()%100),15,PUDAR)

func _ready() -> void:
	layer = 24
	process_mode = Node.PROCESS_MODE_ALWAYS
	hide()

func tutup() -> void:
	hide()
	get_tree().paused = false

func _input(event: InputEvent) -> void:
	if visible and event.is_action_pressed("ui_cancel"):
		get_viewport().set_input_as_handled()
		tutup()

func buka(idx := 0) -> void:
	if idx == 4:
		tutup()
		get_parent().get_parent().get_node("GymUpgradePopup").buka_popup()
		return
	tab = idx
	get_tree().paused = true
	show()
	for node in get_children():
		node.queue_free()
	var latar := ColorRect.new()
	latar.color = Color("0c1726fa")
	add_child(latar)
	latar.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var pusat := CenterContainer.new()
	latar.add_child(pusat)
	pusat.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var badan := VBoxContainer.new()
	badan.custom_minimum_size = Vector2(1060,578)
	badan.add_theme_constant_override("separation",14)
	pusat.add_child(badan)
	var header := HBoxContainer.new()
	header.add_theme_constant_override("separation",20)
	badan.add_child(header)
	judul(header,"Trash Hunter",44,EMAS)
	judul(header,"%d  POIN" % g.score,25).size_flags_horizontal = 0
	judul(header,"%d  KOIN" % g.koin,25,Color("ffd25a")).size_flags_horizontal = 0
	tombol(header,"Kembali",tutup)
	var nav := HBoxContainer.new()
	nav.add_theme_constant_override("separation",8)
	badan.add_child(nav)
	for i in JUDUL.size():
		tombol(nav,JUDUL[i],buka.bind(i),tab == i).size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var konten := HBoxContainer.new()
	konten.size_flags_vertical = Control.SIZE_EXPAND_FILL
	konten.add_theme_constant_override("separation",24)
	badan.add_child(konten)
	if tab not in [1,5]:
		atlet(konten)
	daftar = ScrollContainer.new()
	daftar.size_flags_vertical = Control.SIZE_EXPAND_FILL
	daftar.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	daftar.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	konten.add_child(daftar)
	isi = VBoxContainer.new()
	isi.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	isi.add_theme_constant_override("separation",8)
	daftar.add_child(isi)
	match tab:
		0: profil()
		1: prestasi()
		2: bank()
		3: toko()
		5: emblem()
	isi.modulate.a = 0
	create_tween().set_pause_mode(Tween.TWEEN_PAUSE_PROCESS).tween_property(isi,"modulate:a",1.0,0.14)

func kisi(kolom: int) -> GridContainer:
	var grid := GridContainer.new()
	grid.columns = kolom
	grid.add_theme_constant_override("h_separation",10)
	grid.add_theme_constant_override("v_separation",10)
	isi.add_child(grid)
	return grid

func prestasi() -> void:
	var manajer = get_tree().get_first_node_in_group("achievement_manager")
	judul(isi,"Prestasi    %d / %d" % [g.prestasi.size(),manajer.ACHIEVEMENTS.size()])
	var capaian := {
		"bank":[g.setoran,3],"level":[g.level(),3],"first_ko":[g.total_lifetime_monsters,1],
		"first_sort":[g.total_lifetime_perfect_sorts,1],"stamina_boost":[g.max_hp,165],
		"veteran_patrol":[g.total_lifetime_monsters,3],"eco_champion":[g.rekor,5],
		"gym_member":[g.jab_level+g.hook_level+g.uppercut_level+g.stamina_level-4,1]
	}
	for id in manajer.ACHIEVEMENTS:
		var a = manajer.ACHIEVEMENTS[id]
		var punya: bool = g.prestasi.has(id)
		var row := HBoxContainer.new()
		row.add_theme_constant_override("separation",18)
		isi.add_child(row)
		var n := mini(capaian[id][0],capaian[id][1])
		var info := VBoxContainer.new()
		info.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		row.add_child(info)
		teks(info,a.title,19)
		teks(info,a.desc,15,PUDAR)
		var status := teks(row,"Selesai" if punya else "%d / %d" % [n,capaian[id][1]],17,HIJAU if punya else PUDAR)
		status.size_flags_horizontal = Control.SIZE_SHRINK_END
		var poin := teks(row,"+%d poin" % a.bonus,16,Color("ffce72"))
		poin.size_flags_horizontal = Control.SIZE_SHRINK_END
		poin.custom_minimum_size.x = 110
		isi.add_child(HSeparator.new())

func emblem() -> void:
	teks(isi,"Tahan Blok untuk mengisi energi, lalu tekan Jurus saat penuh.",18,PUDAR)
	for i in Emblem.NAMA.size():
		var row := HBoxContainer.new()
		isi.add_child(row)
		row.add_theme_constant_override("separation",18)
		ikon(row,Emblem.IKON[i],Vector2(60,60))
		var info := VBoxContainer.new()
		info.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		row.add_child(info)
		judul(info, Emblem.JURUS[i],24,Emblem.WARNA[i])
		teks(info,Emblem.INFO[i],16,PUDAR)
		var b := tombol(row, "Dipakai" if g.emblem == i else "Pakai",pakai_emblem.bind(i),g.emblem == i)
		b.disabled = g.emblem == i
		b.custom_minimum_size.x = 142
		isi.add_child(HSeparator.new())

func pakai_emblem(i: int) -> void:
	g.emblem = i
	g.simpan()
	buka(5)

func bank() -> void:
	judul(isi,"Bank sampah    /    %d disetor" % g.setoran)
	var grid := kisi(3)
	for i in 3:
		var info := VBoxContainer.new()
		kartu(grid).add_child(info)
		ikon(info,BIN[i],Vector2(115,128))
		judul(info,["Organik","Anorganik","Residu"][i],24).horizontal_alignment = 1
		teks(info,["Kompos","Daur ulang","Pengolahan akhir"][i],15,PUDAR).horizontal_alignment = 1
	teks(isi,"%d siap disetor    •    20 koin per pilahan benar" % g.siap_setor,18)
	if g.siap_setor > 0:
		tombol(isi,"Setor  +%d koin" % (20*g.siap_setor),func():
			g.setor()
			buka(2)
		,true)
	tombol(isi,"Pilah isi tas",func():
		tutup()
		get_parent().buka_arena_pemilahan()
	,g.siap_setor == 0)

func toko() -> void:
	judul(isi,"Koleksi    %d / %d" % [g.koleksi.size(),g.TOKO.size()])
	var grid := kisi(3)
	for id in g.TOKO:
		var item = g.TOKO[id]
		var punya: bool = id in g.koleksi
		var aktif: bool = id == g.get(item[0])
		var box := VBoxContainer.new()
		kartu(grid,Color("19463f") if aktif else Color("203247")).add_child(box)
		var gambar := ikon(box,SARUNG if item[0]=="sarung" else KAUS,Vector2(80,75))
		gambar.modulate = Color("ff584b") if id=="Merah" else Color(item[3])
		judul(box,id,24).horizontal_alignment = 1
		if aktif:
			teks(box,"Dipakai",17,EMAS).horizontal_alignment = 1
		elif punya or (g.level() >= item[1] and g.koin >= item[2]):
			tombol(box,"Pakai" if punya else "Beli  %d koin" % item[2],belanja.bind(id),true)
		else:
			teks(box,"Lv. %d   /   %d koin" % [item[1],item[2]],16,PUDAR).horizontal_alignment = 1

func belanja(id: String) -> void:
	var y := daftar.scroll_vertical
	g.pakai(id)
	buka(3)
	daftar.set_deferred("scroll_vertical",y)

func profil() -> void:
	judul(isi,"Profil  /  "+g.profil)
	var grid := kisi(3)
	for data in [["Monster kalah",g.total_lifetime_monsters],["Pilahan benar",g.total_lifetime_perfect_sorts],["Rekor beruntun",g.rekor]]:
		var box := VBoxContainer.new()
		kartu(grid).add_child(box)
		judul(box,"%02d" % data[1],38,EMAS)
		teks(box,data[0],16,PUDAR)
	judul(isi,"Misi patroli",25)
	for m in [["Kalahkan monster",g.monsters_defeated,20],["Pilah sampah dengan benar",g.total_trash_sorted,30]]:
		teks(isi,"%s     +%d XP     •     %d / 3" % [m[0],m[2],mini(3,m[1])],16)
		meter(isi,m[1],3)
	teks(isi,"Kosongkan tas untuk menuntaskan patroli.",15,PUDAR)
	var tambah := HBoxContainer.new()
	isi.add_child(tambah)
	var nama := LineEdit.new()
	nama.add_theme_stylebox_override("normal",kotak(Color("25364b")))
	nama.placeholder_text = "Nama profil lokal baru"
	nama.max_length = 16
	nama.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	tambah.add_child(nama)
	tombol(tambah,"Tambah profil",func():
		var n := nama.text.strip_edges()
		if g.arsip.has_section("p_"+n) or n.is_empty() or not n.is_valid_filename() or "[" in n or "]" in n:
			catatan.text = "Pilih nama lain tanpa simbol khusus."
			return
		ganti(n)
	,true)
	catatan = teks(isi,"Ganti profil untuk patroli baru. Progres tiap pemain tersimpan di perangkat ini.",16,EMAS)
	for key in g.arsip.get_sections():
		if key.begins_with("p_") and key != "p_"+g.profil:
			tombol(isi,"Main sebagai "+key.substr(2),ganti.bind(key.substr(2)))

	tombol(isi,"Kembali ke menu utama",func():
		tutup()
		get_tree().change_scene_to_file("res://adegan/antarmuka/menu_utama.tscn")
	)

func ganti(nama: String) -> void:
	g.pilih_profil(nama)
	tutup()
	get_tree().reload_current_scene()
