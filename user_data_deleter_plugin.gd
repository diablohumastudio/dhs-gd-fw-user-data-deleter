@tool
class_name DH_UDD_Plugin
extends EditorPlugin

## Coordinator for the User Data Deleter plugin: owns the config repository, builds
## the toolbar (view), and opens both dialogs in response to toolbar requests.

const TOOLBAR_MENU_NAME: String = "UserDataDeleter"
const _CORE_PATH: String = "res://addons/diablohumastudio_framework/core/main_toolbar_plugin/main_toolbar_plugin.gd"
const _CONFIG_DIALOG_SCENE: PackedScene = preload("uid://ddv12w2ntxhrq")

static var instance: DH_UDD_Plugin

var config_repo: DH_UDD_ConfigRepository

func _enter_tree() -> void:
	instance = self
	config_repo = DH_UDD_ConfigRepository.new()
	config_repo.register_settings()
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
	if instance == self:
		instance = null

## Opens the delete confirmation dialog, describing exactly what will be trashed.
func open_confirm_dialog() -> void:
	var inner: String = config_repo.get_inner_path()
	var target_desc: String
	if inner.is_empty():
		target_desc = "ALL contents of the user data folder:\n%s" % ProjectSettings.globalize_path("user://")
	else:
		target_desc = "this folder:\n%s" % ProjectSettings.globalize_path("user://".path_join(inner))

	var confirm_dialog: DH_UDD_ConfirmDialog = DH_UDD_ConfirmDialog.new()
	confirm_dialog.title = "Delete User Data"
	confirm_dialog.ok_button_text = "Delete"
	confirm_dialog.dialog_text = "The following will be moved to the system trash:\n\n%s\n\nContinue?" % target_desc
	confirm_dialog.confirmed.connect(func() -> void:
		DH_UDD_UserDataDeleter.delete(inner)
		confirm_dialog.queue_free())
	EditorInterface.get_base_control().add_child(confirm_dialog)
	confirm_dialog.popup_centered()

## Opens the settings dialog, injecting the shared config repository.
func open_config_dialog() -> void:
	var config_dialog: DH_UDD_ConfigDialog = _CONFIG_DIALOG_SCENE.instantiate()
	config_dialog.config_repo = config_repo
	EditorInterface.get_base_control().add_child(config_dialog)
	config_dialog.popup_centered()
