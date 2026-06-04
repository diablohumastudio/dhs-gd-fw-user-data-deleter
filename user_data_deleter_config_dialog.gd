@tool
class_name DH_UDD_ConfigDialog
extends ConfirmationDialog

## Configuration popup for the User Data Deleter.
## Lets the user set the inner folder path (stored in ProjectSettings) and capture
## the delete shortcut (stored per-user in EditorSettings). The owner instantiates
## this scene; the dialog frees itself on confirm/cancel/close.

var _accel: int = 0
var _capturing: bool = false

func _ready() -> void:
	_accel = DH_UDD_UserDataDeleter.get_configured_accelerator()
	%InnerPathEdit.text = DH_UDD_UserDataDeleter.get_configured_inner_path()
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
	ProjectSettings.set_setting(DH_UDD_UserDataDeleter.SETTING_KEY, %InnerPathEdit.text.strip_edges())
	ProjectSettings.save()
	EditorInterface.get_editor_settings().set_setting(DH_UDD_UserDataDeleter.SHORTCUT_SETTING_KEY, _accel)
	_dismiss()

func _update_shortcut_button() -> void:
	%ShortcutButton.text = OS.get_keycode_string(_accel)

func _is_bare_modifier(keycode: int) -> bool:
	return keycode == KEY_SHIFT or keycode == KEY_CTRL or keycode == KEY_META or keycode == KEY_ALT

func _dismiss() -> void:
	if not is_queued_for_deletion():
		queue_free()
