extends RefCounted
class_name MeshFactory

static var _tex_cache: Dictionary = {}
static var _glb_mesh_cache: Dictionary = {}
static var _shader_cache: Dictionary = {}

static func clear_caches() -> void:
	_tex_cache.clear()
	_glb_mesh_cache.clear()
	_shader_cache.clear()

static func load_shader(path: String) -> Shader:
	if _shader_cache.has(path):
		return _shader_cache[path]
	if ResourceLoader.exists(path):
		var s: Shader = load(path)
		_shader_cache[path] = s
		return s
	return null

static func make_toon_mat(color: Color, roughness: float = 0.58, metallic: float = 0.0, emission: Color = Color.BLACK, emission_energy: float = 0.0, rim_strength: float = 0.44) -> Material:
	var sh := load_shader("res://assets/shaders/storybook_toon.gdshader")
	if sh == null:
		return make_mat(color, roughness, metallic, emission, emission_energy)
	var sm := ShaderMaterial.new()
	sm.shader = sh
	sm.set_shader_parameter("albedo_color", color)
	sm.set_shader_parameter("shadow_tint", Color(0.68, 0.62, 0.76, 1.0))
	sm.set_shader_parameter("rim_color", Color(1.0, 0.96, 0.86, 1.0))
	sm.set_shader_parameter("rim_strength", rim_strength)
	sm.set_shader_parameter("rim_power", 2.5)
	sm.set_shader_parameter("roughness_val", roughness)
	sm.set_shader_parameter("metallic_val", metallic)
	sm.set_shader_parameter("emission_color", emission)
	sm.set_shader_parameter("emission_energy", emission_energy)
	return sm

static func make_toon_mat_textured(tex_path: String, tint: Color = Color(1.06, 1.01, 0.96), roughness: float = 0.68, rim_strength: float = 0.30) -> Material:
	var sh := load_shader("res://assets/shaders/storybook_toon.gdshader")
	var tex := load_tex(tex_path)
	if sh == null or tex == null:
		var m := StandardMaterial3D.new()
		m.roughness = roughness
		m.albedo_color = tint
		if tex != null:
			m.albedo_texture = tex
		return m
	var sm := ShaderMaterial.new()
	sm.shader = sh
	sm.set_shader_parameter("albedo_color", tint)
	sm.set_shader_parameter("albedo_tex", tex)
	sm.set_shader_parameter("use_texture", true)
	sm.set_shader_parameter("shadow_tint", Color(0.76, 0.68, 0.72, 1.0))
	sm.set_shader_parameter("rim_color", Color(1.0, 0.94, 0.84, 1.0))
	sm.set_shader_parameter("rim_strength", rim_strength)
	sm.set_shader_parameter("rim_power", 2.8)
	sm.set_shader_parameter("roughness_val", roughness)
	sm.set_shader_parameter("metallic_val", 0.0)
	return sm

static func make_water_mat(shallow: Color = Color(0.24, 0.76, 0.92), deep: Color = Color(0.11, 0.48, 0.74)) -> Material:
	var sh := load_shader("res://assets/shaders/storybook_water.gdshader")
	if sh == null:
		return make_mat(shallow, 0.18, 0.10, deep, 0.14)
	var sm := ShaderMaterial.new()
	sm.shader = sh
	sm.set_shader_parameter("shallow_color", shallow)
	sm.set_shader_parameter("deep_color", deep)
	sm.set_shader_parameter("foam_color", Color(0.92, 0.98, 1.0, 1.0))
	sm.set_shader_parameter("wave_speed", 0.85)
	sm.set_shader_parameter("wave_scale", 0.55)
	return sm

static func make_contact_shadow(radius: float = 0.85, alpha: float = 0.40) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	mi.name = "ContactShadow"
	var cyl := CylinderMesh.new()
	cyl.top_radius = radius
	cyl.bottom_radius = radius
	cyl.height = 0.015
	cyl.radial_segments = 18
	mi.mesh = cyl
	mi.position = Vector3(0.0, 0.012, 0.0)
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var mat := StandardMaterial3D.new()
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mat.albedo_color = Color(0.06, 0.09, 0.16, alpha)
	mi.material_override = mat
	return mi

static func make_water_foam_ring(inner_r: float, outer_r: float, y_pos: float = -0.34) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	mi.name = "WaterFoamRing"
	var tm := TorusMesh.new()
	tm.inner_radius = inner_r
	tm.outer_radius = outer_r
	tm.rings = 20
	tm.ring_segments = 8
	mi.mesh = tm
	mi.position = Vector3(0.0, y_pos, 0.0)
	mi.scale = Vector3(1.0, 0.16, 1.0)
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var mat := StandardMaterial3D.new()
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mat.albedo_color = Color(0.88, 0.98, 1.0, 0.62)
	mi.material_override = mat
	return mi

static func load_tex(path: String) -> Texture2D:
	if _tex_cache.has(path):
		return _tex_cache[path]
	if ResourceLoader.exists(path):
		var t: Texture2D = load(path)
		_tex_cache[path] = t
		return t
	return null

static func load_glb_mesh(path: String) -> Mesh:
	if _glb_mesh_cache.has(path):
		return _glb_mesh_cache[path]
	if not ResourceLoader.exists(path):
		return null
	var res := ResourceLoader.load(path)
	if res is PackedScene:
		var inst := (res as PackedScene).instantiate()
		var found := _find_first_mesh(inst)
		inst.free()
		_glb_mesh_cache[path] = found
		return found
	return null

static func _find_first_mesh(node: Node) -> Mesh:
	if node is MeshInstance3D and (node as MeshInstance3D).mesh != null:
		return (node as MeshInstance3D).mesh
	for child in node.get_children():
		var m := _find_first_mesh(child)
		if m != null:
			return m
	return null

# Use DIFFUSE_BURLEY (default) instead of DIFFUSE_LAMBERT_WRAP so gl_compatibility doesn't bleach surfaces!
static func make_tex_mat(albedo_path: String, normal_path: String = "", tint: Color = Color.WHITE, uv_scale: Vector3 = Vector3.ONE, roughness: float = 0.85) -> StandardMaterial3D:
	var mat := StandardMaterial3D.new()
	mat.albedo_color = tint
	mat.roughness = roughness
	mat.uv1_scale = uv_scale
	var atex := load_tex(albedo_path)
	if atex != null:
		mat.albedo_texture = atex
	if normal_path != "":
		var ntex := load_tex(normal_path)
		if ntex != null:
			mat.normal_enabled = true
			mat.normal_texture = ntex
			mat.normal_scale = 0.55
	return mat

static func make_mat(color: Color, roughness: float = 0.72, metallic: float = 0.0, emission: Color = Color.BLACK, emission_energy: float = 0.0) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = color
	m.roughness = roughness
	m.metallic = metallic
	m.diffuse_mode = BaseMaterial3D.DIFFUSE_BURLEY
	m.rim_enabled = true
	m.rim = 0.26
	m.rim_tint = 0.42
	if emission_energy > 0.0:
		m.emission_enabled = true
		m.emission = emission
		m.emission_energy_multiplier = emission_energy
	return m

static func make_pbr_mat(tex_key: String, tint: Color = Color.WHITE, uv_scale: Vector3 = Vector3(1.0, 1.0, 1.0), roughness: float = 0.90) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = tint
	m.roughness = roughness
	m.metallic = 0.0
	m.diffuse_mode = BaseMaterial3D.DIFFUSE_BURLEY
	m.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS_ANISOTROPIC
	m.uv1_scale = uv_scale
	var alb := load_tex("res://assets/textures/%s_albedo.png" % tex_key)
	if alb != null:
		m.albedo_texture = alb
	var nrm := load_tex("res://assets/textures/%s_normal.png" % tex_key)
	if nrm != null:
		m.normal_enabled = true
		m.normal_texture = nrm
		m.normal_scale = 0.65
	return m

static func make_blob_shadow(radius: float = 1.30) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	var q := QuadMesh.new()
	q.size = Vector2(radius, radius)
	mi.mesh = q
	mi.rotation.x = -PI * 0.5
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var mat := StandardMaterial3D.new()
	mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.albedo_color = Color(1.0, 1.0, 1.0, 0.62)
	var tex := load_tex("res://assets/textures/blob_shadow.png")
	if tex != null:
		mat.albedo_texture = tex
	mi.material_override = mat
	return mi

static func make_sphere(r: float, segs: int = 24, rings: int = 16) -> SphereMesh:
	var s := SphereMesh.new()
	s.radius = r
	s.height = r * 2.0
	s.radial_segments = segs
	s.rings = rings
	return s

static func _add_mesh(parent: Node3D, mesh: Mesh, mat: Material, pos: Vector3 = Vector3.ZERO, rot: Vector3 = Vector3.ZERO, scl: Vector3 = Vector3.ONE) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	mi.mesh = mesh
	if mat != null:
		mi.material_override = mat
	mi.position = pos
	mi.rotation = rot
	mi.scale = scl
	parent.add_child(mi)
	return mi

