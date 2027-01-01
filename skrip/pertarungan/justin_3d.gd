extends Node3D

# Ukuran model dalam satuan lokal. Sumbu +Z menghadap lawan.
const E := preload("res://skrip/pertarungan/emblem.gd")
const TINTA := "1b1426"
const KULIT := "ffb172"
const RAMBUT := "372338"
const MERAH := "eb163b"
const PUTIH := "fff8e9"
var bentuk := SphereMesh.new()
var duri := CylinderMesh.new()
var cat := {}
var badan := Node3D.new()
var kepala := Node3D.new()
var mulut: MeshInstance3D
var tangan: Array[Node3D] = []
var ruas: Array[MeshInstance3D] = []
var kaki: Array[MeshInstance3D] = []

func buat(parent: Node3D, p: Vector3, r: Vector3, warna: String, lancip := false) -> MeshInstance3D:
	var m := MeshInstance3D.new()
	if not cat.has(warna):
		var bahan := ShaderMaterial.new()
		bahan.shader = preload("res://skrip/pertarungan/tinta.gdshader")
		bahan.set_shader_parameter("cat",Color(warna))
		cat[warna] = bahan
	m.mesh = duri if lancip else bentuk
	m.material_override = cat[warna]
	m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	parent.add_child(m)
	m.position = p
	m.scale = r
	return m

func _ready() -> void:
	bentuk.radius = 1.
	bentuk.height = 2.
	bentuk.radial_segments = 24
	bentuk.rings = 14
	duri.top_radius = .02
	duri.bottom_radius = 1.
	duri.radial_segments = 10
	duri.height = 2.
	add_child(badan)
	badan.add_child(kepala)
	kepala.position = Vector3(0,1.14,.055)
	buat(badan,Vector3(0,.54,0),Vector3(.17,.31,.17),KULIT)
	buat(badan,Vector3(0,.03,0),Vector3(.495,.69,.327),"f3f3ff")
	buat(badan,Vector3(0,-.31,0),Vector3(.46,.28,.33),"f3f3ff")
	buat(badan,Vector3(0,-.53,0),Vector3(.444,.149,.302),"39243a")
	buat(badan,Vector3(0,-.635,0),Vector3(.462,.247,.32),"a71c37")
	buat(badan,Vector3(0,.115,.327),Vector3(.064,.38,.032),MERAH)
	buat(badan,Vector3(.218,.21,.293),Vector3(.078,.085,.018),"e7472c")
	for s: float in [-1.,1.]:
		buat(badan,Vector3(s*.12,.431,.232),Vector3(.123,.17,.06),PUTIH,true).rotation.z = s*2.86
		var zap := Vector3(s*.458,.135,-s*.26)
		buat(self,zap,Vector3(.209,.13,.326),TINTA)
		buat(self,zap+Vector3(0,-.065,.02),Vector3(.218,.063,.345),PUTIH)
		buat(self,zap+Vector3(0,.063,.057),Vector3(.214,.082,.21),"303052")
		for i in 3:
			buat(self,zap+Vector3(0,.14-i*.011,.05+.05*i),Vector3(.142,.023,.024),PUTIH)
		kaki.append(buat(self,Vector3.ZERO,Vector3.ONE,"aa1e38"))
		kaki.append(buat(self,Vector3.ZERO,Vector3.ONE,KULIT))
		kaki.append(buat(self,Vector3.ZERO,Vector3.ONE,PUTIH))
		ruas.append(buat(self,Vector3.ZERO,Vector3.ONE,KULIT))
		ruas.append(buat(self,Vector3.ZERO,Vector3.ONE,"f3f3ff"))
		ruas.append(buat(self,Vector3.ZERO,Vector3.ONE,KULIT))
		var g := Node3D.new()
		add_child(g)
		tangan.append(g)
		buat(g,Vector3(0,-.27,0),Vector3(.233,.186,.224),"941730")
		buat(g,Vector3(0,-.216,0),Vector3(.253,.072,.245),PUTIH)
		buat(g,Vector3.ZERO,Vector3(.315,.327,.303),"f22337")
		buat(g,Vector3(-.215*s,-.06,-.105),Vector3(.153,.205,.167),"cc1434").rotation.z = -.6*s
		buat(g,Vector3(0,-.108,-.226),Vector3(.219,.126,.084),"9b1831")
		buat(g,Vector3(0,-.07,-.242),Vector3(.196,.031,.082),TINTA)
	cat["f22337"].set_shader_parameter("kilap",.59)
	buat(kepala,Vector3.ZERO,Vector3(.563,.551,.523),KULIT)
	buat(kepala,Vector3(0,.06,-.147),Vector3(.619,.598,.517),RAMBUT)
	for s: float in [-1.,1.]:
		buat(kepala,Vector3(s*.547,-.086,.019),Vector3(.135,.165,.089),KULIT)
		buat(kepala,Vector3(s*.601,-.084,.087),Vector3(.053,.09,.019),"c95a45")
		var ojo := Node3D.new()
		kepala.add_child(ojo)
		ojo.position = Vector3(s*.217,-.065,.463)
		ojo.rotation.y = s*.366
		buat(ojo,Vector3.ZERO,Vector3(.162,.142,.036),TINTA).rotation.z = .19*s
		buat(ojo,Vector3(0,-.009,.012),Vector3(.15,.129,.037),PUTIH).rotation.z = .19*s
		buat(ojo,Vector3(-.032*s,.006,.038),Vector3(.08,.121,.033),TINTA)
		buat(ojo,Vector3(-.041*s,.059,.069),Vector3(.021,.025,.008),"ffffff")
		buat(ojo,Vector3(-.01*s,.126,.057),Vector3(.211,.043,.043),TINTA).rotation.z = .412*s
		for j in 4:
			buat(kepala,Vector3(s*(.495+.022*j),.067-j*.026,-.261+j*.154),Vector3(.116,.171,.136),RAMBUT,true).rotation.z = s*(2.16+j*.26)
		buat(kepala,Vector3(s*.281,.166,.426),Vector3(.158,.18,.097),RAMBUT,true).rotation.z = s*2.65
	buat(kepala,Vector3(0,-.175,.495),Vector3(.049,.05,.046),"ec8857")
	mulut = buat(kepala,Vector3(0,-.298,.442),Vector3(.115,.025,.033),TINTA)
	mulut.rotation.x = .53
	buat(kepala,Vector3(0,.213,.482),Vector3(.114,.152,.076),RAMBUT,true).rotation.z = 2.76
	# Topi terbalik, panel samping, lubang belakang dan kancing.
	buat(kepala,Vector3(0,.395,-.045),Vector3(.674,.479,.672),MERAH)
	buat(kepala,Vector3(0,.242,-.596),Vector3(.625,.068,.485),"bc1331").rotation.x = -.1
	buat(kepala,Vector3(0,.403,-.055),Vector3(.424,.502,.72),PUTIH)
	buat(kepala,Vector3(0,.375,.633),Vector3(.169,.166,.057),TINTA)
	buat(kepala,Vector3(0,.269,.653),Vector3(.23,.052,.055),MERAH)
	buat(kepala,Vector3(0,.902,-.05),Vector3(.077,.046,.077),MERAH)

