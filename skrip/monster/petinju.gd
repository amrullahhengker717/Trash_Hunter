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
	var lama := sprite.get_node_or_null("Wajah")
	if lama:
		lama.free()
	sprite.material = null
	if not GAYA.has(jenis):
		return
	var wajah := kepala(sprite,jenis,261)
	wajah.name = "Wajah"
	sprite.material = pakaian(jenis,-420)
	var ikuti := func():
		var frames := sprite.sprite_frames
		var aksi := sprite.animation
		# Setiap potongan atlas menyimpan jangkar kepala dalam piksel HD.
		var pose := frames.get_frame_texture(aksi,sprite.frame)
		wajah.position = pose.get_meta(&"kepala")
		sprite.material.set_shader_parameter("batas",wajah.position.y+96)
	sprite.frame_changed.connect(ikuti)
	sprite.animation_changed.connect(ikuti)
	wajah.tree_exiting.connect(func():
		sprite.frame_changed.disconnect(ikuti)
		sprite.animation_changed.disconnect(ikuti)
	,CONNECT_ONE_SHOT)
	ikuti.call()