static func build_princess(outfit: Dictionary) -> Dictionary:
	var root := Node3D.new()
	root.name = "PutriMaryam"
	var body_pivot := Node3D.new()
	body_pivot.name = "BodyPivot"
	root.add_child(body_pivot)

	var dress_col: Color = outfit.get("dress", Color(0.88, 0.24, 0.50))
	var trim_col: Color = outfit.get("trim", Color(0.95, 0.78, 0.22))
	var cloak_col: Color = outfit.get("cloak", Color(0.54, 0.16, 0.68))
	var hair_col: Color = outfit.get("hair", Color(0.22, 0.12, 0.08))

	var mat_dress := make_toon_mat(dress_col, 0.54, 0.04, Color.BLACK, 0.0, 0.50)
	var mat_trim := make_toon_mat(trim_col, 0.30, 0.45, trim_col, 0.12, 0.55)
	var mat_cloak := make_toon_mat(cloak_col, 0.62, 0.02, Color.BLACK, 0.0, 0.46)
	var mat_hair := make_toon_mat(hair_col, 0.94, 0.0, Color.BLACK, 0.0, 0.16)
	var mat_skin := make_toon_mat(Color(0.96, 0.80, 0.68), 0.68, 0.0, Color.BLACK, 0.0, 0.32)
	var mat_shoe := make_toon_mat(dress_col.darkened(0.28), 0.38, 0.14, Color.BLACK, 0.0, 0.42)
	var mat_sock := make_toon_mat(Color(0.98, 0.96, 0.94), 0.65, 0.0, Color.BLACK, 0.0, 0.30)

	# Sculpted GLB Ballgown Skirt (y=0.22..0.94, clean bell silhouette!)
	var gown_mesh := load_glb_mesh("res://assets/models/ballgown.glb")
	var gown_mi: MeshInstance3D
	if gown_mesh != null:
		gown_mi = _add_mesh(body_pivot, gown_mesh, mat_dress, Vector3(0.0, 0.22, 0.0))
	else:
		var cyl := CylinderMesh.new()
		cyl.top_radius = 0.20
		cyl.bottom_radius = 0.48
		cyl.height = 0.72
		gown_mi = _add_mesh(body_pivot, cyl, mat_dress, Vector3(0.0, 0.58, 0.0))

	# Golden Waist Sash & Back Ribbon Bow (clearly visible from behind!)
	var belt := TorusMesh.new()
	belt.inner_radius = 0.16
	belt.outer_radius = 0.22
	_add_mesh(body_pivot, belt, mat_trim, Vector3(0.0, 0.94, 0.0), Vector3(PI * 0.5, 0.0, 0.0))

	var waist_bow := Node3D.new()
	waist_bow.position = Vector3(0.0, 0.94, 0.22)
	body_pivot.add_child(waist_bow)
	var bow_sph := make_sphere(0.10)
	_add_mesh(waist_bow, bow_sph, mat_trim, Vector3(-0.11, 0.0, 0.0), Vector3(0.0, 0.0, 0.3), Vector3(1.15, 0.72, 0.5))
	_add_mesh(waist_bow, bow_sph, mat_trim, Vector3(0.11, 0.0, 0.0), Vector3(0.0, 0.0, -0.3), Vector3(1.15, 0.72, 0.5))

	# Bodice Torso
	var torso := CapsuleMesh.new()
	torso.radius = 0.19
	torso.height = 0.42
	_add_mesh(body_pivot, torso, mat_dress, Vector3(0.0, 1.15, 0.0))

	# White Lace Collar + Seamless Skin Neck Cylinder (zero head-to-torso gap!)
	var collar := TorusMesh.new()
	collar.inner_radius = 0.13
	collar.outer_radius = 0.20
	_add_mesh(body_pivot, collar, make_toon_mat(Color(0.97, 0.95, 0.92), 0.66, 0.0, Color.BLACK, 0.0, 0.35), Vector3(0.0, 1.35, 0.0), Vector3(PI * 0.5, 0.0, 0.0))
	var neck := CylinderMesh.new()
	neck.top_radius = 0.072
	neck.bottom_radius = 0.082
	neck.height = 0.16
	var neck_mi := _add_mesh(body_pivot, neck, mat_skin, Vector3(0.0, 1.40, 0.0))
	neck_mi.name = "NeckJoint" 

	# Cute Small Royal Shoulder Capelet (NEVER swallows her dress or head!)
	var cape_pivot := Node3D.new()
	cape_pivot.position = Vector3(0.0, 1.35, 0.195)
	body_pivot.add_child(cape_pivot)
	var cloak_mesh := load_glb_mesh("res://assets/models/royal_cloak.glb")
	if cloak_mesh != null:
		_add_mesh(cape_pivot, cloak_mesh, mat_cloak, Vector3.ZERO)

	# Head with HD hand-painted princess_face.png
	var head_pivot := Node3D.new()
	head_pivot.position = Vector3(0.0, 1.65, 0.0)
	body_pivot.add_child(head_pivot)

	var head_mesh := SphereMesh.new()
	head_mesh.radius = 0.29
	head_mesh.height = 0.56
	head_mesh.radial_segments = 32
	head_mesh.rings = 20
	var mat_face := make_toon_mat_textured("res://assets/textures/princess_face.png", Color(1.12, 1.04, 0.96), 0.68, 0.32)
	var head_mi := _add_mesh(head_pivot, head_mesh, mat_face, Vector3.ZERO, Vector3(0.0, 0.0, 0.0))
	head_mi.name = "PrincessHeadFace"

	# Sculpted Storybook Hair Cap & Parted Sweeping Bangs (zero floating meatball spheres!)
	var hair_glb := load_glb_mesh("res://assets/models/princess_hair_bangs.glb")
	if hair_glb != null:
		_add_mesh(head_pivot, hair_glb, mat_hair, Vector3.ZERO)
	else:
		var hair_back := SphereMesh.new()
		hair_back.radius = 0.305
		hair_back.height = 0.58
		_add_mesh(head_pivot, hair_back, mat_hair, Vector3(0.0, 0.04, 0.06))

	# Articulated Drooping Twin-Tails with Golden Ribbons (hanging naturally downward!)
	var tail_glb := load_glb_mesh("res://assets/models/princess_pigtail.glb")
	var left_tail_pivot := Node3D.new()
	left_tail_pivot.position = Vector3(-0.26, 0.04, 0.08)
	head_pivot.add_child(left_tail_pivot)
	if tail_glb != null:
		_add_mesh(left_tail_pivot, tail_glb, mat_hair, Vector3.ZERO, Vector3(0.10, 0.0, -0.16), Vector3(1.0, 1.0, 1.0))
	else:
		var tail_cap := CapsuleMesh.new()
		tail_cap.radius = 0.095
		tail_cap.height = 0.40
		_add_mesh(left_tail_pivot, tail_cap, mat_hair, Vector3(-0.04, -0.20, 0.04))
	_add_mesh(left_tail_pivot, bow_sph, mat_trim, Vector3(-0.01, 0.01, 0.0), Vector3.ZERO, Vector3(0.62, 0.62, 0.62))

	var right_tail_pivot := Node3D.new()
	right_tail_pivot.position = Vector3(0.26, 0.04, 0.08)
	head_pivot.add_child(right_tail_pivot)
	if tail_glb != null:
		_add_mesh(right_tail_pivot, tail_glb, mat_hair, Vector3.ZERO, Vector3(0.10, 0.0, 0.16), Vector3(1.0, 1.0, 1.0))
	else:
		var tail_cap2 := CapsuleMesh.new()
		tail_cap2.radius = 0.095
		tail_cap2.height = 0.40
		_add_mesh(right_tail_pivot, tail_cap2, mat_hair, Vector3(0.04, -0.20, 0.04))
	_add_mesh(right_tail_pivot, bow_sph, mat_trim, Vector3(0.01, 0.01, 0.0), Vector3.ZERO, Vector3(0.62, 0.62, 0.62))

	# Golden Royal Crown
	var crown_group := Node3D.new()
	crown_group.position = Vector3(0.0, 0.29, -0.02)
	head_pivot.add_child(crown_group)
	var crown_ring := TorusMesh.new()
	crown_ring.inner_radius = 0.11
	crown_ring.outer_radius = 0.16
	_add_mesh(crown_group, crown_ring, mat_trim, Vector3.ZERO, Vector3(PI * 0.5, 0.0, 0.0))
	var gem_mat := make_mat(Color(0.95, 0.20, 0.48), 0.25, 0.2, Color(0.95, 0.20, 0.48), 0.35)
	var gem := make_sphere(0.045)
	_add_mesh(crown_group, gem, gem_mat, Vector3(0.0, 0.09, -0.13))
	var tip := CylinderMesh.new()
	tip.top_radius = 0.0
	tip.bottom_radius = 0.036
	tip.height = 0.12
	for i in range(5):
		var a := float(i) * TAU / 5.0 - PI * 0.5
		_add_mesh(crown_group, tip, mat_trim, Vector3(cos(a) * 0.13, 0.07, sin(a) * 0.13))

	# 2-Joint Arms + Magic Star Wand
	var left_shoulder := Node3D.new()
	left_shoulder.position = Vector3(-0.23, 1.28, 0.0)
	body_pivot.add_child(left_shoulder)
	var puff := make_sphere(0.095)
	_add_mesh(left_shoulder, puff, mat_dress, Vector3(-0.02, -0.02, 0.0))
	var upper_arm := CapsuleMesh.new()
	upper_arm.radius = 0.052
	upper_arm.height = 0.21
	_add_mesh(left_shoulder, upper_arm, mat_skin, Vector3(-0.03, -0.15, 0.0))
	var hand_sph := make_sphere(0.058, 16, 12)
	var left_elbow := Node3D.new()
	left_elbow.position = Vector3(-0.03, -0.24, 0.0)
	left_shoulder.add_child(left_elbow)
	_add_mesh(left_elbow, upper_arm, mat_skin, Vector3(0.0, -0.10, -0.02), Vector3(-0.22, 0.0, 0.0))
	var l_hand := _add_mesh(left_elbow, hand_sph, mat_skin, Vector3(0.0, -0.20, -0.045))
	l_hand.name = "LeftHand"

	var right_shoulder := Node3D.new()
	right_shoulder.position = Vector3(0.23, 1.28, 0.0)
	body_pivot.add_child(right_shoulder)
	_add_mesh(right_shoulder, puff, mat_dress, Vector3(0.02, -0.02, 0.0))
	_add_mesh(right_shoulder, upper_arm, mat_skin, Vector3(0.03, -0.15, 0.0))
	var right_elbow := Node3D.new()
	right_elbow.position = Vector3(0.03, -0.24, 0.0)
	right_shoulder.add_child(right_elbow)
	_add_mesh(right_elbow, upper_arm, mat_skin, Vector3(0.0, -0.10, -0.02), Vector3(-0.22, 0.0, 0.0))
	var r_hand := _add_mesh(right_elbow, hand_sph, mat_skin, Vector3(0.0, -0.20, -0.045))
	r_hand.name = "RightHand" 

	# Magic Star Wand
	var wand_root := Node3D.new()
	wand_root.position = Vector3(0.0, -0.20, -0.09)
	wand_root.rotation = Vector3(-0.52, 0.0, 0.0)
	right_elbow.add_child(wand_root)
	var rod := CylinderMesh.new()
	rod.top_radius = 0.018
	rod.bottom_radius = 0.022
	rod.height = 0.54
	_add_mesh(wand_root, rod, mat_trim, Vector3(0.0, 0.24, 0.0))
	var wand_star := Node3D.new()
	wand_star.position = Vector3(0.0, 0.54, 0.0)
	wand_root.add_child(wand_star)
	var star_mat := make_mat(Color(1.0, 0.88, 0.22), 0.25, 0.3, Color(1.0, 0.82, 0.16), 0.55)
	var oct := PrismMesh.new()
	oct.size = Vector3(0.16, 0.16, 0.06)
	_add_mesh(wand_star, oct, star_mat, Vector3(0.0, 0.02, 0.0))
	_add_mesh(wand_star, oct, star_mat, Vector3(0.0, -0.02, 0.0), Vector3(0.0, 0.0, PI))

	# 2-Joint Precision Legs with Seamless White Ankle Socks & Exact Y=0.000 Shoe Sole!
	var left_hip := Node3D.new()
	left_hip.position = Vector3(-0.11, 0.40, 0.0)
	body_pivot.add_child(left_hip)
	var leg_cap := CapsuleMesh.new()
	leg_cap.radius = 0.054
	leg_cap.height = 0.26
	_add_mesh(left_hip, leg_cap, mat_skin, Vector3(0.0, -0.13, 0.0))
	var left_knee := Node3D.new()
	left_knee.position = Vector3(0.0, -0.24, 0.0)
	left_hip.add_child(left_knee)
	var ankle_sock := CylinderMesh.new()
	ankle_sock.top_radius = 0.052
	ankle_sock.bottom_radius = 0.056
	ankle_sock.height = 0.14
	var l_sock := _add_mesh(left_knee, ankle_sock, mat_sock, Vector3(0.0, -0.04, 0.0))
	l_sock.name = "LeftSock"
	var shoe := make_sphere(0.078)
	var l_shoe := _add_mesh(left_knee, shoe, mat_shoe, Vector3(0.0, -0.109, -0.03), Vector3.ZERO, Vector3(0.92, 0.65, 1.35))
	l_shoe.name = "LeftShoe"

	var right_hip := Node3D.new()
	right_hip.position = Vector3(0.11, 0.40, 0.0)
	body_pivot.add_child(right_hip)
	_add_mesh(right_hip, leg_cap, mat_skin, Vector3(0.0, -0.13, 0.0))
	var right_knee := Node3D.new()
	right_knee.position = Vector3(0.0, -0.24, 0.0)
	right_hip.add_child(right_knee)
	var r_sock := _add_mesh(right_knee, ankle_sock, mat_sock, Vector3(0.0, -0.04, 0.0))
	r_sock.name = "RightSock"
	var r_shoe := _add_mesh(right_knee, shoe, mat_shoe, Vector3(0.0, -0.109, -0.03), Vector3.ZERO, Vector3(0.92, 0.65, 1.35))
	r_shoe.name = "RightShoe" 

	# Shield bubble
	var shield_mesh := MeshInstance3D.new()
	var sh_sph := make_sphere(1.05)
	shield_mesh.mesh = sh_sph
	var sh_mat := StandardMaterial3D.new()
	sh_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	sh_mat.albedo_color = Color(0.28, 0.78, 1.0, 0.24)
	sh_mat.emission_enabled = true
	sh_mat.emission = Color(0.28, 0.78, 1.0)
	sh_mat.emission_energy_multiplier = 0.35
	shield_mesh.material_override = sh_mat
	shield_mesh.position = Vector3(0.0, 1.02, 0.0)
	shield_mesh.visible = false
	body_pivot.add_child(shield_mesh)

	return {
		"root": root,
		"body_pivot": body_pivot,
		"head_pivot": head_pivot,
		"left_shoulder": left_shoulder,
		"left_elbow": left_elbow,
		"right_shoulder": right_shoulder,
		"right_elbow": right_elbow,
		"left_hip": left_hip,
		"left_knee": left_knee,
		"right_hip": right_hip,
		"right_knee": right_knee,
		"left_tail_pivot": left_tail_pivot,
		"right_tail_pivot": right_tail_pivot,
		"cape_pivot": cape_pivot,
		"waist_bow": waist_bow,
		"wand_star": wand_star,
		"crown_group": crown_group,
		"shield_mesh": shield_mesh,
		"gown_mi": gown_mi,
	}

# Cute 3D Bubu the Glowing Firefly Buddy!
static func build_bubu_buddy() -> Node3D:
	var root := Node3D.new()
	root.name = "BubuBuddy"
	var body := make_sphere(0.19)
	_add_mesh(root, body, make_mat(Color(1.0, 0.84, 0.22), 0.3, 0.1, Color(1.0, 0.78, 0.18), 0.55))
	var wing := make_sphere(0.12)
	var mat_w := make_mat(Color(0.75, 0.94, 1.0), 0.3, 0.0, Color(0.65, 0.90, 1.0), 0.3)
	_add_mesh(root, wing, mat_w, Vector3(-0.20, 0.06, 0.05), Vector3(0.0, 0.0, 0.35), Vector3(1.2, 0.45, 0.25))
	_add_mesh(root, wing, mat_w, Vector3(0.20, 0.06, 0.05), Vector3(0.0, 0.0, -0.35), Vector3(1.2, 0.45, 0.25))
	var eye := make_sphere(0.036)
	var mat_e := make_mat(Color(0.12, 0.08, 0.08), 0.2)
	_add_mesh(root, eye, mat_e, Vector3(-0.07, 0.03, -0.17))
	_add_mesh(root, eye, mat_e, Vector3(0.07, 0.03, -0.17))
	return root

# Friendly Local NPC (e.g. Paman Jamur) with floating "!" Sprite3D bubble!
static func build_friend_npc(hat_color: Color) -> Dictionary:
	var root := Node3D.new()
	root.name = "FriendNPC"
	root.add_child(make_contact_shadow(0.68, 0.42))
	var body := CapsuleMesh.new()
	body.radius = 0.32
	body.height = 0.88
	_add_mesh(root, body, make_mat(Color(0.95, 0.88, 0.74), 0.80), Vector3(0.0, 0.52, 0.0))

	# Cozy Mushroom Hat Cap
	var cap_mesh := load_glb_mesh("res://assets/models/mushroom_cap.glb")
	var cap_mat := make_mat(hat_color, 0.65)
	if cap_mesh != null:
		_add_mesh(root, cap_mesh, cap_mat, Vector3(0.0, 0.96, 0.0), Vector3.ZERO, Vector3(0.75, 0.75, 0.75))
	else:
		var dome := make_sphere(0.58)
		_add_mesh(root, dome, cap_mat, Vector3(0.0, 1.05, 0.0), Vector3.ZERO, Vector3(1.0, 0.55, 1.0))

	# Cream toadstool spots on hat cap
	var mat_spot := make_mat(Color(0.99, 0.96, 0.88), 0.72)
	var spot_m := make_sphere(0.095, 10, 8)
	for sp in [Vector3(0.0, 1.38, 0.28), Vector3(-0.34, 1.24, 0.16), Vector3(0.34, 1.24, 0.16), Vector3(-0.24, 1.28, -0.24), Vector3(0.24, 1.28, -0.24)]:
		_add_mesh(root, spot_m, mat_spot, sp, Vector3.ZERO, Vector3(1.0, 0.55, 1.0))

	# Cozy green gardener scarf & cute rounded arms
	var scarf := TorusMesh.new()
	scarf.inner_radius = 0.26
	scarf.outer_radius = 0.36
	_add_mesh(root, scarf, make_mat(Color(0.22, 0.68, 0.34), 0.76), Vector3(0.0, 0.52, 0.0))
	var arm_m := make_sphere(0.11, 10, 8)
	var mat_stem := make_mat(Color(0.95, 0.88, 0.74), 0.80)
	_add_mesh(root, arm_m, mat_stem, Vector3(-0.34, 0.44, 0.06), Vector3.ZERO, Vector3(1.1, 0.85, 0.9))
	_add_mesh(root, arm_m, mat_stem, Vector3(0.34, 0.44, 0.06), Vector3.ZERO, Vector3(1.1, 0.85, 0.9))

	# Friendly eyes with catchlights, rosy cheeks, and warm smile
	var eye := make_sphere(0.055)
	var mat_e := make_mat(Color(0.10, 0.08, 0.08), 0.2)
	var mat_w := make_mat(Color(1.0, 1.0, 1.0), 0.1)
	var mat_blush := make_mat(Color(0.96, 0.58, 0.62), 0.75)
	for side in [-1.0, 1.0]:
		_add_mesh(root, eye, mat_e, Vector3(side * 0.115, 0.74, 0.285))
		_add_mesh(root, make_sphere(0.02, 8, 6), mat_w, Vector3(side * 0.115 + 0.015, 0.76, 0.332))
		_add_mesh(root, make_sphere(0.045, 8, 6), mat_blush, Vector3(side * 0.185, 0.67, 0.255), Vector3.ZERO, Vector3(1.2, 0.7, 0.5))
	var smile := TorusMesh.new()
	smile.inner_radius = 0.032
	smile.outer_radius = 0.046
	_add_mesh(root, smile, mat_e, Vector3(0.0, 0.66, 0.295), Vector3(PI * 0.5, 0.0, 0.0), Vector3(1.1, 0.6, 0.5))

	# Contact shadow
	var sh := make_blob_shadow(1.25)
	sh.position = Vector3(0.0, 0.03, 0.0)
	root.add_child(sh)

	# World-space "!" Quest Bubble Sprite3D (billboard, no shadow!)
	var bubble := Sprite3D.new()
	bubble.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	bubble.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	bubble.pixel_size = 0.0056
	bubble.position = Vector3(0.0, 1.82, 0.0)
	var btex := load_tex("res://assets/ui/ico_quest_bang.png")
	if btex != null:
		bubble.texture = btex
	root.add_child(bubble)

	return {"root": root, "bubble": bubble}

