extends Control
## Bilan : score, couverture de Bloom, competences mobilisees, export CSV.

var _lbl_export: Label


func _ready() -> void:
	Sfx.jouer_musique("result")
	PixelUI.fond(self)
	var r: Dictionary = Game.resultat_fin()

	PixelUI.icone(self, "star", 178, 16, 1.0)
	PixelUI.label(self, "BILAN DE MISSION", 0, 14, 16, PixelUI.JAUNE, 432, 26, true, true)
	PixelUI.icone(self, "check", 186, 46, 1.0)
	PixelUI.label(self, r["rang"], 0, 44, 11, PixelUI.CYAN, Game.LARGEUR, 18, true, true)

	# Colonne gauche : chiffres
	PixelUI.panneau(self, 8, 76, 170, 214, Color("#161636"), PixelUI.BORD)
	PixelUI.label(self, "RÉSULTATS", 18, 84, 9, PixelUI.CYAN, 150, 14)
	PixelUI.icone(self, "check", 160, 84, 1.0)
	PixelUI.label(self, "SCORE", 18, 108, 8, PixelUI.GRIS, 150, 12)
	PixelUI.label(self, str(r["score"]), 18, 122, 14, PixelUI.JAUNE, 150, 20, true, true)
	PixelUI.label(self, "RÉUSSITE", 18, 152, 8, PixelUI.GRIS, 150, 12)
	PixelUI.label(self, "%d %%" % int(r["pourcentage"]), 18, 166, 12, PixelUI.VERT, 150, 18, true, true)
	PixelUI.label(self, "BONNES DÉCISIONS", 18, 194, 8, PixelUI.GRIS, 150, 12)
	PixelUI.label(self, "%d / %d" % [int(r["bonnes"]), int(r["total"])], 18, 208, 10, PixelUI.BLANC, 150, 16, true)
	PixelUI.label(self, "TEMPS TOTAL", 18, 236, 8, PixelUI.GRIS, 150, 12)
	PixelUI.label(self, "%.1f s" % float(r["temps"]), 18, 250, 10, PixelUI.BLANC, 150, 16, true)

	# Colonne centre : taxonomie de Bloom
	PixelUI.panneau(self, 186, 76, 220, 214, Color("#161636"), PixelUI.ROSE)
	PixelUI.label(self, "TAXONOMIE DE BLOOM", 196, 84, 8, PixelUI.ROSE, 200, 14)
	PixelUI.icone(self, "book", 388, 83, 1.0)
	var niveaux := Game.niveaux_bloom()
	for i in range(niveaux.size()):
		var niv: Dictionary = niveaux[i]
		var y := 106 + i * 29
		var stat: Dictionary = Game.partie["bloom"].get(String(niv["id"]), {"total": 0, "reussi": 0})
		var total := int(stat.get("total", 0))
		var reussi := int(stat.get("reussi", 0))
		var ratio := float(reussi) / float(maxi(1, total))
		PixelUI.label(self, String(niv["nom"]).to_upper(), 196, y, 8, PixelUI.BLANC, 96, 12)
		PixelUI.barre(self, 296, y + 1, 100, 10, ratio, PixelUI.couleur_html(String(niv["couleur"])))
		PixelUI.label(self, "%d/%d" % [reussi, total], 400, y, 7, PixelUI.GRIS, 30, 12)

	# Colonne droite : competences professionnelles
	PixelUI.panneau(self, 414, 76, 218, 214, Color("#161636"), PixelUI.CYAN)
	PixelUI.label(self, "COMPÉTENCES MOBILISÉES", 422, 84, 8, PixelUI.CYAN, 200, 14)
	PixelUI.icone(self, "gear", 614, 83, 1.0)
	var bloc: Dictionary = Game.donnees.get("competences", {})
	var ids: Array = bloc.get("competences_clefs", [])
	for i in range(ids.size()):
		var cid := String(ids[i])
		var y := 106 + i * 37
		var stat: Dictionary = Game.partie["competences"].get(cid, {"total": 0, "reussi": 0})
		var total := int(stat.get("total", 0))
		var reussi := int(stat.get("reussi", 0))
		var ratio := float(reussi) / float(maxi(1, total))
		PixelUI.label(self, "%s - %s" % [cid, Game.competence_courte(cid)], 422, y, 7, PixelUI.BLANC, 202, 11)
		PixelUI.barre(self, 422, y + 14, 196, 9, ratio, PixelUI.VERT)

	# Actions
	var brejouer := PixelUI.bouton(self, "REJOUER", 60, 304, 150, 28, true)
	brejouer.pressed.connect(_rejouer)
	var bexport := PixelUI.bouton(self, "EXPORTER CSV", 220, 304, 170, 28)
	bexport.pressed.connect(_exporter)
	var bmenu := PixelUI.bouton(self, "MENU PRINCIPAL", 400, 304, 180, 28)
	bmenu.pressed.connect(func(): Game.aller("title"))
	_lbl_export = PixelUI.label(self, "", 8, 336, 8, PixelUI.GRIS, 480, 14)

	var barre := Toolbar.new(true)
	add_child(barre)
	barre.retour_demande.connect(func(): Game.aller("select"))
	barre.parametres_demande.connect(func(): SettingsOverlay.ouvrir(self))
	barre.quitter_demande.connect(func(): ConfirmOverlay.ouvrir(self, "QUITTER LE JEU ?", func(): get_tree().quit()))
	PixelUI.scanlines(self)


func _rejouer() -> void:
	Sfx.jouer("start")
	Game.nouvelle_partie(Game.sexe)
	Game.aller("game")


func _exporter() -> void:
	var chemin := Game.exporter_csv()
	_lbl_export.text = "EXPORT OK : " + chemin
	Sfx.jouer("confirm")


func _input(event: InputEvent) -> void:
	if Game.overlay_profondeur > 0:
		return
	if event.is_action_pressed("ui_cancel"):
		Game.aller("title")
		get_viewport().set_input_as_handled()
