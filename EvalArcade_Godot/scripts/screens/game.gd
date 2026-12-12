extends Control
## Salle de classe : 20 élèves, 24 situations, décisions à choix multiple.

var situation_index := 0
var situation: Dictionary = {}
var option_choisie := 0
var temps_restant := 20.0
var duree := 20.0
var repondu := false

var _lbl_score: Label
var _lbl_bloom: Label
var _lbl_temps: Label
var _lbl_intitule: Label
var _lbl_contexte: Label
var _lbl_question: Label
var _lbl_focus: Label
var _barre_temps: ColorRect
var _cadre_focus: Panel
var _options: Array[Button] = []
var _feedback: Control = null
var _derniere_seconde := 99


func _ready() -> void:
	Sfx.jouer_musique("game")
	PixelUI.fond(self)
	_construire_interface()

	var barre := Toolbar.new(true)
	add_child(barre)
	barre.retour_demande.connect(func(): PauseOverlay.ouvrir(self))
	barre.parametres_demande.connect(func(): SettingsOverlay.ouvrir(self))
	barre.quitter_demande.connect(func(): ConfirmOverlay.ouvrir(self, "QUITTER LE JEU ?", func(): get_tree().quit()))

	PixelUI.scanlines(self)
	_maj_situation()


func _construire_interface() -> void:
	# Bandeau superieur
	PixelUI.panneau(self, 6, 4, 628, 20, Color("#171735"), PixelUI.BORD)
	PixelUI.label(self, "EVAL'ARCADE", 12, 8, 8, PixelUI.CYAN, 100, 12)
	PixelUI.icone(self, "star", 108, 8, 1.0)
	_lbl_score = PixelUI.label(self, "SCORE 0000", 120, 8, 8, PixelUI.JAUNE, 110, 12)
	PixelUI.icone(self, "book", 222, 8, 1.0)
	_lbl_bloom = PixelUI.label(self, "BLOOM", 236, 8, 8, PixelUI.ROSE, 120, 12)
	PixelUI.icone(self, "clock", 360, 8, 1.0)
	_lbl_temps = PixelUI.label(self, "20s", 374, 8, 8, PixelUI.VERT, 32, 12)
	_barre_temps = PixelUI.rect(self, 410, 12, 26, 6, PixelUI.VERT)

	# Tableau / enonce
	PixelUI.panneau(self, 8, 30, 624, 76, Color("#10352f"), PixelUI.VERT)
	PixelUI.icone(self, "book", 14, 33, 1.0)
	_lbl_intitule = PixelUI.label(self, "SITUATION", 26, 35, 8, PixelUI.VERT, 596, 12)
	_lbl_contexte = PixelUI.paragraphe(self, "", 18, 49, 604, 24, 9, PixelUI.BLANC)
	_lbl_question = PixelUI.paragraphe(self, "", 18, 74, 604, 28, 10, PixelUI.JAUNE)

	# Classe : 20 eleves, 5 colonnes x 4 rangees
	PixelUI.panneau(self, 8, 110, 248, 216, Color("#141430"), PixelUI.BORD)
	PixelUI.image(self, "res://assets/backgrounds/classroom.png", 10, 112, 244, 212)
	PixelUI.label(self, "LA CLASSE : 20 ÉLÈVES", 16, 114, 8, PixelUI.CYAN, 232, 12)
	for id in range(1, 21):
		var eleve: Dictionary = Game.eleve_par_id(id)
		var pos := _pos_eleve(id)
		PixelUI.sprite(self, "res://assets/sprites/student_%d.png" % int(eleve.get("variant", 0)), pos.x, pos.y, 1.0)
		var prenom: String = String(eleve.get("prenom", "?"))
		if prenom.length() > 7:
			prenom = prenom.substr(0, 7)
		PixelUI.label(self, prenom, pos.x - 4, pos.y + 32, 6, PixelUI.BLANC, 28, 8, true)

	_cadre_focus = PixelUI.panneau_contour(self, 0, 0, 28, 36, PixelUI.JAUNE)
	var cadre_sb := StyleBoxFlat.new()
	cadre_sb.bg_color = Color(0, 0, 0, 0)
	cadre_sb.border_color = PixelUI.JAUNE
	cadre_sb.set_border_width_all(2)
	_cadre_focus.add_theme_stylebox_override("panel", cadre_sb)
	_lbl_focus = PixelUI.label(self, "!", 0, 0, 10, PixelUI.JAUNE, 12, 14, true, true)

	# Decisions
	PixelUI.panneau(self, 262, 110, 370, 216, Color("#161636"), PixelUI.CYAN)
	PixelUI.label(self, "VOS DÉCISIONS", 272, 114, 8, PixelUI.CYAN, 350, 12)
	for i in range(4):
		var b := PixelUI.bouton(self, "", 272, 132 + i * 46, 350, 42, i == 0)
		b.pressed.connect(_repondre.bind(i, false))
		_options.append(b)

	# Aide clavier
	PixelUI.panneau(self, 8, 330, 624, 26, Color("#101028"), PixelUI.BORD)
	PixelUI.label(self, "↑ ↓ CHOISIR    ENTRÉE VALIDER    1-4 RACCOURCI    ÉCHAP PAUSE",
		18, 336, 8, PixelUI.GRIS, 604, 14, true)


