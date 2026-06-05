@tool
class_name DH_UDD_ConfigRepository
extends RefCounted

## Single point of access for all User Data Deleter settings.
##  - inner folder path  -> ProjectSettings (per-project, committed to project.godot).
##  - delete shortcut     -> EditorSettings (per-user, not committed).
## Setters stage values; save() persists and emits config_changed so views refresh.

signal config_changed

const SETTING_KEY: String = "diablohumastudio/user_data_deleter/inner_folder_path"
const SHORTCUT_SETTING_KEY: String = "diablohumastudio/user_data_deleter/delete_shortcut"
const DEFAULT_ACCEL: int = KEY_MASK_META | KEY_MASK_SHIFT | KEY_BACKSPACE

## Registers both settings so they appear in their respective settings panels and
## persist. Safe to call repeatedly; each setting is only written when missing.
func register_settings() -> void:
	_register_inner_path_setting()
	_register_shortcut_setting()

## Registers the optional inner-folder setting so it appears in Project Settings
## and is persisted to project.godot. Only writes when missing.
func _register_inner_path_setting() -> void:
	if ProjectSettings.has_setting(SETTING_KEY):
		return
	ProjectSettings.set_setting(SETTING_KEY, "")
	ProjectSettings.set_initial_value(SETTING_KEY, "")
	ProjectSettings.add_property_info({
		"name": SETTING_KEY,
		"type": TYPE_STRING,
		"hint": PROPERTY_HINT_NONE,
	})
	ProjectSettings.set_as_basic(SETTING_KEY, true)
	ProjectSettings.save()

## Registers the per-user delete shortcut in editor settings so it persists and is
## discoverable. The Configure popup is the intended editing UI. Only writes when missing.
func _register_shortcut_setting() -> void:
	var editor_settings: EditorSettings = EditorInterface.get_editor_settings()
	if editor_settings.has_setting(SHORTCUT_SETTING_KEY):
		return
	editor_settings.set_setting(SHORTCUT_SETTING_KEY, DEFAULT_ACCEL)
	editor_settings.set_initial_value(SHORTCUT_SETTING_KEY, DEFAULT_ACCEL, false)
	editor_settings.add_property_info({
		"name": SHORTCUT_SETTING_KEY,
		"type": TYPE_INT,
		"hint": PROPERTY_HINT_NONE,
	})

## Reads the configured inner folder path from project settings (trimmed).
func get_inner_path() -> String:
	return str(ProjectSettings.get_setting(SETTING_KEY, "")).strip_edges()

func set_inner_path(path: String) -> void:
	ProjectSettings.set_setting(SETTING_KEY, path.strip_edges())

## Reads the user-configured delete accelerator from editor settings.
## Falls back to DEFAULT_ACCEL when unset or zero.
func get_accelerator() -> int:
	var accel: int = int(EditorInterface.get_editor_settings().get_setting(SHORTCUT_SETTING_KEY))
	if accel == 0:
		return DEFAULT_ACCEL
	return accel

func set_accelerator(accel: int) -> void:
	EditorInterface.get_editor_settings().set_setting(SHORTCUT_SETTING_KEY, accel)

## Persists project settings and notifies views that configuration changed.
func save() -> void:
	ProjectSettings.save()
	config_changed.emit()
