class_name Toolbar
extends Control
## Boutons permanents RETOUR / PARAMÈTRES / QUITTER.

signal retour_demande
signal parametres_demande
signal quitter_demande


func _init(avec_retour: bool = true) -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	var marge := 6.0
	var haut := 16.0
	var xq := Game.LARGEUR - marge - 52.0
	var xp := xq - marge - 76.0
	if avec_retour:
		var xr := xp - marge - 54.0
		var br := PixelUI.bouton(self, "RETOUR", xr, marge, 54.0, haut)
		br.pressed.connect(func(): retour_demande.emit())
	var bp := PixelUI.bouton(self, "PARAMÈTRES", xp, marge, 76.0, haut)
	bp.pressed.connect(func(): parametres_demande.emit())
	var bq := PixelUI.bouton(self, "QUITTER", xq, marge, 52.0, haut)
	bq.pressed.connect(func(): quitter_demande.emit())