func _pos_eleve(id: int) -> Vector2:
	var idx := clampi(id - 1, 0, 19)
	var col := idx % 5
	var rang := idx / 5
	return Vector2(18.0 + float(col) * 46.0, 134.0 + float(rang) * 40.0)


func _duree_selon_difficulte() -> float:
	var durees := [30.0, 20.0, 12.0]
	return durees[clampi(int(Game.parametres.get("difficulte", 1)), 0, 2)]


func _maj_situation() -> void:
	var liste := Game.situations()
	if situation_index >= liste.size():
		Game.aller("result")
		return
	situation = liste[situation_index]
	repondu = false
	option_choisie = 0
	duree = _duree_selon_difficulte()
	temps_restant = duree
	_derniere_seconde = 99

	var id := String(situation.get("id", "S?"))
	var titre := String(situation.get("titre", ""))
	_lbl_intitule.text = "%s / %02d  -  %s" % [id, situation_index + 1, titre]
	_lbl_contexte.text = String(situation.get("contexte", ""))
	_lbl_question.text = String(situation.get("question", ""))

	var blo: Dictionary = Game.bloom_par_id(String(situation.get("bloom", "")))
	_lbl_bloom.text = String(blo.get("nom", "?")).to_upper()
	var options: Array = situation.get("options", [])
	for i in range(4):
		var texte := String(options[i].get("texte", ""))
		var prefixe: String = ["A.", "B.", "C.", "D."][i]
		_options[i].text = prefixe + " " + PixelUI.couper(texte, 41)

	var eleve_id := clampi(int(situation.get("eleve", 1)), 1, 20)
	var pos := _pos_eleve(eleve_id)
	_cadre_focus.position = Vector2(pos.x - 4.0, pos.y - 4.0)
	_lbl_focus.position = Vector2(pos.x + 16.0, pos.y - 10.0)

	var eleve: Dictionary = Game.eleve_par_id(eleve_id)
	_lbl_score.text = "SCORE %04d" % int(Game.partie.get("score", 0))
	_lbl_focus.tooltip_text = String(eleve.get("prenom", ""))
	_maj_selection()
	_maj_temps()


func _maj_selection() -> void:
	for i in range(_options.size()):
		var b: Button = _options[i]
		var bg := PixelUI.SELECTION if i == option_choisie else PixelUI.PANNEAU
		var bord := PixelUI.JAUNE if i == option_choisie else PixelUI.BORD
		b.add_theme_stylebox_override("normal", PixelUI.style(bg, bord, 2, true))


func _maj_temps() -> void:
	var secondes := int(ceil(temps_restant))
	_lbl_temps.text = "%ds" % secondes
	var proportion := clampf(temps_restant / maxf(0.01, duree), 0.0, 1.0)
	_barre_temps.size.x = float(roundi(26.0 * proportion))
	_barre_temps.color = PixelUI.VERT if proportion > 0.4 else (PixelUI.ORANGE if proportion > 0.2 else PixelUI.ROSE)


func _process(delta: float) -> void:
	if repondu or Game.overlay_profondeur > 0:
		return
	if bool(Game.parametres.get("timer", true)):
		temps_restant = maxf(0.0, temps_restant - delta)
		_maj_temps()
		var sec := int(ceil(temps_restant))
		if sec != _derniere_seconde:
			_derniere_seconde = sec
			if sec > 0 and sec <= 5:
				Sfx.jouer("tick")
		if temps_restant <= 0.0:
			_repondre(0, true)


func _repondre(index: int, force_faux: bool = false) -> void:
	if repondu or Game.overlay_profondeur > 0:
		return
	repondu = true
	Game.pousser_overlay()
	var temps := duree - temps_restant
	var resultat: Dictionary = Game.enregistrer_reponse(situation, index, temps, force_faux)
	_lbl_score.text = "SCORE %04d" % int(Game.partie.get("score", 0))
	Sfx.jouer("correct" if bool(resultat.get("correct", false)) else "wrong")
	_afficher_feedback(resultat, index, force_faux)


