extends StaticBody3D


@export var player: CharacterBody3D
@onready var X_marker = $X_Marker
@onready var Y_marker = $Y_marker
@onready var Z_marker = $Z_Marker

func _process(delta):
	"""
	var dist = self.position - player.position
	var basis = self.get_transform().basis
	var x_len = dist.project(basis.x).length() * (dist.project(basis.x)/dist.project(basis.x).abs()).x
	var g_radius = (dist.project(basis.z) + dist.project(basis.y)) #basically x_len but for the yz circle
	X_marker.position = basis.x*-25.6
	Y_marker.position = basis.y
	Z_marker.position = basis.z
	if -20 < x_len and x_len < 35 and g_radius.length() < 14:
		player.IsPointingToOrigin = false
		player.g_magnitude = 1.5
		if x_len > 25.6:
			player.g_vector_des = basis.x
		elif x_len < -12:
			player.g_vector_des = -basis.x
		else:
			if g_radius.length() < 4:
				player.g_magnitude = 4
				g_radius *= -1
			player.g_vector_des = g_radius.normalized()
	else:
		player.IsPointingToOrigin = true
	"""
	
	
	#var basis = self.transform().basis
	var point1 = self.basis.x * (12)
	var point2 = self.basis.x * (-25.6)
	var grav = (player.position - self.position).project(self.basis.x)
	grav += (player.position - self.position - grav).normalized()*5.1

	var grav_project_basis = grav.project(self.basis.x)
	
	#Smaller cylinder
	if grav_project_basis.length() > 13 and grav_project_basis.sign().x == -1:
		grav = (grav - grav_project_basis)/5*3 + grav_project_basis
	if grav_project_basis.length() > 25.7 and grav_project_basis.sign().x == -1:
		var radius = clamp((player.position - self.position - (player.position - self.position).project(self.basis.x)).length(), 0, 3.5)
		grav = (player.position - self.position - (player.position - self.position).project(self.basis.x)).normalized()*radius + point2
		

	
	if grav_project_basis.length() > point1.length() and grav_project_basis.sign() == point1.sign():
		grav = grav - grav_project_basis + point1
		
		
	var grav_final = grav - (player.position - self.position)
	
	
	if grav_final.length() < 12:
		player.IsPointingToOrigin = false
		player.g_magnitude = 2.3
		player.g_vector_des = grav_final
	else:
		player.IsPointingToOrigin = true
	
	X_marker.position = point1
	Z_marker.position = grav
	print(Z_marker.position)
	
		
