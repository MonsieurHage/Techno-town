extends Node2D
## Point d'entree : remplace l'ecran courant sur signal Game.changer_ecran.
## Options de test : -- --screen=<title|select|game|feedback|result|sources> --capture=<fichier.png>

const TITRE = preload("res://scripts/screens/title.gd")
const SELECTION = preload("res://scripts/screens/selection.gd")
const JEU = preload("res://scripts/screens/game.gd")
const RESULTAT = preload("res://scripts/screens/result.gd")
const SOURCES = preload("res://scripts/screens/sources.gd")

var ecran: Control = null
var nom_ecran := "title"
var _autoplay := false
var _verifier_melange := false
var _auto_ticks := 0


func _ready() -> void:
	Game.changer_ecran.connect(afficher)
	var ecran_demande := ""
	var capture := ""
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--screen="):
			ecran_demande = arg.substr(String("--screen=").length())
		elif arg.begins_with("--capture="):
			capture = arg.substr(String("--capture=").length())
		elif arg == "--autoplay":
			_autoplay = true
		elif arg == "--verify-shuffle":
			_verifier_melange = true

	if _verifier_melange:
		var ok := true
		var pires := 0
		for k in range(50):
			Game.nouvelle_partie("f")
			var positions: Array = []
			for entree in Game.situations():
				var s: Dictionary = entree
				positions.append(Game.index_correct(s))
			for i in range(1, positions.size()):
				if int(positions[i]) == int(positions[i - 1]):
					ok = false
					pires += 1
		print("VERIFY_SHUFFLE : ", "OK" if ok else "ECHEC",
			" (50 parties x %d situations, %d repetitions)" % [Game.situations().size(), pires])
		get_tree().quit()
		return

	if _autoplay:
		Game.nouvelle_partie("f")
		afficher("game")
	elif ecran_demande.is_empty():
		afficher("title")
	else:
		if ecran_demande == "feedback":
			Game.nouvelle_partie("f")
			afficher("game")
			# Capture de test : choisir volontairement une réponse fausse pour
			# vérifier l'affichage de la correction.
			var s: Dictionary = ecran.get("situation")
			var bonne := Game.index_correct(s)
			ecran.call("_repondre", (bonne + 1) % 4, false)
		else:
			if ecran_demande in ["game", "result"]:
				Game.nouvelle_partie("f")
				if ecran_demande == "result":
					for situation in Game.situations():
						var s: Dictionary = situation
						Game.enregistrer_reponse(s, 0, 3.0, false)
			afficher(ecran_demande)

	if not capture.is_empty():
		await get_tree().create_timer(1.4).timeout
		var image := get_viewport().get_texture().get_image()
		image.save_png(capture)
		print("CAPTURE -> ", capture)
		get_tree().quit()


func _process(_delta: float) -> void:
	if not _autoplay:
		return
	_auto_ticks += 1
	if _auto_ticks % 8 != 0:
		return
	if nom_ecran == "result":
		_autoplay = false
		var rapport := "AUTOPLAY TERMINE : %s\n" % str(Game.resultat_fin())
		var fichier := FileAccess.open("user://autoplay_report.txt", FileAccess.WRITE)
		if fichier != null:
			fichier.store_string(rapport)
			fichier.close()
		print(rapport)
		get_tree().quit()
		return
	if ecran != null and ecran.has_method("_repondre") and ecran.has_method("_continuer"):
		if bool(ecran.get("repondu")):
			ecran.call("_continuer")
		else:
			ecran.call("_repondre", randi() % 4)


func afficher(nom: String, _args: Dictionary = {}) -> void:
	if ecran != null and is_instance_valid(ecran):
		ecran.queue_free()
	nom_ecran = nom
	var script: Script = TITRE
	match nom:
		"select":
			script = SELECTION
		"game":
			script = JEU
		"result":
			script = RESULTAT
		"sources":
			script = SOURCES
	ecran = script.new()
	add_child(ecran)
