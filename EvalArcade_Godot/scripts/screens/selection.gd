extends Control
## Selection du personnage (homme / femme) et apercu de la classe.

var _index := 1
var _cartes: Array[Panel] = []
var _demarrer: Button


func _ready() -> void:
	PixelUI.fond(self, "res://assets/backgrounds/selection.png")
	PixelUI.panneau(self, 8, 10, 424, 34, Color("#181838"), PixelUI.CYAN)
	PixelUI.icone(self, "star", 16, 20, 1.0)
	PixelUI.label(self, "CHOISISSEZ VOTRE AVATAR", 8, 14, 13, PixelUI.JAUNE, 424, 24, true, true)

	var configs := [
		{"base": "res://assets/sprites/teacher_m_portrait", "titre": "M.", "sous": "PROFESSEUR"},
		{"base": "res://assets/sprites/teacher_f_portrait", "titre": "Mme", "sous": "PROFESSEURE"},
	]
	for i in configs.size():
		var c: Dictionary = configs[i]
		var x := 12 if i == 0 else 348
		var carte := PixelUI.panneau(self, x, 46, 280, 230, Color("#1a1a3c"), PixelUI.BORD)
		_cartes.append(carte)

		# Portrait 10x 300x320 recadre a 280x230 : aucun pixel n'est etire.
		var fenetre := Control.new()
		fenetre.position = Vector2(x, 46)
		fenetre.size = Vector2(280, 230)
		fenetre.clip_contents = true
		fenetre.mouse_filter = Control.MOUSE_FILTER_IGNORE
		add_child(fenetre)
		PixelUI.sprite_anim(fenetre, String(c["base"]), -10, -10, 1.0)

		PixelUI.panneau(self, x + 2, 244, 276, 32, Color("#1a1a3c"), PixelUI.BORD)
		PixelUI.icone(self, "book" if i == 0 else "star", x + 8, 48, 1.0)
		PixelUI.label(self, String(c["titre"]), x, 48, 11, PixelUI.CYAN, 280, 18, true, true)
		PixelUI.label(self, "DÉFINITION 10×", x, 248, 8, PixelUI.JAUNE, 280, 12, true)
		PixelUI.label(self, String(c["sous"]), x, 260, 9, PixelUI.BLANC, 280, 14, true)
		PixelUI.label(self, "ENTRÉE POUR CHOISIR", x, 272, 7, PixelUI.GRIS, 280, 12, true)

	PixelUI.panneau(self, 12, 282, 616, 46, Color("#141432"), PixelUI.VERT)
	PixelUI.icone(self, "check", 20, 288, 1.0)
	PixelUI.label(self, "VOTRE CLASSE : 20 ÉLÈVES - 4 RANGÉES DE 5", 36, 284, 8, PixelUI.VERT, 580, 12)
	for i in range(8):
		PixelUI.sprite(self, "res://assets/sprites/student_%d.png" % (i % 8), 24 + i * 76, 296, 1.0)

	_demarrer = PixelUI.bouton(self, "COMMENCER LA MISSION", 208, 332, 224, 24, true)
	_demarrer.pressed.connect(_demarrer_mission)

	var barre := Toolbar.new(true)
	add_child(barre)
	barre.retour_demande.connect(func(): Game.aller("title"))
	barre.parametres_demande.connect(func(): SettingsOverlay.ouvrir(self))
	barre.quitter_demande.connect(func(): ConfirmOverlay.ouvrir(self, "QUITTER LE JEU ?", func(): get_tree().quit()))
	PixelUI.scanlines(self)
	_maj()


func _maj() -> void:
	for i in _cartes.size():
		var p: Panel = _cartes[i]
		var sb := PixelUI.style(Color("#24245c") if i == _index else Color("#1a1a3c"),
			PixelUI.JAUNE if i == _index else PixelUI.BORD)
		p.add_theme_stylebox_override("panel", sb)


func _demarrer_mission() -> void:
	Sfx.jouer("start")
	Game.nouvelle_partie("m" if _index == 0 else "f")
	Game.aller("game")


func _input(event: InputEvent) -> void:
	if Game.overlay_profondeur > 0:
		return
	if event.is_action_pressed("ui_left") or event.is_action_pressed("ui_right"):
		_index = 1 - _index
		Sfx.jouer("select")
		_maj()
		get_viewport().set_input_as_handled()
	elif event.is_action_pressed("ui_accept"):
		_demarrer_mission()
		get_viewport().set_input_as_handled()
	elif event.is_action_pressed("ui_cancel"):
		Game.aller("title")
		get_viewport().set_input_as_handled()
