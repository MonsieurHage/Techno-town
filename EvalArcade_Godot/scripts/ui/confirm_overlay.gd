class_name ConfirmOverlay
extends Control
## Petite fenetre de confirmation OUI / NON.

var _oui: Callable
var _non: Callable


static func ouvrir(parent: Node, message: String, oui: Callable, non: Callable = Callable()) -> ConfirmOverlay:
	var overlay := ConfirmOverlay.new()
	overlay._oui = oui
	overlay._non = non
	overlay._message = message
	parent.add_child(overlay)
	return overlay


var _message := "CONFIRMER ?"
var _index := 1


func _init() -> void:
	mouse_filter = Control.MOUSE_FILTER_STOP
	Game.pousser_overlay()


func _ready() -> void:
	PixelUI.rect(self, 0, 0, Game.LARGEUR, Game.HAUTEUR, Color(0.0, 0.0, 0.0, 0.75))
	PixelUI.panneau(self, 170, 118, 300, 124, Color("#1e1e42"), PixelUI.ROSE)
	PixelUI.label(self, _message, 180, 132, 11, PixelUI.BLANC, 280, 22, true)
	var b_oui := PixelUI.bouton(self, "OUI", 196, 174, 104, 28, _index == 0)
	var b_non := PixelUI.bouton(self, "NON", 340, 174, 104, 28, _index == 1)
	b_oui.pressed.connect(_choisir.bind(0))
	b_non.pressed.connect(_choisir.bind(1))
	_maj()


func _maj() -> void:
	for enfant in get_children():
		if enfant is Button:
			var b: Button = enfant
			var est_oui := b.text == "OUI"
			var actif := (est_oui and _index == 0) or (not est_oui and _index == 1)
			var bg := PixelUI.SELECTION if actif else PixelUI.PANNEAU
			var bord := PixelUI.JAUNE if actif else PixelUI.BORD
			b.add_theme_stylebox_override("normal", PixelUI.style(bg, bord, 2, true))


func _choisir(i: int) -> void:
	Game.retirer_overlay()
	Sfx.jouer("confirm")
	queue_free()
	if i == 0:
		if _oui.is_valid():
			_oui.call()
	elif _non.is_valid():
		_non.call()


func _input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_left") or event.is_action_pressed("ui_right"):
		_index = 1 - _index
		Sfx.jouer("select")
		_maj()
		get_viewport().set_input_as_handled()
	elif event.is_action_pressed("ui_accept"):
		_choisir(_index)
		get_viewport().set_input_as_handled()
	elif event.is_action_pressed("ui_cancel"):
		_choisir(1)
		get_viewport().set_input_as_handled()
