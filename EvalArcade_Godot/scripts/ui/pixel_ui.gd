class_name PixelUI
extends RefCounted
## Fabrique de widgets pixel art 16 bits. Tout est construit en code,
## avec des textures nine-patch generees par tools/pixelart/generate_art.py.

const FOND := Color("#0d0d20")
const PANNEAU := Color("#1b1b3a")
const PANNEAU_CLAIRE := Color("#262650")
const BORD := Color("#6c5ce7")
const CYAN := Color("#29d6ff")
const JAUNE := Color("#ffd93d")
const ROSE := Color("#ff3caa")
const VERT := Color("#3ddc84")
const ORANGE := Color("#ff9f1c")
const BLANC := Color("#f2f2ff")
const GRIS := Color("#9a9ac0")
const SELECTION := Color("#35357a")

const FOND_DEFAUT := "res://assets/backgrounds/grid.png"


static func couleur_html(hex: String) -> Color:
	return Color(hex)


static func rect(parent: Node, x: float, y: float, w: float, h: float, color: Color) -> ColorRect:
	var r := ColorRect.new()
	r.position = Vector2(x, y)
	r.size = Vector2(w, h)
	r.color = color
	parent.add_child(r)
	return r


static func _marges(sb: StyleBoxTexture, marge: int) -> void:
	sb.texture_margin_left = marge
	sb.texture_margin_top = marge
	sb.texture_margin_right = marge
	sb.texture_margin_bottom = marge


static func style(bg: Color, bord: Color, epaisseur: int = 2, bouton: bool = false) -> StyleBoxTexture:
	var sb := StyleBoxTexture.new()
	if bord.is_equal_approx(BLANC):
		sb.texture = load("res://assets/ui/button_pressed.png")
		_marges(sb, 6)
		return sb
	var cle := "violet"
	if bord.is_equal_approx(JAUNE):
		cle = "jaune"
	elif bord.is_equal_approx(CYAN):
		cle = "cyan"
	elif bord.is_equal_approx(VERT):
		cle = "vert"
	elif bord.is_equal_approx(ROSE):
		cle = "rose"
	var prefixe := "button_" if bouton else "panel_"
	var texture = load("res://assets/ui/%s%s.png" % [prefixe, cle])
	if texture is Texture2D:
		sb.texture = texture
	_marges(sb, 6 if bouton else 7)
	return sb


static func panneau(parent: Node, x: float, y: float, w: float, h: float,
		bg: Color = PANNEAU, bord: Color = BORD) -> Panel:
	var p := Panel.new()
	p.position = Vector2(x, y)
	p.size = Vector2(w, h)
	p.add_theme_stylebox_override("panel", style(bg, bord))
	parent.add_child(p)
	return p


static func image(parent: Node, chemin: String, x: float = 0.0, y: float = 0.0,
		w: float = 0.0, h: float = 0.0) -> TextureRect:
	var r := TextureRect.new()
	var texture = load(chemin)
	if texture is Texture2D:
		r.texture = texture
	r.position = Vector2(x, y)
	r.size = Vector2(w if w > 0.0 else Game.LARGEUR, h if h > 0.0 else Game.HAUTEUR)
	r.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	r.stretch_mode = TextureRect.STRETCH_SCALE
	r.mouse_filter = Control.MOUSE_FILTER_IGNORE
	parent.add_child(r)
	return r


static func icone(parent: Node, nom: String, x: float, y: float, echelle: float = 1.0) -> TextureRect:
	var r := TextureRect.new()
	var texture = load("res://assets/ui/icons/%s.png" % nom)
	if texture is Texture2D:
		r.texture = texture
	r.position = Vector2(x, y)
	r.scale = Vector2(echelle, echelle)
	r.mouse_filter = Control.MOUSE_FILTER_IGNORE
	parent.add_child(r)
	return r


static func fond(parent: Node, chemin: String = FOND_DEFAUT) -> TextureRect:
	var r := image(parent, chemin)
	return r


static func label(parent: Node, texte: String, x: float, y: float, taille: int = 10,
		color: Color = BLANC, largeur: float = 0.0, hauteur: float = 0.0,
		centre: bool = false, titre: bool = false) -> Label:
	var l := Label.new()
	l.text = texte
	l.position = Vector2(x, y)
	var w := largeur
	if w <= 0.0:
		var facteur := 1.05 if titre else 0.68
		w = maxf(20.0, float(texte.length()) * float(taille) * facteur)
	var h := hauteur
	if h <= 0.0:
		h = float((1 + texte.count("\n")) * (taille + 5))
	l.size = Vector2(w, h)
	var f: Font = Game.font_titre if titre else Game.font_corps
	if f != null:
		l.add_theme_font_override("font", f)
	l.add_theme_font_size_override("font_size", taille)
	l.add_theme_color_override("font_color", color)
	if centre:
		l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	parent.add_child(l)
	return l


