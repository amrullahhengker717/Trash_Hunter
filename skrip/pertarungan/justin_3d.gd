extends AnimatedSprite2D

# Kamera mengorbit ring dalam 3D. Justin selalu memakai lembar pose asli
# dari arena, diproyeksikan tegak di sumbu tengah ring menghadap kamera.
const E := preload("res://skrip/pertarungan/emblem.gd")
# Akhir ketukan, animasi, fraksi menuju kontak, fraksi untuk menarik tangan.
const KETUKAN := [
	[[.32,&"block",.69,1.],[.59,&"block",.65,1.],[1.,&"uppercut_kanan",.72,.65]],
	[[.35,&"jab_kiri",.62,1.],[.68,&"jab_kanan",.57,1.],[1.,&"jab_kiri",.38,.92]],
	[[.54,&"hook_kiri",.66,.85],[1.,&"hook_kanan",.48,1.]],
	[[.62,&"block",.52,.98],[1.,&"hook_kanan",.58,.72]],
	[[.41,&"hook_kanan",.54,1.],[1.,&"hook_kiri",.49,1.]],
	[[.42,&"dodge_kiri",.62,.68],[1.,&"uppercut_kanan",.54,.89]]
]
var pusat := Vector2.ZERO
var tangan := [Vector2.ZERO,Vector2.ZERO]

func pasang(asli: AnimatedSprite2D) -> void:
	sprite_frames = asli.sprite_frames
	material = asli.material
	texture_filter = asli.texture_filter
	offset = asli.offset

func pose(id: int, t: float, kamera: Camera3D) -> void:
	var mulai := 0.
	var dorong := 0.
	var sisi := 1.
	for ketuk in KETUKAN[id]:
		var akhir: float = ketuk[0]
		if t>akhir:
			mulai = akhir
			continue
		animation = ketuk[1]
		var u := inverse_lerp(mulai,akhir,t)
		var batas: float = ketuk[2]
		var n := sprite_frames.get_frame_count(animation)
		var kontak := n-1 if animation==&"block" else n>>1
		for i in n:
			if sprite_frames.get_frame_texture(animation,i).has_meta(&"kontak"):
				kontak = i
				break
		var maju := smoothstep(0.,batas,u)
		var balik := smoothstep(batas,1.,u)
		var f := lerpf(kontak*maju*ketuk[3],0. if animation==&"block" else n-1.,balik)
		set_frame_and_progress(floori(f),fmod(f,1.))
		dorong = maju-balik
		sisi = -1. if String(animation).ends_with("kiri") else 1.
		break
	var dada := Vector3(0,2.23,0)
	var piksel := kamera.unproject_position(dada)
	var ukuran := piksel.distance_to(kamera.unproject_position(dada+kamera.global_basis.y))
	var k := ukuran*3.7/sprite_frames.get_frame_texture(&"idle",0).get_height()
	var angkat := dorong if id==E.METEOR and t>.42 else 0.
	var ayun := sin(TAU*t)*(.32 if id==E.TOPAN else .125)
	pusat = piksel+Vector2(ayun+.095*sisi*dorong,-angkat*.29+.046*cos(TAU*t))*ukuran
	rotation = ayun*.48+.065*sisi*dorong
	scale = Vector2.ONE*k
	position = pusat+Vector2(0,2.23*ukuran).rotated(rotation)
	for i in 2:
		var s := -1. if i==0 else 1.
		var gerak := dorong if sisi==s else 0.
		var arah := Vector2(s*(.56-.26*gerak),-.35-.32*gerak-angkat*.62)
		tangan[i] = pusat+arah.rotated(rotation)*ukuran-Vector2(576,324)