static func build_slime(color: Color, scale_mult: float = 1.0) -> Dictionary:
	var root := Node3D.new()
	var body_pivot := Node3D.new()
	root.add_child(body_pivot)

	var mat := make_mat(color, 0.38, 0.04, color, 0.06)
	var slime_mesh := load_glb_mesh("res://assets/models/slime_body.glb")
	var body_mi: MeshInstance3D
	if slime_mesh != null:
		body_mi = _add_mesh(body_pivot, slime_mesh, mat, Vector3.ZERO, Vector3.ZERO, Vector3.ONE * scale_mult)
	else:
		var sph := make_sphere(0.65 * scale_mult)
		body_mi = _add_mesh(body_pivot, sph, mat, Vector3(0.0, 0.55 * scale_mult, 0.0))

	var mat_white := make_mat(Color(0.96, 0.96, 0.96), 0.3)
	var mat_pupil := make_mat(Color(0.08, 0.06, 0.12), 0.2)
	var eye := make_sphere(0.13 * scale_mult)
	var pupil := make_sphere(0.075 * scale_mult)
	for side in [-1.0, 1.0]:
		_add_mesh(body_pivot, eye, mat_white, Vector3(side * 0.22 * scale_mult, 0.58 * scale_mult, -0.52 * scale_mult))
		_add_mesh(body_pivot, pupil, mat_pupil, Vector3(side * 0.22 * scale_mult, 0.58 * scale_mult, -0.61 * scale_mult))

	var shadow := make_blob_shadow(1.42 * scale_mult)
	shadow.position = Vector3(0.0, 0.03, 0.0)
	root.add_child(shadow)

	return {"root": root, "body_pivot": body_pivot, "body_mi": body_mi, "base_mat": mat}

static func build_mushroom(cap_color: Color, height: float = 1.5, is_bounce_pad: bool = false) -> Node3D:
	var root := Node3D.new()
	root.add_child(make_contact_shadow(0.82 if is_bounce_pad else 0.56, 0.40))
	var stem := CylinderMesh.new()
	stem.top_radius = 0.24 if not is_bounce_pad else 0.42
	stem.bottom_radius = 0.34 if not is_bounce_pad else 0.52
	stem.height = height
	_add_mesh(root, stem, make_mat(Color(0.90, 0.84, 0.72), 0.85), Vector3(0.0, height * 0.5, 0.0))

	var cap_mat := make_mat(cap_color, 0.55, 0.02, cap_color, 0.14 if is_bounce_pad else 0.03)
	var cap_mesh := load_glb_mesh("res://assets/models/mushroom_cap.glb")
	if cap_mesh != null:
		var scl := Vector3(1.12, 0.72, 1.12) if is_bounce_pad else Vector3(0.92, 0.92, 0.92)
		_add_mesh(root, cap_mesh, cap_mat, Vector3(0.0, height * 0.84, 0.0), Vector3.ZERO, scl)
	else:
		var dome := make_sphere(0.92)
		_add_mesh(root, dome, cap_mat, Vector3(0.0, height, 0.0), Vector3.ZERO, Vector3(1.0, 0.55, 1.0))

	if is_bounce_pad:
		var ring := TorusMesh.new()
		ring.inner_radius = 0.62
		ring.outer_radius = 0.78
		_add_mesh(root, ring, make_mat(Color(1.0, 0.84, 0.18), 0.3, 0.4, Color(1.0, 0.78, 0.14), 0.45), Vector3(0.0, height * 1.16, 0.0))
	return root

static func build_crystal(color: Color = Color(0.18, 0.78, 0.96)) -> Node3D:
	var root := Node3D.new()
	var mat := make_mat(color, 0.22, 0.18, color, 0.48)
	var prism := PrismMesh.new()
	prism.size = Vector3(0.62, 1.12, 0.62)
	_add_mesh(root, prism, mat, Vector3(0.0, 0.55, 0.0))
	_add_mesh(root, prism, mat, Vector3(0.0, -0.35, 0.0), Vector3(PI, 0.0, 0.0), Vector3(0.92, 0.72, 0.92))
	var ring := TorusMesh.new()
	ring.inner_radius = 0.56
	ring.outer_radius = 0.66
	_add_mesh(root, ring, make_mat(Color(1.0, 0.86, 0.28), 0.28, 0.45, Color(1.0, 0.80, 0.20), 0.35), Vector3(0.0, 0.15, 0.0), Vector3(PI * 0.5, 0.0, 0.0))
	return root

static func build_star_coin() -> Node3D:
	var root := Node3D.new()
	var mat := make_mat(Color(0.98, 0.78, 0.16), 0.28, 0.55, Color(0.96, 0.70, 0.10), 0.30)
	var cyl := CylinderMesh.new()
	cyl.top_radius = 0.32
	cyl.bottom_radius = 0.32
	cyl.height = 0.10
	_add_mesh(root, cyl, mat, Vector3.ZERO, Vector3(PI * 0.5, 0.0, 0.0))
	return root

static func build_tree(theme: String) -> Node3D:
	var root := Node3D.new()
	root.add_child(make_contact_shadow(1.15, 0.34))
	var trunk := CylinderMesh.new()
	trunk.top_radius = 0.24
	trunk.bottom_radius = 0.40
	trunk.height = 2.7
	_add_mesh(root, trunk, make_mat(Color(0.38, 0.22, 0.12), 0.90), Vector3(0.0, 1.35, 0.0))

	var leaf_col := Color(0.16, 0.54, 0.22)
	if theme == "rainbow":
		leaf_col = Color(0.84, 0.36, 0.60)
	elif theme == "crystal":
		leaf_col = Color(0.20, 0.56, 0.78)
	elif theme == "cave":
		leaf_col = Color(0.42, 0.26, 0.68)
	elif theme == "castle":
		leaf_col = Color(0.72, 0.32, 0.24)

	var mat_leaf := make_toon_mat(leaf_col, 0.84, 0.0, Color.BLACK, 0.0, 0.26)
	var pine_m := load_glb_mesh("res://assets/models/storybook_pine.glb")
	var bush_m := load_glb_mesh("res://assets/models/organic_bush.glb")
	if pine_m != null and (theme == "forest" or theme == "crystal"):
		_add_mesh(root, pine_m, mat_leaf, Vector3(0.0, 0.15, 0.0))
	elif bush_m != null:
		_add_mesh(root, bush_m, mat_leaf, Vector3(0.0, 2.35, 0.0), Vector3.ZERO, Vector3(1.95, 1.85, 1.95))
		_add_mesh(root, bush_m, make_toon_mat(leaf_col.lightened(0.12), 0.84, 0.0, Color.BLACK, 0.0, 0.28), Vector3(0.55, 2.65, 0.25), Vector3(0.0, 1.4, 0.0), Vector3(1.25, 1.25, 1.25))
	else:
		var s1 := make_sphere(1.35)
		_add_mesh(root, s1, mat_leaf, Vector3(0.0, 3.2, 0.0))
	return root

static func build_portal_gate() -> Node3D:
	var root := Node3D.new()
	var mat_gold := make_mat(Color(0.92, 0.72, 0.20), 0.36, 0.55, Color(0.92, 0.70, 0.16), 0.12)
	var mat_portal := make_mat(Color(0.42, 0.24, 0.88), 0.24, 0.15, Color(0.48, 0.30, 0.92), 0.55)
	var pillar := CylinderMesh.new()
	pillar.top_radius = 0.36
	pillar.bottom_radius = 0.46
	pillar.height = 4.2
	_add_mesh(root, pillar, mat_gold, Vector3(-2.1, 2.1, 0.0))
	_add_mesh(root, pillar, mat_gold, Vector3(2.1, 2.1, 0.0))
	var arch := TorusMesh.new()
	arch.inner_radius = 1.75
	arch.outer_radius = 2.25
	_add_mesh(root, arch, mat_gold, Vector3(0.0, 3.8, 0.0))
	var disc := CylinderMesh.new()
	disc.top_radius = 1.85
	disc.bottom_radius = 1.85
	disc.height = 0.14
	_add_mesh(root, disc, mat_portal, Vector3(0.0, 2.2, 0.0), Vector3(PI * 0.5, 0.0, 0.0))
	return root

# Surrounding rolling hills skirt so there are NEVER flat floating world edges!
static func build_perimeter_hills(parent: Node3D, hill_color: Color, theme: String) -> void:
	var mat_hill := make_toon_mat(hill_color, 0.90, 0.0, Color.BLACK, 0.0, 0.18)
	var mat_hill2 := make_toon_mat(hill_color.darkened(0.12), 0.90, 0.0, Color.BLACK, 0.0, 0.16)
	var mat_hill_warm := make_toon_mat(hill_color.lightened(0.10), 0.90, 0.0, Color.BLACK, 0.0, 0.20)
	var hill_mesh := load_glb_mesh("res://assets/models/storybook_hill.glb")
	if hill_mesh == null:
		hill_mesh = make_sphere(1.0)
	var rng := RandomNumberGenerator.new()
	rng.seed = 404
	# Organic rolling sculpted hill ridges framing the valley (zero identical domes!)
	for z_step in range(-64, 16, 11):
		for side in [-1.0, 1.0]:
			var h_mat := mat_hill if (int(z_step) % 22 == 0) else (mat_hill_warm if side > 0.0 else mat_hill2)
			var h := _add_mesh(
				parent, hill_mesh, h_mat,
				Vector3(side * rng.randf_range(23.5, 30.5), -1.6, float(z_step) + rng.randf_range(-2.0, 2.0)),
				Vector3(0.0, rng.randf_range(0.0, TAU), 0.0),
				Vector3(rng.randf_range(9.5, 14.5), rng.randf_range(5.2, 10.8), rng.randf_range(9.0, 13.5))
			)
			h.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	# Layered organic distant hills behind the portal gate
	for x_step in range(-30, 34, 13):
		var bh := _add_mesh(
			parent, hill_mesh, mat_hill2 if (int(x_step) % 2 == 0) else mat_hill_warm,
			Vector3(float(x_step) + rng.randf_range(-2.5, 2.5), -1.8, -64.0 + rng.randf_range(-3.0, 3.0)),
			Vector3(0.0, rng.randf_range(0.0, TAU), 0.0),
			Vector3(rng.randf_range(11.0, 16.0), rng.randf_range(6.8, 12.8), rng.randf_range(10.0, 14.0))
		)
		bh.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	# Extra dense perimeter trees along both edges
	for i in range(16):
		var tz := -float(i) * 3.8 + 4.0
		for side in [-1.0, 1.0]:
			var t := build_tree(theme)
			t.position = Vector3(side * rng.randf_range(16.5, 22.5), 0.0, tz)
			t.scale = Vector3.ONE * rng.randf_range(1.15, 1.55)
			parent.add_child(t)

# ============================================================================
# PUTRI MARYAM 1 — 1:1 STORYBOOK DIORAMA PROPS (BAB 1: JEMBATAN BATU AJAIB)
# ============================================================================

static func build_magic_lantern() -> Node3D:
	var root := Node3D.new()
	root.name = "LampuAjaib"
	var mat_gold := make_mat(Color(0.94, 0.74, 0.18), 0.32, 0.55, Color(0.94, 0.74, 0.18), 0.18)
	var mat_core := make_mat(Color(1.0, 0.94, 0.55), 0.15, 0.0, Color(1.0, 0.86, 0.24), 0.95)
	var base := CylinderMesh.new()
	base.top_radius = 0.20
	base.bottom_radius = 0.24
	base.height = 0.10
	_add_mesh(root, base, mat_gold, Vector3(0.0, 0.05, 0.0))
	var core := CylinderMesh.new()
	core.top_radius = 0.16
	core.bottom_radius = 0.16
	core.height = 0.36
	_add_mesh(root, core, mat_core, Vector3(0.0, 0.28, 0.0))
	var cap := CylinderMesh.new()
	cap.top_radius = 0.06
	cap.bottom_radius = 0.24
	cap.height = 0.16
	_add_mesh(root, cap, mat_gold, Vector3(0.0, 0.54, 0.0))
	var ring := TorusMesh.new()
	ring.inner_radius = 0.07
	ring.outer_radius = 0.11
	_add_mesh(root, ring, mat_gold, Vector3(0.0, 0.68, 0.0))
	return root

static func build_lantern_pedestal() -> Node3D:
	var root := Node3D.new()
	root.name = "MejaLampuKosong"
	var mat_stone := make_mat(Color(0.84, 0.80, 0.72), 0.84)
	var mat_gold := make_mat(Color(0.92, 0.74, 0.22), 0.38, 0.45)
	var col := CylinderMesh.new()
	col.top_radius = 0.34
	col.bottom_radius = 0.44
	col.height = 1.05
	_add_mesh(root, col, mat_stone, Vector3(0.0, 0.525, 0.0))
	var top := CylinderMesh.new()
	top.top_radius = 0.48
	top.bottom_radius = 0.42
	top.height = 0.14
	_add_mesh(root, top, mat_gold, Vector3(0.0, 1.08, 0.0))
	var sh := make_blob_shadow(1.35)
	sh.position = Vector3(0.0, 0.03, 0.0)
	root.add_child(sh)
	return root