static func paragraphe(parent: Node, texte: String, x: float, y: float,
		w: float, h: float, taille: int = 10, color: Color = BLANC) -> Label:
	var l := label(parent, texte, x, y, taille, color, w, h)
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	l.vertical_alignment = VERTICAL_ALIGNMENT_TOP
	return l


static func bouton(parent: Node, texte: String, x: float, y: float, w: float, h: float,
		selectionne: bool = false, actif: bool = true) -> Button:
	var b := Button.new()
	b.text = texte
	b.position = Vector2(x, y)
	b.size = Vector2(w, h)
	b.focus_mode = Control.FOCUS_NONE
	b.disabled = not actif
	if Game.font_corps != null:
		b.add_theme_font_override("font", Game.font_corps)
	b.add_theme_font_size_override("font_size", 9)
	var bg := SELECTION if selectionne else PANNEAU
	var bord := JAUNE if selectionne else BORD
	b.add_theme_stylebox_override("normal", style(bg, bord, 2, true))
	b.add_theme_stylebox_override("hover", style(PANNEAU_CLAIRE, CYAN, 2, true))
	b.add_theme_stylebox_override("pressed", style(CYAN, BLANC, 2, true))
	b.add_theme_stylebox_override("focus", style(bg, bord, 2, true))
	b.add_theme_color_override("font_color", BLANC)
	b.add_theme_color_override("font_hover_color", JAUNE)
	parent.add_child(b)
	return b


static func sprite(parent: Node, chemin: String, x: float, y: float, echelle: float = 1.0) -> Sprite2D:
	var s := Sprite2D.new()
	var texture = load(chemin)
	if texture is Texture2D:
		s.texture = texture
	s.centered = true
	s.scale = Vector2(echelle, echelle)
	if texture is Texture2D:
		s.position = Vector2(x, y) + Vector2(texture.get_width(), texture.get_height()) * echelle * 0.5
	else:
		s.position = Vector2(x, y)
	parent.add_child(s)
	return s


static func sprite_anim(parent: Node, chemin_base: String, x: float, y: float,
		echelle: float = 1.0, poses: int = 5) -> AnimatedSprite2D:
	var s := AnimatedSprite2D.new()
	var frames := SpriteFrames.new()
	if frames.has_animation("default"):
		frames.remove_animation("default")
	frames.add_animation("idle")
	frames.set_animation_speed("idle", 3.0)
	for i in range(poses):
		var texture = load("%s_%d.png" % [chemin_base, i])
		if texture is Texture2D:
			frames.add_frame("idle", texture)
	s.sprite_frames = frames
	s.play("idle")
	s.centered = true
	s.scale = Vector2(echelle, echelle)
	var premiere = load("%s_0.png" % chemin_base)
	if premiere is Texture2D:
		s.position = Vector2(x, y) + Vector2(premiere.get_width(), premiere.get_height()) * echelle * 0.5
	else:
		s.position = Vector2(x, y)
	parent.add_child(s)
	return s


static func scanlines(parent: Node) -> ColorRect:
	var r := ColorRect.new()
	r.position = Vector2.ZERO
	r.size = Vector2(Game.LARGEUR, Game.HAUTEUR)
	var materiau := ShaderMaterial.new()
	materiau.shader = load("res://assets/shaders/scanlines.gdshader")
	r.material = materiau
	r.mouse_filter = Control.MOUSE_FILTER_IGNORE
	r.visible = bool(Game.parametres.get("scanlines", true))
	parent.add_child(r)
	return r


static func barre(parent: Node, x: float, y: float, w: float, h: float,
		pourcentage: float, color: Color) -> ColorRect:
	rect(parent, x, y, w, h, Color(0.0, 0.0, 0.0, 0.55))
	var largeur := float(roundi((w - 2.0) * clampf(pourcentage, 0.0, 1.0)))
	var rempl := rect(parent, x + 1.0, y + 1.0, maxf(0.0, largeur), h - 2.0, color)
	panneau_contour(parent, x, y, w, h, GRIS)
	return rempl


static func panneau_contour(parent: Node, x: float, y: float, w: float, h: float, color: Color) -> Panel:
	var p := Panel.new()
	p.position = Vector2(x, y)
	p.size = Vector2(w, h)
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(0, 0, 0, 0)
	sb.border_color = color
	sb.set_border_width_all(1)
	p.add_theme_stylebox_override("panel", sb)
	p.mouse_filter = Control.MOUSE_FILTER_IGNORE
	parent.add_child(p)
	return p


static func couper(texte: String, max_car: int) -> String:
	if texte.length() <= max_car:
		return texte
	var mots := texte.split(" ")
	var lignes := [""]
	for mot in mots:
		var courante: String = lignes[lignes.size() - 1]
		if courante.length() + mot.length() + 1 > max_car and courante.length() > 0:
			lignes.append(String(mot))
		else:
			lignes[lignes.size() - 1] = (courante + " " + String(mot)).strip_edges()
	return "\n".join(PackedStringArray(lignes))
