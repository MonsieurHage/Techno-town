extends Control
## Referentiels officiels utilises pour construire les situations.

func _ready() -> void:
	PixelUI.fond(self)
	PixelUI.label(self, "SOURCES VALIDÉES", 0, 14, 15, PixelUI.JAUNE, 432, 26, true, true)
	PixelUI.label(self, "LES DÉCISIONS DU JEU S'ANCRENT DANS CES TEXTES", 0, 42, 9, PixelUI.CYAN, Game.LARGEUR, 14, true)

	var entrees: Array = []
	var eval_bloc: Dictionary = Game.donnees.get("evaluation", {})
	for s in eval_bloc.get("sources", []):
		var d: Dictionary = s
		entrees.append({"titre": d.get("titre", ""), "editeur": d.get("editeur", ""), "url": d.get("url", "")})
	var bloom: Dictionary = Game.donnees.get("bloom", {})
	entrees.append({"titre": bloom.get("titre", ""), "editeur": "Anderson & Krathwohl, 2001", "url": bloom.get("reference_fr", "")})
	var comp: Dictionary = Game.donnees.get("competences", {})
	entrees.append({"titre": comp.get("titre", ""), "editeur": "BO n°30 du 25 juillet 2013", "url": comp.get("source_url", "")})

	for i in range(mini(entrees.size(), 6)):
		var e: Dictionary = entrees[i]
		var y := 66 + i * 43
		PixelUI.panneau(self, 24, y, 592, 38, Color("#161636"), PixelUI.BORD)
		PixelUI.label(self, "%d. %s" % [i + 1, String(e["titre"])], 34, y + 3, 9, PixelUI.CYAN, 572, 13)
		PixelUI.label(self, String(e["editeur"]), 34, y + 17, 8, PixelUI.BLANC, 572, 11)
		var url: String = String(e["url"])
		if url.length() > 92:
			url = url.substr(0, 91) + "…"
		PixelUI.label(self, url, 34, y + 27, 7, PixelUI.GRIS, 572, 10)

	PixelUI.label(self, "EVAL'ARCADE - JEU SÉRIEUX DE FORMATION - USAGE PÉDAGOGIQUE",
		0, 332, 8, PixelUI.VERT, Game.LARGEUR, 14, true)

	var barre := Toolbar.new(true)
	add_child(barre)
	barre.retour_demande.connect(func(): Game.aller("title"))
	barre.parametres_demande.connect(func(): SettingsOverlay.ouvrir(self))
	barre.quitter_demande.connect(func(): ConfirmOverlay.ouvrir(self, "QUITTER LE JEU ?", func(): get_tree().quit()))
	PixelUI.scanlines(self)


func _input(event: InputEvent) -> void:
	if Game.overlay_profondeur > 0:
		return
	if event.is_action_pressed("ui_cancel"):
		Game.aller("title")
		get_viewport().set_input_as_handled()
