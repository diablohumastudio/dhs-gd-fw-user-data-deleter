@tool
class_name DH_UserDataDeleterToolbar
extends PopupMenu

const _DELETE_ITEM_ID: int = 0

func _enter_tree() -> void:
	set_meta("dhs_toolbar", true)
	clear()
	add_item("Delete User Data", _DELETE_ITEM_ID)
	id_pressed.connect(_on_menu_id_pressed)

func _on_menu_id_pressed(id: int) -> void:
	if id == _DELETE_ITEM_ID:
		_confirm_delete()

func _confirm_delete() -> void:
	var inner: String = DH_UDD_UserDataDeleter.get_configured_inner_path()
	var target_desc: String
	if inner.is_empty():
		target_desc = "ALL contents of the user data folder:\n%s" % ProjectSettings.globalize_path("user://")
	else:
		target_desc = "this folder:\n%s" % ProjectSettings.globalize_path("user://".path_join(inner))

	var dialog: DH_UDD_ConfirmDialog = DH_UDD_ConfirmDialog.new()
	dialog.title = "Delete User Data"
	dialog.ok_button_text = "Delete"
	dialog.dialog_text = "The following will be moved to the system trash:\n\n%s\n\nContinue?" % target_desc
	dialog.confirmed.connect(func() -> void:
		DH_UDD_UserDataDeleter.delete(inner)
		dialog.queue_free())
	EditorInterface.get_base_control().add_child(dialog)
	dialog.popup_centered()