func _afficher_feedback(resultat: Dictionary, index: int, force_faux: bool) -> void:
	var correct: bool = bool(resultat.get("correct", false))
	var couleur := PixelUI.VERT if correct else PixelUI.ROSE
	var titre := "BONNE DÉCISION !" if correct else "À REVOIR ENSEMBLE"
	var points := int(resultat.get("points", 0))
	var score_txt := "+%d points" % points if points > 0 else "Pas de point cette fois"
	var options: Array = situation.get("options", [])
	var option: Dictionary = options[clampi(index, 0, options.size() - 1)]

	var calque := Control.new()
	calque.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(calque)
	_feedback = calque
	PixelUI.rect(calque, 0, 0, Game.LARGEUR, Game.HAUTEUR, Color(0.0, 0.0, 0.0, 0.78))
	PixelUI.panneau(calque, 40, 40, 560, 280, Color("#1b1b3f"), couleur)
	PixelUI.label(calque, titre, 56, 48, 13, couleur, 528, 24, true, true)
	PixelUI.label(calque, score_txt, 56, 74, 10, PixelUI.JAUNE, 528, 16, true)

	var texte_feedback := String(resultat.get("feedback", ""))
	if force_faux:
		texte_feedback = "Le chronomètre est écoulé. " + texte_feedback
	var explication := String(resultat.get("explication", situation.get("explication", "")))

	if correct:
		PixelUI.label(calque, "CE QUI EST JUSTE", 60, 96, 8, PixelUI.VERT, 400, 12)
		PixelUI.paragraphe(calque, texte_feedback, 60, 110, 400, 40, 9, PixelUI.BLANC)
		PixelUI.label(calque, "À RETENIR", 60, 152, 8, PixelUI.CYAN, 400, 12)
		PixelUI.paragraphe(calque, explication, 60, 166, 400, 48, 9, PixelUI.CYAN)
	else:
		PixelUI.label(calque, "BONNE RÉPONSE", 60, 96, 8, PixelUI.VERT, 400, 12)
		PixelUI.paragraphe(calque, String(resultat.get("bonne_reponse", "")),
			60, 110, 400, 28, 9, PixelUI.VERT)
		PixelUI.label(calque, "À RETENIR", 60, 142, 8, PixelUI.CYAN, 400, 12)
		PixelUI.paragraphe(calque, explication, 60, 156, 400, 42, 9, PixelUI.CYAN)
		PixelUI.label(calque, "POURQUOI VOTRE CHOIX N'AIDE PAS", 60, 200, 7, PixelUI.GRIS, 400, 10)
		PixelUI.paragraphe(calque, texte_feedback, 60, 212, 400, 24, 8, PixelUI.GRIS)

	# Portrait 10x de l'élève concerné : 120x160 à l'échelle 1, aucun étirement.
	var eleve: Dictionary = Game.eleve_par_id(clampi(int(situation.get("eleve", 1)), 1, 20))
	var variant := clampi(int(eleve.get("variant", 0)), 0, 7)
	PixelUI.label(calque, "ÉLÈVE CONCERNÉ", 470, 84, 7, PixelUI.JAUNE, 120, 10, true)
	PixelUI.sprite(calque, "res://assets/sprites/student_portrait_%d.png" % variant, 470, 96, 1.0)

	var blo: Dictionary = Game.bloom_par_id(String(situation.get("bloom", "")))
	var comp: Dictionary = Game.competence_par_id(String(situation.get("competences", [""])[0]))
	var eval_: Dictionary = Game.evaluation_par_id(String(situation.get("evaluation", "")))
	PixelUI.label(calque, "TAXONOMIE : %s   •   COMPÉTENCE : %s" % [
		String(blo.get("nom", "?")).to_upper(), String(comp.get("id", "?")),
	], 60, 236, 8, PixelUI.GRIS, 400, 12)
	PixelUI.label(calque, "FONCTION : %s" % String(eval_.get("nom", "?")).to_upper(),
		60, 250, 8, PixelUI.GRIS, 400, 12)
	PixelUI.label(calque, "SOURCE : " + String(situation.get("source", "")),
		60, 264, 7, PixelUI.BORD, 400, 10)

	var bouton := PixelUI.bouton(calque, "CONTINUER (ENTRÉE)", 216, 282, 208, 30, true)
	bouton.pressed.connect(_continuer)


func _continuer() -> void:
	if _feedback != null and is_instance_valid(_feedback):
		_feedback.queue_free()
	_feedback = null
	Game.retirer_overlay()
	situation_index += 1
	_maj_situation()


func _input(event: InputEvent) -> void:
	if repondu:
		if Game.overlay_profondeur > 1:
			return
		if event.is_action_pressed("ui_accept") or event.is_action_pressed("ui_cancel"):
			_continuer()
			get_viewport().set_input_as_handled()
		return
	if Game.overlay_profondeur > 0:
		return
	if event.is_action_pressed("ui_up"):
		option_choisie = wrapi(option_choisie - 1, 0, 4)
		Sfx.jouer("select")
		_maj_selection()
		get_viewport().set_input_as_handled()
	elif event.is_action_pressed("ui_down"):
		option_choisie = wrapi(option_choisie + 1, 0, 4)
		Sfx.jouer("select")
		_maj_selection()
		get_viewport().set_input_as_handled()
	elif event.is_action_pressed("ui_accept"):
		_repondre(option_choisie)
		get_viewport().set_input_as_handled()
	elif event.is_action_pressed("ui_cancel"):
		PauseOverlay.ouvrir(self)
		get_viewport().set_input_as_handled()
	elif event is InputEventKey and event.pressed:
		var cle := event as InputEventKey
		var raccourcis := {
			KEY_1: 0, KEY_KP_1: 0, KEY_2: 1, KEY_KP_2: 1,
			KEY_3: 2, KEY_KP_3: 2, KEY_4: 3, KEY_KP_4: 3,
		}
		if raccourcis.has(cle.keycode):
			_repondre(int(raccourcis[cle.keycode]))
			get_viewport().set_input_as_handled()