static func build_koko_fox() -> Dictionary:
	var root := Node3D.new()
	root.name = "KokoSiRubah"
	root.add_child(make_contact_shadow(0.62, 0.40))
	var body_pivot := Node3D.new()
	root.add_child(body_pivot)

	var mat_fur := make_mat(Color(0.86, 0.40, 0.14), 0.72)
	var mat_cream := make_mat(Color(0.96, 0.90, 0.78), 0.78)
	var mat_mask := make_mat(Color(0.36, 0.16, 0.54), 0.62)
	var mat_dark := make_mat(Color(0.12, 0.10, 0.14), 0.30)

	# Torso & white belly
	var torso := CapsuleMesh.new()
	torso.radius = 0.28
	torso.height = 0.58
	_add_mesh(body_pivot, torso, mat_fur, Vector3(0.0, 0.68, 0.0))
	_add_mesh(body_pivot, make_sphere(0.22), mat_cream, Vector3(0.0, 0.66, -0.14), Vector3.ZERO, Vector3(0.9, 1.15, 0.6))

	# Head + Snout + Bandit Mask
	var head := Node3D.new()
	head.position = Vector3(0.0, 1.24, 0.0)
	body_pivot.add_child(head)
	_add_mesh(head, make_sphere(0.30), mat_fur, Vector3.ZERO)
	# Snout
	var snout := CylinderMesh.new()
	snout.top_radius = 0.05
	snout.bottom_radius = 0.15
	snout.height = 0.24
	_add_mesh(head, snout, mat_cream, Vector3(0.0, -0.05, -0.32), Vector3(-PI * 0.5, 0.0, 0.0))
	_add_mesh(head, make_sphere(0.055), mat_dark, Vector3(0.0, -0.04, -0.44))
	# Purple bandit mask band
	var mask := BoxMesh.new()
	mask.size = Vector3(0.50, 0.14, 0.18)
	_add_mesh(head, mask, mat_mask, Vector3(0.0, 0.06, -0.21))
	# Bright eyes
	var eye_w := make_mat(Color(0.98, 0.98, 0.98), 0.2)
	for sx in [-1.0, 1.0]:
		_add_mesh(head, make_sphere(0.055), eye_w, Vector3(sx * 0.11, 0.07, -0.29))
		_add_mesh(head, make_sphere(0.032), mat_dark, Vector3(sx * 0.11, 0.07, -0.33))
	# Pointy Fox Ears
	var ear := CylinderMesh.new()
	ear.top_radius = 0.0
	ear.bottom_radius = 0.12
	ear.height = 0.30
	_add_mesh(head, ear, mat_fur, Vector3(-0.18, 0.32, 0.02), Vector3(0.0, 0.0, 0.28))
	_add_mesh(head, ear, mat_fur, Vector3(0.18, 0.32, 0.02), Vector3(0.0, 0.0, -0.28))

	# Fluffy Tail with white tip
	var tail := Node3D.new()
	tail.position = Vector3(0.0, 0.52, 0.28)
	body_pivot.add_child(tail)
	var tail_m := CapsuleMesh.new()
	tail_m.radius = 0.15
	tail_m.height = 0.56
	_add_mesh(tail, tail_m, mat_fur, Vector3(0.0, 0.10, 0.20), Vector3(0.95, 0.0, 0.0))
	_add_mesh(tail, make_sphere(0.16), mat_cream, Vector3(0.0, 0.28, 0.44))

	# Legs
	var leg := CapsuleMesh.new()
	leg.radius = 0.08
	leg.height = 0.28
	_add_mesh(body_pivot, leg, mat_dark, Vector3(-0.14, 0.22, 0.0))
	_add_mesh(body_pivot, leg, mat_dark, Vector3(0.14, 0.22, 0.0))

	# Holding the stolen Lampu Ajaib Istana!
	var lantern := build_magic_lantern()
	lantern.position = Vector3(0.36, 0.72, -0.24)
	lantern.scale = Vector3.ONE * 0.85
	body_pivot.add_child(lantern)

	var sh := make_blob_shadow(1.30)
	sh.position = Vector3(0.0, 0.03, 0.0)
	root.add_child(sh)

	return {"root": root, "body_pivot": body_pivot, "tail": tail, "lantern": lantern}

static func build_symbol_3d(shape_id: String, scale_mult: float = 1.0) -> Node3D:
	var root := Node3D.new()
	var s := scale_mult
	if shape_id == "circle":
		var mat := make_mat(Color(0.92, 0.22, 0.28), 0.35, 0.08, Color(0.92, 0.22, 0.28), 0.22)
		var disc := CylinderMesh.new()
		disc.top_radius = 0.46 * s
		disc.bottom_radius = 0.48 * s
		disc.height = 0.18 * s
		_add_mesh(root, disc, mat, Vector3(0.0, 0.09 * s, 0.0))
		var ring := TorusMesh.new()
		ring.inner_radius = 0.24 * s
		ring.outer_radius = 0.34 * s
		_add_mesh(root, ring, make_mat(Color(1.0, 0.78, 0.80), 0.3), Vector3(0.0, 0.18 * s, 0.0))
	elif shape_id == "star":
		var mat := make_mat(Color(0.98, 0.78, 0.12), 0.28, 0.35, Color(0.98, 0.76, 0.12), 0.32)
		var prism := PrismMesh.new()
		prism.size = Vector3(0.76 * s, 0.76 * s, 0.22 * s)
		_add_mesh(root, prism, mat, Vector3(0.0, 0.14 * s, -0.05 * s), Vector3(-PI * 0.5, 0.0, 0.0))
		_add_mesh(root, prism, mat, Vector3(0.0, 0.14 * s, 0.05 * s), Vector3(PI * 0.5, 0.0, 0.0))
	elif shape_id == "square":
		var mat := make_mat(Color(0.16, 0.54, 0.94), 0.34, 0.10, Color(0.16, 0.54, 0.94), 0.24)
		var box := BoxMesh.new()
		box.size = Vector3(0.76 * s, 0.20 * s, 0.76 * s)
		_add_mesh(root, box, mat, Vector3(0.0, 0.10 * s, 0.0))
		var inner := BoxMesh.new()
		inner.size = Vector3(0.44 * s, 0.06 * s, 0.44 * s)
		_add_mesh(root, inner, make_mat(Color(0.72, 0.90, 1.0), 0.3), Vector3(0.0, 0.21 * s, 0.0))
	elif shape_id == "triangle":
		var mat := make_mat(Color(0.18, 0.74, 0.36), 0.36, 0.08, Color(0.18, 0.74, 0.36), 0.22)
		var tri := CylinderMesh.new()
		tri.top_radius = 0.06 * s
		tri.bottom_radius = 0.52 * s
		tri.height = 0.26 * s
		tri.radial_segments = 3
		_add_mesh(root, tri, mat, Vector3(0.0, 0.13 * s, 0.0))
	else:
		var mat := make_mat(Color(0.56, 0.28, 0.86), 0.32, 0.10, Color(0.56, 0.28, 0.86), 0.32)
		var disc := CylinderMesh.new()
		disc.top_radius = 0.46 * s
		disc.bottom_radius = 0.48 * s
		disc.height = 0.18 * s
		_add_mesh(root, disc, mat, Vector3(0.0, 0.09 * s, 0.0))
	return root

static func build_pattern_stone(shape_id: String) -> Dictionary:
	var root := Node3D.new()
	root.add_child(make_water_foam_ring(1.18, 1.46, -0.34))
	var body := Node3D.new()
	root.add_child(body)

	# Generous mossy stepping stone cylinder (radius 1.18m so kids land comfortably!)
	var stone_mat := make_mat(Color(0.84, 0.80, 0.72), 0.84)
	var rim_mat := make_mat(Color(0.62, 0.58, 0.52), 0.88)
	var cyl := CylinderMesh.new()
	cyl.top_radius = 1.14
	cyl.bottom_radius = 1.24
	cyl.height = 0.58
	var stone_mi := _add_mesh(body, cyl, stone_mat, Vector3(0.0, -0.29, 0.0))

	# Outer stone collar
	var collar := TorusMesh.new()
	collar.inner_radius = 1.02
	collar.outer_radius = 1.18
	_add_mesh(body, collar, rim_mat, Vector3(0.0, -0.04, 0.0))

	# Raised 3D Emblem (Double-Coded Shape + Color)
	var sym := build_symbol_3d(shape_id, 1.05)
	sym.position = Vector3(0.0, 0.02, 0.0)
	body.add_child(sym)

	# Golden Lock Ring (appears when stepped on correctly!)
	var lock_ring := MeshInstance3D.new()
	var lr_mesh := TorusMesh.new()
	lr_mesh.inner_radius = 1.14
	lr_mesh.outer_radius = 1.30
	lock_ring.mesh = lr_mesh
	lock_ring.rotation = Vector3.ZERO
	lock_ring.position = Vector3(0.0, 0.05, 0.0)
	lock_ring.material_override = make_mat(Color(1.0, 0.84, 0.16), 0.25, 0.4, Color(1.0, 0.82, 0.14), 0.65)
	lock_ring.visible = false
	body.add_child(lock_ring)

	# Active Hint Glow Ring (pulses gently when this row is the active row)
	var hint_ring := MeshInstance3D.new()
	var hr_mesh := TorusMesh.new()
	hr_mesh.inner_radius = 1.20
	hr_mesh.outer_radius = 1.32
	hint_ring.mesh = hr_mesh
	hint_ring.rotation = Vector3.ZERO
	hint_ring.position = Vector3(0.0, 0.04, 0.0)
	hint_ring.material_override = make_mat(Color(0.95, 0.98, 1.0), 0.2, 0.0, Color(0.85, 0.96, 1.0), 0.50)
	hint_ring.visible = false
	body.add_child(hint_ring)

	# Soft white water ripple ring at waterline
	var rip := TorusMesh.new()
	rip.inner_radius = 1.24
	rip.outer_radius = 1.38
	var rip_mi := _add_mesh(root, rip, make_mat(Color(0.84, 0.96, 1.0), 0.2, 0.0, Color(0.82, 0.95, 1.0), 0.28), Vector3(0.0, -0.38, 0.0))
	rip_mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF

	return {
		"root": root,
		"body": body,
		"stone_mi": stone_mi,
		"stone_mat": stone_mat,
		"lock_ring": lock_ring,
		"hint_ring": hint_ring,
	}

static func build_pattern_board(symbols: Array) -> Node3D:
	var root := Node3D.new()
	root.name = "PapanBatu"
	root.add_child(make_contact_shadow(1.35, 0.34))
	var count := symbols.size()
	var board_w := maxf(2.6, float(count) * 1.15 + 0.7)

	var mat_wood := make_mat(Color(0.46, 0.28, 0.14), 0.88)
	var mat_slate := make_mat(Color(0.94, 0.89, 0.78), 0.82)
	var mat_gold := make_mat(Color(0.92, 0.72, 0.20), 0.38, 0.45)

	# Two sturdy wooden legs
	var post := CylinderMesh.new()
	post.top_radius = 0.14
	post.bottom_radius = 0.16
	post.height = 1.24
	_add_mesh(root, post, mat_wood, Vector3(-board_w * 0.38, 0.62, 0.0))
	_add_mesh(root, post, mat_wood, Vector3(board_w * 0.38, 0.62, 0.0))

	# Sign frame + warm parchment-stone face
	var frame := BoxMesh.new()
	frame.size = Vector3(board_w + 0.26, 1.48, 0.24)
	_add_mesh(root, frame, mat_wood, Vector3(0.0, 1.88, 0.0))
	var face := BoxMesh.new()
	face.size = Vector3(board_w, 1.24, 0.28)
	_add_mesh(root, face, mat_slate, Vector3(0.0, 1.88, 0.0))

	# Top golden roof bar
	var roof := BoxMesh.new()
	roof.size = Vector3(board_w + 0.42, 0.18, 0.38)
	_add_mesh(root, roof, mat_gold, Vector3(0.0, 2.66, 0.0))

	# Crisp 2D-to-3D matching Sprite3D badges on the front face (facing +Z toward approaching player!)
	var start_x := -float(count - 1) * 0.54
	for i in range(count):
		var sym_id: String = str(symbols[i])
		var info: Dictionary = BookData.SYMBOL_INFO.get(sym_id, BookData.SYMBOL_INFO["question"])
		var sp := Sprite3D.new()
		sp.pixel_size = 0.0072
		sp.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		sp.position = Vector3(start_x + float(i) * 1.08, 1.88, 0.18)
		var tex := load_tex(str(info.get("icon", "")))
		if tex != null:
			sp.texture = tex
		root.add_child(sp)

	return root

static func build_wooden_gate() -> Dictionary:
	var root := Node3D.new()
	var mat_wood := make_mat(Color(0.46, 0.28, 0.14), 0.86)
	var mat_gold := make_mat(Color(0.92, 0.74, 0.20), 0.36, 0.45, Color(0.92, 0.72, 0.16), 0.14)
	var mat_leaf := make_mat(Color(0.20, 0.62, 0.28), 0.84)

	# Two sturdy side posts with cute leafy crowns (no low overhead beam blocking camera!)
	var post := CylinderMesh.new()
	post.top_radius = 0.24
	post.bottom_radius = 0.30
	post.height = 2.1
	_add_mesh(root, post, mat_wood, Vector3(-2.5, 1.05, 0.0))
	_add_mesh(root, post, mat_wood, Vector3(2.5, 1.05, 0.0))
	_add_mesh(root, make_sphere(0.38), mat_leaf, Vector3(-2.5, 2.25, 0.0))
	_add_mesh(root, make_sphere(0.38), mat_leaf, Vector3(2.5, 2.25, 0.0))
	_add_mesh(root, make_sphere(0.22), mat_gold, Vector3(-2.5, 2.55, 0.0))
	_add_mesh(root, make_sphere(0.22), mat_gold, Vector3(2.5, 2.55, 0.0))

	# Butterfly-split swinging wooden doors with clean non-overlapping center seam & gold latch posts
	var left_door := Node3D.new()
	left_door.position = Vector3(-2.35, 0.0, 0.0)
	root.add_child(left_door)
	var panel := BoxMesh.new()
	panel.size = Vector3(2.22, 1.25, 0.18)
	_add_mesh(left_door, panel, mat_wood, Vector3(1.11, 0.78, 0.0))
	var trim := BoxMesh.new()
	trim.size = Vector3(2.20, 0.20, 0.23)
	_add_mesh(left_door, trim, mat_gold, Vector3(1.11, 1.28, 0.0))
	var latch := BoxMesh.new()
	latch.size = Vector3(0.12, 1.30, 0.24)
	_add_mesh(left_door, latch, mat_gold, Vector3(2.16, 0.78, 0.0))

	var right_door := Node3D.new()
	right_door.position = Vector3(2.35, 0.0, 0.0)
	root.add_child(right_door)
	_add_mesh(right_door, panel, mat_wood, Vector3(-1.11, 0.78, 0.0))
	_add_mesh(right_door, trim, mat_gold, Vector3(-1.11, 1.28, 0.0))
	_add_mesh(right_door, latch, mat_gold, Vector3(-2.16, 0.78, 0.0))

	return {"root": root, "left_door": left_door, "right_door": right_door}

