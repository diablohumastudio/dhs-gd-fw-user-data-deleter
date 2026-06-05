@tool
class_name DH_UDD_ConfigDialog
extends ConfirmationDialog

## Configuration popup for the User Data Deleter.
## Lets the user set the inner folder path and capture the delete shortcut. All
## persistence goes through the injected config repository; the owner instantiates
## this scene, sets config_repo, and the dialog frees itself on confirm/cancel/close.

var config_repo: DH_UDD_ConfigRepository

var _accel: int = 0
var _capturing: bool = false

func _ready() -> void:
	# config_repo is injected by the coordinator before popup. When the scene is
	# opened/scanned in the editor without injection, there is nothing to configure.
	if config_repo == null:
		return
	_accel = config_repo.get_accelerator()
	%InnerPathEdit.text = config_repo.get_inner_path()
	_update_shortcut_button()
	%ShortcutButton.pressed.connect(_on_shortcut_button_pressed)
	confirmed.connect(_on_confirmed)
	canceled.connect(_dismiss)
	close_requested.connect(_dismiss)

func _input(event: InputEvent) -> void:
	if not _capturing:
		return
	if event is InputEventKey and event.pressed and not _is_bare_modifier(event.keycode):
		_accel = event.get_keycode_with_modifiers()
		_capturing = false
		_update_shortcut_button()
		get_viewport().set_input_as_handled()

func _on_shortcut_button_pressed() -> void:
	_capturing = true
	%ShortcutButton.text = "Press keys…"

func _on_confirmed() -> void:
	config_repo.set_inner_path(%InnerPathEdit.text)
	config_repo.set_accelerator(_accel)
	config_repo.save()
	_dismiss()

func _update_shortcut_button() -> void:
	%ShortcutButton.text = OS.get_keycode_string(_accel)

func _is_bare_modifier(keycode: int) -> bool:
	return keycode == KEY_SHIFT or keycode == KEY_CTRL or keycode == KEY_META or keycode == KEY_ALT

func _dismiss() -> void:
	if not is_queued_for_deletion():
		queue_free()
