extends RefCounted

const WAJAH := preload("res://aset/gambar/monster/wajah.png")
const BUSANA := preload("res://skrip/monster/busana.gdshader")
const GAYA := {
	"kardus": [0, Color("e17a35"), Color("584163")],
	"kaleng": [1, Color("408bc9"), Color("243958")],
	"apel": [2, Color("de3055"), Color("27473d")]
}

# Titik kepala dalam koordinat lembar pose, satu per keyframe.
const TITIK := [
	Vector2(58,44),Vector2(180,46),Vector2(303,45),Vector2(427,53),Vector2(549,44),Vector2(671,44),Vector2(778,51),
	Vector2(40,61),Vector2(179,44),Vector2(305,44),Vector2(439,50),Vector2(565,62),Vector2(673,47),Vector2(797,49),
	Vector2(58,46),Vector2(178,46),Vector2(305,45),Vector2(429,46),Vector2(548,45),Vector2(675,45),Vector2(798,45),
	Vector2(56,48),Vector2(179,53),Vector2(305,49),Vector2(430,45),Vector2(551,49),Vector2(672,54),Vector2(797,50),
	Vector2(60,45),Vector2(180,61),Vector2(307,51),Vector2(430,48),Vector2(548,45),Vector2(676,62),Vector2(797,51),
	Vector2(45,48),Vector2(178,45)
]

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

static func titik(frame: AtlasTexture) -> Vector2:
	var sel := frame.region.position / Vector2(255,273)
	var i := int(sel.x) + int(sel.y)*7
	return TITIK[i] * (1785.0/860) - Vector2(frame.region.position.x,2) + Vector2(-116.14,-266)

static func ring(sprite: AnimatedSprite2D, jenis: String) -> void:
	var lama := sprite.get_node_or_null("Wajah")
	if lama:
		lama.free()
	sprite.material = null
	if not GAYA.has(jenis):
		return
	var wajah := kepala(sprite,jenis,87)
	wajah.name = "Wajah"
	sprite.material = pakaian(jenis,-140)
	var ikuti := func():
		var frames := sprite.sprite_frames
		var aksi := sprite.animation
		var awal := sprite.frame - sprite.frame%3
		var akhir := mini(awal+3,frames.get_frame_count(aksi)-1)
		var a := titik(frames.get_frame_texture(aksi,awal))
		var b := titik(frames.get_frame_texture(aksi,akhir))
		wajah.position = a.lerp(b,float(sprite.frame-awal)/3.0)
		sprite.material.set_shader_parameter("batas",wajah.position.y+32)
	sprite.frame_changed.connect(ikuti)
	sprite.animation_changed.connect(ikuti)
	wajah.tree_exiting.connect(func():
		sprite.frame_changed.disconnect(ikuti)
		sprite.animation_changed.disconnect(ikuti)
	,CONNECT_ONE_SHOT)
	ikuti.call()