static func build_forest_gate_with_slots() -> Dictionary:
	var root := Node3D.new()
	root.name = "GerbangHutan"
	var mat_stone := make_mat(Color(0.76, 0.72, 0.64), 0.84)
	var mat_gold := make_mat(Color(0.92, 0.74, 0.22), 0.34, 0.50, Color(0.92, 0.72, 0.16), 0.15)
	var mat_portal := make_mat(Color(0.24, 0.76, 0.56), 0.22, 0.10, Color(0.24, 0.86, 0.58), 0.65)

	var pillar := CylinderMesh.new()
	pillar.top_radius = 0.42
	pillar.bottom_radius = 0.54
	pillar.height = 4.5
	_add_mesh(root, pillar, mat_stone, Vector3(-2.4, 2.25, 0.0))
	_add_mesh(root, pillar, mat_stone, Vector3(2.4, 2.25, 0.0))

	var arch := TorusMesh.new()
	arch.inner_radius = 2.0
	arch.outer_radius = 2.55
	_add_mesh(root, arch, mat_gold, Vector3(0.0, 4.0, 0.0), Vector3(PI * 0.5, 0.0, 0.0))

	# 3 Diegetic Lantern Slots above the gate (light up as Bridges 1, 2, 3 complete!)
	var slot_mats: Array = []
	for i in range(3):
		var sx := (float(i) - 1.0) * 1.15
		var sm := make_mat(Color(0.32, 0.30, 0.36), 0.65)
		slot_mats.append(sm)
		_add_mesh(root, make_sphere(0.30), sm, Vector3(sx, 4.85, 0.32))

	var portal_disc := MeshInstance3D.new()
	var disc := CylinderMesh.new()
	disc.top_radius = 2.0
	disc.bottom_radius = 2.0
	disc.height = 0.14
	portal_disc.mesh = disc
	portal_disc.rotation = Vector3(PI * 0.5, 0.0, 0.0)
	portal_disc.position = Vector3(0.0, 2.2, 0.0)
	portal_disc.material_override = mat_portal
	portal_disc.visible = false
	root.add_child(portal_disc)

	return {"root": root, "slot_mats": slot_mats, "portal_disc": portal_disc}

static func build_hedge_fence_segment(length: float) -> Node3D:
	var root := Node3D.new()
	var mat_hedge1 := make_toon_mat(Color(0.20, 0.58, 0.24), 0.86, 0.0, Color.BLACK, 0.0, 0.26)
	var mat_hedge2 := make_toon_mat(Color(0.28, 0.66, 0.28), 0.84, 0.0, Color.BLACK, 0.0, 0.28)
	var mat_wood := make_toon_mat(Color(0.54, 0.34, 0.18), 0.84, 0.0, Color.BLACK, 0.0, 0.24)
	var mat_rock := make_toon_mat(Color(0.62, 0.60, 0.56), 0.88, 0.0, Color.BLACK, 0.0, 0.22)
	var flower_cols := [Color(1.0, 0.80, 0.24), Color(0.98, 0.46, 0.58), Color(0.56, 0.78, 1.0)]

	# Charming Dual-Rail Wooden Storybook Garden Fence (matches diorama cover!)
	var rail := BoxMesh.new()
	rail.size = Vector3(0.14, 0.14, length)
	_add_mesh(root, rail, mat_wood, Vector3(0.0, 0.42, 0.0))
	_add_mesh(root, rail, mat_wood, Vector3(0.0, 0.82, 0.0))

	var post := BoxMesh.new()
	post.size = Vector3(0.20, 1.12, 0.20)
	var bush_m := load_glb_mesh("res://assets/models/organic_bush.glb")
	var rock_m := load_glb_mesh("res://assets/models/river_boulder.glb")
	var steps := maxi(3, int(round(length / 1.75)))
	for i in range(steps):
		var t := (float(i) + 0.5) / float(steps) - 0.5
		var zp := t * (length - 0.6)
		_add_mesh(root, post, mat_wood, Vector3(0.0, 0.56, zp), Vector3(0.0, 0.0, 0.03 * (-1.0 if i % 2 == 0 else 1.0)))
		if bush_m != null and (i % 2 == 0):
			var b_sc := Vector3(0.88 + float(i % 3) * 0.12, 0.84 + float(i % 2) * 0.18, 0.92)
			_add_mesh(root, bush_m, mat_hedge1 if (i % 4 == 0) else mat_hedge2, Vector3(0.22, 0.0, zp), Vector3(0.0, float(i) * 1.35, 0.0), b_sc)
			var fm := make_toon_mat(flower_cols[i % flower_cols.size()], 0.48, 0.0, Color.BLACK, 0.0, 0.35)
			_add_mesh(root, make_sphere(0.11, 8, 6), fm, Vector3(0.42, 0.55, zp + 0.18))
		elif rock_m != null:
			_add_mesh(root, rock_m, mat_rock, Vector3(0.18, 0.0, zp), Vector3(0.0, float(i) * 1.9, 0.0), Vector3(0.68, 0.62, 0.68))
	return root

static func build_magic_leaf_cover() -> Node3D:
	var root := Node3D.new()
	var mat_leaf := make_mat(Color(0.46, 0.24, 0.72), 0.65, 0.05, Color(0.52, 0.26, 0.82), 0.25)
	var mat_leaf2 := make_mat(Color(0.28, 0.62, 0.34), 0.72)
	var leaf := make_sphere(0.52, 12, 8)
	_add_mesh(root, leaf, mat_leaf, Vector3(0.0, 0.36, 0.0), Vector3.ZERO, Vector3(1.5, 0.45, 1.5))
	_add_mesh(root, leaf, mat_leaf2, Vector3(-0.35, 0.44, 0.20), Vector3.ZERO, Vector3(1.0, 0.38, 1.0))
	_add_mesh(root, leaf, mat_leaf, Vector3(0.35, 0.46, -0.18), Vector3.ZERO, Vector3(1.0, 0.38, 1.0))
	return root


# ============================================================================
# BAB 2: KOLAM KATAK BERNYANYI — 3D LILY PADS, SINGING FROGS, DOCK & LOTUS
# ============================================================================

static func build_singing_frog(body_color: Color, is_conductor: bool = false) -> Dictionary:
	var root := Node3D.new()
	root.name = "KatakBernyanyi"
	var body_pivot := Node3D.new()
	root.add_child(body_pivot)

	var mat_body := make_mat(body_color, 0.55)
	var mat_belly := make_mat(body_color.lightened(0.45), 0.72)
	var mat_white := make_mat(Color(0.98, 0.98, 0.98), 0.35)
	var mat_dark := make_mat(Color(0.10, 0.08, 0.12), 0.25)
	var mat_gold := make_mat(Color(1.0, 0.84, 0.18), 0.25, 0.35, Color(1.0, 0.82, 0.18), 0.65)

	# Plump rounded frog body
	var body := make_sphere(0.56, 16, 12)
	_add_mesh(body_pivot, body, mat_body, Vector3(0.0, 0.44, 0.0), Vector3.ZERO, Vector3(1.15, 0.88, 1.05))
	var belly := make_sphere(0.44, 14, 10)
	_add_mesh(body_pivot, belly, mat_belly, Vector3(0.0, 0.38, 0.22), Vector3.ZERO, Vector3(0.95, 0.76, 0.78))

	# Cute folded frog legs on left & right
	for side in [-1.0, 1.0]:
		var leg := make_sphere(0.24, 12, 8)
		_add_mesh(body_pivot, leg, mat_body, Vector3(side * 0.56, 0.22, -0.08), Vector3.ZERO, Vector3(0.85, 0.65, 1.25))

	# Big bulging frog eyes on top
	for side in [-1.0, 1.0]:
		var eye_bump := make_sphere(0.20, 12, 10)
		_add_mesh(body_pivot, eye_bump, mat_body, Vector3(side * 0.28, 0.88, 0.18))
		var eye_w := make_sphere(0.15, 12, 10)
		_add_mesh(body_pivot, eye_w, mat_white, Vector3(side * 0.28, 0.90, 0.30))
		var pupil := make_sphere(0.075, 10, 8)
		_add_mesh(body_pivot, pupil, mat_dark, Vector3(side * 0.28, 0.91, 0.41))

	# Happy smiling mouth band
	var smile := TorusMesh.new()
	smile.inner_radius = 0.14
	smile.outer_radius = 0.18
	_add_mesh(body_pivot, smile, mat_dark, Vector3(0.0, 0.46, 0.48), Vector3(PI * 0.5, 0.0, 0.0), Vector3(1.1, 0.55, 0.5))

	# Conductor mini gold bow-tie + hat if Pak Katak Dirigen!
	if is_conductor:
		var hat_brim := CylinderMesh.new()
		hat_brim.top_radius = 0.34
		hat_brim.bottom_radius = 0.34
		hat_brim.height = 0.06
		_add_mesh(body_pivot, hat_brim, mat_dark, Vector3(0.0, 1.04, 0.0))
		var hat_top := CylinderMesh.new()
		hat_top.top_radius = 0.24
		hat_top.bottom_radius = 0.22
		hat_top.height = 0.34
		_add_mesh(body_pivot, hat_top, mat_dark, Vector3(0.0, 1.22, 0.0))
		var band := CylinderMesh.new()
		band.top_radius = 0.25
		band.bottom_radius = 0.25
		band.height = 0.08
		_add_mesh(body_pivot, band, mat_gold, Vector3(0.0, 1.10, 0.0))
		# Exclamation badge above conductor frog
		var badge := Sprite3D.new()
		badge.texture = load("res://assets/ui/ico_quest_bang.png") if ResourceLoader.exists("res://assets/ui/ico_quest_bang.png") else null
		badge.pixel_size = 0.013
		badge.billboard = BaseMaterial3D.BILLBOARD_ENABLED
		badge.position = Vector3(0.0, 1.72, 0.0)
		root.add_child(badge)

	# Floating golden musical note (visible & pops up when singing!)
	var note_root := Node3D.new()
	note_root.position = Vector3(0.0, 1.48, 0.0)
	note_root.visible = false
	root.add_child(note_root)
	var note_head := make_sphere(0.18, 12, 8)
	_add_mesh(note_root, note_head, mat_gold, Vector3(-0.06, 0.0, 0.0), Vector3.ZERO, Vector3(1.2, 0.85, 0.7))
	var note_stem := CylinderMesh.new()
	note_stem.top_radius = 0.045
	note_stem.bottom_radius = 0.045
	note_stem.height = 0.64
	_add_mesh(note_root, note_stem, mat_gold, Vector3(0.10, 0.32, 0.0))
	var note_flag := BoxMesh.new()
	note_flag.size = Vector3(0.28, 0.12, 0.08)
	_add_mesh(note_root, note_flag, mat_gold, Vector3(0.24, 0.56, 0.0), Vector3(0.0, 0.0, -0.35))

	var sh := make_blob_shadow(1.25)
	sh.position = Vector3(0.0, 0.03, 0.0)
	root.add_child(sh)
	return {"root": root, "body": body_pivot, "note": note_root}

static func build_lily_pad(accent_color: Color, frog_color: Color) -> Dictionary:
	var root := Node3D.new()
	root.name = "DaunTeratai"
	root.add_child(make_water_foam_ring(1.34, 1.62, -0.20))

	# Lush emerald lily pad disc
	var pad := CylinderMesh.new()
	pad.top_radius = 1.55
	pad.bottom_radius = 1.48
	pad.height = 0.24
	var mat_pad := make_mat(Color(0.22, 0.68, 0.30), 0.72)
	var pad_mi := _add_mesh(root, pad, mat_pad, Vector3(0.0, 0.08, 0.0))

	# Colored inner flower ring (double-coded color cue matching the frog!)
	var ring := TorusMesh.new()
	ring.inner_radius = 0.86
	ring.outer_radius = 1.18
	var mat_ring := make_mat(accent_color, 0.42, 0.12, accent_color, 0.25)
	var ring_mi := _add_mesh(root, ring, mat_ring, Vector3(0.0, 0.22, 0.0))

	# Cute flower petals around back rim of the pad
	var petal_m := make_sphere(0.26, 10, 8)
	var mat_petal := make_mat(accent_color.lightened(0.20), 0.48)
	for a in range(5):
		var ang := -PI * 0.85 + float(a) * (PI * 0.70 / 4.0)
		_add_mesh(root, petal_m, mat_petal, Vector3(cos(ang) * 1.15, 0.26, sin(ang) * 1.15), Vector3.ZERO, Vector3(1.1, 0.45, 1.1))

	# White waterline ripple ring
	var ripple := TorusMesh.new()
	ripple.inner_radius = 1.62
	ripple.outer_radius = 1.78
	var mat_rip := make_mat(Color(0.92, 0.99, 1.0, 0.65), 0.25, 0.0, Color(0.85, 0.97, 1.0), 0.28)
	mat_rip.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	_add_mesh(root, ripple, mat_rip, Vector3(0.0, -0.02, 0.0))

	# Glowing celebration ring when active/sung
	var glow_ring := TorusMesh.new()
	glow_ring.inner_radius = 1.40
	glow_ring.outer_radius = 1.62
	var mat_glow := make_mat(Color(1.0, 0.90, 0.30), 0.18, 0.2, Color(1.0, 0.88, 0.24), 0.95)
	var glow_mi := _add_mesh(root, glow_ring, mat_glow, Vector3(0.0, 0.25, 0.0))
	glow_mi.visible = false

	# Companion singing frog perched on the back edge of the lily pad!
	var frog := build_singing_frog(frog_color, false)
	frog["root"].position = Vector3(0.0, 0.20, -1.10)
	frog["root"].scale = Vector3.ONE * 0.82
	root.add_child(frog["root"])

	return {
		"root": root,
		"pad": pad_mi,
		"ring": ring_mi,
		"glow": glow_mi,
		"frog": frog,
	}

static func build_wooden_dock(width: float, depth: float) -> Node3D:
	var root := Node3D.new()
	root.name = "DermagaKayu"
	var mat_wood := make_mat(Color(0.58, 0.38, 0.20), 0.82)
	var mat_plank := make_tex_mat("res://assets/textures/wood_plank_albedo.png", "res://assets/textures/wood_plank_normal.png", Color(1.04, 0.98, 0.90), Vector3(3.0, 1.0, 1.0), 0.80)
	var mat_cap := make_mat(Color(0.95, 0.78, 0.24), 0.40, 0.25)

	var deck := BoxMesh.new()
	deck.size = Vector3(width, 0.34, depth)
	_add_mesh(root, deck, mat_wood, Vector3(0.0, -0.17, 0.0))

	# Wooden planks on top
	var plank_cnt := maxi(3, int(depth / 0.95))
	var step_z := depth / float(plank_cnt)
	var plank := BoxMesh.new()
	plank.size = Vector3(width - 0.18, 0.06, step_z * 0.82)
	for i in range(plank_cnt):
		var pz := -depth * 0.5 + step_z * (float(i) + 0.5)
		_add_mesh(root, plank, mat_plank, Vector3(0.0, 0.02, pz))

	# 4 corner pilings with gold caps
	var post := CylinderMesh.new()
	post.top_radius = 0.22
	post.bottom_radius = 0.24
	post.height = 1.65
	var cap := make_sphere(0.24, 10, 8)
	for sx in [-1.0, 1.0]:
		for sz in [-1.0, 1.0]:
			var px: float = float(sx) * (width * 0.5 - 0.25)
			var pz: float = float(sz) * (depth * 0.5 - 0.25)
			_add_mesh(root, post, mat_wood, Vector3(px, 0.15, pz))
			_add_mesh(root, cap, mat_cap, Vector3(px, 1.02, pz))
	return root

