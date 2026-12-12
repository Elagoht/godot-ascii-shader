extends SceneTree

## Kirmizi hücre kenarlarindan gercek cell boyutunu olc.

func _init() -> void:
	var img := Image.load_from_file("res://poc.png")
	var w := img.get_width()
	var h := img.get_height()
	print("boyut: %dx%d" % [w, h])

	# kirmizi sutunlar (r>0.7, g<0.3, b<0.3) — y=400 satirinda
	var reds := []
	for x in range(576, w):
		var c := img.get_pixel(x, 400)
		if c.r > 0.7 and c.g < 0.3 and c.b < 0.3:
			reds.append(x)
	print("kirmizi sutun x (y=400): ", reds.slice(0, mini(20, reds.size())))
	if reds.size() >= 2:
		var diffs := []
		for i in range(mini(19, reds.size() - 1)):
			diffs.append(reds[i + 1] - reds[i])
		print("farklar: ", diffs)

	# dikey olarak da kontrol: x=800 sutununda kirmizi satirlar
	var red_y := []
	for y in range(0, h):
		var c := img.get_pixel(800, y)
		if c.r > 0.7 and c.g < 0.3 and c.b < 0.3:
			red_y.append(y)
	print("x=800'de kirmizi satir sayisi: ", red_y.size())
	if red_y.size() >= 2:
		var d2 := []
		for i in range(mini(10, red_y.size() - 1)):
			d2.append(red_y[i + 1] - red_y[i])
		print("dikey farklar (ilk): ", d2)

	# bolme cizgisi
	for x in range(560, 600):
		var c := img.get_pixel(x, 100)
		if c.r > 0.9 and c.g > 0.85 and c.b < 0.6:
			print("bolme cizgisi sarisi x=", x)
			break
	quit()
