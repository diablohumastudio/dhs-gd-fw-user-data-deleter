
class_name DH_UserDataDeleterToolbar
extends PopupMenu

const _DELETE_ITEM_ID: int = 0
const _CONFIGURE_ITEM_ID: int = 1
const _CONFIG_DIALOG_SCENE: PackedScene = preload("uid://ddv12w2ntxhrq")

func _enter_tree() -> void:
	set_meta("dhs_toolbar", true)
	_rebuild()
	id_pressed.connect(_on_menu_id_pressed)

## Rebuilds the menu items so the delete label and accelerator always reflect the
## current configuration (inner folder path + user shortcut).
func _rebuild() -> void:
	clear()
	add_item(DH_UDD_UserDataDeleter.build_delete_label(), _DELETE_ITEM_ID, DH_UDD_UserDataDeleter.get_configured_accelerator())
	add_item("Configure…", _CONFIGURE_ITEM_ID)

func _on_menu_id_pressed(id: int) -> void:
	if id == _DELETE_ITEM_ID:
		_confirm_delete()
	elif id == _CONFIGURE_ITEM_ID:
		_open_config()

func _open_config() -> void:
	var config_dialog: DH_UDD_ConfigDialog = _CONFIG_DIALOG_SCENE.instantiate()
	EditorInterface.get_base_control().add_child(config_dialog)
	config_dialog.confirmed.connect(_on_config_dialog_confirmes)
	config_dialog.popup_centered()

func _on_config_dialog_confirmes():
	_rebuild()

func _confirm_delete() -> void:
	var inner: String = DH_UDD_UserDataDeleter.get_configured_inner_path()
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
