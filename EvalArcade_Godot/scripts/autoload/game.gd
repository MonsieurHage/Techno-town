extends Node
## Etat global, donnees pedagogiques chargees depuis data/, sauvegarde et export.

signal changer_ecran(nom: String)

const LARGEUR := 640
const HAUTEUR := 360
const VERSION := "1.0"

const DEFAUTS_PARAMETRES := {
	"musique": 0.45,
	"effets": 0.70,
	"scanlines": true,
	"timer": true,
	"difficulte": 1,
}

var donnees: Dictionary = {}
var font_titre: Font
var font_corps: Font

var sexe := "f"
var partie: Dictionary = {}
var parametres: Dictionary = DEFAUTS_PARAMETRES.duplicate()

var overlay_profondeur := 0


func _ready() -> void:
	font_titre = load("res://assets/fonts/PressStart2P-Regular.ttf")
	font_corps = load("res://assets/fonts/Silkscreen-Regular.ttf")
	# Polices pixel : rendu dur, sans lissage ni hinting, pour des lettres nettes.
	for f in [font_titre, font_corps]:
		if f is Font:
			f.set("antialiasing", 0)
			f.set("hinting", 0)
			f.set("subpixel_positioning", 0)
	donnees["bloom"] = charger_json("res://data/bloom.json")
	donnees["competences"] = charger_json("res://data/competences.json")
	donnees["evaluation"] = charger_json("res://data/evaluation.json")
	donnees["eleves"] = charger_json("res://data/eleves.json")
	donnees["situations"] = charger_json("res://data/situations.json")
	charger_parametres()


func charger_json(chemin: String) -> Variant:
	var fichier := FileAccess.open(chemin, FileAccess.READ)
	if fichier == null:
		push_error("Fichier introuvable : %s" % chemin)
		return {}
	var texte := fichier.get_as_text()
	fichier.close()
	var parse: Variant = JSON.parse_string(texte)
	if parse == null:
		push_error("JSON invalide : %s" % chemin)
		return {}
	return parse


func aller(nom: String) -> void:
	changer_ecran.emit(nom)


func situations() -> Array:
	if not partie.is_empty() and partie.has("situations"):
		return partie["situations"]
	var bloc: Dictionary = donnees.get("situations", {})
	return bloc.get("situations", [])


func index_correct(situation: Dictionary) -> int:
	var options: Array = situation.get("options", [])
	for i in options.size():
		if bool((options[i] as Dictionary).get("correct", false)):
			return i
	return 0


## Melange l'ordre des questions et des 4 reponses. La bonne reponse change
## toujours de position d'une question a la suivante.
func preparer_situations() -> Array:
	var bloc: Dictionary = donnees.get("situations", {})
	var base: Array = bloc.get("situations", []).duplicate(true)
	var rng := RandomNumberGenerator.new()
	rng.randomize()
	# Melange des questions (algorithme de Fisher-Yates).
	for i in range(base.size() - 1, 0, -1):
		var j := rng.randi_range(0, i)
		var tmp: Variant = base[i]
		base[i] = base[j]
		base[j] = tmp

	var resultat: Array = []
	var position_precedente := -1
	for entree in base:
		var s: Dictionary = (entree as Dictionary).duplicate(true)
		var options: Array = s.get("options", []).duplicate(true)
		var bonne: Dictionary = {}
		var autres: Array = []
		for o in options:
			var d: Dictionary = (o as Dictionary).duplicate(true)
			if bool(d.get("correct", false)):
				bonne = d
			else:
				autres.append(d)
		if bonne.is_empty() and not options.is_empty():
			bonne = (options[0] as Dictionary).duplicate(true)
		# Choisir une position differente de la precedente.
		var positions: Array = [0, 1, 2, 3]
		if position_precedente >= 0:
			positions.erase(position_precedente)
		var cible: int = positions[rng.randi_range(0, positions.size() - 1)]
		# Melanger les trois leurres.
		for i in range(autres.size() - 1, 0, -1):
			var j := rng.randi_range(0, i)
			var tmp: Variant = autres[i]
			autres[i] = autres[j]
			autres[j] = tmp
		var melangees: Array = []
		var suivant := 0
		for i in range(4):
			if i == cible:
				bonne["correct"] = true
				melangees.append(bonne)
			else:
				var leurre: Dictionary = autres[suivant % maxi(1, autres.size())]
				leurre["correct"] = false
				melangees.append(leurre.duplicate(true))
				suivant += 1
		s["options"] = melangees
		s["bonne_position"] = cible
		resultat.append(s)
		position_precedente = cible
	return resultat


