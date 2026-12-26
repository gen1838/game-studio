class_name CloudTop
extends RefCounted
## How high the top of the cloud sea is drawn at a place: it rolls up to 80 m below the flight's "sea_level". For what
## dives into it. The same reckoning as sea() in sky/shaders/sea.gdshader, from the same two pictures and the same clock.

const HEIGHT := 70.0

static var _noise: Image = null
static var _balls: Image = null


## Reads the two pictures back once. To be called while a flight loads, not in the air.
static func prepare() -> void:
	if _noise == null and SkyLight._pictures.size() > 1:
		_noise = _plain(SkyLight._pictures[0])
		_balls = _plain(SkyLight._pictures[1])


static func at(x: float, z: float, sea: float) -> float:
	if _noise == null or _balls == null:
		return sea - 30.0
	var p := Vector2(x + Game.seconds() * 1.5, z)
	p += (Vector2(_read(_noise, p * 0.0006), _read(_noise, p * 0.0006 + Vector2.ONE * 0.5)) - Vector2.ONE * 0.5) * 60.0
	var big := smoothstep(0.36, 0.66, _read(_noise, p * 0.00016))
	var h := big * 0.3
	h += _puff(p * 0.00042) * 0.55 * (0.3 + 0.7 * big)
	h += _puff(p * 0.0011 + Vector2.ONE * 0.3) * 0.34 * (0.35 + 0.65 * big)
	h += _puff(p * 0.0031 + Vector2.ONE * 0.7) * 0.13 * (0.5 + 0.5 * big)
	return sea + (h - 1.15) * HEIGHT


static func _puff(at_: Vector2) -> float:
	var d := _read(_balls, at_)
	return sqrt(maxf(1.0 - d * d * 1.25, 0.0))


static func _plain(picture: Texture2D) -> Image:
	var image := picture.get_image()
	if image == null or image.is_empty():
		return null
	image.clear_mipmaps()
	if image.is_compressed():
		image.decompress()
	return image


static func _read(image: Image, at_: Vector2) -> float:
	var wide := image.get_width()
	var tall := image.get_height()
	var x := at_.x * wide - 0.5
	var y := at_.y * tall - 0.5
	var i := floori(x)
	var k := floori(y)
	var a := image.get_pixel(posmod(i, wide), posmod(k, tall)).r
	var b := image.get_pixel(posmod(i + 1, wide), posmod(k, tall)).r
	var c := image.get_pixel(posmod(i, wide), posmod(k + 1, tall)).r
	var d := image.get_pixel(posmod(i + 1, wide), posmod(k + 1, tall)).r
	return lerpf(lerpf(a, b, x - i), lerpf(c, d, x - i), y - k)
