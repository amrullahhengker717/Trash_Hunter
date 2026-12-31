extends RefCounted

enum { NAGA, PISTOL, PETIR, ES, TOPAN, METEOR }
const NAMA := ["Naga","Pistol","Petir","Es","Topan","Meteor"]
const JURUS := ["Naga Bara","Tiga Tembakan","Sambar Kilat","Tinju Beku","Pusaran Angin","Meteor Tinju"]
const INFO := [
	"Tiga pukulan dan uppercut naga sambil melompat.",
	"Tiga jab yang menembakkan peluru energi.",
	"Serangan kilat yang membuat lawan limbung.",
	"Bekukan lawan selama 1 detik jika kombo masuk.",
	"Dua hook dan uppercut yang memulihkan hingga 12 HP.",
	"Jatuhkan sarung tinju raksasa setelah tiga pukulan."
]
# Setiap baris berisi jenis pukulan, sisi relatif, damage, waktu ke kontak dan pemulihan.
const KOMBO := [
	[["jab",1,5,.21,.17],["hook",-1,7,.29,.21],["jab",1,5,.20,.17],["uppercut",-1,29,1.76,.81]],
	[["jab",1,11,.23,.15],["jab",-1,11,.20,.15],["jab",1,17,.71,.46]],
	[["jab",-1,5,.18,.15],["jab",1,5,.17,.14],["hook",-1,7,.25,.17],["hook",1,14,.76,.47]],
	[["hook",1,9,.33,.21],["jab",-1,6,.21,.17],["hook",1,20,.88,.48]],
	[["hook",-1,7,.32,.18],["hook",1,8,.29,.21],["uppercut",-1,17,.92,.51]],
	[["jab",1,5,.21,.17],["hook",-1,7,.32,.20],["uppercut",1,8,.37,.28],["meteor",1,24,2.05,.78]]
]
# Jeda kontak merupakan bagian dari waktu pemulihan, bukan tambahan cooldown.
const TAHAN := [.093, .052, .071, .066, .059, .104]
const WARNA := [Color("ff7146"),Color("ffcb55"),Color("ac9aff"),Color("66e1ff"),Color("5ce7ab"),Color("ff5575")]
const IKON := [
	preload("res://aset/gambar/emblem/naga.svg"),
	preload("res://aset/gambar/emblem/pistol.svg"),
	preload("res://aset/gambar/emblem/petir.svg"),
	preload("res://aset/gambar/emblem/es.svg"),
	preload("res://aset/gambar/emblem/topan.svg"),
	preload("res://aset/gambar/emblem/meteor.svg")
]
