class_name PauseOverlay
extends Control
## Menu pause : reprise, reglages, retour au menu, quitter.

var _items := ["REPRENDRE", "PARAMÈTRES", "RETOUR AU MENU", "QUITTER"]
var _index := 0
var _boutons: Array[Button] = []


static func ouvrir(parent: Node) -> PauseOverlay:
	var overlay := PauseOverlay.new()
	parent.add_child(overlay)
	return overlay


func _init() -> void:
	mouse_filter = Control.MOUSE_FILTER_STOP
	Game.pousser_overlay()


func _ready() -> void:
	PixelUI.rect(self, 0, 0, Game.LARGEUR, Game.HAUTEUR, Color(0.0, 0.0, 0.0, 0.76))
	PixelUI.panneau(self, 180, 36, 280, 288, Color("#181838"), PixelUI.CYAN)
	PixelUI.label(self, "PAUSE", 0, 52, 14, PixelUI.JAUNE, Game.LARGEUR, 24, true, true)
	for i in _items.size():
		var b := PixelUI.bouton(self, _items[i], 204, 94 + i * 38, 232, 30, i == _index)
		b.pressed.connect(_activer.bind(i))
		_boutons.append(b)
	_maj()


func _maj() -> void:
	for i in _boutons.size():
		var b: Button = _boutons[i]
		var bg := PixelUI.SELECTION if i == _index else PixelUI.PANNEAU
		var bord := PixelUI.JAUNE if i == _index else PixelUI.BORD
		b.add_theme_stylebox_override("normal", PixelUI.style(bg, bord, 2, true))


func fermer() -> void:
	Game.retirer_overlay()
	Sfx.jouer("page")
	queue_free()


func _activer(i: int) -> void:
	Sfx.jouer("confirm")
	match i:
		0:
			fermer()
		1:
			SettingsOverlay.ouvrir(self)
		2:
			Game.retirer_overlay()
			get_tree().change_scene_to_file("res://scenes/main.tscn")
		3:
			ConfirmOverlay.ouvrir(self, "QUITTER LE JEU ?", func(): get_tree().quit())
	_maj()


func _input(event: InputEvent) -> void:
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
		fermer()
		get_viewport().set_input_as_handled()
