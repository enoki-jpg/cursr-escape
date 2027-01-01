class_name Cards
extends CanvasLayer

signal picked(index)

const LOOK = """
shader_type canvas_item;
uniform int style;
uniform vec2 tilt;
uniform float shine;
varying vec2 spot;

float rand(vec2 p) {
	return fract(sin(dot(p, vec2(12.9898, 78.233))) * 43758.5453);
}

float noise(vec2 p) {
	vec2 i = floor(p);
	vec2 f = smoothstep(vec2(0.0), vec2(1.0), fract(p));
	return mix(mix(rand(i), rand(i + vec2(1.0, 0.0)), f.x),
		mix(rand(i + vec2(0.0, 1.0)), rand(i + vec2(1.0, 1.0)), f.x), f.y);
}

float rough(vec2 p) {
	return noise(p) * 0.6 + noise(p * 2.3) * 0.3 + noise(p * 5.0) * 0.1;
}

void vertex() {
	vec2 size = vec2(240.0, 180.0);
	spot = VERTEX / size;
	vec2 p = VERTEX - size / 2.0;
	VERTEX += p * dot(p / size, tilt) * 0.25;
}

void fragment() {
	vec2 p = spot * vec2(4.0, 3.0);
	vec3 c = vec3(0.2, 0.18, 0.35);
	if (style == 1) { // lava
		float n = rough(p + vec2(TIME * 0.2, -TIME * 0.3));
		c = mix(vec3(0.25, 0.02, 0.0), vec3(0.9, 0.2, 0.0), smoothstep(0.35, 0.6, n));
		c = mix(c, vec3(1.0, 0.8, 0.1), smoothstep(0.62, 0.75, n));
	} else if (style == 2) { // ice
		c = mix(vec3(0.2, 0.5, 0.8), vec3(0.65, 0.88, 1.0), rough(p));
		float crack = 1.0 - smoothstep(0.0, 0.03, abs(rough(p * 1.7) - 0.5));
		c = mix(c, vec3(1.0), crack);
	} else if (style == 3) { // gold
		float band = sin((spot.x + spot.y) * 9.0 - TIME * 2.0);
		c = mix(vec3(0.6, 0.38, 0.0), vec3(0.95, 0.72, 0.1), band * 0.5 + 0.5);
		c += smoothstep(0.9, 1.0, band) * 0.35;
	} else if (style == 4) { // green slime
		float n = rough(p + vec2(0.0, TIME * 0.25));
		c = mix(vec3(0.03, 0.35, 0.12), vec3(0.2, 0.75, 0.25), smoothstep(0.4, 0.55, n));
	} else if (style == 5) { // shiny
		c = mix(vec3(0.45, 0.48, 0.6), vec3(0.8, 0.82, 0.95), spot.y);
		vec2 cell = floor(spot * vec2(16.0, 12.0));
		float star = step(0.9, rand(cell)) * max(0.0, sin(TIME * 4.0 + rand(cell) * 60.0));
		c += star;
	} else if (style == 6) { // shadow
		float n = rough(p * 0.8 + vec2(TIME * 0.4, 0.0));
		c = mix(vec3(0.02, 0.0, 0.05), vec3(0.28, 0.1, 0.4), smoothstep(0.35, 0.7, n));
	} else if (style == 7) { // easy
		c = vec3(0.15, 0.65, 0.25);
	} else if (style == 8) { // normal
		c = vec3(0.85, 0.65, 0.05);
	} else if (style == 9) { // hard
		c = vec3(0.8, 0.15, 0.15);
	}
	vec3 rainbow = 0.5 + 0.5 * cos((spot.x + spot.y) * 4.0 + tilt.x * 6.0 + vec3(0.0, 2.0, 4.0));
	float glare = max(0.0, 1.0 - distance(spot, tilt + 0.5) * 1.6);
	c = mix(c, rainbow, shine * 0.15) + glare * shine * 0.35;
	COLOR = vec4(c, COLOR.a);
}
"""

const STYLES = {"Lava": 1, "Ice": 2, "Gold": 3, "Green": 4, "Shiny": 5, "Shadow": 6, "EASY": 7, "NORMAL": 8, "HARD": 9}

var cards = []

func setup(title, options, _colors = []):
	var screen = get_viewport().get_visible_rect().size

	var dim = ColorRect.new()
	dim.color = Color(0.05, 0.05, 0.15, 0.95)
	dim.size = screen
	add_child(dim)

	var heading = Label.new()
	heading.text = title
	heading.size = Vector2(screen.x, 180)
	heading.position.y = 40
	heading.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	heading.add_theme_font_size_override("font_size", 32)
	add_child(heading)

	var shader = Shader.new()
	shader.code = LOOK

	var left = (screen.x - options.size() * 280 + 40) / 2
	for i in options.size():
		var card = Button.new()
		card.text = options[i]
		card.size = Vector2(240, 180)
		card.position = Vector2(left + i * 280, screen.y)
		card.pivot_offset = card.size / 2
		card.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
		card.add_theme_font_size_override("font_size", 24)
		card.add_theme_constant_override("outline_size", 8)
		card.add_theme_color_override("font_outline_color", Color.BLACK)
		for state in ["normal", "hover", "pressed", "focus"]:
			card.add_theme_stylebox_override(state, StyleBoxEmpty.new())

		var face = Panel.new()
		face.size = card.size
		face.show_behind_parent = true
		face.mouse_filter = Control.MOUSE_FILTER_IGNORE
		var box = StyleBoxFlat.new()
		box.bg_color = Color.WHITE
		box.set_corner_radius_all(18)
		face.add_theme_stylebox_override("panel", box)

		var style = STYLES.get(options[i].split("\n")[0], 0)
		if "(good)" in options[i]:
			style = 4
		elif "(bad)" in options[i]:
			style = 1

		face.material = ShaderMaterial.new()
		face.material.shader = shader
		face.material.set_shader_parameter("style", style)
		face.material.set_shader_parameter("tilt", Vector2.ZERO)
		face.material.set_shader_parameter("shine", 0.0)
		card.add_child(face)

		add_child(card)
		cards.append(card)
		create_tween().tween_property(card, "position:y", 260.0, 0.5).set_delay(i * 0.15).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		card.mouse_entered.connect(func(): grow(card, 1.12))
		card.mouse_exited.connect(func(): grow(card, 1.0))
		card.pressed.connect(func():
			picked.emit(i)
			queue_free())

func _process(delta):
	for card in cards:
		var tilt = Vector2.ZERO
		var shine = 0.0
		if card.is_hovered():
			var from_middle = get_viewport().get_mouse_position() - card.position - card.size / 2
			tilt = (from_middle / card.size).clamp(Vector2(-0.5, -0.5), Vector2(0.5, 0.5))
			shine = 1.0
		var mat = card.get_child(0).material
		mat.set_shader_parameter("tilt", mat.get_shader_parameter("tilt").lerp(tilt, delta * 10))
		mat.set_shader_parameter("shine", lerpf(mat.get_shader_parameter("shine"), shine, delta * 8))

func grow(card, amount):
	create_tween().tween_property(card, "scale", Vector2(amount, amount), 0.1)
