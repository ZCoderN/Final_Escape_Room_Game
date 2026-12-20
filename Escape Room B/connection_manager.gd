extends Node

var PROJECT_DIR := ProjectSettings.globalize_path("res://")
var CONNECTION_FILE: String = (
	PROJECT_DIR.path_join("../connection.json").simplify_path()
)

var connection_dot: Label
var connection_data := {
	"visual_novel": false,
	"point_and_click": false
}

signal scissors_unlock_changed(unlocked: bool)
var scissors_unlocked: bool = false
signal magnet_unlock_changed(unlocked: bool)
var magnet_unlocked: bool = false
var old_room_popup: TextureRect

func _ready() -> void:
	_create_indicator()
	_create_old_room_popup()
	_update_connection("point_and_click", true)
	var timer := Timer.new()
	timer.wait_time = 0.5
	timer.timeout.connect(_refresh_connection)
	add_child(timer)
	timer.start()
	_refresh_connection()

func _create_indicator() -> void:
	var canvas := CanvasLayer.new()
	canvas.layer = 100
	add_child(canvas)
	connection_dot = Label.new()
	connection_dot.text = "●"
	connection_dot.add_theme_font_size_override("font_size", 40)
	connection_dot.add_theme_color_override(
		"font_color", Color("#35D68A")
	)
	connection_dot.position = Vector2(10, 10)
	connection_dot.visible = false
	canvas.add_child(connection_dot)

func _read_connection() -> Dictionary:
	if not FileAccess.file_exists(CONNECTION_FILE):
		return {
			"visual_novel": false,
			"point_and_click": false
		}
	var file := FileAccess.open(CONNECTION_FILE, FileAccess.READ)
	if file == null:
		return {}
	var parsed = JSON.parse_string(file.get_as_text())
	if parsed is Dictionary:
		return parsed
	return {}

func _update_connection(key: String, value: bool) -> void:
	var data := _read_connection()
	data["visual_novel"] = data.get("visual_novel", false)
	data["point_and_click"] = data.get("point_and_click", false)
	data[key] = value
	if not data["visual_novel"] and not data["point_and_click"]:
		var reset_variables = [
			"scissors_unlocked",
			"magnet_unlocked",
			"window_checked",
			"carpet_checked",
			"old_room",
			"goodbye_reached",
			"bad_ending_reached",
			"bad_route_active"
		]
		for variable in reset_variables:
			data[variable] = false
	var file := FileAccess.open(CONNECTION_FILE, FileAccess.WRITE)
	if file == null:
		push_error("Could not open connection.json")
		return
	file.store_string(JSON.stringify(data, "\t"))
	file.close()

func _refresh_connection() -> void:
	var data := _read_connection()
	var connected: bool = (
		data.get("visual_novel", false) == true
		and data.get("point_and_click", false) == true
	)
	connection_dot.visible = connected
	var unlocked: bool = data.get("scissors_unlocked", false) == true
	if scissors_unlocked != unlocked:
		scissors_unlocked = unlocked
		scissors_unlock_changed.emit(unlocked)
	var magnet: bool = data.get("magnet_unlocked", false) == true
	if magnet_unlocked != magnet:
		magnet_unlocked = magnet
		magnet_unlock_changed.emit(magnet)
	if data.get("old_room", false) == true:
		show_old_room_popup()
		_update_connection("old_room", false)

func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_CLOSE_REQUEST:
		_update_connection("point_and_click", false)
		get_tree().quit()
		
func _create_old_room_popup() -> void:
	var canvas := CanvasLayer.new()
	canvas.layer = 110
	add_child(canvas)
	old_room_popup = TextureRect.new()
	old_room_popup.texture = preload("res://assets/oldroom1.png")
	old_room_popup.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	old_room_popup.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	old_room_popup.stretch_mode = TextureRect.STRETCH_SCALE
	old_room_popup.visible = false
	canvas.add_child(old_room_popup)
	
func show_old_room_popup() -> void:
	old_room_popup.show()
	await get_tree().create_timer(1.0).timeout
	old_room_popup.hide()
	
func has_goodbye_reached() -> bool:
	var data := _read_connection()
	return data.get("goodbye_reached", false) == true
	
func has_bad_ending_reached() -> bool:
	var data := _read_connection()
	return data.get("bad_ending_reached", false) == true
	
func is_visual_novel_running() -> bool:
	var data := _read_connection()
	return data.get("visual_novel", false) == true
	
func wait_for_visual_novel_ending() -> void:
	while (
		is_visual_novel_running()
		and not has_goodbye_reached()
		and not has_bad_ending_reached()
	):
		await get_tree().create_timer(0.5).timeout
