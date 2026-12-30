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
	[["jab",1,5,.19,.13],["hook",-1,7,.24,.16],["jab",1,5,.17,.14],["uppercut",-1,29,.78,.66]],
	[["jab",1,11,.21,.12],["jab",-1,11,.17,.12],["jab",1,17,.32,.34]],
	[["jab",-1,5,.16,.12],["jab",1,5,.15,.11],["hook",-1,7,.22,.14],["hook",1,14,.32,.34]],
	[["hook",1,9,.29,.18],["jab",-1,6,.18,.14],["hook",1,20,.48,.38]],
	[["hook",-1,7,.28,.15],["hook",1,8,.24,.18],["uppercut",-1,17,.38,.37]],
	[["jab",1,5,.18,.14],["hook",-1,7,.27,.16],["uppercut",1,8,.31,.24],["meteor",1,24,.68,.46]]
]
const WARNA := [Color("ff7146"),Color("ffcb55"),Color("ac9aff"),Color("66e1ff"),Color("5ce7ab"),Color("ff5575")]
const IKON := [
	preload("res://aset/gambar/emblem/naga.svg"),
	preload("res://aset/gambar/emblem/pistol.svg"),
	preload("res://aset/gambar/emblem/petir.svg"),
	preload("res://aset/gambar/emblem/es.svg"),
	preload("res://aset/gambar/emblem/topan.svg"),
	preload("res://aset/gambar/emblem/meteor.svg")
]
