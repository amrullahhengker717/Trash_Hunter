extends RefCounted

const WAJAH := preload("res://aset/gambar/monster/wajah.png")
const BUSANA := preload("res://skrip/monster/busana.gdshader")
const GAYA := {
	"kardus": [0, Color("e17a35"), Color("584163")],
	"kaleng": [1, Color("408bc9"), Color("243958")],
	"apel": [2, Color("de3055"), Color("27473d")]
}

static func kepala(induk: Node2D, jenis: String, ukuran: float, samping := false) -> Sprite2D:
	var gambar := Sprite2D.new()
	gambar.texture = WAJAH
	gambar.hframes = 3
	gambar.vframes = 2
	gambar.frame = GAYA[jenis][0] + (3 if samping else 0)
	gambar.scale = Vector2.ONE * ukuran / 512.0
	induk.add_child(gambar)
	return gambar

static func pakaian(jenis: String, batas: float) -> ShaderMaterial:
	var bahan := ShaderMaterial.new()
	bahan.shader = BUSANA
	bahan.set_shader_parameter("kaus",GAYA[jenis][1])
	bahan.set_shader_parameter("celana",GAYA[jenis][2])
	bahan.set_shader_parameter("batas",batas)
	return bahan

static func kota(sprite: AnimatedSprite2D, langkah: Node2D, jenis: String) -> void:
	if not GAYA.has(jenis):
		return
	sprite.material = pakaian(jenis,-320)
	kepala(sprite,jenis,222).position = Vector2(0,-412)
	langkah.material = pakaian(jenis,-1000)
	langkah.kepala = kepala(langkah,jenis,78,true)

static func ring(sprite: AnimatedSprite2D, jenis: String) -> void:
	for nama in ["Rangka","Wajah","KepalaBotol"]:
		var lama := sprite.get_node_or_null(nama)
		if lama:
			lama.free()
	# SpriteFrames tetap menjadi jam kontak. Bagian tubuh digambar pada setiap refresh.
	sprite.self_modulate.a = 0.0
	var rangka := preload("res://skrip/monster/gerak_ring.gd").new()
	rangka.name = "Rangka"
	sprite.add_child(rangka)
	var wajah: Sprite2D
	if GAYA.has(jenis):
		wajah = kepala(sprite,jenis,261)
		wajah.name = "Wajah"
		rangka.pasang(sprite,wajah,GAYA[jenis][1],GAYA[jenis][2])
	else:
		wajah = Sprite2D.new()
		wajah.name = "KepalaBotol"
		var kepala_botol := AtlasTexture.new()
		kepala_botol.atlas = preload("res://aset/gambar/monster/plastik/ring_hd_0.webp")
		kepala_botol.region = Rect2(2746,2212,276,242)
		kepala_botol.filter_clip = true
		wajah.texture = kepala_botol
		sprite.add_child(wajah)
		rangka.pasang(sprite,wajah,Color("ae7844"),Color("463c42"))
