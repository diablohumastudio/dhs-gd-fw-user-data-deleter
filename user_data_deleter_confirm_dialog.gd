@tool
class_name DH_UDD_ConfirmDialog
extends ConfirmationDialog

## Self-dismissing confirmation dialog used by the User Data Deleter toolbar.
## Closes on:
##  - Cancel button / Esc -> AcceptDialog emits `canceled`.
##  - Window close button  -> `close_requested`.
##  - Clicking outside     -> the dialog window loses focus (WM_WINDOW_FOCUS_OUT).
## The owner connects `confirmed` to run the deletion and free this dialog.

func _ready() -> void:
	canceled.connect(_dismiss)
	close_requested.connect(_dismiss)

func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_WINDOW_FOCUS_OUT:
		_dismiss()

func _dismiss() -> void:
	if not is_queued_for_deletion():
		queue_free()
