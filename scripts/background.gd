extends Node2D
## Fondo del Reino, pintado con PixelLab (tools/bg arma las capas): cielo de noche con luna (fijo),
## estrellas que titilan, nubes, la cordillera con el castillo del rey (parallax 0.25) y el bosque, las
## ruinas y las murallas según la zona (0.5).

const W := 256
# estrellas que titilan: x, y, velocidad, fase (TWINKLE del original)
const TWINKLE := [[191.5, 54, 1.897, 5.519], [110.5, 3, 1.795, 2.069], [139.5, 63.5, 3.092, 2.865], [72, 66, 1.845, 1.066], [36.5, 65.5, 2.397, 3.710], [164.5, 54.5, 2.454, 2.164], [98, 50.5, 3.298, 1.206], [32, 69.5, 2.480, 3.104], [232.5, 32.5, 1.525, 3.650], [198.5, 5.5, 1.959, 5.685], [88.5, 35, 2.159, 0.847], [241.5, 38.5, 2.051, 4.334], [15.5, 27, 3.149, 0.849], [223, 53.5, 3.126, 1.478], [132, 67, 3.111, 3.827], [7.5, 71, 3.465, 5.585]]
# nubes: x, y, velocidad
const CLOUDS := [[20, 18, 3], [120, 34, 2], [230, 12, 4]]

var main  # main.gd, para leer la cámara
var sky: Sprite2D
var far: Sprite2D
var mid: Sprite2D
var clouds: Array = []
var stars: Node2D
var t := 0.0


func _ready() -> void:
	z_index = -10
	var dir: String = main.level_dir() if main else "res://assets/level1/"
	sky = _layer(load(dir + "sky.png"))
	stars = Stars.new()
	add_child(stars)
	# la luna, las estrellas y las nubes son del Reino: en el bosque el cielo lo tapan los árboles
	var open_sky: bool = main == null or main.level == 0
	stars.visible = open_sky
	if open_sky:
		var tex := [preload("res://assets/level1/cloud0.png"), preload("res://assets/level1/cloud1.png"), preload("res://assets/level1/cloud2.png")]
		for i in CLOUDS.size():
			clouds.append(_layer(tex[i]))
	far = _layer(load(dir + "far.png"))
	mid = _layer(load(dir + "mid.png"))


func _layer(tex: Texture2D) -> Sprite2D:
	var s := Sprite2D.new()
	s.texture = tex
	s.centered = false
	s.scale = Vector2(0.5, 0.5)
	add_child(s)
	return s


func _process(dt: float) -> void:
	t += dt
	var cx: float = main.cam_x if main else 0.0
	# cámara alejada (multijugador): el cielo se estira para llenar la pantalla, apoyado en el piso
	var cz: float = main.cam_z if main else 1.0
	var top: float = main.cam_y if main else 0.0
	var up := maxf(0.0, top)  # de cerca, los planos de atrás bajan menos que el piso (parallax a lo alto)
	sky.scale = Vector2(0.5, 0.5) / cz
	sky.position = Vector2(cx, top)
	stars.scale = Vector2.ONE / cz
	stars.position = Vector2(cx, top)
	stars.t = t
	for i in clouds.size():
		var c: Array = CLOUDS[i]
		var x := fposmod(c[0] + t * c[2] - cx * 0.2, W + 60.0) - 40.0
		clouds[i].position = Vector2(cx + x - 4, c[1] - 7 + up * 0.85)
	far.position = Vector2(cx - minf(cx * 0.25, 640.0 - W / cz), up * 0.4)
	# el bosque llega justo hasta arriba: al alejarse, los árboles crecen desde el piso para no dejar un hueco
	var k := 1.0 if stars.visible or cz >= 1.0 else 1.0 + 1.125 * (1.0 / cz - 1.0)
	var cc := cx + W / cz / 2.0
	mid.scale = Vector2(0.5, 0.5) * k
	mid.position = Vector2(minf(cc - k * (cc * 0.5 + 64.0), cx), up * 0.2 - 128.0 * (k - 1.0))


class Stars extends Node2D:
	var t := 0.0

	func _process(_dt: float) -> void:
		queue_redraw()

	func _draw() -> void:
		for s in TWINKLE:
			var v := sin(t * s[2] + s[3])
			if v < 0.2:
				continue
			draw_rect(Rect2(s[0], s[1], 0.5, 0.5), Color.WHITE if v > 0.8 else Pal.S)
			if v > 0.93:
				var c: Color = Pal.RAMP_S[3]
				draw_rect(Rect2(s[0] - 0.5, s[1], 0.5, 0.5), c)
				draw_rect(Rect2(s[0] + 0.5, s[1], 0.5, 0.5), c)
				draw_rect(Rect2(s[0], s[1] - 0.5, 0.5, 0.5), c)
				draw_rect(Rect2(s[0], s[1] + 0.5, 0.5, 0.5), c)
