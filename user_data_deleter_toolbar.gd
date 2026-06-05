
class_name DH_UserDataDeleterToolbar
extends PopupMenu

## View: renders the menu and emits intent signals. The coordinator (DH_UDD_Plugin)
## opens the dialogs. Self-wires in _enter_tree from the plugin singleton so it keeps
## working after the menu is duplicated during toolbar relocation.

signal delete_requested
signal configure_requested

const _DELETE_ITEM_ID: int = 0
const _CONFIGURE_ITEM_ID: int = 1

var plugin: DH_UDD_Plugin 

func _enter_tree() -> void:
	set_meta("dhs_toolbar", true)
	plugin = DH_UDD_Plugin.instance
	if plugin == null: return

	plugin.config_repo.config_changed.connect(_rebuild)
	id_pressed.connect(_on_menu_id_pressed)

	_rebuild()

## Rebuilds the menu so the delete label and accelerator always reflect the current
## configuration (inner folder path + user shortcut).
func _rebuild() -> void:
	clear()
	add_item(_build_delete_label(), _DELETE_ITEM_ID, DH_UDD_Plugin.instance.config_repo.get_accelerator())
	add_separator()
	add_item("Configure…", _CONFIGURE_ITEM_ID)

func _build_delete_label() -> String:
	var inner: String = DH_UDD_Plugin.instance.config_repo.get_inner_path()
	if inner.is_empty():
		return "Delete All [user://] folder data"
	return "Delete [user://%s] folder from User Data" % inner

func _on_menu_id_pressed(id: int) -> void:
	if plugin == null: return

	if id == _DELETE_ITEM_ID:
		plugin.open_confirm_dialog()
	elif id == _CONFIGURE_ITEM_ID:
		plugin.open_config_dialog()