static func build_lotus_bud() -> Dictionary:
	var root := Node3D.new()
	root.name = "KuncupTeratai"
	var mat_pink := make_mat(Color(0.96, 0.42, 0.66), 0.48, 0.05, Color(0.96, 0.42, 0.66), 0.20)
	var mat_leaf := make_mat(Color(0.20, 0.66, 0.30), 0.72)

	var base := CylinderMesh.new()
	base.top_radius = 0.95
	base.bottom_radius = 0.92
	base.height = 0.14
	_add_mesh(root, base, mat_leaf, Vector3(0.0, 0.07, 0.0))

	# Glowing golden lotus heart inside the cupped sculpted petals
	var mat_core := make_mat(Color(1.0, 0.88, 0.24), 0.30, 0.1, Color(1.0, 0.82, 0.18), 0.55)
	_add_mesh(root, make_sphere(0.24, 12, 10), mat_core, Vector3(0.0, 0.32, 0.0))

	var petals: Array[Node3D] = []
	var petal_glb := load_glb_mesh("res://assets/models/lotus_petal.glb")
	var petal_m: Mesh = petal_glb if petal_glb != null else make_sphere(0.38, 12, 10)
	for i in range(6):
		var ang := float(i) * TAU / 6.0
		var piv := Node3D.new()
		piv.position = Vector3(cos(ang) * 0.24, 0.14, sin(ang) * 0.24)
		piv.rotation.y = -ang + PI * 0.5
		root.add_child(piv)
		if petal_glb != null:
			_add_mesh(piv, petal_m, mat_pink, Vector3(0.0, 0.0, 0.0), Vector3(-0.22, 0.0, 0.0), Vector3(1.05, 1.05, 1.05))
		else:
			_add_mesh(piv, petal_m, mat_pink, Vector3(0.18, 0.44, 0.0), Vector3(0.0, 0.0, 0.35), Vector3(0.65, 1.45, 0.85))
		petals.append(piv)

	var star := build_star_coin()
	star.position = Vector3(0.0, 0.52, 0.0)
	star.scale = Vector3.ONE * 0.01
	star.visible = false
	root.add_child(star)

	return {"root": root, "petals": petals, "star": star, "bloomed": false}


static func build_flat_bridge_plank(width: float, depth: float) -> Node3D:
	var root := Node3D.new()
	root.name = "PapanJembatan"
	var mat_wood := make_mat(Color(0.58, 0.38, 0.20), 0.82)
	var mat_plank := make_mat(Color(0.72, 0.50, 0.28), 0.78)
	var mat_gold := make_mat(Color(0.96, 0.78, 0.22), 0.35, 0.30)

	var base := BoxMesh.new()
	base.size = Vector3(width, 0.26, depth)
	_add_mesh(root, base, mat_wood, Vector3(0.0, -0.13, 0.0))

	var plank := BoxMesh.new()
	plank.size = Vector3(width - 0.16, 0.06, depth * 0.28)
	for i in range(3):
		var pz: float = -depth * 0.32 + float(i) * (depth * 0.32)
		_add_mesh(root, plank, mat_plank, Vector3(0.0, 0.02, pz))

	# Low decorative side trim rails (no tall posts!)
	var rail := BoxMesh.new()
	rail.size = Vector3(0.18, 0.18, depth)
	for side in [-1.0, 1.0]:
		_add_mesh(root, rail, mat_gold, Vector3(float(side) * (width * 0.5 - 0.10), 0.10, 0.0))
	return root

static func build_neutral_hub_pad() -> Node3D:
	var root := Node3D.new()
	root.name = "PulauTengahAman"
	var mat_wood := make_mat(Color(0.68, 0.48, 0.28), 0.76)
	var mat_rim := make_mat(Color(0.96, 0.82, 0.34), 0.38, 0.25)
	var mat_rip := make_mat(Color(0.92, 0.99, 1.0, 0.62), 0.25, 0.0, Color(0.85, 0.97, 1.0), 0.24)
	mat_rip.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA

	var disc := CylinderMesh.new()
	disc.top_radius = 1.50
	disc.bottom_radius = 1.44
	disc.height = 0.24
	_add_mesh(root, disc, mat_wood, Vector3(0.0, 0.08, 0.0))

	var rim := TorusMesh.new()
	rim.inner_radius = 1.24
	rim.outer_radius = 1.48
	_add_mesh(root, rim, mat_rim, Vector3(0.0, 0.21, 0.0))

	var rip := TorusMesh.new()
	rip.inner_radius = 1.56
	rip.outer_radius = 1.72
	_add_mesh(root, rip, mat_rip, Vector3(0.0, -0.02, 0.0))
	return root

static func build_decorative_water_lily(flower_color: Color) -> Node3D:
	var root := Node3D.new()
	root.name = "TerataiHias"
	var mat_leaf := make_mat(Color(0.20, 0.64, 0.28), 0.76)
	var mat_fl := make_mat(flower_color, 0.45, 0.05, flower_color, 0.18)
	var mat_ctr := make_mat(Color(1.0, 0.86, 0.20), 0.40)

	var pad := CylinderMesh.new()
	pad.top_radius = 0.92
	pad.bottom_radius = 0.88
	pad.height = 0.10
	_add_mesh(root, pad, mat_leaf, Vector3(0.0, 0.02, 0.0))

	var pet := make_sphere(0.20, 10, 8)
	for i in range(6):
		var a: float = float(i) * TAU / 6.0
		_add_mesh(root, pet, mat_fl, Vector3(cos(a) * 0.24, 0.14, sin(a) * 0.24), Vector3.ZERO, Vector3(1.15, 0.55, 0.85))
	_add_mesh(root, make_sphere(0.14, 10, 8), mat_ctr, Vector3(0.0, 0.18, 0.0))
	return root


# ============================================================================
# BAB 3: TAMAN CERMIN MATAHARI — SUN PILLAR, MIRROR, GUARDIAN SUNFLOWER, BEAM
# ============================================================================

static func build_sun_pillar() -> Node3D:
	var root := Node3D.new()
	root.name = "TiangMatahari"
	var mat_stone := make_mat(Color(0.86, 0.78, 0.62), 0.80)
	var mat_gold := make_mat(Color(0.96, 0.76, 0.18), 0.30, 0.45, Color(0.96, 0.76, 0.18), 0.25)
	var mat_sun := make_mat(Color(1.0, 0.92, 0.36), 0.15, 0.0, Color(1.0, 0.84, 0.18), 1.15)

	var col := CylinderMesh.new()
	col.top_radius = 0.46
	col.bottom_radius = 0.58
	col.height = 1.12
	_add_mesh(root, col, mat_stone, Vector3(0.0, 0.56, 0.0))

	var cap := CylinderMesh.new()
	cap.top_radius = 0.62
	cap.bottom_radius = 0.52
	cap.height = 0.16
	_add_mesh(root, cap, mat_gold, Vector3(0.0, 1.18, 0.0))

	var orb := make_sphere(0.46, 16, 12)
	_add_mesh(root, orb, mat_sun, Vector3(0.0, 1.65, 0.0))

	var ring := TorusMesh.new()
	ring.inner_radius = 0.56
	ring.outer_radius = 0.66
	_add_mesh(root, ring, mat_gold, Vector3(0.0, 1.65, 0.0), Vector3(PI * 0.5, 0.0, 0.0))
	return root

static func build_mirror_stand() -> Dictionary:
	var root := Node3D.new()
	root.name = "CerminBatu"
	root.add_child(make_contact_shadow(0.95, 0.40))
	var mat_base := make_mat(Color(0.68, 0.64, 0.58), 0.82)
	var mat_gold := make_mat(Color(0.96, 0.76, 0.18), 0.28, 0.50, Color(0.96, 0.76, 0.18), 0.20)
	var mat_glass := make_mat(Color(0.66, 0.92, 1.0), 0.08, 0.35, Color(0.55, 0.88, 1.0), 0.45)
	var mat_arrow := make_mat(Color(1.0, 0.84, 0.18), 0.20, 0.20, Color(1.0, 0.82, 0.16), 0.75)

	# Heavy round turntable pedestal
	var base := CylinderMesh.new()
	base.top_radius = 0.82
	base.bottom_radius = 0.92
	base.height = 0.34
	_add_mesh(root, base, mat_base, Vector3(0.0, 0.17, 0.0))

	# Rotating pivot (rotates cleanly in 90-degree increments around Y!)
	var pivot := Node3D.new()
	pivot.position = Vector3(0.0, 0.34, 0.0)
	root.add_child(pivot)

	var neck := CylinderMesh.new()
	neck.top_radius = 0.22
	neck.bottom_radius = 0.28
	neck.height = 0.55
	_add_mesh(pivot, neck, mat_gold, Vector3(0.0, 0.275, 0.0))

	# Golden mirror frame + bright blue glass facing -Z (forward direction of beam output!)
	var frame := BoxMesh.new()
	frame.size = Vector3(1.25, 1.38, 0.22)
	_add_mesh(pivot, frame, mat_gold, Vector3(0.0, 1.31, 0.0))

	var glass := BoxMesh.new()
	glass.size = Vector3(0.98, 1.10, 0.26)
	_add_mesh(pivot, glass, mat_glass, Vector3(0.0, 1.31, 0.0))

	# Crystal-clear Golden Aim Arrow pointing toward -Z so kids immediately see where light shoots!
	var arrow_shaft := BoxMesh.new()
	arrow_shaft.size = Vector3(0.24, 0.10, 0.55)
	_add_mesh(pivot, arrow_shaft, mat_arrow, Vector3(0.0, 0.12, -0.58))
	var arrow_tip := CylinderMesh.new()
	arrow_tip.top_radius = 0.02
	arrow_tip.bottom_radius = 0.30
	arrow_tip.height = 0.42
	_add_mesh(pivot, arrow_tip, mat_arrow, Vector3(0.0, 0.12, -0.96), Vector3(-PI * 0.5, 0.0, 0.0))

	var sh := make_blob_shadow(1.85)
	sh.position = Vector3(0.0, 0.03, 0.0)
	root.add_child(sh)
	return {"root": root, "pivot": pivot}

static func build_guardian_sunflower() -> Dictionary:
	var root := Node3D.new()
	root.name = "BungaPenjaga"
	root.add_child(make_contact_shadow(0.88, 0.38))
	var mat_stem := make_mat(Color(0.20, 0.62, 0.26), 0.78)
	var mat_center := make_mat(Color(0.46, 0.26, 0.12), 0.72)
	var mat_petal_dim := make_mat(Color(0.76, 0.64, 0.28), 0.65)
	var mat_white := make_mat(Color(0.98, 0.98, 0.98), 0.35)
	var mat_dark := make_mat(Color(0.14, 0.10, 0.10), 0.30)

	var pot := CylinderMesh.new()
	pot.top_radius = 0.76
	pot.bottom_radius = 0.62
	pot.height = 0.55
	_add_mesh(root, pot, make_mat(Color(0.74, 0.44, 0.24), 0.78), Vector3(0.0, 0.275, 0.0))

	var stem := CylinderMesh.new()
	stem.top_radius = 0.14
	stem.bottom_radius = 0.18
	stem.height = 1.15
	_add_mesh(root, stem, mat_stem, Vector3(0.0, 1.00, 0.0))

	var head := Node3D.new()
	head.position = Vector3(0.0, 1.65, 0.0)
	root.add_child(head)

	var core := make_sphere(0.48, 16, 12)
	_add_mesh(head, core, mat_center, Vector3.ZERO, Vector3.ZERO, Vector3(1.0, 1.0, 0.55))

	# Two lush leaves along stem
	var leaf_m := load_glb_mesh("res://assets/models/sunflower_petal.glb")
	if leaf_m != null:
		_add_mesh(root, leaf_m, mat_stem, Vector3(-0.16, 0.92, 0.0), Vector3(0.0, 0.0, 1.1), Vector3(1.1, 1.1, 1.1))
		_add_mesh(root, leaf_m, mat_stem, Vector3(0.16, 0.80, 0.0), Vector3(0.0, 0.0, -1.1), Vector3(1.1, 1.1, 1.1))

	# Warm friendly smiling storybook face (cute dark shiny eyes + catchlights + rosy cheeks + smile!)
	var mat_blush := make_mat(Color(0.96, 0.52, 0.54), 0.72)
	for side in [-1.0, 1.0]:
		_add_mesh(head, make_sphere(0.068, 10, 8), mat_dark, Vector3(float(side) * 0.15, 0.07, 0.25))
		_add_mesh(head, make_sphere(0.026, 8, 6), mat_white, Vector3(float(side) * 0.15 + 0.02, 0.095, 0.305))
		_add_mesh(head, make_sphere(0.055, 8, 6), mat_blush, Vector3(float(side) * 0.24, -0.04, 0.22), Vector3.ZERO, Vector3(1.25, 0.75, 0.45))
	var sm := TorusMesh.new()
	sm.inner_radius = 0.045
	sm.outer_radius = 0.068
	_add_mesh(head, sm, mat_dark, Vector3(0.0, -0.06, 0.255), Vector3(PI * 0.5, 0.0, 0.0), Vector3(1.2, 0.65, 0.5))

	var petals: Array[MeshInstance3D] = []
	var pet_glb := load_glb_mesh("res://assets/models/sunflower_petal.glb")
	for i in range(12):
		var ang: float = float(i) * TAU / 12.0
		var pmi: MeshInstance3D
		if pet_glb != null:
			pmi = _add_mesh(head, pet_glb, mat_petal_dim, Vector3(cos(ang) * 0.42, sin(ang) * 0.42, -0.04), Vector3(0.0, 0.0, ang - PI * 0.5), Vector3(1.05, 1.05, 1.05))
		else:
			pmi = _add_mesh(head, make_sphere(0.28, 10, 8), mat_petal_dim, Vector3(cos(ang) * 0.58, sin(ang) * 0.58, -0.04), Vector3.ZERO, Vector3(0.75, 0.75, 0.38))
		petals.append(pmi)

	return {"root": root, "head": head, "petals": petals, "bloomed": false}

static func build_moss_blocker() -> Node3D:
	var root := Node3D.new()
	root.name = "SemakLumut"
	var mat_moss := make_mat(Color(0.38, 0.26, 0.54), 0.78)
	var mat_leaf := make_mat(Color(0.24, 0.58, 0.32), 0.76)
	var sph := make_sphere(0.75, 14, 10)
	_add_mesh(root, sph, mat_moss, Vector3(0.0, 0.72, 0.0), Vector3.ZERO, Vector3(1.25, 1.35, 1.15))
	_add_mesh(root, sph, mat_leaf, Vector3(-0.48, 0.58, 0.22), Vector3.ZERO, Vector3(0.75, 0.85, 0.75))
	_add_mesh(root, sph, mat_leaf, Vector3(0.48, 0.62, -0.18), Vector3.ZERO, Vector3(0.75, 0.90, 0.75))
	var badge := Sprite3D.new()
	badge.texture = load("res://assets/ui/ico_quest_bang.png") if ResourceLoader.exists("res://assets/ui/ico_quest_bang.png") else null
	badge.pixel_size = 0.0074
	badge.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	badge.position = Vector3(0.0, 2.25, 0.0)
	root.add_child(badge)
	return root

