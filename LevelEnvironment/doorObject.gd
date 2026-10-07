extends FunctionObject
class_name DoorObject

var is_open: bool = false

func trigger():
	is_open = not is_open
	print_debug("Door is ",is_open)
