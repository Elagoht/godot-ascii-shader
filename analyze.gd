extends SceneTree

## poc.png dogrulama: sag taraftaki her ASCII hucreyi cikarip
## beklenen 5x7 bitmap desenleriyle karsilastirir.
## Hucresin en sik rengi arkaplan kabul edilir; bundan 0.25'ten fazla
## sapan pikseller glif pikseli sayilir.

const RAMP := " .:-+=*%@#"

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

func _init() -> void:
	var img := Image.load_from_file("res://poc.png")
	var w := img.get_width()
	var h := img.get_height()

	var line_x := -1
	for x in w:
		var c := img.get_pixel(x, h / 2)
		if c.r > 0.9 and c.g > 0.85 and c.b < 0.6:
			line_x = x
			break
	print("boyut: %dx%d | bolme cizgisi x: %d" % [w, h, line_x])

	# beklenen 8x8 desenler (satir 0 ust)
	var expected := {}
	for i in RAMP.length():
		var rows: Array = GLYPHS[RAMP[i]]
		var pat := ""
		for y in 8:
			for x in 8:
				var on: bool = y < 7 and x >= 1 and x <= 5 and rows[y][x - 1] == "#"
				pat += "#" if on else " "
		expected[pat] = RAMP[i]

	var total := 0
	var matched := 0
	var per_char := {}
	var unmatched: Array = []
	var x0 := ((line_x + 16) / 8) * 8 # bolme cizgisinden sonra ilk tam hucre
	for cy in range(0, h - 7, 8):
		for cx in range(x0, w - 7, 8):
			total += 1
			# arkaplan = hucrenin en sik rengi
			var counts := {}
			for y in 8:
				for x in 8:
					var c := img.get_pixel(cx + x, cy + y)
					var key := "%d,%d,%d" % [int(round(c.r * 255.0)), int(round(c.g * 255.0)), int(round(c.b * 255.0))]
					counts[key] = counts.get(key, 0) + 1
			var bg_key := ""
			var best := -1
			for k in counts.keys():
				if counts[k] > best:
					best = counts[k]
					bg_key = k
			var parts := bg_key.split(",")
			var bg := Vector3(float(parts[0]) / 255.0, float(parts[1]) / 255.0, float(parts[2]) / 255.0)
			# glif maskesi
			var pat := ""
			for y in 8:
				for x in 8:
					var c := img.get_pixel(cx + x, cy + y)
					var d := absf(c.r - bg.x) + absf(c.g - bg.y) + absf(c.b - bg.z)
					pat += "#" if d > 0.25 else " "
			if expected.has(pat):
				matched += 1
				var ch: String = expected[pat]
				per_char[ch] = per_char.get(ch, 0) + 1
			elif unmatched.size() < 3:
				unmatched.append([Vector2i(cx, cy), pat])

	print("hucre sayisi: %d | eslesen: %d (%.1f%%) | eslesmeyen: %d" % [total, matched, 100.0 * matched / float(total), total - matched])
	var dist := ""
	for ch in RAMP:
		dist += "'%s':%d  " % [ch, per_char.get(ch, 0)]
	print("karakter dagilimi: ", dist)
	for u in unmatched:
		print("--- eslesmeyen @", u[0])
		var p: String = u[1]
		for y in 8:
			print("   |" + p.substr(y * 8, 8) + "|")
	quit()
