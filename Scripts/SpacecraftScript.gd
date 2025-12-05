extends StaticBody3D


@export var player: CharacterBody3D
@onready var X_marker = $X_Marker
@onready var Y_marker = $Y_marker
@onready var Z_marker = $Z_Marker

func _process(delta):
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
		player.g_magnitude = 0.3
		player.g_vector_des = grav_final
	else:
		"CODE FOR VECTOR ROTS"
		player.IsPointingToOrigin = true 
		
		"CODE FOR PLAYTEST"
		#player.g_vector_des = Vector3(1, 0, 0)
		#player.g_magnitude = 0.4
		
	
	X_marker.position = point1
	Z_marker.position = grav
	
		
