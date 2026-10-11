extends StaticBody3D
class_name OpenableDoor

var is_open: bool = false


func trigger():
	if not is_open:
		print(self.name, " opened!")
		# Open the door here
	else:
		print(self.name, " closed!")
		# Close the door here
	is_open = not is_open
