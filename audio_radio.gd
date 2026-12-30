extends Node

var music_player: AudioStreamPlayer
var sfx_player: AudioStreamPlayer
var file_dialog: FileDialog

func _ready():
	add_to_group("audio_radio")
	music_player = AudioStreamPlayer.new()
	music_player.volume_db = -6.0
	add_child(music_player)
	
	sfx_player = AudioStreamPlayer.new()
	sfx_player.volume_db = -4.0
	add_child(sfx_player)
	
	var canvas = CanvasLayer.new()
	canvas.layer = 30
	add_child(canvas)
	file_dialog = FileDialog.new()
	file_dialog.file_mode = FileDialog.FILE_MODE_OPEN_FILE
	file_dialog.access = FileDialog.ACCESS_FILESYSTEM
	file_dialog.filters = PackedStringArray(["*.mp3 ; MP3 Audio", "*.ogg ; OGG Audio", "*.wav ; WAV Audio"])
	file_dialog.size = Vector2(700, 450)
	file_dialog.file_selected.connect(_on_music_file_selected)
	file_dialog.canceled.connect(func(): Input.set_mouse_mode(Input.MOUSE_MODE_CAPTURED))
	canvas.add_child(file_dialog)

func _input(event: InputEvent):
	if event is InputEventKey and event.pressed and event.keycode == KEY_M:
		open_music_picker()

func open_music_picker():
	Input.set_mouse_mode(Input.MOUSE_MODE_VISIBLE)
	file_dialog.popup_centered()

func _on_music_file_selected(path: String):
	Input.set_mouse_mode(Input.MOUSE_MODE_CAPTURED)
	var ext = path.get_extension().to_lower()
	var stream: AudioStream = null
	if ext == "mp3":
		var mp3 = AudioStreamMP3.new()
		mp3.data = FileAccess.get_file_as_bytes(path)
		mp3.loop = true
		stream = mp3
	elif ext == "ogg":
		stream = AudioStreamOggVorbis.load_from_file(path)
	elif ext == "wav":
		stream = load(path)
	if stream:
		music_player.stream = stream
		music_player.play()

func play_tone(freq: float, duration: float = 0.12):
	var gen = AudioStreamGenerator.new()
	gen.mix_rate = 22050
	gen.buffer_length = duration + 0.05
	sfx_player.stream = gen
	sfx_player.play()
	var playback = sfx_player.get_stream_playback()
	if playback:
		var frames = int(22050 * duration)
		for i in range(frames):
			var t = float(i) / 22050.0
			var env = 1.0 - (float(i) / float(frames))
			var sample = sin(t * freq * TAU) * 0.35 * env
			playback.push_frame(Vector2(sample, sample))

func play_install_click():
	play_tone(520.0, 0.08)

func play_coin_sound():
	play_tone(880.0, 0.10)
	await get_tree().create_timer(0.09).timeout
	play_tone(1174.0, 0.18)