func kostum() -> void:
	cat["f3f3ff"].set_shader_parameter("cat",Color(GameManager.TOKO[GameManager.baju][3]))
	var merah := GameManager.sarung=="Merah"
	var utama := Color("f22337") if merah else Color(GameManager.TOKO[GameManager.sarung][3])
	for kode in ["941730","f22337","cc1434","9b1831"]:
		cat[kode].set_shader_parameter("cat",Color(kode) if merah else utama*Color(kode).r)

func sambung(m: MeshInstance3D, awal: Vector3, akhir: Vector3, r: float) -> void:
	var sumbu := akhir-awal
	var basis := Basis(Quaternion(Vector3.UP,sumbu.normalized()))
	m.transform = Transform3D(basis.scaled_local(Vector3(r,sumbu.length()*.5+r*.62,r)),(awal+akhir)*.5)

func pose(id: int,t: float) -> void:
	var isi := smoothstep(.02,.55,t)
	var lepas := smoothstep(.57,.82,t)
	var tahan := isi-lepas
	var ketuk := maxf(smoothstep(.06,.22,t)*(1.-smoothstep(.22,.34,t)),smoothstep(.34,.48,t)*(1.-smoothstep(.48,.62,t)))
	var putar := .31*sin(PI*2.*t)
	if id==E.TOPAN: putar += .79*sin(t*TAU)
	if id==E.PETIR: putar -= .52*tahan
	badan.position = Vector3(.12*sin(t*TAU),1.68-.22*tahan+.038*sin(t*PI*3.),.09*tahan)
	badan.rotation = Vector3(.135+.22*tahan,putar,-.115*cos(t*TAU))
	kepala.rotation = Vector3(-.105+.14*tahan-.126*lepas,-.74*putar,.103*cos(t*TAU))
	mulut.scale.y = .021+.063*lepas*(1.-smoothstep(.89,1.,t))
	for i in 2:
		var s := -1. if i==0 else 1.
		var pangkal := badan.transform*Vector3(.213*s,-.65,0)
		var tumit := Vector3(.458*s,.204,-s*.26)
		var lutut := pangkal.lerp(tumit,.49)+Vector3(.092*s,0,.172+.17*tahan)
		sambung(kaki[i*3],pangkal,lutut,.218)
		sambung(kaki[i*3+1],lutut,tumit,.127)
		sambung(kaki[i*3+2],lutut.lerp(tumit,.52),tumit,.136)
		var bahu := badan.transform*Vector3(.413*s,.343,0.)
		var kepal := Vector3(s*.598,.71+.1*s,.636)
		match id:
			E.NAGA:
				kepal += Vector3(-s*.302*ketuk,.068*ketuk-.32*lepas,.18*ketuk)
			E.PISTOL:
				var tembak := smoothstep(.08,.22,t)*(1.-smoothstep(.22,.38,t)) if i==0 else smoothstep(.39,.54,t)*(1.-smoothstep(.58,.73,t))
				kepal += Vector3(-s*.24,.06,.47)*tembak
			E.PETIR: kepal += Vector3(-s*.67,.25*s,.04)*tahan+Vector3(.36*s,-s*.46,-.33)*lepas
			E.ES: kepal += Vector3(-s*.283*isi+s*.57*lepas,-.21*isi,0.)
			E.TOPAN: kepal += Vector3(s*.31,.61*sin(t*TAU)*s,-.24)*isi
			E.METEOR:
				if i==1: kepal += Vector3(.027,.88,-.45)*smoothstep(.23,.69,t)
		var pusat := badan.transform*kepal
		var siku := bahu.lerp(pusat,.49)+Vector3(s*.178,-.406,-.12)*clampf(1.54-bahu.distance_to(pusat),.22,1.)
		sambung(ruas[i*3],bahu,siku,.137)
		sambung(ruas[i*3+1],bahu,bahu.lerp(siku,.59),.188)
		sambung(ruas[i*3+2],siku,pusat,.128)
		tangan[i].transform = Transform3D(Basis(Quaternion(Vector3.UP,(pusat-siku).normalized())),pusat)
