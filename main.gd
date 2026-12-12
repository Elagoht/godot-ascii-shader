extends Node

## ASCII split-screen POC.
## Fare konumundan dikey çizgi; sol taraf ham dünya, sağ taraf ASCII render.
## ASCII tarafı: hücre arkaplanı 16 koyu renkten, glif önplanı 16 açık renkten seçilir.

const RAMP := " .:-+=*%@#" # yoğunluğu artan 10 karakter (5x7 bitmap)

const GLYPHS := {
	" ": [".....", ".....", ".....", ".....", ".....", ".....", "....."],
	".": [".....", ".....", ".....", ".....", ".....", ".....", "..#.."],
	":": [".....", ".....", "..#..", ".....", "..#..", ".....", "....."],
	"-": [".....", ".....", ".....", "#####", ".....", ".....", "....."],
	"+": [".....", "..#..", "..#..", "#####", "..#..", "..#..", "....."],
	"=": [".....", ".....", "#####", ".....", "#####", ".....", "....."],
	"*": ["..#..", ".#.#.", "..#..", ".###.", "..#..", ".#.#.", "..#.."],
	"%": ["##..#", "##..#", "...#.", "..#..", ".#...", "#..##", "#..##"],
	"@": [".###.", "#...#", "#.###", "#.#.#", "#.###", "#...#", ".###."],
	"#": ["#####", "##.##", "##.##", "#####", "##.##", "##.##", "#####"],
}

const HUES: Array[float] = [0.0, 0.125, 0.25, 0.375, 0.5, 0.625, 0.75]

const MIN_CELL := 4.0 # px — en ince grid
const MAX_CELL := 32.0 # px — en kaba grid

var world_mat: ShaderMaterial
var ascii_mat: ShaderMaterial
var cell_px := 8.0
var mouse_u := 0.45 # fare hareket edene kadar bolme cizgisi ekranin ortasinda yakin
var poctest := false


func _ready() -> void:
	poctest = "--poctest" in OS.get_cmdline_user_args()
	if poctest:
		seed(20261202) # tekrarlanabilir ekran goruntusu icin sabit tohum
	else:
		randomize()

	# Alt katman: prosedürel 2B dünya (shader içinde fbm gürültüsü)
	var world := ColorRect.new()
	world.name = "World"
	world.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	world_mat = ShaderMaterial.new()
	world_mat.shader = load("res://world.gdshader")
	world.material = world_mat
	add_child(world)

	# Üst katman: ekran dokusunu örnekleyip sağ yarıyı ASCII'ye çeviren shader
	var ascii := ColorRect.new()
	ascii.name = "Ascii"
	ascii.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	ascii_mat = ShaderMaterial.new()
	ascii_mat.shader = load("res://ascii.gdshader")
	ascii.material = ascii_mat
	add_child(ascii)

	ascii_mat.set_shader_parameter("ascii_tex", make_ascii_atlas())
	ascii_mat.set_shader_parameter("bg_pal", make_palette(true))
	ascii_mat.set_shader_parameter("fg_pal", make_palette(false))
	if poctest and "--griddebug" in OS.get_cmdline_user_args():
		ascii_mat.set_shader_parameter("debug_grid", true)
	_set_cell(cell_px)
	reseed_world()

	if poctest:
		get_tree().create_timer(1.2).timeout.connect(_screenshot_and_quit)
	print("ASCII POC hazir | R: yeni dunya, TEKERLEK/YUKARI/ASAGI: hucre boyutu (%d-%dpx), ESC: cikis" % [int(MIN_CELL), int(MAX_CELL)])


func _process(_delta: float) -> void:
	# Bölme çizgisi ekran genişliğinin oranı olarak taşınır (hiDPI'ya dayanıklı)
	if not poctest:
		var vp := get_viewport()
		var mx := vp.get_mouse_position().x
		if mx > 0.0: # fare pencereye ilk girene kadar son geçerli konumda kal
			mouse_u = clampf(mx / maxf(vp.size.x, 1.0), 0.0, 1.0)
	ascii_mat.set_shader_parameter("mouse_u", mouse_u)


func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo:
		match event.keycode:
			KEY_ESCAPE:
				get_tree().quit()
			KEY_R:
				reseed_world()
			KEY_UP:
				_set_cell(cell_px * 2.0) # hizli kaba
			KEY_DOWN:
				_set_cell(cell_px * 0.5) # hizli ince
	elif event is InputEventMouseButton and event.pressed:
		match event.button_index:
			MOUSE_BUTTON_WHEEL_UP:
				_set_cell(cell_px + 1.0) # tekerlek yukari: hucre buyur
			MOUSE_BUTTON_WHEEL_DOWN:
				_set_cell(cell_px - 1.0) # tekerlek asagi: hucre kuculur


func _set_cell(px: float) -> void:
	# ust/alt sinir burada uygulanir; tum girisler (tekerlek, klavye) buradan gecer
	var clamped := clampf(px, MIN_CELL, MAX_CELL)
	if poctest == false and absf(clamped - px) > 0.001:
		print("hucre boyutu sinira takildi: %.0fpx" % clamped)
	cell_px = clamped
	ascii_mat.set_shader_parameter("cell_size", cell_px)


func reseed_world() -> void:
	world_mat.set_shader_parameter("seed_offset", Vector2(randf() * 4096.0, randf() * 4096.0))


func make_ascii_atlas() -> ImageTexture:
	# Her karakter 8x8 hücrede, glif 5x7, 1px soldan ofset. Atlas: 80x8.
	var img := Image.create_empty(RAMP.length() * 8, 8, false, Image.FORMAT_RGB8)
	img.fill(Color.BLACK)
	for i in RAMP.length():
		var rows: Array = GLYPHS[RAMP[i]]
		for y in rows.size():
			var row: String = rows[y]
			for x in row.length():
				if row[x] == "#":
					img.set_pixel(i * 8 + 1 + x, y, Color.WHITE)
	return ImageTexture.create_from_image(img)


func make_palette(dark: bool) -> ImageTexture:
	# 16 koyu / 16 açık: 7 renk tonu x 2 parlaklık seviyesi + 2 gri.
	var img := Image.create_empty(16, 1, false, Image.FORMAT_RGBF)
	var levels: Array = [0.14, 0.30] if dark else [0.72, 0.95]
	var idx := 0
	for h in HUES:
		for v in levels:
			img.set_pixel(idx, 0, Color.from_hsv(h, 0.65, v))
			idx += 1
	img.set_pixel(14, 0, Color(0.10, 0.10, 0.10) if dark else Color(0.80, 0.80, 0.80))
	img.set_pixel(15, 0, Color(0.02, 0.02, 0.02) if dark else Color(0.98, 0.98, 0.98))
	return ImageTexture.create_from_image(img)


func _screenshot_and_quit() -> void:
	var img := get_viewport().get_texture().get_image()
	img.save_png("res://poc.png")
	print("screenshot kaydedildi: res://poc.png | cell_px=%.2f" % cell_px)
	get_tree().quit()
