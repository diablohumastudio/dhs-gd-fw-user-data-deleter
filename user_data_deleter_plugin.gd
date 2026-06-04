@tool
extends EditorPlugin

const TOOLBAR_MENU_NAME: String = "UserDataDeleter"
const _CORE_PATH: String = "res://addons/diablohumastudio_framework/core/main_toolbar_plugin/main_toolbar_plugin.gd"

func _enter_tree() -> void:
	_register_setting()
	_register_shortcut_setting()
	add_toolbar_menu()

func add_toolbar_menu() -> void:
	var tool_bar_menu: DH_UserDataDeleterToolbar = DH_UserDataDeleterToolbar.new()
	if ResourceLoader.exists(_CORE_PATH):
		load(_CORE_PATH).add_toolbar_submenu(TOOLBAR_MENU_NAME, tool_bar_menu, self)
	else:
		add_tool_submenu_item(TOOLBAR_MENU_NAME, tool_bar_menu)

func _exit_tree() -> void:
	if ResourceLoader.exists(_CORE_PATH):
		load(_CORE_PATH).remove_toolbar_submenu(TOOLBAR_MENU_NAME, self)
	else:
		remove_tool_menu_item(TOOLBAR_MENU_NAME)

## Registers the optional inner-folder setting so it appears in Project Settings
## and is persisted to project.godot. Only writes when missing.
func _register_setting() -> void:
	var key: String = DH_UDD_UserDataDeleter.SETTING_KEY
	if ProjectSettings.has_setting(key):
		return
	ProjectSettings.set_setting(key, "")
	ProjectSettings.set_initial_value(key, "")
	ProjectSettings.add_property_info({
		"name": key,
		"type": TYPE_STRING,
		"hint": PROPERTY_HINT_NONE,
	})
	ProjectSettings.set_as_basic(key, true)
	ProjectSettings.save()

## Registers the per-user delete shortcut in editor settings so it persists and is
## discoverable. The Configure popup is the intended editing UI. Only writes when missing.
func _register_shortcut_setting() -> void:
	var key: String = DH_UDD_UserDataDeleter.SHORTCUT_SETTING_KEY
	var editor_settings: EditorSettings = EditorInterface.get_editor_settings()
	if editor_settings.has_setting(key):
		return
	editor_settings.set_setting(key, DH_UDD_UserDataDeleter.DEFAULT_ACCEL)
	editor_settings.set_initial_value(key, DH_UDD_UserDataDeleter.DEFAULT_ACCEL, false)
	editor_settings.add_property_info({
		"name": key,
		"type": TYPE_INT,
		"hint": PROPERTY_HINT_NONE,
	})
