extends Node
## Musiques chiptune et effets sonores synthetises (aucun asset tiers).

var _flux: Dictionary = {}
var _music: AudioStreamPlayer
var _effets: AudioStreamPlayer


func _ready() -> void:
	var noms := [
		"music_title", "music_game", "music_result",
		"sfx_select", "sfx_confirm", "sfx_correct", "sfx_wrong",
		"sfx_tick", "sfx_start", "sfx_page",
	]
	for nom in noms:
		var stream = load("res://assets/audio/%s.wav" % nom)
		if stream is AudioStreamWAV and nom.begins_with("music_"):
			stream.loop_mode = AudioStreamWAV.LOOP_FORWARD
		_flux[nom] = stream

	_music = AudioStreamPlayer.new()
	_music.name = "Musique"
	add_child(_music)
	_effets = AudioStreamPlayer.new()
	_effets.name = "Effets"
	add_child(_effets)
	appliquer_volumes()


func appliquer_volumes() -> void:
	if _music == null or _effets == null:
		return
	_music.volume_db = linear_to_db(maxf(0.001, float(Game.parametres.get("musique", 0.45))))
	_effets.volume_db = linear_to_db(maxf(0.001, float(Game.parametres.get("effets", 0.70))))


func jouer_musique(nom: String) -> void:
	var cle := "music_" + nom
	var flux: AudioStream = _flux.get(cle)
	if flux == null or _music == null:
		return
	if _music.stream != flux:
		_music.stream = flux
		_music.play()


func arreter_musique() -> void:
	if _music != null:
		_music.stop()


func jouer(nom: String) -> void:
	var cle := "sfx_" + nom if not nom.begins_with("sfx_") else nom
	var flux: AudioStream = _flux.get(cle)
	if flux == null or _effets == null:
		return
	_effets.stream = flux
	_effets.play()