static func build_sunbeam_segment() -> Node3D:
	var root := Node3D.new()
	root.name = "SinarMatahari"
	var mat_outer := make_mat(Color(1.0, 0.88, 0.24, 0.62), 0.10, 0.0, Color(1.0, 0.86, 0.20), 1.05)
	mat_outer.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	var mat_core := make_mat(Color(1.0, 0.99, 0.85), 0.05, 0.0, Color(1.0, 0.98, 0.80), 1.40)

	# Unit-length cylinders oriented along -Z so scale.z = exact segment length!
	var outer := CylinderMesh.new()
	outer.top_radius = 0.22
	outer.bottom_radius = 0.22
	outer.height = 1.0
	var omi := _add_mesh(root, outer, mat_outer, Vector3(0.0, 0.0, -0.5), Vector3(PI * 0.5, 0.0, 0.0))
	omi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF

	var core := CylinderMesh.new()
	core.top_radius = 0.09
	core.bottom_radius = 0.09
	core.height = 1.0
	var cmi := _add_mesh(root, core, mat_core, Vector3(0.0, 0.0, -0.5), Vector3(PI * 0.5, 0.0, 0.0))
	cmi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	return root

# ============================================================================
# CHAPTER 4: GUDANG RAHASIA KOKO 3D BUILDERS
# ============================================================================

static func build_village_item(item_type: String, scale_mult: float = 1.0) -> Node3D:
	var root := Node3D.new()
	root.name = "Item_" + item_type
	var holder := Node3D.new()
	holder.scale = Vector3.ONE * scale_mult
	root.add_child(holder)

	if item_type == "buah":
		# Glossy Red Apple (Bulat Merah) with brown stem & bright green leaf
		var mat_apple := make_mat(Color(0.92, 0.16, 0.18), 0.25, 0.05, Color(0.55, 0.08, 0.08), 0.12)
		var mat_stem := make_mat(Color(0.42, 0.24, 0.12), 0.85)
		var mat_leaf := make_mat(Color(0.22, 0.78, 0.28), 0.55)
		_add_mesh(holder, make_sphere(0.44, 18, 14), mat_apple, Vector3(0.0, 0.44, 0.0), Vector3.ZERO, Vector3(1.06, 0.96, 1.06))
		var stem := CylinderMesh.new()
		stem.top_radius = 0.045
		stem.bottom_radius = 0.06
		stem.height = 0.24
		_add_mesh(holder, stem, mat_stem, Vector3(0.0, 0.92, 0.0), Vector3(0.0, 0.0, -0.18))
		_add_mesh(holder, make_sphere(0.18, 10, 8), mat_leaf, Vector3(0.18, 0.94, 0.0), Vector3(0.0, 0.0, -0.45), Vector3(1.3, 0.42, 0.7))
	elif item_type == "kue":
		# Golden Square Cake / Gift Box (Kotak Emas) with red ribbon cross & top bow
		var mat_box := make_mat(Color(0.98, 0.78, 0.22), 0.35, 0.05, Color(0.65, 0.45, 0.05), 0.12)
		var mat_ribbon := make_mat(Color(0.92, 0.22, 0.26), 0.30, 0.05)
		var box_m := BoxMesh.new()
		box_m.size = Vector3(0.76, 0.68, 0.76)
		_add_mesh(holder, box_m, mat_box, Vector3(0.0, 0.36, 0.0))
		var lid_m := BoxMesh.new()
		lid_m.size = Vector3(0.82, 0.14, 0.82)
		_add_mesh(holder, lid_m, mat_box, Vector3(0.0, 0.72, 0.0))
		var rib1 := BoxMesh.new()
		rib1.size = Vector3(0.85, 0.76, 0.16)
		_add_mesh(holder, rib1, mat_ribbon, Vector3(0.0, 0.40, 0.0))
		var rib2 := BoxMesh.new()
		rib2.size = Vector3(0.16, 0.76, 0.85)
		_add_mesh(holder, rib2, mat_ribbon, Vector3(0.0, 0.40, 0.0))
		for side in [-1.0, 1.0]:
			var sf: float = float(side)
			_add_mesh(holder, make_sphere(0.14, 10, 8), mat_ribbon, Vector3(sf * 0.16, 0.88, 0.0), Vector3(0.0, 0.0, -sf * 0.35), Vector3(1.25, 0.75, 0.65))
	else:
		# Sky-Blue 5-Pointed Star Toy (Bintang Biru) with warm gold button center
		var mat_star := make_mat(Color(0.24, 0.66, 0.98), 0.24, 0.10, Color(0.12, 0.42, 0.82), 0.22)
		var mat_center := make_mat(Color(1.0, 0.88, 0.26), 0.20, 0.20, Color(0.95, 0.78, 0.15), 0.25)
		var star_core := Node3D.new()
		star_core.position = Vector3(0.0, 0.50, 0.0)
		holder.add_child(star_core)
		_add_mesh(star_core, make_sphere(0.24, 14, 10), mat_star, Vector3.ZERO, Vector3.ZERO, Vector3(1.0, 1.0, 0.55))
		var cone := CylinderMesh.new()
		cone.top_radius = 0.02
		cone.bottom_radius = 0.18
		cone.height = 0.38
		for i in range(5):
			var ang: float = float(i) * TAU / 5.0
			var px: float = sin(ang) * 0.30
			var py: float = cos(ang) * 0.30
			_add_mesh(star_core, cone, mat_star, Vector3(px, py, 0.0), Vector3(0.0, 0.0, -ang))
		_add_mesh(star_core, make_sphere(0.14, 12, 10), mat_center, Vector3(0.0, 0.0, 0.12), Vector3.ZERO, Vector3(1.0, 1.0, 0.55))

	return root

static func build_leaf_bundle() -> Node3D:
	var root := Node3D.new()
	root.name = "BungkusanDaun"
	var mat_leaf := make_mat(Color(0.24, 0.66, 0.32), 0.72)
	var mat_leaf2 := make_mat(Color(0.32, 0.76, 0.38), 0.68)
	var mat_tie := make_mat(Color(0.96, 0.78, 0.24), 0.35, 0.10, Color(0.85, 0.65, 0.15), 0.18)
	_add_mesh(root, make_sphere(0.58, 16, 12), mat_leaf, Vector3(0.0, 0.52, 0.0), Vector3.ZERO, Vector3(1.12, 0.92, 1.08))
	for i in range(4):
		var ang: float = float(i) * PI * 0.5 + 0.4
		_add_mesh(root, make_sphere(0.26, 10, 8), mat_leaf2, Vector3(cos(ang) * 0.24, 1.06, sin(ang) * 0.24), Vector3(0.35, ang, 0.0), Vector3(0.75, 1.25, 0.45))
	var tie := TorusMesh.new()
	tie.inner_radius = 0.24
	tie.outer_radius = 0.34
	_add_mesh(root, tie, mat_tie, Vector3(0.0, 0.88, 0.0))
	var badge := Sprite3D.new()
	badge.texture = load("res://assets/ui/ico_quest_bang.png") if ResourceLoader.exists("res://assets/ui/ico_quest_bang.png") else null
	badge.pixel_size = 0.0072
	badge.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	badge.position = Vector3(0.0, 1.85, 0.0)
	root.add_child(badge)
	return root

static func build_sorting_basket(item_type: String) -> Dictionary:
	var root := Node3D.new()
	root.name = "Keranjang_" + item_type
	root.add_child(make_contact_shadow(0.95, 0.40))
	var mat_wicker := make_mat(Color(0.72, 0.48, 0.24), 0.82)
	var mat_rim := make_mat(Color(0.56, 0.35, 0.16), 0.80)
	var mat_inner := make_mat(Color(0.36, 0.22, 0.10), 0.92)
	var mat_sign := make_mat(Color(0.98, 0.94, 0.84), 0.65)
	var mat_accent := make_mat(Color(0.92, 0.22, 0.22), 0.35)
	if item_type == "kue":
		mat_accent = make_mat(Color(0.98, 0.76, 0.18), 0.35)
	elif item_type == "mainan":
		mat_accent = make_mat(Color(0.24, 0.64, 0.98), 0.35)

	# Woven tapered basket tub
	var tub := CylinderMesh.new()
	tub.top_radius = 1.22
	tub.bottom_radius = 0.92
	tub.height = 1.15
	_add_mesh(root, tub, mat_wicker, Vector3(0.0, 0.58, 0.0))

	# Dark recessed basket interior
	var inner_c := CylinderMesh.new()
	inner_c.top_radius = 1.06
	inner_c.bottom_radius = 0.90
	inner_c.height = 0.18
	_add_mesh(root, inner_c, mat_inner, Vector3(0.0, 1.10, 0.0))

	# Woven rim + decorative accent band
	var rim := TorusMesh.new()
	rim.inner_radius = 1.06
	rim.outer_radius = 1.30
	_add_mesh(root, rim, mat_rim, Vector3(0.0, 1.15, 0.0))

	var band := TorusMesh.new()
	band.inner_radius = 0.98
	band.outer_radius = 1.16
	_add_mesh(root, band, mat_accent, Vector3(0.0, 0.72, 0.0))

	# Side handles
	var handle_m := TorusMesh.new()
	handle_m.inner_radius = 0.16
	handle_m.outer_radius = 0.26
	for side in [-1.0, 1.0]:
		var sf: float = float(side)
		_add_mesh(root, handle_m, mat_rim, Vector3(sf * 1.18, 1.18, 0.0), Vector3(0.0, 0.0, PI * 0.5))

	# Front wooden sign plaque with clear 3D miniature emblem!
	var plaque := BoxMesh.new()
	plaque.size = Vector3(1.16, 0.92, 0.12)
	_add_mesh(root, plaque, mat_sign, Vector3(0.0, 0.58, 1.12), Vector3(-0.18, 0.0, 0.0))
	var frame_top := BoxMesh.new()
	frame_top.size = Vector3(1.24, 0.12, 0.15)
	_add_mesh(root, frame_top, mat_accent, Vector3(0.0, 1.02, 1.04), Vector3(-0.18, 0.0, 0.0))

	var emb_scale: float = 0.56 if item_type == "kue" else 0.66
	var emblem := build_village_item(item_type, emb_scale)
	emblem.position = Vector3(0.0, 0.28, 1.34)
	root.add_child(emblem)

	# Stack root inside basket where sorted items land and stay visible!
	var stack_root := Node3D.new()
	stack_root.name = "StackRoot"
	stack_root.position = Vector3(0.0, 1.08, 0.0)
	root.add_child(stack_root)

	return {"root": root, "stack_root": stack_root, "item_type": item_type, "count": 0}

static func build_wooden_crate(scale_mult: float = 1.0) -> Node3D:
	var root := Node3D.new()
	root.add_child(make_contact_shadow(0.82 * scale_mult, 0.38))
	var mat_wood := make_tex_mat("res://assets/textures/wood_plank_albedo.png", "res://assets/textures/wood_plank_normal.png", Color(0.94, 0.86, 0.76), Vector3(1.5, 1.5, 1.0), 0.84)
	var mat_frame := make_mat(Color(0.46, 0.28, 0.14), 0.85)
	var s: float = 1.25 * scale_mult
	var core := BoxMesh.new()
	core.size = Vector3(s, s, s)
	_add_mesh(root, core, mat_wood, Vector3(0.0, s * 0.5, 0.0))
	var strip := BoxMesh.new()
	strip.size = Vector3(s * 1.05, s * 0.14, s * 1.05)
	_add_mesh(root, strip, mat_frame, Vector3(0.0, s * 0.12, 0.0))
	_add_mesh(root, strip, mat_frame, Vector3(0.0, s * 0.88, 0.0))
	return root

static func build_lantern_post() -> Node3D:
	var root := Node3D.new()
	root.add_child(make_contact_shadow(0.55, 0.38))
	var mat_wood := make_mat(Color(0.44, 0.27, 0.14), 0.84)
	var mat_glow := make_mat(Color(1.0, 0.90, 0.42), 0.15, 0.0, Color(1.0, 0.84, 0.30), 1.35)
	var post := CylinderMesh.new()
	post.top_radius = 0.14
	post.bottom_radius = 0.20
	post.height = 3.2
	_add_mesh(root, post, mat_wood, Vector3(0.0, 1.6, 0.0))
	var arm := BoxMesh.new()
	arm.size = Vector3(0.85, 0.14, 0.14)
	_add_mesh(root, arm, mat_wood, Vector3(0.32, 3.05, 0.0))
	var jar := CylinderMesh.new()
	jar.top_radius = 0.20
	jar.bottom_radius = 0.22
	jar.height = 0.46
	_add_mesh(root, jar, mat_glow, Vector3(0.66, 2.66, 0.0))
	var cap := CylinderMesh.new()
	cap.top_radius = 0.14
	cap.bottom_radius = 0.24
	cap.height = 0.14
	_add_mesh(root, cap, mat_wood, Vector3(0.66, 2.94, 0.0))
	return root

static func build_secret_star_chest() -> Dictionary:
	var root := Node3D.new()
	root.name = "PetiRahasia"
	var mat_body := make_mat(Color(0.95, 0.45, 0.72), 0.42)
	var mat_gold := make_mat(Color(1.0, 0.84, 0.20), 0.22, 0.25, Color(0.92, 0.74, 0.12), 0.25)
	var body := BoxMesh.new()
	body.size = Vector3(1.10, 0.62, 0.78)
	_add_mesh(root, body, mat_body, Vector3(0.0, 0.31, 0.0))
	var band := BoxMesh.new()
	band.size = Vector3(1.16, 0.14, 0.84)
	_add_mesh(root, band, mat_gold, Vector3(0.0, 0.56, 0.0))

	var lid_pivot := Node3D.new()
	lid_pivot.position = Vector3(0.0, 0.62, -0.39)
	root.add_child(lid_pivot)
	var lid := BoxMesh.new()
	lid.size = Vector3(1.12, 0.24, 0.80)
	_add_mesh(lid_pivot, lid, mat_body, Vector3(0.0, 0.12, 0.39))
	var clasp := BoxMesh.new()
	clasp.size = Vector3(0.22, 0.22, 0.10)
	_add_mesh(lid_pivot, clasp, mat_gold, Vector3(0.0, 0.04, 0.80))
	var lid_star := build_star_coin()
	lid_star.position = Vector3(0.0, 0.30, 0.40)
	lid_star.scale = Vector3.ONE * 0.45
	lid_pivot.add_child(lid_star)

	var star := build_star_coin()
	star.position = Vector3(0.0, 0.55, 0.0)
	star.scale = Vector3.ONE * 0.85
	star.visible = false
	root.add_child(star)
	return {"root": root, "lid": lid_pivot, "star": star, "opened": false}

