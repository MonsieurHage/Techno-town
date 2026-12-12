class_name SettingsOverlay
extends Control
## Panneau de reglages (volumes, scanlines, chronometre, difficulte).

var _lignes := ["MUSIQUE", "EFFETS", "SCANLINES", "CHRONOMÈTRE", "DIFFICULTÉ", "RETOUR"]
var _index := 0
var _valeurs: Array[Label] = []
var _categories: Array[Label] = []


static func ouvrir(parent: Node) -> SettingsOverlay:
	var overlay := SettingsOverlay.new()
	parent.add_child(overlay)
	return overlay


func _init() -> void:
	mouse_filter = Control.MOUSE_FILTER_STOP
	Game.pousser_overlay()


func _ready() -> void:
	PixelUI.rect(self, 0, 0, Game.LARGEUR, Game.HAUTEUR, Color(0.0, 0.0, 0.0, 0.78))
	PixelUI.panneau(self, 104, 30, 432, 300, Color("#171736"), PixelUI.CYAN)
	PixelUI.label(self, "PARAMÈTRES", 0, 44, 14, PixelUI.JAUNE, Game.LARGEUR, 24, true, true)
	var difficultes := ["FACILE", "NORMAL", "EXPERT"]
	for i in _lignes.size():
		var y := 82 + i * 31
		var cat := PixelUI.label(self, _lignes[i], 128, y, 10, PixelUI.GRIS, 150, 16)
		var val := PixelUI.label(self, "", 292, y, 10, PixelUI.BLANC, 200, 16, true)
		_categories.append(cat)
		_valeurs.append(val)
		var fond_ligne := PixelUI.rect(self, 122, y - 3, 396, 24, Color(0, 0, 0, 0))
		fond_ligne.mouse_filter = Control.MOUSE_FILTER_IGNORE
	PixelUI.label(self, "HAUT/BAS : CHOISIR   GAUCHE/DROITE : RÉGLER   ÉCHAP : RETOUR",
		124, 292, 8, PixelUI.GRIS, 392, 18, true)
	_maj()


func _texte_valeur(i: int) -> String:
	match i:
		0: return "%d %%" % int(round(100.0 * float(Game.parametres.get("musique", 0.45))))
		1: return "%d %%" % int(round(100.0 * float(Game.parametres.get("effets", 0.70))))
		2: return "OUI" if bool(Game.parametres.get("scanlines", true)) else "NON"
		3: return "OUI" if bool(Game.parametres.get("timer", true)) else "NON"
		4:
			var noms := ["FACILE", "NORMAL", "EXPERT"]
			return noms[clampi(int(Game.parametres.get("difficulte", 1)), 0, 2)]
		5: return "RETOUR"
	return ""


func _maj() -> void:
	for i in _valeurs.size():
		_valeurs[i].text = _texte_valeur(i)
		_valeurs[i].add_theme_color_override("font_color", PixelUI.JAUNE if i == _index else PixelUI.BLANC)
		_categories[i].add_theme_color_override("font_color", PixelUI.CYAN if i == _index else PixelUI.GRIS)


func _changer(direction: int) -> void:
	match _index:
		0:
			Game.parametres["musique"] = clampf(float(Game.parametres["musique"]) + 0.1 * float(direction), 0.0, 1.0)
			Sfx.appliquer_volumes()
		1:
			Game.parametres["effets"] = clampf(float(Game.parametres["effets"]) + 0.1 * float(direction), 0.0, 1.0)
			Sfx.appliquer_volumes()
			Sfx.jouer("select")
		2: Game.parametres["scanlines"] = not bool(Game.parametres["scanlines"])
		3: Game.parametres["timer"] = not bool(Game.parametres["timer"])
		4: Game.parametres["difficulte"] = wrapi(int(Game.parametres["difficulte"]) + direction, 0, 3)
		5:
			fermer()
			return
	Game.sauvegarder_parametres()
	Sfx.jouer("select")
	_maj()


func fermer() -> void:
	Game.retirer_overlay()
	Sfx.jouer("page")
	queue_free()


func _input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_up"):
		_index = wrapi(_index - 1, 0, _lignes.size())
		Sfx.jouer("select")
		_maj()
		get_viewport().set_input_as_handled()
	elif event.is_action_pressed("ui_down"):
		_index = wrapi(_index + 1, 0, _lignes.size())
		Sfx.jouer("select")
		_maj()
		get_viewport().set_input_as_handled()
	elif event.is_action_pressed("ui_left"):
		_changer(-1)
		get_viewport().set_input_as_handled()
	elif event.is_action_pressed("ui_right"):
		_changer(1)
		get_viewport().set_input_as_handled()
	elif event.is_action_pressed("ui_accept"):
		if _index == _lignes.size() - 1:
			fermer()
		else:
			_changer(1)
		get_viewport().set_input_as_handled()
	elif event.is_action_pressed("ui_cancel"):
		fermer()
		get_viewport().set_input_as_handled()
