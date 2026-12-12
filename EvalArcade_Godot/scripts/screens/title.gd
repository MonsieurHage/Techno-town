extends Control
## Ecran d'accueil, maintenant sur un decor pixel art anime.

var _items := ["JOUER", "PARAMÈTRES", "SOURCES VALIDÉES", "QUITTER"]
var _index := 0
var _boutons: Array[Button] = []
var _temps := 0.0
var _clignote := true
var _blink: Label


func _ready() -> void:
	Sfx.jouer_musique("title")
	PixelUI.fond(self, "res://assets/backgrounds/title.png")

	# Portraits 10x recadres 300x320, affiches a l'echelle 1 : aucun pixel n'est etire.
	PixelUI.sprite_anim(self, "res://assets/sprites/teacher_f_portrait", 0, 36, 1.0)
	PixelUI.sprite_anim(self, "res://assets/sprites/teacher_m_portrait", 340, 36, 1.0)

	PixelUI.panneau(self, 150, 14, 340, 40, Color("#181838"), PixelUI.BORD)
	PixelUI.icone(self, "star", 158, 26, 1.0)
	PixelUI.label(self, "EVAL'ARCADE", 0, 20, 18, PixelUI.JAUNE, Game.LARGEUR, 28, true, true)
	PixelUI.label(self, "L'ÉVALUATION PAR COMPÉTENCES", 0, 56, 10, PixelUI.CYAN, Game.LARGEUR, 16, true)
	PixelUI.label(self, "JEU SÉRIEUX - FORMATION DES ENSEIGNANTS", 0, 74, 9, PixelUI.GRIS, Game.LARGEUR, 14, true)

	for i in _items.size():
		var b := PixelUI.bouton(self, _items[i], 200, 116 + i * 34, 240, 26, i == 0)
		b.pressed.connect(_activer.bind(i))
		_boutons.append(b)
	PixelUI.icone(self, "book", 176, 122, 1.0)
	PixelUI.icone(self, "gear", 176, 156, 1.0)
	PixelUI.icone(self, "check", 176, 190, 1.0)
	PixelUI.icone(self, "cross", 176, 224, 1.0)

	_blink = PixelUI.label(self, "APPUYEZ SUR ENTRÉE", 0, 266, 9, PixelUI.VERT, Game.LARGEUR, 16, true)
	PixelUI.label(self, "HAUT/BAS : NAVIGUER    ENTRÉE : VALIDER", 0, 306, 9, PixelUI.GRIS, Game.LARGEUR, 16, true)
	PixelUI.label(self, "v%s  -  SOURCES VALIDÉES : BO / BLOOM / SCRIVEN" % Game.VERSION,
		0, 332, 8, PixelUI.BORD, Game.LARGEUR, 14, true)
	PixelUI.scanlines(self)


func _maj() -> void:
	for i in _boutons.size():
		var b: Button = _boutons[i]
		var bg := PixelUI.SELECTION if i == _index else PixelUI.PANNEAU
		var bord := PixelUI.JAUNE if i == _index else PixelUI.BORD
		b.add_theme_stylebox_override("normal", PixelUI.style(bg, bord, 2, true))


func _process(delta: float) -> void:
	_temps += delta
	if _temps >= 0.55:
		_temps = 0.0
		_clignote = not _clignote
		if _blink != null:
			_blink.visible = _clignote


func _activer(i: int) -> void:
	Sfx.jouer("confirm")
	match i:
		0:
			Game.aller("select")
		1:
			SettingsOverlay.ouvrir(self)
		2:
			Game.aller("sources")
		3:
			ConfirmOverlay.ouvrir(self, "QUITTER LE JEU ?", func(): get_tree().quit())


func _input(event: InputEvent) -> void:
	if Game.overlay_profondeur > 0:
		return
	if event.is_action_pressed("ui_up"):
		_index = wrapi(_index - 1, 0, _items.size())
		Sfx.jouer("select")
		_maj()
		get_viewport().set_input_as_handled()
	elif event.is_action_pressed("ui_down"):
		_index = wrapi(_index + 1, 0, _items.size())
		Sfx.jouer("select")
		_maj()
		get_viewport().set_input_as_handled()
	elif event.is_action_pressed("ui_accept"):
		_activer(_index)
		get_viewport().set_input_as_handled()
	elif event.is_action_pressed("ui_cancel"):
		ConfirmOverlay.ouvrir(self, "QUITTER LE JEU ?", func(): get_tree().quit())
		get_viewport().set_input_as_handled()