func eleves() -> Array:
	var bloc: Dictionary = donnees.get("eleves", {})
	return bloc.get("eleves", [])


func niveaux_bloom() -> Array:
	var bloc: Dictionary = donnees.get("bloom", {})
	return bloc.get("niveaux", [])


func bloom_par_id(id: String) -> Dictionary:
	for entree in niveaux_bloom():
		var d: Dictionary = entree
		if String(d.get("id", "")) == id:
			return d
	return {}


func competence_par_id(id: String) -> Dictionary:
	var bloc: Dictionary = donnees.get("competences", {})
	for domaine in bloc.get("domaines", []):
		var dom: Dictionary = domaine
		for entree in dom.get("competences", []):
			var d: Dictionary = entree
			if String(d.get("id", "")) == id:
				return d
	return {}


func competence_courte(id: String) -> String:
	var c := competence_par_id(id)
	var libelle := String(c.get("libelle", id))
	if libelle.length() > 30:
		return libelle.substr(0, 29) + "…"
	return libelle


func evaluation_par_id(id: String) -> Dictionary:
	var bloc: Dictionary = donnees.get("evaluation", {})
	for entree in bloc.get("fonctions", []):
		var d: Dictionary = entree
		if String(d.get("id", "")) == id:
			return d
	return {}


func principe_par_id(id: String) -> Dictionary:
	var bloc: Dictionary = donnees.get("evaluation", {})
	for entree in bloc.get("principes", []):
		var d: Dictionary = entree
		if String(d.get("id", "")) == id:
			return d
	return {}


func eleve_par_id(id: int) -> Dictionary:
	for entree in eleves():
		var d: Dictionary = entree
		if int(d.get("id", 0)) == id:
			return d
	return {}


func nouvelle_partie(sexe_choisi: String) -> void:
	sexe = sexe_choisi
	partie = {
		"index": 0,
		"score": 0,
		"bonnes": 0,
		"temps_total": 0.0,
		"reponses": [],
		"bloom": {},
		"competences": {},
		"situations": preparer_situations(),
	}
	for entree in niveaux_bloom():
		var d: Dictionary = entree
		partie["bloom"][String(d.get("id", ""))] = {"total": 0, "reussi": 0}
	var bloc: Dictionary = donnees.get("competences", {})
	for cid in bloc.get("competences_clefs", []):
		partie["competences"][String(cid)] = {"total": 0, "reussi": 0}


