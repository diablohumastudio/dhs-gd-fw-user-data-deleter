@tool
class_name DH_UDD_UserDataDeleter
extends RefCounted

## Erases the project user data folder (user://).
##
## Behavior is driven by the project setting SETTING_KEY:
##  - empty  -> every top-level entry inside user:// is moved to the system trash.
##  - set    -> only user://<inner_folder_path> is moved to the system trash.
## Deletions use OS.move_to_trash, so they are recoverable from the OS trash.

const SETTING_KEY: String = "diablohumastudio/user_data_deleter/inner_folder_path"
const SHORTCUT_SETTING_KEY: String = "diablohumastudio/user_data_deleter/delete_shortcut"
const DEFAULT_ACCEL: int = KEY_MASK_META | KEY_MASK_SHIFT | KEY_BACKSPACE

## Reads the configured inner folder path from project settings (trimmed).
static func get_configured_inner_path() -> String:
	return str(ProjectSettings.get_setting(SETTING_KEY, "")).strip_edges()

## Reads the user-configured delete accelerator from editor settings.
## Falls back to DEFAULT_ACCEL when unset or zero.
static func get_configured_accelerator() -> int:
	var accel: int = int(EditorInterface.get_editor_settings().get_setting(SHORTCUT_SETTING_KEY))
	if accel == 0:
		return DEFAULT_ACCEL
	return accel

## Builds the menu item label reflecting what would be deleted.
static func build_delete_label() -> String:
	var inner: String = get_configured_inner_path()
	if inner.is_empty():
		return "Delete All user:// folder data"
	return "Delete user://%s folder from User Data" % inner

## Entry point: erases according to the (already trimmed) inner_folder_path.
static func delete(inner_folder_path: String) -> void:
	if inner_folder_path.is_empty():
		_delete_all()
	else:
		_delete_inner(inner_folder_path)

static func _delete_all() -> void:
	var dir: DirAccess = DirAccess.open("user://")
	if dir == null:
		push_warning("UserDataDeleter: could not open user:// (error %d)." % DirAccess.get_open_error())
		return
	var moved: int = 0
	dir.list_dir_begin()
	var entry: String = dir.get_next()
	while entry != "":
		if entry != "." and entry != "..":
			if _trash("user://".path_join(entry)):
				moved += 1
		entry = dir.get_next()
	dir.list_dir_end()
	print("UserDataDeleter: moved %d top-level item(s) from user:// to trash." % moved)

static func _delete_inner(inner_folder_path: String) -> void:
	var user_path: String = "user://".path_join(inner_folder_path)
	if not DirAccess.dir_exists_absolute(user_path) and not FileAccess.file_exists(user_path):
		push_warning("UserDataDeleter: '%s' does not exist; nothing deleted." % user_path)
		return
	if _trash(user_path):
		print("UserDataDeleter: moved '%s' to trash." % user_path)

## Moves a user:// path to the OS trash. Returns true on success.
static func _trash(user_path: String) -> bool:
	var global_path: String = ProjectSettings.globalize_path(user_path)
	var err: Error = OS.move_to_trash(global_path)
	if err != OK:
		push_warning("UserDataDeleter: failed to trash '%s' (error %d)." % [global_path, err])
		return false
	return true