static func build_hollow_tree_backdrop() -> Node3D:
	var root := Node3D.new()
	root.name = "HollowTreeBackdrop"
	var mat_bark := make_toon_mat(Color(0.44, 0.27, 0.15), 0.90, 0.0, Color.BLACK, 0.0, 0.18)
	var mat_inner := make_tex_mat("res://assets/textures/wood_plank_albedo.png", "res://assets/textures/wood_plank_normal.png", Color(0.88, 0.76, 0.62), Vector3(2.0, 2.0, 1.0), 0.84)
	var mat_canopy := make_toon_mat(Color(0.22, 0.58, 0.26), 0.86, 0.0, Color.BLACK, 0.0, 0.22)
	var trunk_glb := load_glb_mesh("res://assets/models/great_tree_trunk.glb")
	var canopy_glb := load_glb_mesh("res://assets/models/great_tree_canopy.glb")

	for side in [-1.0, 1.0]:
		var sf: float = float(side)
		if trunk_glb != null:
			_add_mesh(root, trunk_glb, mat_bark, Vector3(sf * 7.6, 0.0, 0.0), Vector3(0.0, sf * 0.6, sf * 0.06), Vector3(0.76, 0.96, 0.76))
		else:
			var trunk := CylinderMesh.new()
			trunk.top_radius = 1.65
			trunk.bottom_radius = 2.35
			trunk.height = 8.2
			_add_mesh(root, trunk, mat_bark, Vector3(sf * 7.6, 3.9, 0.0), Vector3(0.0, 0.0, sf * 0.14))
		var beam := BoxMesh.new()
		beam.size = Vector3(0.55, 6.2, 0.55)
		_add_mesh(root, beam, mat_inner, Vector3(sf * 5.6, 3.0, 0.6))
		if canopy_glb != null:
			_add_mesh(root, canopy_glb, mat_canopy, Vector3(sf * 6.8, 7.2, -0.4), Vector3(0.0, sf * 0.9, 0.0), Vector3(0.82, 0.72, 0.76))
		else:
			_add_mesh(root, make_sphere(2.8, 16, 12), mat_canopy, Vector3(sf * 6.8, 7.8, -0.4), Vector3.ZERO, Vector3(1.25, 0.82, 1.0))

	var top_beam := BoxMesh.new()
	top_beam.size = Vector3(14.8, 0.95, 1.25)
	_add_mesh(root, top_beam, mat_inner, Vector3(0.0, 6.4, -0.2))
	if canopy_glb != null:
		_add_mesh(root, canopy_glb, mat_canopy, Vector3(0.0, 7.6, -0.6), Vector3(0.0, 0.4, 0.0), Vector3(1.05, 0.66, 0.78))
	else:
		_add_mesh(root, make_sphere(3.2, 16, 12), mat_canopy, Vector3(0.0, 8.3, -0.6), Vector3.ZERO, Vector3(1.65, 0.72, 1.0))
	return root

# ============================================================================
# CHAPTER 5: POHON BESAR DI TENGAH HUTAN 3D BUILDERS
# ============================================================================

static func build_great_tree() -> Dictionary:
	var root := Node3D.new()
	root.name = "PohonBesar"
	root.add_child(make_contact_shadow(3.10, 0.44))
	var mat_bark := make_mat(Color(0.42, 0.25, 0.14), 0.90)
	var mat_chilly := make_mat(Color(0.44, 0.56, 0.80), 0.78)
	var mat_heart_dim := make_mat(Color(0.55, 0.62, 0.78), 0.45)
	var mat_gold := make_mat(Color(1.0, 0.86, 0.22), 0.20, 0.15, Color(1.0, 0.82, 0.16), 0.85)

	# Sculpted Ancient Gnarled Trunk with Flared Buttress Roots & Organic Boughs!
	var trunk_glb := load_glb_mesh("res://assets/models/great_tree_trunk.glb")
	if trunk_glb != null:
		_add_mesh(root, trunk_glb, mat_bark, Vector3.ZERO)
	else:
		var trunk := CylinderMesh.new()
		trunk.top_radius = 1.75
		trunk.bottom_radius = 2.65
		trunk.height = 5.4
		_add_mesh(root, trunk, mat_bark, Vector3(0.0, 2.6, 0.0))

	# Glowing Crystal Heart Emblem framed by golden ring in the center of the trunk
	var heart_frame := TorusMesh.new()
	heart_frame.inner_radius = 0.56
	heart_frame.outer_radius = 0.72
	_add_mesh(root, heart_frame, mat_gold, Vector3(0.0, 2.45, 2.02), Vector3(PI * 0.5, 0.0, 0.0))
	var heart_orb := _add_mesh(root, make_sphere(0.54, 16, 12), mat_heart_dim, Vector3(0.0, 2.45, 2.05), Vector3.ZERO, Vector3(1.0, 1.08, 0.55))

	# 3 Distinct Organic Sculpted Canopy Clusters (Left, Right, Center) + 3 Hanging Branch Lanterns!
	var canopy_glb := load_glb_mesh("res://assets/models/great_tree_canopy.glb")
	var flower_glb := load_glb_mesh("res://assets/models/garden_flower.glb")
	var canopy_left: Array[MeshInstance3D] = []
	var canopy_right: Array[MeshInstance3D] = []
	var canopy_center: Array[MeshInstance3D] = []
	var blossoms_left: Array[MeshInstance3D] = []
	var blossoms_right: Array[MeshInstance3D] = []
	var blossoms_center: Array[MeshInstance3D] = []
	var lanterns: Array[MeshInstance3D] = []

	var left_pts: Array = [Vector3(-3.4, 4.9, 0.3), Vector3(-2.3, 5.9, -0.2)]
	for idx_l in range(left_pts.size()):
		var p: Vector3 = left_pts[idx_l]
		var cm: Mesh = canopy_glb if canopy_glb != null else make_sphere(1.85, 16, 12)
		canopy_left.append(_add_mesh(root, cm, mat_chilly, p, Vector3(0.0, float(idx_l) * 1.1, 0.0), Vector3(1.22, 1.08, 1.12)))
		var bm: Mesh = flower_glb if flower_glb != null else make_sphere(0.36, 10, 8)
		var bl := _add_mesh(root, bm, mat_gold, p + Vector3(0.0, 0.15, 1.55), Vector3(PI * 0.4, 0.0, 0.0), Vector3(1.5, 1.5, 1.5))
		bl.visible = false
		blossoms_left.append(bl)

	var right_pts: Array = [Vector3(3.4, 4.9, 0.3), Vector3(2.3, 5.9, -0.2)]
	for idx_r in range(right_pts.size()):
		var p: Vector3 = right_pts[idx_r]
		var cm: Mesh = canopy_glb if canopy_glb != null else make_sphere(1.85, 16, 12)
		canopy_right.append(_add_mesh(root, cm, mat_chilly, p, Vector3(0.0, float(idx_r) * 1.3 + 0.6, 0.0), Vector3(1.22, 1.08, 1.12)))
		var bm: Mesh = flower_glb if flower_glb != null else make_sphere(0.36, 10, 8)
		var bl := _add_mesh(root, bm, mat_gold, p + Vector3(0.0, 0.15, 1.55), Vector3(PI * 0.4, 0.0, 0.0), Vector3(1.5, 1.5, 1.5))
		bl.visible = false
		blossoms_right.append(bl)

	var center_pts: Array = [Vector3(0.0, 6.3, 0.15), Vector3(-1.1, 5.6, 0.75), Vector3(1.1, 5.6, 0.75)]
	for idx_c in range(center_pts.size()):
		var p: Vector3 = center_pts[idx_c]
		var cm: Mesh = canopy_glb if canopy_glb != null else make_sphere(1.95, 16, 12)
		canopy_center.append(_add_mesh(root, cm, mat_chilly, p, Vector3(0.0, float(idx_c) * 0.9, 0.0), Vector3(1.30, 1.12, 1.15)))
		var bm: Mesh = flower_glb if flower_glb != null else make_sphere(0.40, 10, 8)
		var bl := _add_mesh(root, bm, mat_gold, p + Vector3(0.0, 0.10, 1.65), Vector3(PI * 0.4, 0.0, 0.0), Vector3(1.6, 1.6, 1.6))
		bl.visible = false
		blossoms_center.append(bl)

	# 3 Hanging Branch Lanterns (left, right, center) matching book_ch5.png!
	var lan_cyl := CylinderMesh.new()
	lan_cyl.top_radius = 0.22
	lan_cyl.bottom_radius = 0.26
	lan_cyl.height = 0.56
	var lan_pts: Array = [Vector3(-3.4, 3.2, 1.5), Vector3(3.4, 3.2, 1.5), Vector3(0.0, 4.1, 1.9)]
	for lp in lan_pts:
		lanterns.append(_add_mesh(root, lan_cyl, mat_heart_dim, lp))

	return {
		"root": root,
		"heart": heart_orb,
		"lanterns": lanterns,
		"canopy_left": canopy_left,
		"canopy_right": canopy_right,
		"canopy_center": canopy_center,
		"blossoms_left": blossoms_left,
		"blossoms_right": blossoms_right,
		"blossoms_center": blossoms_center,
	}

static func build_warmth_crystal_pillar() -> Dictionary:
	var root := Node3D.new()
	root.name = "KristalNada"
	var mat_stone := make_mat(Color(0.84, 0.78, 0.66), 0.82)
	var mat_dim := make_mat(Color(0.42, 0.62, 0.92), 0.25, 0.15, Color(0.20, 0.38, 0.70), 0.25)
	var base := CylinderMesh.new()
	base.top_radius = 0.56
	base.bottom_radius = 0.74
	base.height = 1.15
	_add_mesh(root, base, mat_stone, Vector3(0.0, 0.58, 0.0))

	var crystal := _add_mesh(root, make_sphere(0.48, 16, 12), mat_dim, Vector3(0.0, 1.65, 0.0), Vector3.ZERO, Vector3(0.85, 1.25, 0.85))
	var ring := TorusMesh.new()
	ring.inner_radius = 0.55
	ring.outer_radius = 0.66
	var ring_mi := _add_mesh(root, ring, mat_dim, Vector3(0.0, 1.65, 0.0), Vector3(PI * 0.5, 0.0, 0.0))
	return {"root": root, "crystal": crystal, "ring": ring_mi, "lit": false}

static func build_frost_mist_cloud() -> Node3D:
	var root := Node3D.new()
	root.name = "KabutDingin"
	var mat_mist := make_toon_mat(Color(0.46, 0.34, 0.78), 0.42, 0.08, Color(0.32, 0.22, 0.66), 0.38, 0.48)
	var mist_glb := load_glb_mesh("res://assets/models/shadow_mist.glb")
	if mist_glb != null:
		_add_mesh(root, mist_glb, mat_mist, Vector3(0.0, 0.05, 0.0), Vector3.ZERO, Vector3(1.25, 1.25, 1.25))
	else:
		var sph := make_sphere(0.70, 14, 10)
		_add_mesh(root, sph, mat_mist, Vector3(0.0, 1.05, 0.0), Vector3.ZERO, Vector3(1.35, 1.05, 1.25))
	var badge := Sprite3D.new()
	badge.texture = load("res://assets/ui/ico_quest_bang.png") if ResourceLoader.exists("res://assets/ui/ico_quest_bang.png") else null
	badge.pixel_size = 0.0068
	badge.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	badge.position = Vector3(0.0, 2.05, 0.0)
	root.add_child(badge)
	return root

static func build_lotus_water_basin() -> Node3D:
	var root := Node3D.new()
	root.name = "KolamMiniTeratai"
	var mat_stone := make_toon_mat(Color(0.84, 0.78, 0.66), 0.85, 0.0, Color.BLACK, 0.0, 0.20)
	var mat_water := make_toon_mat(Color(0.24, 0.72, 0.94), 0.20, 0.0, Color(0.14, 0.52, 0.74), 0.18, 0.35)
	var rim := TorusMesh.new()
	rim.inner_radius = 1.05
	rim.outer_radius = 1.32
	_add_mesh(root, rim, mat_stone, Vector3(0.0, 0.16, 0.0), Vector3.ZERO, Vector3(1.0, 0.65, 1.0))
	var pool := CylinderMesh.new()
	pool.top_radius = 1.12
	pool.bottom_radius = 1.12
	pool.height = 0.16
	_add_mesh(root, pool, mat_water, Vector3(0.0, 0.09, 0.0))
	return root

static func build_root_vine_mesh(length: float) -> Dictionary:
	var root := Node3D.new()
	var mat_dim := make_mat(Color(0.45, 0.36, 0.28), 0.85)
	var cyl := CylinderMesh.new()
	cyl.top_radius = 0.21
	cyl.bottom_radius = 0.21
	cyl.height = length
	var mi := _add_mesh(root, cyl, mat_dim, Vector3(0.0, 0.13, -length * 0.5), Vector3(PI * 0.5, 0.0, 0.0))
	return {"root": root, "mesh": mi}

static func build_secret_star_mushroom() -> Dictionary:
	var root := Node3D.new()
	root.name = "JamurRahasia"
	var mat_stem := make_mat(Color(0.98, 0.94, 0.86), 0.65)
	var mat_cap := make_mat(Color(0.95, 0.38, 0.72), 0.38, 0.05, Color(0.65, 0.15, 0.45), 0.22)
	var mat_spot := make_mat(Color(1.0, 0.90, 0.28), 0.22, 0.15, Color(0.95, 0.80, 0.18), 0.35)
	var stem := CylinderMesh.new()
	stem.top_radius = 0.26
	stem.bottom_radius = 0.34
	stem.height = 0.65
	_add_mesh(root, stem, mat_stem, Vector3(0.0, 0.32, 0.0))
	var cap := _add_mesh(root, make_sphere(0.68, 16, 12), mat_cap, Vector3(0.0, 0.78, 0.0), Vector3.ZERO, Vector3(1.15, 0.68, 1.15))
	for i in range(4):
		var ang: float = float(i) * PI * 0.5 + 0.3
		_add_mesh(root, make_sphere(0.13, 8, 8), mat_spot, Vector3(cos(ang) * 0.45, 0.95, sin(ang) * 0.45))
	var star := build_star_coin()
	star.position = Vector3(0.0, 0.85, 0.0)
	star.scale = Vector3.ONE * 0.85
	star.visible = false
	root.add_child(star)
	return {"root": root, "cap": cap, "star": star, "opened": false}