func enregistrer_reponse(situation: Dictionary, index: int, temps: float, force_faux: bool = false) -> Dictionary:
	var options: Array = situation.get("options", [])
	if index < 0 or index >= options.size():
		index = 0
	var option: Dictionary = options[index]
	var correct: bool = bool(option.get("correct", false)) and not force_faux
	var bi := index_correct(situation)
	var bonne: Dictionary = options[bi] if bi < options.size() and options.size() > 0 else {}
	var gagne := 0
	if correct:
		var multiplicateurs := [0.8, 1.0, 1.2]
		var diff := clampi(int(parametres.get("difficulte", 1)), 0, 2)
		gagne = int(100.0 * float(multiplicateurs[diff]))
	partie["score"] = int(partie["score"]) + gagne
	if correct:
		partie["bonnes"] = int(partie["bonnes"]) + 1
	partie["temps_total"] = float(partie["temps_total"]) + temps

	var bid := String(situation.get("bloom", ""))
	var sb: Dictionary = partie["bloom"].get(bid, {"total": 0, "reussi": 0})
	sb["total"] = int(sb["total"]) + 1
	if correct:
		sb["reussi"] = int(sb["reussi"]) + 1
	partie["bloom"][bid] = sb

	for cid in situation.get("competences", []):
		var cs: Dictionary = partie["competences"].get(String(cid), {"total": 0, "reussi": 0})
		cs["total"] = int(cs["total"]) + 1
		if correct:
			cs["reussi"] = int(cs["reussi"]) + 1
		partie["competences"][String(cid)] = cs

	partie["reponses"].append({
		"id": String(situation.get("id", "")),
		"eleve": int(situation.get("eleve", 0)),
		"bloom": bid,
		"competences": ", ".join(PackedStringArray(situation.get("competences", []))),
		"correct": correct,
		"points": gagne,
		"temps": snappedf(temps, 0.1),
		"question": String(situation.get("question", "")),
		"reponse": String(option.get("texte", "")),
		"bonne_reponse": String(bonne.get("texte", "")),
	})
	return {
		"correct": correct,
		"points": gagne,
		"feedback": String(option.get("feedback", "")),
		"force_faux": force_faux,
		"bonne_reponse": String(bonne.get("texte", "")),
		"explication": String(situation.get("explication", "")),
		"reponse_donnee": String(option.get("texte", "")),
	}


func resultat_fin() -> Dictionary:
	var total := situations().size()
	var bonnes := int(partie.get("bonnes", 0))
	var pourcentage := int(round(100.0 * float(bonnes) / float(maxi(1, total))))
	var rang := "DEBUTANT(E) EN EVALUATION"
	if pourcentage >= 90:
		rang = "EXPERT(E) EN EVALUATION"
	elif pourcentage >= 70:
		rang = "PRATICIEN(NE) CONFIRME(E)"
	elif pourcentage >= 50:
		rang = "PROFESSEUR EN PROGRESSION"
	return {
		"total": total,
		"bonnes": bonnes,
		"pourcentage": pourcentage,
		"score": int(partie.get("score", 0)),
		"temps": float(partie.get("temps_total", 0.0)),
		"rang": rang,
	}


func exporter_csv() -> String:
	var lignes := ["situation;eleve;bloom;competences;reussi;points;temps_s;question;reponse_donnee;bonne_reponse"]
	for entree in partie.get("reponses", []):
		var r: Dictionary = entree
		var champs := [
			String(r.get("id", "")),
			str(int(r.get("eleve", 0))),
			String(r.get("bloom", "")),
			String(r.get("competences", "")).replace(";", ","),
			"OUI" if bool(r.get("correct", false)) else "NON",
			str(int(r.get("points", 0))),
			str(float(r.get("temps", 0.0))),
			String(r.get("question", "")).replace(";", ","),
			String(r.get("reponse", "")).replace(";", ","),
			String(r.get("bonne_reponse", "")).replace(";", ","),
		]
		lignes.append(";".join(PackedStringArray(champs)))
	var chemin := "user://resultats_evalarcade.csv"
	var fichier := FileAccess.open(chemin, FileAccess.WRITE)
	if fichier != null:
		fichier.store_string("\n".join(PackedStringArray(lignes)))
		fichier.close()
	return ProjectSettings.globalize_path(chemin)


func charger_parametres() -> void:
	var cfg := ConfigFile.new()
	if cfg.load("user://parametres.cfg") != OK:
		return
	for cle in DEFAUTS_PARAMETRES.keys():
		if cfg.has_section_key("options", cle):
			parametres[cle] = cfg.get_value("options", cle)


func sauvegarder_parametres() -> void:
	var cfg := ConfigFile.new()
	for cle in parametres.keys():
		cfg.set_value("options", cle, parametres[cle])
	cfg.save("user://parametres.cfg")


func pousser_overlay() -> void:
	overlay_profondeur += 1


func retirer_overlay() -> void:
	overlay_profondeur = maxi(0, overlay_profondeur - 1)
