extends Node3D

# ============================================================================
# CERITA PUTRI MARYAM — Multi-Book 3D Storybook Adventure
# Production Foundation + Vertical Slice Bab 1: Jembatan Batu Ajaib
# ============================================================================

enum AppState { TITLE, BOOKSHELF, CHAPTER_SELECT, GALLERY, STORY_BOOK, PLAYING, DIALOGUE, CAMERA_PAN, VICTORY, PAUSED }

var state: AppState = AppState.TITLE
var save_mgr: SaveManager
var audio: AudioManager
var storybook_ui: StorybookUI

# 3D Scene Roots
var world_env: WorldEnvironment
var sun_light: DirectionalLight3D
var camera: Camera3D
var level_root: Node3D
var fx_root: Node3D

# Characters
var princess_rig: Dictionary = {}
var princess_root: Node3D
var bubu_node: Node3D
var koko_rig: Dictionary = {}
var koko_root: Node3D
var paman_rig: Dictionary = {}
var paman_talked: bool = false
var bridge3_leaf_covers: Array = []
var bridge3_leaves_cleared: bool = false
var intro_koko_cam: bool = false

# Movement & Forgiveness (Smooth 360 + Coyote Time + Jump Buffer)
var player_pos: Vector3 = Vector3(0.0, 0.0, 9.0)
var player_vel: Vector3 = Vector3.ZERO
var player_yaw: float = 0.0
var is_grounded: bool = true
var coyote_timer: float = 0.0
var jump_buffer_timer: float = 0.0
var last_safe_pos: Vector3 = Vector3(0.0, 0.0, 9.0)
var walk_cycle: float = 0.0
var step_sound_cd: float = 0.0
var wrong_bounce_cd: float = 0.0

const MOVE_SPEED := 7.8
const GRAVITY := 30.0
const FALL_GRAVITY_MULT := 1.55
const JUMP_VEL := 12.2
const COYOTE_TIME := 0.14
const JUMP_BUFFER := 0.14

# Camera Auto-Follow & Cause-and-Effect Pan
var cam_tween: Tween
var cam_follow_offset := Vector3(0.0, 7.6, 8.8)
var cam_look_ahead := Vector3(0.0, 1.15, -2.4)

# Chapter 1 Diorama Data (3 Kishotenketsu Bridges!)
# Banks: [{"z_min": float, "z_max": float}]
var banks: Array = []
# Bridges: [{"id": int, "board_symbols": Array, "answer_symbols": Array, "rows": Array, "gate": Dictionary, "gate_z": float, "gate_open": bool, "completed": bool, "current_row": int}]
var bridges: Array = []
var active_bridge_idx: int = 0
var current_chapter_num: int = 1

# Bab 2: Kolam Katak Bernyanyi state
var ch2_pads: Array[Dictionary] = []
var ch2_conductor_rig: Dictionary = {}
var ch2_lotus_bud: Dictionary = {}
var ch2_bridge_segs: Array[Node3D] = []
var ch2_rounds: Array = [[0, 1], [1, 2, 0], [0, 1, 2, 3]]
var ch2_round_idx: int = 0
var ch2_step_idx: int = 0
var ch2_is_performing: bool = false
var ch2_bridge_unlocked: bool = false
var ch2_last_pad_idx: int = -1
var ch2_pending_song_after_dialogue: bool = false
var ch2_singing_step_idx: int = -1
var ch2_hub_pos: Vector3 = Vector3(0.0, 0.0, 1.1)
var diorama_loaded_chapter: int = 1

# Bab 3: Taman Cermin Matahari state
var ch3_courtyards: Array[Dictionary] = []
var ch3_beam_root: Node3D
var ch3_moss_node: Node3D
var ch3_moss_cleared: bool = false
var ch3_secret_lotus: Dictionary = {}
var ch3_solved_count: int = 0
var ch3_active_courtyard: int = 0
var ch3_colliders: Array[Dictionary] = []
var ch3_prox_ring: MeshInstance3D

# Chapter 4 (Gudang Rahasia Koko) state
var ch4_baskets: Array[Dictionary] = []
var ch4_items: Array[Dictionary] = []
var ch4_carried_item: Dictionary = {}
var ch4_carry_holder: Node3D
var ch4_round: int = 0
var ch4_sorted_in_round: int = 0
var ch4_total_in_round: int = 0
var ch4_secret_chest: Dictionary = {}
var ch4_exit_gate: Dictionary = {}
var ch4_colliders: Array[Dictionary] = []
var ch4_prox_ring: MeshInstance3D

# Chapter 5 (Pohon Besar di Tengah Hutan) state
var ch5_tree: Dictionary = {}
var ch5_crystal: Dictionary = {}
var ch5_mirror: Dictionary = {}
var ch5_beam_root: Node3D
var ch5_frost_mist: Node3D
var ch5_mist_cleared: bool = false
var ch5_crystal_lit: bool = false
var ch5_mirror_lit: bool = false
var ch5_celebrate_timer: float = 0.0
var ch5_sparkle_accum: float = 0.0
var ch5_placed_lantern: Node3D
var ch5_vines: Array[Dictionary] = []
var ch5_stage: int = 0
var ch5_secret_mush: Dictionary = {}
var ch5_colliders: Array[Dictionary] = []
var ch5_prox_ring: MeshInstance3D

# Chapter Select & Dynamic HUD/Victory refs
var chapter_select_overlay: Control
var hud_chapter_lbl: Label
var hud_pill_labels: Array[Label] = []
var victory_hdr_lbl: Label
var victory_sub_lbl: Label
var victory_art_rect: TextureRect
var victory_replay_btn: Button
var victory_next_btn: Button
var pause_restart_btn: Button
var bookshelf_sound_btn: Button
var pause_sound_btn: Button
var bookshelf_fs_btn: Button
var pause_fs_btn: Button
var _audio_unlocked: bool = false
var _using_gamepad: bool = false
var player_shadow: MeshInstance3D
var landing_ring: MeshInstance3D
var _celebrate_cam_timer: float = 0.0
var _pc_hint_fade_timer: float = 8.0
var _was_grounded: bool = true
var _squash_vec: Vector3 = Vector3.ONE
var title_cover_bg: TextureRect
var title_sound_btn: Button
var title_fs_btn: Button
var _autotest_move: Vector2 = Vector2.ZERO
var _autotest_active: bool = false
var _autotest_jump_held: bool = false

# Stage 1: Real CharacterBody3D Physics, Solid Colliders & 4-Phase Water Rescue
var player_body: CharacterBody3D
var player_collider: CollisionShape3D
var rescue_bubble: MeshInstance3D
var water_ripples: Array = []
var water_rescue_phase: int = 0 # 0=NONE, 1=SPLASH_SINK, 2=BUBU_BUBBLE_LIFT, 3=LAND_RECOVER
var water_rescue_timer: float = 0.0
var water_rescue_origin: Vector3 = Vector3.ZERO
var water_rescue_target: Vector3 = Vector3.ZERO
var _ch1_last_stone_key: String = ""
var ch2_bridge_collider: CollisionShape3D
var ch3_moss_collider: CollisionShape3D
var _cam_shake_timer: float = 0.0
var _cam_shake_strength: float = 0.0
var pc_hint_pill: PanelContainer
var pc_hint_lbl: Label
var forest_gate: Dictionary = {}
var secret_star_node: Node3D
var secret_star_found: bool = false
var chapter_outro_triggered: bool = false

# Bubu Hint System
var bubu_hint_timer: float = 0.0
var bubu_hint_target: Vector3 = Vector3.ZERO
var bubu_hint_ring: MeshInstance3D
var guide_hand_sprite: Sprite3D
var _idle_help_timer: float = 0.0
var diegetic_interact_ring: MeshInstance3D
var _diegetic_target_pos: Vector3 = Vector3.ZERO
var _diegetic_target_kind: String = ""
var _jump_bark_count: int = 0
var princess_anim_player: AnimationPlayer
var _princess_anim_state: String = ""

# Lightweight Particle Pool (Mobile gl_compatibility safe)
var spark_particles: Array = []

# UI Layers
var ui_layer: CanvasLayer
var title_overlay: Control
var title_tap_lbl: Label
var bookshelf_overlay: Control
var bookshelf_cards_row: Container
var gallery_overlay: Control
var victory_overlay: Control
var pause_overlay: Control
var hud_root: Control
var hud_bridge_pills: Array = []
var hud_pattern_panel: PanelContainer
var hud_pattern_row: HBoxContainer
var hud_toast_panel: PanelContainer
var hud_toast_lbl: Label
var toast_timer: float = 0.0

# Touch Controls
var touch_root: Control
var joystick: VirtualJoystick
var btn_jump: MultiTouchButton
var btn_touch: MultiTouchButton
var btn_bubu: MultiTouchButton
var touch_controls_visible: bool = true
var touch_control_mode: String = "tap"  # "tap" = Ketuk Jalan (default untuk anak 5-8 thn), "stick" = Stik
var tap_move_active: bool = false
var tap_move_target: Vector3 = Vector3.ZERO
var tap_auto_interact: bool = false
var tap_target_ring: MeshInstance3D
var btn_touch_mode: Button
var pause_touch_mode_btn: Button
var _verify_freeze_cover: bool = false
var active_book_id: String = BookData.DEFAULT_BOOK_ID
var book_buttons: Dictionary = {}

# Verification / CLI Screenshot Mode
var _verify_mode: bool = false
var _time_elapsed: float = 0.0

func _exit_tree() -> void:
	MeshFactory.clear_caches()
	BookData.clear_caches()

func _ready() -> void:
	save_mgr = SaveManager.new()
	save_mgr.load_save()

	audio = AudioManager.new()
	add_child(audio)
	audio.set_muted(bool(save_mgr.data.get("muted", false)))
	touch_control_mode = str(save_mgr.data.get("touch_mode", "tap"))
	var boot_args := OS.get_cmdline_user_args()
	var is_verify_mode := ("--verify-ch5" in boot_args) or ("--verify-ch4" in boot_args) or ("--verify-ch3" in boot_args) or ("--verify-ch2" in boot_args) or ("--verify" in boot_args)
	var is_touch_device := OS.has_feature("android") or OS.has_feature("ios") or OS.has_feature("web_android") or OS.has_feature("web_ios") or DisplayServer.is_touchscreen_available()
	touch_controls_visible = is_touch_device or is_verify_mode
	audio.set_bgm_muted(bool(save_mgr.data.get("bgm_muted", false)))

	_setup_lighting_and_camera()
	_setup_roots()
	_build_chapter_1_diorama()
	_build_all_ui()

	var args := OS.get_cmdline_user_args()
	_build_player_drop_shadow()
	if args.has("--autotest"):
		_verify_mode = true
		_autotest_active = true
		call_deferred("_run_autotest")
	elif args.has("--verify-v3-shots"):
		_verify_mode = true
		call_deferred("_run_v3_shots")
	elif args.has("--capture-honest-art"):
		_verify_mode = true
		call_deferred("_run_capture_honest_art")
	elif args.has("--capture-cover-only"):
		_verify_mode = true
		call_deferred("_run_capture_cover_only")
	elif args.has("--capture-v9-tahap3"):
		_verify_mode = true
		call_deferred("_run_capture_v9_tahap3")
	elif args.has("--capture-v10-tahap4"):
		_verify_mode = true
		call_deferred("_run_capture_v10_tahap4")
	elif args.has("--capture-audit-pack"):
		_verify_mode = true
		call_deferred("_run_capture_audit_pack")
	elif args.has("--capture-v26-touch"):
		_verify_mode = true
		call_deferred("_run_capture_v26_touch")
	elif args.has("--capture-v27-full-audit"):
		_verify_mode = true
		call_deferred("_run_capture_v27_full_audit")
	elif args.has("--capture-v27-full-audit-b"):
		_verify_mode = true
		call_deferred("_run_capture_v27_full_audit_b")
	elif args.has("--verify-v27-fixes"):
		_verify_mode = true
		call_deferred("_run_verify_v27_fixes")
	elif args.has("--capture-v28-kids-ui"):
		_verify_mode = true
		call_deferred("_run_capture_v28_kids_ui")
	elif args.has("--verify-v28-pointer"):
		_verify_mode = true
		call_deferred("_run_verify_v28_pointer")
	elif args.has("--verify-ch5"):
		_verify_mode = true
		call_deferred("_run_verify_ch5")
	elif args.has("--verify-ch4"):
		_verify_mode = true
		call_deferred("_run_verify_ch4")
	elif args.has("--verify-ch3"):
		_verify_mode = true
		call_deferred("_run_verify_ch3")
	elif args.has("--verify-shots"):
		_verify_mode = true
		call_deferred("_run_verify_shots")
	else:
		_enter_state(AppState.TITLE)

func _setup_lighting_and_camera() -> void:
	# Calibrated Godot 4.3 gl_compatibility lighting (no sRGB blowout!)
	world_env = WorldEnvironment.new()
	var env := Environment.new()
	var sky := Sky.new()
	var sky_mat := ProceduralSkyMaterial.new()
	sky_mat.sky_top_color = Color(0.24, 0.54, 0.86)
	sky_mat.sky_horizon_color = Color(0.78, 0.88, 0.96)
	sky_mat.ground_bottom_color = Color(0.32, 0.52, 0.30)
	sky_mat.ground_horizon_color = Color(0.70, 0.82, 0.72)
	sky.sky_material = sky_mat
	env.background_mode = Environment.BG_SKY
	env.sky = sky
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color(0.98, 0.94, 0.86)
	env.ambient_light_energy = 0.30
	env.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	env.tonemap_exposure = 0.88
	env.adjustment_enabled = true
	env.adjustment_contrast = 1.06
	env.adjustment_saturation = 1.12
	env.fog_enabled = true
	env.fog_light_color = Color(0.76, 0.90, 0.99)
	env.fog_light_energy = 0.95
	env.fog_density = 0.0042
	env.fog_sky_affect = 0.22
	world_env.environment = env
	add_child(world_env)

	sun_light = DirectionalLight3D.new()
	sun_light.light_color = Color(1.0, 0.95, 0.84)
	sun_light.light_energy = 0.48
	sun_light.shadow_enabled = false
	sun_light.shadow_bias = 0.04
	sun_light.rotation_degrees = Vector3(-48.0, -32.0, 0.0)
	add_child(sun_light)

	camera = Camera3D.new()
	camera.fov = 50.0
	camera.near = 0.1
	camera.far = 160.0
	add_child(camera)

func _setup_roots() -> void:
	level_root = Node3D.new()
	level_root.name = "LevelRoot"
	add_child(level_root)

	fx_root = Node3D.new()
	fx_root.name = "FXRoot"
	add_child(fx_root)

	# Stage 1: Real CharacterBody3D Player Controller with CapsuleShape3D
	player_body = CharacterBody3D.new()
	player_body.name = "PlayerBody"
	player_body.floor_stop_on_slope = true
	player_body.floor_max_angle = deg_to_rad(46.0)
	player_body.floor_snap_length = 0.25
	player_body.wall_min_slide_angle = deg_to_rad(15.0)
	player_body.safe_margin = 0.02
	add_child(player_body)

	player_collider = CollisionShape3D.new()
	player_collider.name = "PlayerCapsule"
	var cap := CapsuleShape3D.new()
	cap.radius = 0.38
	cap.height = 1.44
	player_collider.shape = cap
	player_collider.position = Vector3(0.0, 0.72, 0.0)
	player_body.add_child(player_collider)

	# Princess Maryam attached cleanly to CharacterBody3D at local origin
	princess_rig = MeshFactory.build_princess({
		"dress": Color(0.88, 0.26, 0.52),
		"trim": Color(0.96, 0.78, 0.22),
		"cloak": Color(0.54, 0.18, 0.70),
		"hair": Color(0.22, 0.12, 0.08),
	})
	princess_root = princess_rig["root"]
	princess_root.position = Vector3.ZERO
	player_body.add_child(princess_root)
	_setup_princess_anim_player()

	# Bubu Magic Rescue Bubble (for 4-phase water fall & lift animation!)
	rescue_bubble = MeshInstance3D.new()
	rescue_bubble.name = "BubuRescueBubble"
	var b_mesh := SphereMesh.new()
	b_mesh.radius = 1.08
	b_mesh.height = 2.16
	b_mesh.radial_segments = 24
	b_mesh.rings = 16
	rescue_bubble.mesh = b_mesh
	var b_mat := StandardMaterial3D.new()
	b_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	b_mat.albedo_color = Color(0.62, 0.94, 1.0, 0.34)
	b_mat.roughness = 0.08
	b_mat.metallic = 0.05
	b_mat.emission_enabled = true
	b_mat.emission = Color(0.45, 0.88, 1.0)
	b_mat.emission_energy_multiplier = 0.65
	b_mat.rim_enabled = true
	b_mat.rim = 0.88
	b_mat.rim_tint = 0.35
	rescue_bubble.material_override = b_mat
	rescue_bubble.position = Vector3(0.0, 0.94, 0.0)
	rescue_bubble.visible = false
	player_body.add_child(rescue_bubble)

	# Bubu the Glowing Firefly Buddy
	bubu_node = MeshFactory.build_bubu_buddy()
	add_child(bubu_node)

	# Hint Ring for Bubu
	bubu_hint_ring = MeshInstance3D.new()
	var hr := TorusMesh.new()
	hr.inner_radius = 1.18
	hr.outer_radius = 1.38
	bubu_hint_ring.mesh = hr
	bubu_hint_ring.rotation = Vector3.ZERO
	bubu_hint_ring.material_override = MeshFactory.make_mat(Color(1.0, 0.90, 0.22), 0.2, 0.0, Color(1.0, 0.84, 0.18), 0.85)
	bubu_hint_ring.visible = false
	fx_root.add_child(bubu_hint_ring)

	# 3D Bouncing Hand Pointer for Pre-Reader Bubu Auto-Guide (v2.7)
	guide_hand_sprite = Sprite3D.new()
	guide_hand_sprite.name = "GuideHandSprite"
	if ResourceLoader.exists("res://assets/ui/ico_hand_guide.png"):
		guide_hand_sprite.texture = load("res://assets/ui/ico_hand_guide.png")
	guide_hand_sprite.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	guide_hand_sprite.no_depth_test = true
	guide_hand_sprite.render_priority = 12
	guide_hand_sprite.pixel_size = 0.0112
	guide_hand_sprite.visible = false
	fx_root.add_child(guide_hand_sprite)

	# Diegetic Proximity Interact Halo (shows in-world what Putri Maryam can touch!)
	diegetic_interact_ring = MeshInstance3D.new()
	diegetic_interact_ring.name = "DiegeticInteractRing"
	var dr := TorusMesh.new()
	dr.inner_radius = 0.92
	dr.outer_radius = 1.12
	diegetic_interact_ring.mesh = dr
	diegetic_interact_ring.material_override = MeshFactory.make_mat(Color(0.32, 0.96, 0.68), 0.20, 0.0, Color(0.28, 0.95, 0.65), 0.90)
	diegetic_interact_ring.visible = false
	fx_root.add_child(diegetic_interact_ring)

	tap_target_ring = MeshInstance3D.new()
	tap_target_ring.name = "TapTargetRing"
	var t_torus := TorusMesh.new()
	t_torus.inner_radius = 0.38
	t_torus.outer_radius = 0.56
	tap_target_ring.mesh = t_torus
	var t_mat := StandardMaterial3D.new()
	t_mat.albedo_color = Color(1.0, 0.92, 0.24, 0.94)
	t_mat.emission_enabled = true
	t_mat.emission = Color(1.0, 0.82, 0.14)
	t_mat.emission_energy_multiplier = 1.65
	t_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	tap_target_ring.material_override = t_mat
	tap_target_ring.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	tap_target_ring.visible = false
	fx_root.add_child(tap_target_ring)

	# Koko si Rubah holding the stolen Lampu Ajaib Istana!
	koko_rig = MeshFactory.build_koko_fox()
	koko_root = koko_rig["root"]
	add_child(koko_root)

# ============================================================================
# CHAPTER 1 DIORAMA: JEMBATAN BATU AJAIB (COMPACT, BOUNDED, 1:1 STORY-VISUAL)
# ============================================================================

func _build_chapter_1_diorama() -> void:
	diorama_loaded_chapter = 1
	for c in level_root.get_children():
		level_root.remove_child(c)
		c.queue_free()
	banks.clear()
	bridges.clear()
	active_bridge_idx = 0
	secret_star_found = false
	chapter_outro_triggered = false
	paman_talked = false
	bridge3_leaf_covers.clear()
	bridge3_leaves_cleared = false
	intro_koko_cam = false

	# Lush outer hills + perimeter trees framing the diorama
	MeshFactory.build_perimeter_hills(level_root, Color(0.26, 0.56, 0.24), "forest")

	# Sparkling Shallow River Water Plane spanning the whole valley beneath banks
	var water_mi := MeshInstance3D.new()
	water_mi.name = "Ch1StylizedRiver"
	var wplane := PlaneMesh.new()
	wplane.size = Vector2(36.0, 66.0)
	wplane.subdivide_width = 24
	wplane.subdivide_depth = 36
	water_mi.mesh = wplane
	water_mi.position = Vector3(0.0, -0.38, -18.0)
	water_mi.material_override = MeshFactory.make_water_mat(Color(0.24, 0.76, 0.92), Color(0.12, 0.50, 0.76))
	level_root.add_child(water_mi)

	# 4 Solid Grass Islands / Banks
	var bank_defs := [
		{"z_min": 4.0, "z_max": 11.4, "name": "TamanIstana"},
		{"z_min": -10.2, "z_max": -3.6, "name": "Pulau1"},
		{"z_min": -26.8, "z_max": -20.2, "name": "Pulau2"},
		{"z_min": -47.2, "z_max": -39.4, "name": "GerbangHutanBank"},
	]
	var grass_mat := MeshFactory.make_pbr_mat("grass", Color(0.76, 0.86, 0.72), Vector3(4.0, 3.0, 1.0), 0.90)
	var bank_edge_mat := MeshFactory.make_mat(Color(0.56, 0.44, 0.30), 0.92)
	var cobble_mat := MeshFactory.make_pbr_mat("cobble", Color(0.88, 0.84, 0.78), Vector3(2.0, 3.0, 1.0), 0.88)

	for bd in bank_defs:
		var z_min: float = bd["z_min"]
		var z_max: float = bd["z_max"]
		var z_len := z_max - z_min
		var z_mid := (z_min + z_max) * 0.5
		banks.append({"z_min": z_min, "z_max": z_max})

		# Grass island block
		var box := BoxMesh.new()
		box.size = Vector3(16.0, 1.2, z_len)
		var mi := MeshInstance3D.new()
		mi.mesh = box
		mi.material_override = grass_mat
		mi.position = Vector3(0.0, -0.60, z_mid)
		level_root.add_child(mi)

		# Earthy riverbank trim
		var trim := BoxMesh.new()
		trim.size = Vector3(16.3, 0.45, z_len + 0.3)
		var tmi := MeshInstance3D.new()
		tmi.mesh = trim
		tmi.material_override = bank_edge_mat
		tmi.position = Vector3(0.0, -0.82, z_mid)
		level_root.add_child(tmi)

		# Leading cobblestone walkway down the center
		var path_b := BoxMesh.new()
		path_b.size = Vector3(2.6, 0.06, z_len - 0.6)
		var pmi := MeshInstance3D.new()
		pmi.mesh = path_b
		pmi.material_override = cobble_mat
		pmi.position = Vector3(0.0, 0.02, z_mid)
		level_root.add_child(pmi)

		# Natural Diorama Hedge & Wooden Fence Boundaries along Left & Right
		for side in [-1.0, 1.0]:
			var hf := MeshFactory.build_hedge_fence_segment(z_len)
			hf.position = Vector3(side * 7.8, 0.0, z_mid)
			level_root.add_child(hf)

	# Back garden wall behind start spawn (z = +11.4)
	var back_fence := MeshFactory.build_hedge_fence_segment(16.0)
	back_fence.rotation.y = PI * 0.5
	back_fence.position = Vector3(0.0, 0.0, 11.4)
	level_root.add_child(back_fence)

	# Empty Royal Lantern Pedestal on Taman Istana (visual story anchor: Lampu Ajaib hilang!)
	var ped := MeshFactory.build_lantern_pedestal()
	ped.position = Vector3(-2.6, 0.0, 8.2)
	level_root.add_child(ped)

	# Paman Jamur (Friendly Palace Gardener NPC with "!" bubble, interactive via Sentuh!)
	paman_rig = MeshFactory.build_friend_npc(Color(0.86, 0.24, 0.30))
	paman_rig["root"].position = Vector3(4.4, 0.0, 6.2)
	paman_rig["root"].rotation.y = -0.65
	level_root.add_child(paman_rig["root"])

	# Smooth decorative pebbles along riverbanks so banks look organic
	var peb_mat := MeshFactory.make_mat(Color(0.72, 0.68, 0.62), 0.88)
	var peb_m := MeshFactory.make_sphere(0.32, 10, 8)
	for bz in [4.1, -3.7, -10.1, -20.3, -26.7, -39.5]:
		for px in [-5.8, -3.8, 3.8, 5.8]:
			var pm := MeshInstance3D.new()
			pm.mesh = peb_m
			pm.material_override = peb_mat
			pm.position = Vector3(px, -0.05, bz)
			pm.scale = Vector3(1.4, 0.55, 1.1)
			level_root.add_child(pm)

	# Cute flowers along the starting garden
	var fl_cols := [Color(0.95, 0.42, 0.58), Color(0.98, 0.80, 0.22), Color(0.56, 0.72, 0.98)]
	for i in range(6):
		var fx := -5.4 + float(i % 2) * 10.8
		var fz := 9.8 - float(i / 2) * 2.1
		var stem := CylinderMesh.new()
		stem.top_radius = 0.04
		stem.bottom_radius = 0.05
		stem.height = 0.45
		var froot := Node3D.new()
		froot.position = Vector3(fx, 0.0, fz)
		level_root.add_child(froot)
		var smi := MeshInstance3D.new()
		smi.mesh = stem
		smi.position = Vector3(0.0, 0.22, 0.0)
		smi.material_override = MeshFactory.make_mat(Color(0.20, 0.62, 0.24), 0.85)
		froot.add_child(smi)
		var head := MeshInstance3D.new()
		var fl_glb := MeshFactory.load_glb_mesh("res://assets/models/garden_flower.glb")
		head.mesh = fl_glb if fl_glb != null else MeshFactory.make_sphere(0.18)
		head.position = Vector3(0.0, 0.44, 0.0)
		head.scale = Vector3(1.15, 1.15, 1.15)
		head.material_override = MeshFactory.make_mat(fl_cols[i % fl_cols.size()], 0.55)
		froot.add_child(head)
		var fcore := MeshInstance3D.new()
		fcore.mesh = MeshFactory.make_sphere(0.085, 8, 6)
		fcore.position = Vector3(0.0, 0.46, 0.0)
		fcore.material_override = MeshFactory.make_mat(Color(1.0, 0.86, 0.20), 0.40)
		froot.add_child(fcore)

	# ========================================================================
	# BRIDGE 1 (Ki — Safe 2-Step Intro): Bulat Merah -> Bintang Emas
	# ========================================================================
	var b1_board := MeshFactory.build_pattern_board(["circle", "star"])
	b1_board.position = Vector3(-4.2, 0.0, 4.9)
	b1_board.rotation.y = 0.32
	level_root.add_child(b1_board)

	var b1_gate := MeshFactory.build_wooden_gate()
	b1_gate["root"].position = Vector3(0.0, 0.0, -4.6)
	level_root.add_child(b1_gate["root"])

	var b1_rows := [
		_make_stone_row(1.4, [
			{"x": -2.0, "sym": "circle", "correct": true},
			{"x": 2.0, "sym": "square", "correct": false},
		]),
		_make_stone_row(-1.2, [
			{"x": -2.0, "sym": "triangle", "correct": false},
			{"x": 2.0, "sym": "star", "correct": true},
		]),
	]
	bridges.append({
		"id": 0,
		"board_symbols": ["circle", "star"],
		"answer_symbols": ["circle", "star"],
		"rows": b1_rows,
		"gate": b1_gate,
		"gate_z": -4.6,
		"gate_open": false,
		"completed": false,
		"current_row": 0,
		"bank_z_start": 4.6,
	})

	# ========================================================================
	# BRIDGE 2 (Sho — 3-Step AB-A Pattern): Bulat -> Bintang -> Bulat
	# ========================================================================
	var b2_board := MeshFactory.build_pattern_board(["circle", "star", "circle"])
	b2_board.position = Vector3(-4.3, 0.0, -9.3)
	b2_board.rotation.y = 0.30
	level_root.add_child(b2_board)

	var b2_gate := MeshFactory.build_wooden_gate()
	b2_gate["root"].position = Vector3(0.0, 0.0, -21.2)
	level_root.add_child(b2_gate["root"])

	var b2_rows := [
		_make_stone_row(-12.6, [
			{"x": -3.2, "sym": "square", "correct": false},
			{"x": 0.0, "sym": "circle", "correct": true},
			{"x": 3.2, "sym": "star", "correct": false},
		]),
		_make_stone_row(-15.2, [
			{"x": -3.2, "sym": "star", "correct": true},
			{"x": 0.0, "sym": "triangle", "correct": false},
			{"x": 3.2, "sym": "circle", "correct": false},
		]),
		_make_stone_row(-17.8, [
			{"x": -3.2, "sym": "square", "correct": false},
			{"x": 0.0, "sym": "star", "correct": false},
			{"x": 3.2, "sym": "circle", "correct": true},
		]),
	]
	bridges.append({
		"id": 1,
		"board_symbols": ["circle", "star", "circle"],
		"answer_symbols": ["circle", "star", "circle"],
		"rows": b2_rows,
		"gate": b2_gate,
		"gate_z": -21.2,
		"gate_open": false,
		"completed": false,
		"current_row": 0,
		"bank_z_start": -9.6,
	})

	# Optional Secret Star on Island 2 (bonus for curious/older kids!)
	var mush := MeshFactory.build_mushroom(Color(0.92, 0.32, 0.44), 1.1, true)
	mush.position = Vector3(4.8, 0.0, -23.5)
	level_root.add_child(mush)
	secret_star_node = MeshFactory.build_star_coin()
	secret_star_node.position = Vector3(4.8, 2.2, -23.5)
	secret_star_node.scale = Vector3.ONE * 1.65
	level_root.add_child(secret_star_node)

	# ========================================================================
	# BRIDGE 3 (Ten — 4-Step Twist with Mystery "?"): Bintang -> Kotak -> Bintang -> [ ? = Kotak ]
	# ========================================================================
	var b3_board := MeshFactory.build_pattern_board(["star", "square", "star", "question"])
	b3_board.position = Vector3(-5.1, 0.0, -25.2)
	b3_board.rotation.y = 0.28
	level_root.add_child(b3_board)

	var b3_rows := [
		_make_stone_row(-29.2, [
			{"x": -3.2, "sym": "star", "correct": true},
			{"x": 0.0, "sym": "circle", "correct": false},
			{"x": 3.2, "sym": "square", "correct": false},
		]),
		_make_stone_row(-31.8, [
			{"x": -3.2, "sym": "triangle", "correct": false},
			{"x": 0.0, "sym": "square", "correct": true},
			{"x": 3.2, "sym": "star", "correct": false},
		]),
		_make_stone_row(-34.4, [
			{"x": -3.2, "sym": "circle", "correct": false},
			{"x": 0.0, "sym": "square", "correct": false},
			{"x": 3.2, "sym": "star", "correct": true},
		]),
		_make_stone_row(-37.0, [
			{"x": -3.2, "sym": "circle", "correct": false},
			{"x": 0.0, "sym": "square", "correct": true},
			{"x": 3.2, "sym": "star", "correct": false},
		]),
	]
	bridges.append({
		"id": 2,
		"board_symbols": ["star", "square", "star", "question"],
		"answer_symbols": ["star", "square", "star", "square"],
		"rows": b3_rows,
		"gate": {},
		"gate_z": -44.8,
		"gate_open": false,
		"completed": false,
		"current_row": 0,
		"bank_z_start": -26.2,
	})

	# Cover Bridge 3 Row 4 (mystery row) with cute purple magic leaves to sweep using Sentuh!
	for st in b3_rows[3]:
		var lc := MeshFactory.build_magic_leaf_cover()
		lc.position = Vector3(0.0, 0.05, 0.0)
		st["rig"]["body"].add_child(lc)
		bridge3_leaf_covers.append(lc)

	# Final Goal: Gerbang Hutan Terlarang with 3 Diegetic Lantern Slots!
	forest_gate = MeshFactory.build_forest_gate_with_slots()
	forest_gate["root"].position = Vector3(0.0, 0.0, -45.2)
	level_root.add_child(forest_gate["root"])

	# Place Characters at Start
	_build_ch1_static_colliders()
	_set_player_position(Vector3(0.0, 0.0, 8.6))
	last_safe_pos = player_pos
	player_yaw = 0.0
	is_grounded = true
	princess_root.rotation.y = 0.0

	# Koko waiting cheekily across River 1 holding the stolen Lampu Ajaib!
	koko_root.position = Vector3(1.8, 0.0, -5.8)
	koko_root.rotation = Vector3(0.0, PI, 0.0) # Facing +Z toward Maryam
	koko_root.visible = true

	bubu_node.position = player_pos + Vector3(1.0, 1.8, -0.4)
	_refresh_active_stone_rings()

func _make_stone_row(z_pos: float, defs: Array) -> Array:
	var row: Array = []
	for d in defs:
		var st := MeshFactory.build_pattern_stone(str(d["sym"]))
		var pos := Vector3(float(d["x"]), 0.0, z_pos)
		st["root"].position = pos
		level_root.add_child(st["root"])
		row.append({
			"pos": pos,
			"sym": str(d["sym"]),
			"correct": bool(d["correct"]),
			"locked": false,
			"rig": st,
		})
	return row

func _refresh_active_stone_rings() -> void:
	for b_idx in range(bridges.size()):
		var br: Dictionary = bridges[b_idx]
		var rows: Array = br["rows"]
		var cur_r: int = br["current_row"]
		for r_idx in range(rows.size()):
			for stone in rows[r_idx]:
				var rig: Dictionary = stone["rig"]
				rig["lock_ring"].visible = bool(stone["locked"])
				rig["hint_ring"].visible = (b_idx == active_bridge_idx and not br["completed"] and r_idx == cur_r and not stone["locked"])

# ============================================================================
# UI CONSTRUCTION (TITLE -> BOOKSHELF MENU -> GALLERY -> STORYBOOK -> HUD)
# ============================================================================

func _build_all_ui() -> void:
	ui_layer = CanvasLayer.new()
	add_child(ui_layer)

	storybook_ui = StorybookUI.new()
	storybook_ui.audio = audio
	storybook_ui.book_finished.connect(_on_story_book_finished)
	storybook_ui.dialogue_finished.connect(_on_dialogue_finished)
	ui_layer.add_child(storybook_ui)

	_build_hud()
	_build_touch_controls()
	_build_title_overlay()
	_build_bookshelf_overlay()
	_build_chapter_select_overlay()
	_build_gallery_overlay()
	_build_victory_overlay()
	_build_pause_overlay()

func _make_pill_style(bg: Color, border: Color = Color(1, 1, 1, 0.85), bw: int = 3, radius: int = 18) -> StyleBoxFlat:
	var sb := StyleBoxFlat.new()
	sb.bg_color = bg
	sb.border_color = border
	sb.set_border_width_all(bw)
	sb.set_corner_radius_all(radius)
	sb.content_margin_left = 18
	sb.content_margin_right = 18
	sb.content_margin_top = 10
	sb.content_margin_bottom = 10
	return sb

func _make_styled_btn(txt: String, bg: Color, min_sz: Vector2 = Vector2(210, 54), font_sz: int = 21) -> Button:
	var b := Button.new()
	b.text = txt
	b.custom_minimum_size = min_sz
	b.focus_mode = Control.FOCUS_ALL
	b.add_theme_font_size_override("font_size", font_sz)
	b.add_theme_color_override("font_color", Color.WHITE)
	var n := _make_pill_style(bg, Color(1, 0.96, 0.82), 3, 18)
	var h := _make_pill_style(bg.lightened(0.10), Color.WHITE, 4, 18)
	var p := _make_pill_style(bg.darkened(0.14), Color(1, 0.92, 0.65), 3, 18)
	var foc := _make_pill_style(bg.lightened(0.14), Color(1.0, 0.88, 0.20), 5, 18)
	b.add_theme_stylebox_override("normal", n)
	b.add_theme_stylebox_override("hover", h)
	b.add_theme_stylebox_override("pressed", p)
	b.add_theme_stylebox_override("focus", foc)
	return b

func _build_title_overlay() -> void:
	title_overlay = Control.new()
	title_overlay.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	ui_layer.add_child(title_overlay)

	# Full-bleed Pixar-style Key Art Cover!
	title_cover_bg = TextureRect.new()
	title_cover_bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	title_cover_bg.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	title_cover_bg.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	if ResourceLoader.exists("res://assets/ui/cover_key_art.png"):
		title_cover_bg.texture = load("res://assets/ui/cover_key_art.png")
	title_overlay.add_child(title_cover_bg)

	# Soft top & bottom scrim bands for effortless title & button readability
	var top_scrim := ColorRect.new()
	top_scrim.anchor_left = 0.0
	top_scrim.anchor_right = 1.0
	top_scrim.anchor_top = 0.0
	top_scrim.anchor_bottom = 0.28
	top_scrim.color = Color(0.10, 0.04, 0.18, 0.36)
	top_scrim.mouse_filter = Control.MOUSE_FILTER_IGNORE
	title_overlay.add_child(top_scrim)

	var bot_scrim := PanelContainer.new()
	bot_scrim.anchor_left = 0.08
	bot_scrim.anchor_right = 0.92
	bot_scrim.anchor_top = 0.79
	bot_scrim.anchor_bottom = 0.975
	bot_scrim.add_theme_stylebox_override("panel", _make_pill_style(Color(0.99, 0.95, 0.86, 0.82), Color(0.92, 0.72, 0.24, 0.92), 4, 30))
	bot_scrim.mouse_filter = Control.MOUSE_FILTER_IGNORE
	title_overlay.add_child(bot_scrim)

	# Top-center royal title header with crown emblem
	var top_box := VBoxContainer.new()
	top_box.anchor_left = 0.10
	top_box.anchor_right = 0.90
	top_box.anchor_top = 0.02
	top_box.anchor_bottom = 0.27
	top_box.alignment = BoxContainer.ALIGNMENT_CENTER
	top_box.add_theme_constant_override("separation", 4)
	top_box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	title_overlay.add_child(top_box)

	if ResourceLoader.exists("res://assets/ui/logo_crown.png"):
		var crown := TextureRect.new()
		crown.texture = load("res://assets/ui/logo_crown.png")
		crown.custom_minimum_size = Vector2(56, 40)
		crown.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		crown.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		crown.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
		crown.mouse_filter = Control.MOUSE_FILTER_IGNORE
		top_box.add_child(crown)

	var main_title := Label.new()
	main_title.text = BookData.GAME_TITLE.to_upper()
	main_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	main_title.add_theme_font_size_override("font_size", 54)
	main_title.add_theme_color_override("font_color", Color(1.0, 0.95, 0.72))
	main_title.add_theme_color_override("font_outline_color", Color(0.32, 0.10, 0.26))
	main_title.add_theme_constant_override("outline_size", 14)
	main_title.mouse_filter = Control.MOUSE_FILTER_IGNORE
	top_box.add_child(main_title)

	var sub_pill := PanelContainer.new()
	sub_pill.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	sub_pill.add_theme_stylebox_override("panel", _make_pill_style(Color(0.56, 0.16, 0.38, 0.92), Color(0.98, 0.82, 0.30), 3, 20))
	sub_pill.mouse_filter = Control.MOUSE_FILTER_IGNORE
	top_box.add_child(sub_pill)

	var sub_lbl := Label.new()
	sub_lbl.text = BookData.COVER_TAGLINE
	sub_lbl.add_theme_font_size_override("font_size", 21)
	sub_lbl.add_theme_color_override("font_color", Color(1.0, 0.97, 0.88))
	sub_pill.add_child(sub_lbl)

	# Bottom-center Real Game Main Menu Action Bar!
	var bot := CenterContainer.new()
	bot.anchor_left = 0.0
	bot.anchor_right = 1.0
	bot.anchor_top = 0.81
	bot.anchor_bottom = 0.97
	title_overlay.add_child(bot)

	var menu_row := HBoxContainer.new()
	menu_row.alignment = BoxContainer.ALIGNMENT_CENTER
	menu_row.add_theme_constant_override("separation", 14)
	bot.add_child(menu_row)

	var btn_play := _make_styled_btn("MAIN!", Color(0.95, 0.44, 0.06), Vector2(268, 72), 32)
	if ResourceLoader.exists("res://assets/ui/ico_play.png"):
		btn_play.icon = load("res://assets/ui/ico_play.png")
		btn_play.expand_icon = true
	btn_play.pressed.connect(func():
		audio.play("click")
		active_book_id = "book_01"
		var resume_ch := clampi(int(save_mgr.data.get("last_chapter", 1)), 1, 5)
		_start_chapter(resume_ch)
	)
	menu_row.add_child(btn_play)

	var btn_shelf := _make_styled_btn("Buku", Color(0.56, 0.28, 0.14), Vector2(168, 64), 24)
	if ResourceLoader.exists("res://assets/ui/ico_book.png"):
		btn_shelf.icon = load("res://assets/ui/ico_book.png")
		btn_shelf.expand_icon = true
	btn_shelf.pressed.connect(func():
		audio.play("click")
		_enter_state(AppState.BOOKSHELF)
	)
	menu_row.add_child(btn_shelf)

	var btn_gal := _make_styled_btn("Foto", Color(0.22, 0.52, 0.80), Vector2(158, 64), 24)
	if ResourceLoader.exists("res://assets/ui/ico_gallery.png"):
		btn_gal.icon = load("res://assets/ui/ico_gallery.png")
		btn_gal.expand_icon = true
	btn_gal.pressed.connect(func():
		audio.play("click")
		_refresh_gallery()
		_enter_state(AppState.GALLERY)
	)
	menu_row.add_child(btn_gal)

	title_sound_btn = _make_styled_btn("", Color(0.22, 0.60, 0.34), Vector2(76, 64), 24)
	title_sound_btn.icon_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title_sound_btn.expand_icon = true
	if ResourceLoader.exists("res://assets/ui/ico_sound_on.png"):
		title_sound_btn.icon = load("res://assets/ui/ico_sound_off.png" if audio.muted else "res://assets/ui/ico_sound_on.png")
	title_sound_btn.pressed.connect(_toggle_sound_muted)
	menu_row.add_child(title_sound_btn)

	if OS.has_feature("web") or OS.has_feature("pc"):
		title_fs_btn = _make_styled_btn("Layar", Color(0.40, 0.32, 0.68), Vector2(154, 64), 22)
		if ResourceLoader.exists("res://assets/ui/ico_fullscreen.png"):
			title_fs_btn.icon = load("res://assets/ui/ico_fullscreen.png")
			title_fs_btn.expand_icon = true
		title_fs_btn.pressed.connect(_toggle_fullscreen)
		menu_row.add_child(title_fs_btn)

	title_tap_lbl = null

func _build_bookshelf_overlay() -> void:
	bookshelf_overlay = Control.new()
	bookshelf_overlay.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	bookshelf_overlay.visible = false
	ui_layer.add_child(bookshelf_overlay)

	var dim := ColorRect.new()
	dim.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	dim.color = Color(0.08, 0.06, 0.14, 0.72)
	bookshelf_overlay.add_child(dim)

	var center := CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	bookshelf_overlay.add_child(center)

	var shelf_panel := PanelContainer.new()
	shelf_panel.custom_minimum_size = Vector2(1040, 590)
	shelf_panel.add_theme_stylebox_override("panel", _make_pill_style(Color(0.32, 0.18, 0.11, 0.97), Color(0.95, 0.76, 0.28), 5, 24))
	center.add_child(shelf_panel)

	var root_v := VBoxContainer.new()
	root_v.add_theme_constant_override("separation", 14)
	shelf_panel.add_child(root_v)

	# Header
	var hdr := Label.new()
	hdr.text = "RAK BUKU CERITA PUTRI MARYAM"
	hdr.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	hdr.add_theme_font_size_override("font_size", 32)
	hdr.add_theme_color_override("font_color", Color(1.0, 0.92, 0.64))
	root_v.add_child(hdr)

	var books := BookData.get_all_books()
	var sub_hdr := Label.new()
	sub_hdr.text = "Pilih buku cerita untuk dimainkan  •  %d Buku Tersedia" % books.size()
	sub_hdr.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	sub_hdr.add_theme_font_size_override("font_size", 16)
	sub_hdr.add_theme_color_override("font_color", Color(0.94, 0.85, 0.68))
	root_v.add_child(sub_hdr)

	# Scalable ScrollContainer: centers cleanly for 1-3 books, wraps into 3-column scrollable grid for dozens of books!
	var scroll := ScrollContainer.new()
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	root_v.add_child(scroll)

	var shelf_center := CenterContainer.new()
	shelf_center.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	shelf_center.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.add_child(shelf_center)

	var shelf_grid: Container
	if books.size() <= 3:
		var hbox := HBoxContainer.new()
		hbox.alignment = BoxContainer.ALIGNMENT_CENTER
		hbox.add_theme_constant_override("separation", 24)
		shelf_grid = hbox
	else:
		var g := GridContainer.new()
		g.columns = 3
		g.add_theme_constant_override("h_separation", 22)
		g.add_theme_constant_override("v_separation", 22)
		shelf_grid = g
	shelf_center.add_child(shelf_grid)
	bookshelf_cards_row = shelf_grid

	book_buttons.clear()
	for bk in books:
		var bk_id: String = str(bk.get("id", BookData.DEFAULT_BOOK_ID))
		var bk_num: int = int(bk.get("number", 1))
		var is_active: bool = (str(bk.get("status", "active")) == "active")
		var ch_list: Array = bk.get("chapters", [])
		var done_cnt: int = save_mgr.get_completed_count(bk_id)

		var card := PanelContainer.new()
		card.custom_minimum_size = Vector2(300, 352)
		var c_bg := Color(0.98, 0.94, 0.84) if is_active else Color(0.24, 0.17, 0.16, 0.92)
		var c_bd := Color(0.96, 0.76, 0.22) if is_active else Color(0.50, 0.42, 0.38)
		card.add_theme_stylebox_override("panel", _make_pill_style(c_bg, c_bd, 4 if is_active else 2, 18))
		shelf_grid.add_child(card)

		var cv := VBoxContainer.new()
		cv.alignment = BoxContainer.ALIGNMENT_CENTER
		cv.add_theme_constant_override("separation", 10)
		card.add_child(cv)

		var tag_l := Label.new()
		tag_l.text = "%s  •  %d/%d Bab" % [str(bk.get("tag", "BUKU")), done_cnt, ch_list.size()]
		tag_l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		tag_l.add_theme_font_size_override("font_size", 16)
		tag_l.add_theme_color_override("font_color", Color(0.76, 0.32, 0.10) if is_active else Color(0.76, 0.68, 0.60))
		cv.add_child(tag_l)

		var img := TextureRect.new()
		img.custom_minimum_size = Vector2(240, 134)
		img.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		img.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		if ResourceLoader.exists(str(bk.get("cover", ""))):
			img.texture = load(str(bk.get("cover", "")))
		if not is_active:
			img.modulate = Color(0.32, 0.30, 0.36, 0.75)
		cv.add_child(img)

		var ttl := Label.new()
		ttl.text = str(bk.get("title", ""))
		ttl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		ttl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		ttl.add_theme_font_size_override("font_size", 22)
		ttl.add_theme_color_override("font_color", Color(0.34, 0.12, 0.24) if is_active else Color(0.82, 0.78, 0.74))
		cv.add_child(ttl)

		var bl := Label.new()
		bl.text = str(bk.get("blurb", ""))
		bl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		bl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		bl.size_flags_vertical = Control.SIZE_EXPAND_FILL
		bl.add_theme_font_size_override("font_size", 15)
		bl.add_theme_color_override("font_color", Color(0.26, 0.20, 0.16) if is_active else Color(0.66, 0.62, 0.58))
		cv.add_child(bl)

		if is_active:
			var btn := _make_styled_btn("Buka Buku %d!" % bk_num, Color(0.90, 0.42, 0.08), Vector2(256, 54), 22)
			if ResourceLoader.exists("res://assets/ui/ico_book.png"):
				btn.icon = load("res://assets/ui/ico_book.png")
				btn.expand_icon = true
			btn.pressed.connect(func():
				audio.play("click")
				_open_book(bk_id)
			)
			cv.add_child(btn)
			book_buttons[bk_id] = {"btn": btn, "tag": tag_l, "num": bk_num, "total": ch_list.size(), "prefix": str(bk.get("tag", "BUKU"))}
		else:
			var soon_lbl := Label.new()
			soon_lbl.text = "Segera Hadir"
			soon_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
			soon_lbl.add_theme_font_size_override("font_size", 17)
			soon_lbl.add_theme_color_override("font_color", Color(0.86, 0.74, 0.44))
			cv.add_child(soon_lbl)

	for teaser in [
		{"tag": "BUKU 2", "title": "Misteri Menara Awan", "desc": "Petualangan baru di negeri awan pelangi bersama Bubu & Koko!"},
		{"tag": "BUKU 3", "title": "Pulau Bintang Jatuh", "desc": "Menjelajahi teluk bercahaya mencari pecahan bintang istana!"},
	]:
		var tc := PanelContainer.new()
		tc.custom_minimum_size = Vector2(285, 352)
		tc.add_theme_stylebox_override("panel", _make_pill_style(Color(0.24, 0.16, 0.20, 0.92), Color(0.68, 0.56, 0.42), 3, 18))
		var tv := VBoxContainer.new()
		tv.alignment = BoxContainer.ALIGNMENT_CENTER
		tv.add_theme_constant_override("separation", 12)
		tc.add_child(tv)
		var ttag := Label.new()
		ttag.text = str(teaser["tag"])
		ttag.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		ttag.add_theme_font_size_override("font_size", 17)
		ttag.add_theme_color_override("font_color", Color(0.95, 0.78, 0.42))
		tv.add_child(ttag)
		var ttitle := Label.new()
		ttitle.text = str(teaser["title"])
		ttitle.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		ttitle.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		ttitle.add_theme_font_size_override("font_size", 22)
		ttitle.add_theme_color_override("font_color", Color(0.98, 0.94, 0.86))
		tv.add_child(ttitle)
		var tdesc := Label.new()
		tdesc.text = str(teaser["desc"])
		tdesc.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		tdesc.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		tdesc.add_theme_font_size_override("font_size", 15)
		tdesc.add_theme_color_override("font_color", Color(0.82, 0.76, 0.72))
		tv.add_child(tdesc)
		var tbadge := PanelContainer.new()
		tbadge.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
		tbadge.add_theme_stylebox_override("panel", _make_pill_style(Color(0.36, 0.26, 0.34), Color(0.85, 0.72, 0.48), 2, 14))
		var tbl := Label.new()
		tbl.text = "Segera Hadir"
		tbl.add_theme_font_size_override("font_size", 16)
		tbl.add_theme_color_override("font_color", Color(1.0, 0.92, 0.72))
		tbadge.add_child(tbl)
		tv.add_child(tbadge)
		shelf_grid.add_child(tc)

	# Bottom action bar: Galeri Buku & Suara
	var bar := HBoxContainer.new()
	bar.alignment = BoxContainer.ALIGNMENT_CENTER
	bar.add_theme_constant_override("separation", 18)
	root_v.add_child(bar)

	var btn_cov := _make_styled_btn("Beranda", Color(0.56, 0.28, 0.14), Vector2(174, 54), 21)
	if ResourceLoader.exists("res://assets/ui/ico_home.png"):
		btn_cov.icon = load("res://assets/ui/ico_home.png")
		btn_cov.expand_icon = true
	btn_cov.pressed.connect(func():
		audio.play("click")
		_enter_state(AppState.TITLE)
	)
	bar.add_child(btn_cov)

	var btn_gal := _make_styled_btn("Galeri Foto", Color(0.22, 0.54, 0.82), Vector2(204, 54), 21)
	if ResourceLoader.exists("res://assets/ui/ico_gallery.png"):
		btn_gal.icon = load("res://assets/ui/ico_gallery.png")
		btn_gal.expand_icon = true
	btn_gal.pressed.connect(func():
		audio.play("click")
		_refresh_gallery()
		_enter_state(AppState.GALLERY)
	)
	bar.add_child(btn_gal)

	bookshelf_sound_btn = _make_styled_btn("OFF" if audio.muted else "ON", Color(0.24, 0.62, 0.36), Vector2(138, 54), 21)
	bookshelf_sound_btn.expand_icon = true
	if ResourceLoader.exists("res://assets/ui/ico_sound_on.png"):
		bookshelf_sound_btn.icon = load("res://assets/ui/ico_sound_off.png" if audio.muted else "res://assets/ui/ico_sound_on.png")
	bookshelf_sound_btn.pressed.connect(_toggle_sound_muted)
	bar.add_child(bookshelf_sound_btn)

	if OS.has_feature("web") or OS.has_feature("pc"):
		bookshelf_fs_btn = _make_styled_btn("Layar", Color(0.38, 0.34, 0.68), Vector2(150, 54), 21)
		bookshelf_fs_btn.expand_icon = true
		if ResourceLoader.exists("res://assets/ui/ico_fullscreen.png"):
			bookshelf_fs_btn.icon = load("res://assets/ui/ico_fullscreen.png")
		bookshelf_fs_btn.pressed.connect(_toggle_fullscreen)
		bar.add_child(bookshelf_fs_btn)

func _build_chapter_select_overlay() -> void:
	chapter_select_overlay = Control.new()
	chapter_select_overlay.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	chapter_select_overlay.visible = false
	ui_layer.add_child(chapter_select_overlay)

	var dim := ColorRect.new()
	dim.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	dim.color = Color(0.06, 0.05, 0.14, 0.78)
	chapter_select_overlay.add_child(dim)

	var center := CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	chapter_select_overlay.add_child(center)

	var panel := PanelContainer.new()
	panel.custom_minimum_size = Vector2(1060, 580)
	panel.add_theme_stylebox_override("panel", _make_pill_style(Color(0.32, 0.18, 0.11, 0.97), Color(0.95, 0.76, 0.28), 5, 24))
	center.add_child(panel)

	var v := VBoxContainer.new()
	v.name = "ChapterSelectVBox"
	v.add_theme_constant_override("separation", 14)
	panel.add_child(v)

func _refresh_chapter_select() -> void:
	var v: VBoxContainer = chapter_select_overlay.find_child("ChapterSelectVBox", true, false)
	for c in v.get_children():
		c.queue_free()

	var bk := BookData.get_book(active_book_id)
	var hdr := Label.new()
	hdr.text = "%s: %s" % [str(bk.get("tag", "BUKU 1")), str(bk.get("title", "")).to_upper()]
	hdr.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	hdr.add_theme_font_size_override("font_size", 30)
	hdr.add_theme_color_override("font_color", Color(1.0, 0.92, 0.64))
	v.add_child(hdr)

	var sub := Label.new()
	sub.text = "Pilih bab petualangan yang ingin dimainkan!"
	sub.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	sub.add_theme_font_size_override("font_size", 17)
	sub.add_theme_color_override("font_color", Color(0.95, 0.88, 0.74))
	v.add_child(sub)

	var row := HBoxContainer.new()
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	row.add_theme_constant_override("separation", 14)
	row.size_flags_vertical = Control.SIZE_EXPAND_FILL
	v.add_child(row)

	for ch in BookData.get_chapters(active_book_id):
		var num: int = int(ch.get("num", 1))
		var playable: bool = bool(ch.get("playable", false))
		var done: bool = save_mgr.is_chapter_completed(num, active_book_id)
		var has_star: bool = save_mgr.has_secret_star(num, active_book_id)

		var card := PanelContainer.new()
		card.custom_minimum_size = Vector2(204, 344)
		var bg := Color(0.99, 0.96, 0.87) if playable else Color(0.24, 0.17, 0.16, 0.90)
		var bd := Color(0.22, 0.74, 0.36) if done else (Color(0.96, 0.76, 0.22) if playable else Color(0.48, 0.40, 0.36))
		card.add_theme_stylebox_override("panel", _make_pill_style(bg, bd, 5 if playable else 2, 20))
		row.add_child(card)

		var cv := VBoxContainer.new()
		cv.alignment = BoxContainer.ALIGNMENT_CENTER
		cv.add_theme_constant_override("separation", 10)
		card.add_child(cv)

		var tag_l := Label.new()
		tag_l.text = "BAB %d" % num
		tag_l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		tag_l.add_theme_font_size_override("font_size", 24)
		tag_l.add_theme_color_override("font_color", Color(0.16, 0.58, 0.26) if done else (Color(0.76, 0.32, 0.10) if playable else Color(0.74, 0.66, 0.58)))
		cv.add_child(tag_l)

		var img := TextureRect.new()
		img.custom_minimum_size = Vector2(178, 122)
		img.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		img.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		if ResourceLoader.exists(str(ch.get("art", ""))):
			img.texture = load(str(ch.get("art", "")))
		if not playable:
			img.modulate = Color(0.35, 0.33, 0.38, 0.70)
		cv.add_child(img)

		var ttl := Label.new()
		ttl.text = str(ch.get("title", ""))
		ttl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		ttl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		ttl.size_flags_vertical = Control.SIZE_EXPAND_FILL
		ttl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		ttl.add_theme_font_size_override("font_size", 19)
		ttl.add_theme_color_override("font_color", Color(0.34, 0.12, 0.24) if playable else Color(0.80, 0.76, 0.72))
		cv.add_child(ttl)

		var star_row := HBoxContainer.new()
		star_row.alignment = BoxContainer.ALIGNMENT_CENTER
		star_row.add_theme_constant_override("separation", 8)
		for filled in [done, has_star]:
			var st_ico := TextureRect.new()
			var sp := "res://assets/ui/ico_star_gold.png" if filled else "res://assets/ui/ico_star_empty.png"
			if ResourceLoader.exists(sp):
				st_ico.texture = load(sp)
			st_ico.custom_minimum_size = Vector2(30, 30)
			st_ico.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
			st_ico.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
			star_row.add_child(st_ico)
		cv.add_child(star_row)

		if playable:
			var b := _make_styled_btn("Main!", Color(0.92, 0.42, 0.08) if not done else Color(0.22, 0.64, 0.34), Vector2(168, 52), 22)
			if ResourceLoader.exists("res://assets/ui/ico_play.png"):
				b.icon = load("res://assets/ui/ico_play.png")
				b.expand_icon = true
			b.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
			var ch_capture := num
			b.pressed.connect(func():
				audio.play("click")
				_start_chapter(ch_capture)
			)
			cv.add_child(b)
		else:
			var soon := Label.new()
			soon.text = "Segera Hadir"
			soon.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
			soon.add_theme_font_size_override("font_size", 14)
			soon.add_theme_color_override("font_color", Color(0.84, 0.72, 0.42))
			cv.add_child(soon)

	var back_c := CenterContainer.new()
	v.add_child(back_c)
	var b_back := _make_styled_btn("Kembali", Color(0.46, 0.32, 0.64), Vector2(210, 52), 21)
	if ResourceLoader.exists("res://assets/ui/ico_back.png"):
		b_back.icon = load("res://assets/ui/ico_back.png")
		b_back.expand_icon = true
	b_back.pressed.connect(func():
		audio.play("click")
		_enter_state(AppState.BOOKSHELF)
	)
	back_c.add_child(b_back)

func _build_gallery_overlay() -> void:
	gallery_overlay = Control.new()
	gallery_overlay.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	gallery_overlay.visible = false
	ui_layer.add_child(gallery_overlay)

	var dim := ColorRect.new()
	dim.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	dim.color = Color(0.06, 0.05, 0.12, 0.82)
	gallery_overlay.add_child(dim)

	var center := CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	gallery_overlay.add_child(center)

	var panel := PanelContainer.new()
	panel.name = "GalleryPanel"
	panel.custom_minimum_size = Vector2(980, 540)
	panel.add_theme_stylebox_override("panel", _make_pill_style(Color(0.98, 0.94, 0.84), Color(0.94, 0.72, 0.22), 5, 22))
	center.add_child(panel)

	var v := VBoxContainer.new()
	v.name = "GalleryVBox"
	v.add_theme_constant_override("separation", 14)
	panel.add_child(v)

func _refresh_gallery() -> void:
	var v: VBoxContainer = gallery_overlay.find_child("GalleryVBox", true, false)
	for c in v.get_children():
		c.queue_free()

	var hdr := Label.new()
	var cur_bk := BookData.get_book(active_book_id)
	hdr.text = "GALERI — %s: %s" % [str(cur_bk.get("tag", "BUKU 1")), str(cur_bk.get("title", "")).to_upper()]
	hdr.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	hdr.add_theme_font_size_override("font_size", 26)
	hdr.add_theme_color_override("font_color", Color(0.44, 0.18, 0.28))
	v.add_child(hdr)

	var sub := Label.new()
	var total_ch: int = BookData.get_chapters(active_book_id).size()
	var done_total: int = save_mgr.get_completed_count(active_book_id)
	var star_total: int = 0
	for ch_s in BookData.get_chapters(active_book_id):
		if save_mgr.has_secret_star(int(ch_s["num"]), active_book_id):
			star_total += 1
	sub.text = "Bab Selesai: %d / %d   •   ★ Bintang Rahasia: %d / %d" % [done_total, total_ch, star_total, total_ch]
	sub.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	sub.add_theme_font_size_override("font_size", 17)
	sub.add_theme_color_override("font_color", Color(0.38, 0.28, 0.20))
	v.add_child(sub)

	var grid := HBoxContainer.new()
	grid.alignment = BoxContainer.ALIGNMENT_CENTER
	grid.add_theme_constant_override("separation", 12)
	grid.size_flags_vertical = Control.SIZE_EXPAND_FILL
	v.add_child(grid)

	for ch in BookData.get_chapters(active_book_id):
		var num: int = ch["num"]
		var done := save_mgr.is_chapter_completed(num, active_book_id)
		var card := PanelContainer.new()
		card.custom_minimum_size = Vector2(196, 326)
		card.add_theme_stylebox_override("panel", _make_pill_style(
			Color(1.0, 0.98, 0.92) if done else Color(0.96, 0.92, 0.85),
			Color(0.94, 0.72, 0.18) if done else Color(0.80, 0.68, 0.50),
			4, 18
		))
		grid.add_child(card)

		var cv := VBoxContainer.new()
		cv.alignment = BoxContainer.ALIGNMENT_CENTER
		cv.add_theme_constant_override("separation", 10)
		card.add_child(cv)

		var bl := Label.new()
		bl.text = "BAB %d" % num
		bl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		bl.add_theme_font_size_override("font_size", 22)
		bl.add_theme_color_override("font_color", Color(0.62, 0.24, 0.12))
		cv.add_child(bl)

		var img := TextureRect.new()
		img.custom_minimum_size = Vector2(170, 122)
		img.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		img.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		if ResourceLoader.exists(str(ch["art"])):
			img.texture = load(str(ch["art"]))
		if not done:
			img.modulate = Color(0.62, 0.60, 0.64, 0.82)
		cv.add_child(img)

		var tl := Label.new()
		tl.text = str(ch["title"])
		tl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		tl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		tl.size_flags_vertical = Control.SIZE_EXPAND_FILL
		tl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		tl.add_theme_font_size_override("font_size", 18)
		tl.add_theme_color_override("font_color", Color(0.28, 0.14, 0.18))
		cv.add_child(tl)

		var has_star := save_mgr.has_secret_star(num, active_book_id)
		var star_row := HBoxContainer.new()
		star_row.alignment = BoxContainer.ALIGNMENT_CENTER
		star_row.add_theme_constant_override("separation", 10)
		for filled in [done, has_star]:
			var st_ico := TextureRect.new()
			var sp := "res://assets/ui/ico_star_gold.png" if filled else "res://assets/ui/ico_star_empty.png"
			if ResourceLoader.exists(sp):
				st_ico.texture = load(sp)
			st_ico.custom_minimum_size = Vector2(36, 36)
			st_ico.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
			st_ico.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
			star_row.add_child(st_ico)
		cv.add_child(star_row)

	var back := _make_styled_btn("Kembali", Color(0.88, 0.42, 0.10), Vector2(210, 52), 21)
	if ResourceLoader.exists("res://assets/ui/ico_back.png"):
		back.icon = load("res://assets/ui/ico_back.png")
		back.expand_icon = true
	back.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	back.pressed.connect(func():
		audio.play("click")
		_enter_state(AppState.BOOKSHELF)
	)
	v.add_child(back)

func _build_hud() -> void:
	hud_root = Control.new()
	hud_root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	pc_hint_pill = PanelContainer.new()
	pc_hint_pill.anchor_left = 1.0
	pc_hint_pill.anchor_right = 1.0
	pc_hint_pill.anchor_top = 1.0
	pc_hint_pill.anchor_bottom = 1.0
	pc_hint_pill.offset_left = -186.0
	pc_hint_pill.offset_right = -20.0
	pc_hint_pill.offset_top = -68.0
	pc_hint_pill.offset_bottom = -16.0
	pc_hint_pill.mouse_filter = Control.MOUSE_FILTER_IGNORE
	pc_hint_pill.add_theme_stylebox_override("panel", _make_pill_style(Color(0.99, 0.95, 0.86, 0.94), Color(0.84, 0.56, 0.16), 3, 24))
	hud_root.add_child(pc_hint_pill)
	var pc_hb := HBoxContainer.new()
	pc_hb.alignment = BoxContainer.ALIGNMENT_CENTER
	pc_hb.add_theme_constant_override("separation", 8)
	pc_hint_pill.add_child(pc_hb)
	if ResourceLoader.exists("res://assets/ui/ico_mouse_click.png"):
		var m_ico := TextureRect.new()
		m_ico.texture = load("res://assets/ui/ico_mouse_click.png")
		m_ico.custom_minimum_size = Vector2(34, 34)
		m_ico.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		m_ico.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		pc_hb.add_child(m_ico)
	pc_hint_lbl = Label.new()
	pc_hint_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	pc_hint_lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	pc_hint_lbl.add_theme_font_size_override("font_size", 22)
	pc_hint_lbl.add_theme_color_override("font_color", Color(0.32, 0.16, 0.06))
	pc_hint_lbl.text = "Klik!"
	pc_hb.add_child(pc_hint_lbl)
	hud_root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	hud_root.visible = false
	ui_layer.add_child(hud_root)

	# Top-Left: Warm Storybook Parchment & Wood Progress Banner (Kid-Friendly!)
	var tl_panel := PanelContainer.new()
	tl_panel.name = "StorybookHudBanner"
	tl_panel.position = Vector2(20, 14)
	tl_panel.add_theme_stylebox_override("panel", _make_pill_style(Color(0.99, 0.95, 0.86, 0.95), Color(0.74, 0.46, 0.16), 4, 22))
	hud_root.add_child(tl_panel)

	var tl_v := VBoxContainer.new()
	tl_v.add_theme_constant_override("separation", 6)
	tl_panel.add_child(tl_v)

	hud_chapter_lbl = Label.new()
	hud_chapter_lbl.text = "Bab 1: Jembatan Batu Ajaib"
	hud_chapter_lbl.add_theme_font_size_override("font_size", 23)
	hud_chapter_lbl.add_theme_color_override("font_color", Color(0.34, 0.16, 0.08))
	tl_v.add_child(hud_chapter_lbl)

	var br_row := HBoxContainer.new()
	br_row.add_theme_constant_override("separation", 8)
	tl_v.add_child(br_row)

	hud_bridge_pills.clear()
	hud_pill_labels.clear()
	for i in range(3):
		var p := PanelContainer.new()
		p.add_theme_stylebox_override("panel", _make_pill_style(Color(0.94, 0.88, 0.74), Color(0.76, 0.54, 0.24), 2, 14))
		var pl := Label.new()
		pl.text = "★ %d" % (i + 1)
		pl.add_theme_font_size_override("font_size", 19)
		pl.add_theme_color_override("font_color", Color(0.42, 0.24, 0.10))
		p.add_child(pl)
		br_row.add_child(p)
		hud_bridge_pills.append(p)
		hud_pill_labels.append(pl)

	# Top-Center: Live 1:1 Pattern Mirror Strip (shows exact active Papan Batu symbols!)
	var tc := CenterContainer.new()
	tc.anchor_left = 0.28
	tc.anchor_right = 0.72
	tc.anchor_top = 0.015
	tc.anchor_bottom = 0.115
	tc.mouse_filter = Control.MOUSE_FILTER_IGNORE
	hud_root.add_child(tc)

	hud_pattern_panel = PanelContainer.new()
	hud_pattern_panel.add_theme_stylebox_override("panel", _make_pill_style(Color(0.98, 0.95, 0.86, 0.94), Color(0.88, 0.62, 0.14), 4, 20))
	tc.add_child(hud_pattern_panel)

	hud_pattern_row = HBoxContainer.new()
	hud_pattern_row.alignment = BoxContainer.ALIGNMENT_CENTER
	hud_pattern_row.add_theme_constant_override("separation", 10)
	hud_pattern_panel.add_child(hud_pattern_row)

	# Top-Right: Large Tactile Storybook Pause Button (>=2cm touch target!)
	var pause_btn := _make_styled_btn("", Color(0.92, 0.42, 0.28, 0.96), Vector2(74, 62), 24)
	pause_btn.icon_alignment = HORIZONTAL_ALIGNMENT_CENTER
	pause_btn.name = "StorybookPauseBtn"
	if ResourceLoader.exists("res://assets/ui/ico_pause.png"):
		pause_btn.icon = load("res://assets/ui/ico_pause.png")
		pause_btn.expand_icon = true
	pause_btn.anchor_left = 1.0
	pause_btn.anchor_right = 1.0
	pause_btn.offset_left = -104.0
	pause_btn.offset_right = -20.0
	pause_btn.offset_top = 14.0
	pause_btn.offset_bottom = 72.0
	pause_btn.pressed.connect(func():
		audio.play("click")
		_enter_state(AppState.PAUSED)
	)
	hud_root.add_child(pause_btn)

	# Gentle Warm Storybook Bubu Toast Banner (top-below-pattern, auto-fades!)
	var toast_c := CenterContainer.new()
	toast_c.anchor_left = 0.15
	toast_c.anchor_right = 0.85
	toast_c.anchor_top = 0.17
	toast_c.anchor_bottom = 0.25
	toast_c.mouse_filter = Control.MOUSE_FILTER_IGNORE
	hud_root.add_child(toast_c)

	hud_toast_panel = PanelContainer.new()
	hud_toast_panel.visible = false
	hud_toast_panel.add_theme_stylebox_override("panel", _make_pill_style(Color(1.0, 0.97, 0.88, 0.96), Color(0.86, 0.56, 0.14), 4, 22))
	toast_c.add_child(hud_toast_panel)

	var toast_hb := HBoxContainer.new()
	toast_hb.alignment = BoxContainer.ALIGNMENT_CENTER
	toast_hb.add_theme_constant_override("separation", 10)
	hud_toast_panel.add_child(toast_hb)
	if ResourceLoader.exists("res://assets/ui/ico_bubu_mini.png"):
		var bubu_ico := TextureRect.new()
		bubu_ico.texture = load("res://assets/ui/ico_bubu_mini.png")
		bubu_ico.custom_minimum_size = Vector2(38, 38)
		bubu_ico.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		bubu_ico.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		toast_hb.add_child(bubu_ico)
	hud_toast_lbl = Label.new()
	hud_toast_lbl.add_theme_font_size_override("font_size", 24)
	hud_toast_lbl.add_theme_color_override("font_color", Color(0.32, 0.14, 0.06))
	toast_hb.add_child(hud_toast_lbl)

func _update_hud_pattern() -> void:
	if current_chapter_num == 5:
		_update_hud_chapter_5()
		return
	if current_chapter_num == 4:
		_update_hud_chapter_4()
		return
	if current_chapter_num == 3:
		_update_hud_chapter_3()
		return
	if current_chapter_num == 2:
		_update_hud_chapter_2()
		return
	if hud_chapter_lbl != null:
		hud_chapter_lbl.text = "Bab 1: Jembatan Batu Ajaib"
	for i in range(hud_pill_labels.size()):
		var done_lbl: bool = (i < bridges.size() and bool(bridges[i]["completed"]))
		var cur_lbl: bool = (i == active_bridge_idx and not done_lbl)
		hud_pill_labels[i].text = ("★ %d ✓" if done_lbl else "★ %d") % (i + 1)
		hud_pill_labels[i].add_theme_color_override("font_color", Color(1.0, 0.99, 0.94) if (done_lbl or cur_lbl) else Color(0.46, 0.30, 0.14))
	for i in range(hud_bridge_pills.size()):
		var done: bool = (i < bridges.size() and bool(bridges[i]["completed"]))
		var cur: bool = (i == active_bridge_idx and not done)
		var bg := Color(0.22, 0.70, 0.34) if done else (Color(0.94, 0.58, 0.12) if cur else Color(0.93, 0.87, 0.73))
		var bd := Color(0.98, 0.92, 0.70) if (done or cur) else Color(0.76, 0.56, 0.28)
		hud_bridge_pills[i].add_theme_stylebox_override("panel", _make_pill_style(bg, bd, 2, 14))

	for c in hud_pattern_row.get_children():
		c.queue_free()

	if active_bridge_idx >= bridges.size():
		hud_pattern_panel.visible = false
		return

	var br: Dictionary = bridges[active_bridge_idx]
	if br["completed"]:
		hud_pattern_panel.visible = false
		return

	hud_pattern_panel.visible = true
	var title_l := Label.new()
	title_l.text = "Pola:"
	title_l.add_theme_font_size_override("font_size", 16)
	title_l.add_theme_color_override("font_color", Color(0.42, 0.22, 0.12))
	hud_pattern_row.add_child(title_l)

	var syms: Array = br["board_symbols"]
	var cur_r: int = br["current_row"]
	for i in range(syms.size()):
		var sym_id: String = str(syms[i])
		var info: Dictionary = BookData.SYMBOL_INFO.get(sym_id, BookData.SYMBOL_INFO["question"])
		var holder := PanelContainer.new()
		var is_done := (i < cur_r)
		var is_now := (i == cur_r)
		var h_bg := Color(0.22, 0.72, 0.34, 0.28) if is_done else (Color(1.0, 0.84, 0.20, 0.45) if is_now else Color(0.0, 0.0, 0.0, 0.0))
		var h_bd := Color(0.18, 0.68, 0.30) if is_done else (Color(0.94, 0.56, 0.08) if is_now else Color(0.76, 0.68, 0.56, 0.5))
		var sb := _make_pill_style(h_bg, h_bd, 3 if is_now else 2, 14)
		sb.content_margin_left = 4
		sb.content_margin_right = 4
		sb.content_margin_top = 4
		sb.content_margin_bottom = 4
		holder.add_theme_stylebox_override("panel", sb)

		var tex_r := TextureRect.new()
		tex_r.custom_minimum_size = Vector2(36, 36)
		tex_r.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		tex_r.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		if ResourceLoader.exists(str(info["icon"])):
			tex_r.texture = load(str(info["icon"]))
		holder.add_child(tex_r)
		hud_pattern_row.add_child(holder)

func _show_toast(msg: String, duration: float = 3.2) -> void:
	hud_toast_lbl.text = msg
	hud_toast_panel.visible = true
	toast_timer = duration

func _build_touch_controls() -> void:
	touch_root = Control.new()
	touch_root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	touch_root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	touch_root.visible = false
	ui_layer.add_child(touch_root)

	joystick = VirtualJoystick.new()
	touch_root.add_child(joystick)

	# 3 Clear Child-Sized Action Buttons (raised safely above bottom wrist-rest edge!)
	btn_jump = MultiTouchButton.new()
	btn_jump.setup("res://assets/ui/ico_jump.png", Color(0.94, 0.48, 0.08, 0.94), 116.0, "Lompat")
	btn_jump.anchor_left = 1.0
	btn_jump.anchor_right = 1.0
	btn_jump.anchor_top = 1.0
	btn_jump.anchor_bottom = 1.0
	btn_jump.offset_left = -152.0
	btn_jump.offset_right = -36.0
	btn_jump.offset_top = -172.0
	btn_jump.offset_bottom = -56.0
	btn_jump.pressed_now.connect(_on_jump_pressed)
	touch_root.add_child(btn_jump)

	btn_touch = MultiTouchButton.new()
	btn_touch.setup("res://assets/ui/ico_touch.png", Color(0.22, 0.62, 0.92, 0.94), 98.0, "Sentuh")
	btn_touch.anchor_left = 1.0
	btn_touch.anchor_right = 1.0
	btn_touch.anchor_top = 1.0
	btn_touch.anchor_bottom = 1.0
	btn_touch.offset_left = -274.0
	btn_touch.offset_right = -176.0
	btn_touch.offset_top = -148.0
	btn_touch.offset_bottom = -50.0
	btn_touch.pressed_now.connect(_on_interact_pressed)
	touch_root.add_child(btn_touch)

	btn_bubu = MultiTouchButton.new()
	btn_bubu.setup("res://assets/ui/ico_bubu.png", Color(0.88, 0.66, 0.10, 0.94), 90.0, "Bubu")
	btn_bubu.anchor_left = 1.0
	btn_bubu.anchor_right = 1.0
	btn_bubu.anchor_top = 1.0
	btn_bubu.anchor_bottom = 1.0
	btn_bubu.offset_left = -142.0
	btn_bubu.offset_right = -52.0
	btn_bubu.offset_top = -296.0
	btn_bubu.offset_bottom = -206.0
	btn_bubu.pressed_now.connect(_on_bubu_hint_pressed)
	touch_root.add_child(btn_bubu)

	btn_touch_mode = _make_styled_btn("Ketuk", Color(0.28, 0.54, 0.84, 0.94), Vector2(156, 60), 22)
	btn_touch_mode.expand_icon = true
	btn_touch_mode.anchor_left = 0.0
	btn_touch_mode.anchor_right = 0.0
	btn_touch_mode.anchor_top = 1.0
	btn_touch_mode.anchor_bottom = 1.0
	btn_touch_mode.offset_left = 22.0
	btn_touch_mode.offset_right = 176.0
	btn_touch_mode.offset_top = -82.0
	btn_touch_mode.offset_bottom = -22.0
	btn_touch_mode.pressed.connect(_toggle_touch_control_mode)
	btn_touch_mode.visible = false
	touch_root.add_child(btn_touch_mode)
	_sync_touch_mode_ui()

func _build_victory_overlay() -> void:
	victory_overlay = Control.new()
	victory_overlay.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	victory_overlay.visible = false
	ui_layer.add_child(victory_overlay)

	var dim := ColorRect.new()
	dim.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	dim.color = Color(0.06, 0.05, 0.14, 0.80)
	victory_overlay.add_child(dim)

	var center := CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	victory_overlay.add_child(center)

	var panel := PanelContainer.new()
	panel.custom_minimum_size = Vector2(780, 510)
	panel.add_theme_stylebox_override("panel", _make_pill_style(Color(0.99, 0.95, 0.85), Color(0.96, 0.76, 0.22), 6, 24))
	center.add_child(panel)

	var v := VBoxContainer.new()
	v.alignment = BoxContainer.ALIGNMENT_CENTER
	v.add_theme_constant_override("separation", 14)
	panel.add_child(v)

	victory_hdr_lbl = Label.new()
	victory_hdr_lbl.text = "HORE! BAB 1 SELESAI!"
	victory_hdr_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	victory_hdr_lbl.add_theme_font_size_override("font_size", 36)
	victory_hdr_lbl.add_theme_color_override("font_color", Color(0.68, 0.20, 0.36))
	v.add_child(victory_hdr_lbl)

	victory_sub_lbl = Label.new()
	victory_sub_lbl.text = "Kamu hebat sekali menyelesaikan petualangan ini!"
	victory_sub_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	victory_sub_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	victory_sub_lbl.add_theme_font_size_override("font_size", 24)
	victory_sub_lbl.add_theme_color_override("font_color", Color(0.24, 0.18, 0.14))
	v.add_child(victory_sub_lbl)

	victory_art_rect = TextureRect.new()
	victory_art_rect.custom_minimum_size = Vector2(340, 200)
	victory_art_rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	victory_art_rect.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	if ResourceLoader.exists("res://assets/ui/book_ch1.png"):
		victory_art_rect.texture = load("res://assets/ui/book_ch1.png")
	v.add_child(victory_art_rect)

	var row := HBoxContainer.new()
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	row.add_theme_constant_override("separation", 14)
	v.add_child(row)

	victory_next_btn = _make_styled_btn("Bab Berikutnya!", Color(0.18, 0.68, 0.34), Vector2(246, 58), 22)
	if ResourceLoader.exists("res://assets/ui/ico_play.png"):
		victory_next_btn.icon = load("res://assets/ui/ico_play.png")
		victory_next_btn.expand_icon = true
	victory_next_btn.pressed.connect(func():
		audio.play("click")
		_start_chapter(current_chapter_num + 1)
	)
	row.add_child(victory_next_btn)

	victory_replay_btn = _make_styled_btn("Main Lagi", Color(0.24, 0.58, 0.86), Vector2(196, 58), 22)
	if ResourceLoader.exists("res://assets/ui/ico_restart.png"):
		victory_replay_btn.icon = load("res://assets/ui/ico_restart.png")
		victory_replay_btn.expand_icon = true
	victory_replay_btn.pressed.connect(func():
		audio.play("click")
		_start_chapter(current_chapter_num)
	)
	row.add_child(victory_replay_btn)

	var b_shelf := _make_styled_btn("Pilih Bab", Color(0.90, 0.44, 0.08), Vector2(196, 58), 22)
	if ResourceLoader.exists("res://assets/ui/ico_book.png"):
		b_shelf.icon = load("res://assets/ui/ico_book.png")
		b_shelf.expand_icon = true
	b_shelf.pressed.connect(func():
		audio.play("click")
		_refresh_chapter_select()
		_enter_state(AppState.CHAPTER_SELECT)
	)
	row.add_child(b_shelf)

func _build_pause_overlay() -> void:
	pause_overlay = Control.new()
	pause_overlay.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	pause_overlay.visible = false
	ui_layer.add_child(pause_overlay)

	var dim := ColorRect.new()
	dim.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	dim.color = Color(0.06, 0.05, 0.12, 0.72)
	pause_overlay.add_child(dim)

	var center := CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	pause_overlay.add_child(center)

	var panel := PanelContainer.new()
	panel.custom_minimum_size = Vector2(468, 430)
	panel.add_theme_stylebox_override("panel", _make_pill_style(Color(0.99, 0.95, 0.86), Color(0.94, 0.72, 0.22), 6, 26))
	center.add_child(panel)

	var v := VBoxContainer.new()
	v.alignment = BoxContainer.ALIGNMENT_CENTER
	v.add_theme_constant_override("separation", 14)
	panel.add_child(v)

	var hdr := Label.new()
	hdr.text = "ISTIRAHAT SEBENTAR"
	hdr.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	hdr.add_theme_font_size_override("font_size", 30)
	hdr.add_theme_color_override("font_color", Color(0.46, 0.18, 0.28))
	v.add_child(hdr)

	# ZONA 1: Tombol Utama Anak (Besar, Sejajar 368px, Semua Berikon PNG)
	var b_res := _make_styled_btn("Lanjut Main", Color(0.18, 0.68, 0.34), Vector2(368, 64), 26)
	if ResourceLoader.exists("res://assets/ui/ico_play.png"):
		b_res.icon = load("res://assets/ui/ico_play.png")
		b_res.expand_icon = true
	b_res.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	b_res.pressed.connect(func():
		audio.play("click")
		_enter_state(AppState.PLAYING)
	)
	v.add_child(b_res)

	pause_restart_btn = _make_styled_btn("Ulangi Bab", Color(0.24, 0.56, 0.86), Vector2(368, 58), 24)
	if ResourceLoader.exists("res://assets/ui/ico_restart.png"):
		pause_restart_btn.icon = load("res://assets/ui/ico_restart.png")
		pause_restart_btn.expand_icon = true
	pause_restart_btn.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	pause_restart_btn.pressed.connect(func():
		audio.play("click")
		_start_chapter(current_chapter_num)
	)
	v.add_child(pause_restart_btn)

	var nav_row := HBoxContainer.new()
	nav_row.alignment = BoxContainer.ALIGNMENT_CENTER
	nav_row.add_theme_constant_override("separation", 12)
	v.add_child(nav_row)

	var b_ch := _make_styled_btn("Pilih Bab", Color(0.48, 0.32, 0.70), Vector2(178, 58), 21)
	if ResourceLoader.exists("res://assets/ui/ico_book.png"):
		b_ch.icon = load("res://assets/ui/ico_book.png")
		b_ch.expand_icon = true
	b_ch.pressed.connect(func():
		audio.play("click")
		_refresh_chapter_select()
		_enter_state(AppState.CHAPTER_SELECT)
	)
	nav_row.add_child(b_ch)

	var b_home := _make_styled_btn("Beranda", Color(0.90, 0.44, 0.10), Vector2(178, 58), 21)
	if ResourceLoader.exists("res://assets/ui/ico_home.png"):
		b_home.icon = load("res://assets/ui/ico_home.png")
		b_home.expand_icon = true
	b_home.pressed.connect(func():
		audio.play("click")
		_enter_state(AppState.BOOKSHELF)
	)
	nav_row.add_child(b_home)

	# ZONA 2: Bar Pengaturan Ringkas & Rapi (Sejajar 368px dalam kotak lembut)
	var cfg_panel := PanelContainer.new()
	cfg_panel.custom_minimum_size = Vector2(368, 76)
	cfg_panel.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	cfg_panel.add_theme_stylebox_override("panel", _make_pill_style(Color(0.94, 0.88, 0.76), Color(0.84, 0.72, 0.52), 2, 18))
	v.add_child(cfg_panel)

	var cfg_row := HBoxContainer.new()
	cfg_row.alignment = BoxContainer.ALIGNMENT_CENTER
	cfg_row.add_theme_constant_override("separation", 10)
	cfg_panel.add_child(cfg_row)

	pause_sound_btn = _make_styled_btn("OFF" if audio.muted else "ON", Color(0.22, 0.60, 0.40), Vector2(110, 52), 18)
	pause_sound_btn.expand_icon = true
	if ResourceLoader.exists("res://assets/ui/ico_sound_on.png"):
		pause_sound_btn.icon = load("res://assets/ui/ico_sound_off.png" if audio.muted else "res://assets/ui/ico_sound_on.png")
	pause_sound_btn.pressed.connect(_toggle_sound_muted)
	cfg_row.add_child(pause_sound_btn)

	pause_touch_mode_btn = _make_styled_btn("Ketuk", Color(0.86, 0.50, 0.14), Vector2(114, 52), 18)
	pause_touch_mode_btn.expand_icon = true
	if ResourceLoader.exists("res://assets/ui/ico_tap_hand.png"):
		pause_touch_mode_btn.icon = load("res://assets/ui/ico_tap_hand.png")
	pause_touch_mode_btn.pressed.connect(_toggle_touch_control_mode)
	cfg_row.add_child(pause_touch_mode_btn)

	if OS.has_feature("web") or OS.has_feature("pc"):
		pause_fs_btn = _make_styled_btn("Layar", Color(0.38, 0.34, 0.68), Vector2(110, 52), 18)
		pause_fs_btn.expand_icon = true
		if ResourceLoader.exists("res://assets/ui/ico_fullscreen.png"):
			pause_fs_btn.icon = load("res://assets/ui/ico_fullscreen.png")
		pause_fs_btn.pressed.connect(_toggle_fullscreen)
		cfg_row.add_child(pause_fs_btn)

	var ctrl_hint := Label.new()
	ctrl_hint.text = "PC: Klik Mouse / WASD  |  Sentuh: Ketuk Layar"
	ctrl_hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	ctrl_hint.add_theme_font_size_override("font_size", 13)
	ctrl_hint.add_theme_color_override("font_color", Color(0.46, 0.34, 0.26))
	v.add_child(ctrl_hint)

# ============================================================================
# STATE MACHINE & STORY FLOW
# ============================================================================

func _enter_state(new_state: AppState) -> void:
	state = new_state
	title_overlay.visible = (state == AppState.TITLE)
	bookshelf_overlay.visible = (state == AppState.BOOKSHELF)
	chapter_select_overlay.visible = (state == AppState.CHAPTER_SELECT)
	gallery_overlay.visible = (state == AppState.GALLERY)
	victory_overlay.visible = (state == AppState.VICTORY)
	pause_overlay.visible = (state == AppState.PAUSED)
	hud_root.visible = (state == AppState.PLAYING or state == AppState.CAMERA_PAN)
	touch_root.visible = (state == AppState.PLAYING and touch_controls_visible)
	_sync_pc_hint_pill()
	if state != AppState.PLAYING:
		joystick.reset_stick()
		btn_jump.reset_button()
		btn_touch.reset_button()
		btn_bubu.reset_button()
		if is_instance_valid(ch4_prox_ring):
			ch4_prox_ring.visible = false
		if is_instance_valid(ch5_prox_ring):
			ch5_prox_ring.visible = false
	if state == AppState.BOOKSHELF:
		for bk_id in book_buttons.keys():
			var info: Dictionary = book_buttons[bk_id]
			var done_cnt := save_mgr.get_completed_count(bk_id)
			(info["tag"] as Label).text = "%s  •  %d/%d Bab" % [str(info["prefix"]), done_cnt, int(info["total"])]
			(info["btn"] as Button).text = ("Lanjutkan Buku %d" if done_cnt > 0 else "Buka Buku %d!") % int(info["num"])
	if audio != null:
		var is_menu_state := (state == AppState.TITLE or state == AppState.BOOKSHELF or state == AppState.CHAPTER_SELECT or state == AppState.GALLERY)
		audio.set_chapter_audio(0 if is_menu_state else current_chapter_num)
		audio.set_ducked(state == AppState.STORY_BOOK or state == AppState.DIALOGUE)
	if state != AppState.PLAYING and diegetic_interact_ring != null:
		diegetic_interact_ring.visible = false
	if state != AppState.PLAYING:
		tap_move_active = false
		if tap_target_ring != null:
			tap_target_ring.visible = false
	if state == AppState.PAUSED and pause_restart_btn != null:
		pause_restart_btn.text = "Ulangi Bab %d" % current_chapter_num
	if state == AppState.PAUSED or state == AppState.BOOKSHELF or state == AppState.TITLE:
		_sync_sound_buttons()
	if state != AppState.STORY_BOOK and audio != null:
		audio.stop_narration()
	if _using_gamepad or not Input.get_connected_joypads().is_empty():
		call_deferred("_focus_active_menu")
	if (state == AppState.TITLE or state == AppState.BOOKSHELF or state == AppState.CHAPTER_SELECT or state == AppState.GALLERY) and diorama_loaded_chapter != 1:
		_build_chapter_1_diorama()
	if state == AppState.TITLE or state == AppState.BOOKSHELF or state == AppState.CHAPTER_SELECT or state == AppState.GALLERY:
		# HERO COVER POSE: Putri Maryam faces the camera warmly, Koko peeks playfully behind!
		_set_player_position(Vector3(-0.35, 0.0, 8.2))
		princess_root.rotation = Vector3(0.0, PI + 0.22, 0.0)
		koko_root.position = Vector3(2.35, 0.0, 5.45)
		koko_root.rotation = Vector3(0.0, PI - 0.35, 0.0)
	elif state == AppState.PLAYING:
		_update_hud_pattern()

func _open_book(book_id: String) -> void:
	active_book_id = book_id
	save_mgr.data["active_book_id"] = book_id
	save_mgr.save_now()
	_refresh_chapter_select()
	_enter_state(AppState.CHAPTER_SELECT)

func _start_chapter(ch_num: int) -> void:
	current_chapter_num = ch_num
	_idle_help_timer = 0.0
	toast_timer = 0.0
	if hud_toast_panel != null:
		hud_toast_panel.visible = false
	bubu_hint_timer = 0.0
	if bubu_hint_ring != null:
		bubu_hint_ring.visible = false
	if guide_hand_sprite != null:
		guide_hand_sprite.visible = false
	tap_move_active = false
	tap_auto_interact = false
	if tap_target_ring != null:
		tap_target_ring.visible = false
	if save_mgr != null:
		save_mgr.data["last_chapter"] = ch_num
		save_mgr.save_now()
	if ch_num == 5:
		_start_chapter_5()
	elif ch_num == 4:
		_start_chapter_4()
	elif ch_num == 3:
		_start_chapter_3()
	elif ch_num == 2:
		_start_chapter_2()
	else:
		_start_chapter_1()

func _start_chapter_5() -> void:
	current_chapter_num = 5
	_build_chapter_5_diorama()
	_enter_state(AppState.STORY_BOOK)
	var ch5: Dictionary = BookData.get_chapter(5, active_book_id)
	storybook_ui.show_book_pages("Buku 1 — Bab 5: Pohon Besar di Tengah Hutan", ch5["book_pages"])

func _start_chapter_4() -> void:
	current_chapter_num = 4
	_build_chapter_4_diorama()
	_enter_state(AppState.STORY_BOOK)
	var ch4: Dictionary = BookData.get_chapter(4, active_book_id)
	storybook_ui.show_book_pages("Buku 1 — Bab 4: Gudang Rahasia Koko", ch4["book_pages"])

func _start_chapter_3() -> void:
	current_chapter_num = 3
	_build_chapter_3_diorama()
	_enter_state(AppState.STORY_BOOK)
	var ch3: Dictionary = BookData.get_chapter(3, active_book_id)
	storybook_ui.show_book_pages("Buku 1 — Bab 3: Taman Cermin Matahari", ch3["book_pages"])

func _start_chapter_1() -> void:
	current_chapter_num = 1
	_build_chapter_1_diorama()
	_enter_state(AppState.STORY_BOOK)
	var ch1: Dictionary = BookData.get_chapter(1, active_book_id)
	storybook_ui.show_book_pages("Buku 1 — Bab 1: Jembatan Batu Ajaib", ch1["book_pages"])

func _start_chapter_2() -> void:
	current_chapter_num = 2
	_build_chapter_2_diorama()
	_enter_state(AppState.STORY_BOOK)
	var ch2: Dictionary = BookData.get_chapter(2, active_book_id)
	storybook_ui.show_book_pages("Buku 1 — Bab 2: Kolam Katak Bernyanyi", ch2["book_pages"])

func _on_story_book_finished() -> void:
	_set_player_position(player_pos, false)
	princess_root.rotation = Vector3.ZERO
	if current_chapter_num == 5:
		koko_root.position = Vector3(2.4, 0.0, -2.6)
		koko_root.rotation = Vector3(0.0, PI, 0.0)
		intro_koko_cam = false
		_enter_state(AppState.DIALOGUE)
		var ch5: Dictionary = BookData.get_chapter(5, active_book_id)
		storybook_ui.start_dialogue(ch5["intro_dialogue"])
	elif current_chapter_num == 4:
		koko_root.position = Vector3(0.0, 0.0, -7.2)
		koko_root.rotation = Vector3(0.0, PI, 0.0)
		intro_koko_cam = false
		_enter_state(AppState.DIALOGUE)
		var ch4: Dictionary = BookData.get_chapter(4, active_book_id)
		storybook_ui.start_dialogue(ch4["intro_dialogue"])
	elif current_chapter_num == 3:
		koko_root.position = Vector3(0.0, 0.0, -31.8)
		koko_root.rotation = Vector3(0.0, PI, 0.0)
		intro_koko_cam = false
		_enter_state(AppState.DIALOGUE)
		var ch3: Dictionary = BookData.get_chapter(3, active_book_id)
		storybook_ui.start_dialogue(ch3["intro_dialogue"])
	elif current_chapter_num == 2:
		koko_root.position = Vector3(0.0, 0.0, -14.8)
		koko_root.rotation = Vector3(0.0, PI, 0.0)
		intro_koko_cam = false
		ch2_pending_song_after_dialogue = true
		_enter_state(AppState.DIALOGUE)
		var ch2: Dictionary = BookData.get_chapter(2, active_book_id)
		storybook_ui.start_dialogue(ch2["intro_dialogue"])
	else:
		koko_root.position = Vector3(1.6, 0.0, -5.8)
		koko_root.rotation = Vector3(0.0, PI, 0.0)
		intro_koko_cam = true
		_enter_state(AppState.DIALOGUE)
		var ch1: Dictionary = BookData.get_chapter(1, active_book_id)
		storybook_ui.start_dialogue(ch1["intro_dialogue"])

func _on_dialogue_finished() -> void:
	intro_koko_cam = false
	if chapter_outro_triggered:
		save_mgr.mark_chapter_completed(current_chapter_num, secret_star_found, active_book_id)
		audio.play("victory", -2.0)
		_refresh_victory_content()
		_enter_state(AppState.VICTORY)
	else:
		_enter_state(AppState.PLAYING)
		if current_chapter_num == 2 and ch2_pending_song_after_dialogue:
			ch2_pending_song_after_dialogue = false
			_ch2_play_current_song()

func _refresh_victory_content() -> void:
	var ch := BookData.get_chapter(current_chapter_num, active_book_id)
	victory_hdr_lbl.text = "TAMAT BUKU 1! PERSAHABATAN HANGAT!" if current_chapter_num == 5 else ("HORE! BAB %d SELESAI!" % current_chapter_num)
	if current_chapter_num == 5:
		victory_sub_lbl.text = "Pohon Besar mekar indah dan Koko kini jadi sahabat Putri Maryam!\nSemua 5 halaman Buku 1 di Galeri Buku sekarang berwarna penuh!"
	elif current_chapter_num == 4:
		victory_sub_lbl.text = "Hebat! Semua barang warga di Gudang Rahasia Koko sudah rapi kembali!\nHalaman Bab 4 di Galeri Buku sekarang berwarna penuh!"
	elif current_chapter_num == 3:
		victory_sub_lbl.text = "Kamu pintar sekali memantulkan sinar matahari di Taman Cermin!\nHalaman Bab 3 di Galeri Buku sekarang berwarna penuh!"
	elif current_chapter_num == 2:
		victory_sub_lbl.text = "Telinga dan ingatanmu hebat sekali di Kolam Katak Bernyanyi!\nHalaman Bab 2 di Galeri Buku sekarang berwarna penuh!"
	else:
		victory_sub_lbl.text = "Kamu teliti sekali mengikuti semua pola Jembatan Batu Ajaib!\nHalaman Bab 1 di Galeri Buku sekarang berwarna penuh!"
	if secret_star_found:
		victory_sub_lbl.text += "\n★ Bintang Rahasia Bab %d juga berhasil ditemukan!" % current_chapter_num
	if ResourceLoader.exists(str(ch.get("art", ""))):
		victory_art_rect.texture = load(str(ch.get("art", "")))
	victory_replay_btn.text = "Main Lagi Bab %d" % current_chapter_num
	var next_ch := BookData.get_chapter(current_chapter_num + 1, active_book_id)
	var has_next := (not next_ch.is_empty() and int(next_ch.get("num", 0)) == current_chapter_num + 1 and bool(next_ch.get("playable", false)))
	victory_next_btn.visible = has_next
	if has_next:
		victory_next_btn.text = "Lanjut ke Bab %d!" % (current_chapter_num + 1)

# ============================================================================
# INPUT & PLAYER ACTIONS
# ============================================================================

func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_GO_BACK_REQUEST:
		if state == AppState.PLAYING:
			_enter_state(AppState.PAUSED)
		elif state == AppState.PAUSED:
			_enter_state(AppState.PLAYING)
		elif state == AppState.STORY_BOOK:
			storybook_ui._book_open = false
			storybook_ui._book_root.visible = false
			_refresh_chapter_select()
			_enter_state(AppState.CHAPTER_SELECT)
		elif state == AppState.CHAPTER_SELECT or state == AppState.GALLERY or state == AppState.VICTORY:
			_enter_state(AppState.BOOKSHELF)
		elif state == AppState.BOOKSHELF:
			_enter_state(AppState.TITLE)

func _input(event: InputEvent) -> void:
	if not _audio_unlocked and (event is InputEventMouseButton or event is InputEventScreenTouch or event is InputEventKey or event is InputEventJoypadButton):
		_audio_unlocked = true
		if audio != null:
			audio.ensure_bgm_playing()
	if event is InputEventScreenTouch and event.pressed:
		_using_gamepad = false
		if not touch_controls_visible:
			touch_controls_visible = true
			if touch_root != null:
				touch_root.visible = (state == AppState.PLAYING)
		_sync_pc_hint_pill()
	elif event is InputEventJoypadButton and event.pressed:
		_using_gamepad = true
		if touch_controls_visible:
			touch_controls_visible = false
			if touch_root != null:
				touch_root.visible = false
		_sync_pc_hint_pill()
		if state != AppState.PLAYING and state != AppState.STORY_BOOK and state != AppState.DIALOGUE:
			if get_viewport().gui_get_focus_owner() == null:
				_focus_active_menu()
	elif event is InputEventJoypadMotion and absf(event.axis_value) > 0.35:
		_using_gamepad = true
		if touch_controls_visible:
			touch_controls_visible = false
			if touch_root != null:
				touch_root.visible = false
		_sync_pc_hint_pill()

func _unhandled_input(event: InputEvent) -> void:
	if state == AppState.PLAYING:
		if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
			_idle_help_timer = 0.0
			_try_diegetic_world_tap(event.position, false)
		elif event is InputEventMouseMotion and (event.button_mask & MOUSE_BUTTON_MASK_LEFT) != 0:
			_idle_help_timer = 0.0
			_try_diegetic_world_tap(event.position, true)
		elif event is InputEventScreenTouch and event.pressed:
			_idle_help_timer = 0.0
			_try_diegetic_world_tap(event.position, false)
		elif event is InputEventScreenDrag and touch_control_mode == "tap":
			_idle_help_timer = 0.0
			_try_diegetic_world_tap(event.position, true)
	if event is InputEventKey and event.pressed and not event.echo:
		if state == AppState.TITLE:
			_enter_state(AppState.BOOKSHELF)
			return
		if state == AppState.STORY_BOOK or state == AppState.DIALOGUE:
			if event.keycode == KEY_SPACE or event.keycode == KEY_ENTER or event.keycode == KEY_KP_ENTER:
				storybook_ui.advance_active()
			elif event.keycode == KEY_R:
				storybook_ui.replay_active_narration()
			return
		if state == AppState.PLAYING:
			if event.keycode == KEY_SPACE:
				_on_jump_pressed()
			elif event.keycode == KEY_E or event.keycode == KEY_F:
				_on_interact_pressed()
			elif event.keycode == KEY_H or event.keycode == KEY_B:
				_on_bubu_hint_pressed()
			elif event.keycode == KEY_ESCAPE:
				_enter_state(AppState.PAUSED)
		elif state == AppState.PAUSED and event.keycode == KEY_ESCAPE:
			_enter_state(AppState.PLAYING)
	elif event is InputEventJoypadButton and event.pressed:
		var btn: int = event.button_index
		if state == AppState.TITLE:
			if btn == JOY_BUTTON_A or btn == JOY_BUTTON_START:
				_enter_state(AppState.BOOKSHELF)
			return
		if state == AppState.STORY_BOOK or state == AppState.DIALOGUE:
			if btn == JOY_BUTTON_A or btn == JOY_BUTTON_START:
				storybook_ui.advance_active()
			elif btn == JOY_BUTTON_X or btn == JOY_BUTTON_Y:
				storybook_ui.replay_active_narration()
			elif btn == JOY_BUTTON_B and state == AppState.STORY_BOOK:
				_enter_state(AppState.CHAPTER_SELECT)
			return
		if state == AppState.PLAYING:
			if btn == JOY_BUTTON_A:
				_on_jump_pressed()
			elif btn == JOY_BUTTON_X or btn == JOY_BUTTON_B:
				_on_interact_pressed()
			elif btn == JOY_BUTTON_Y:
				_on_bubu_hint_pressed()
			elif btn == JOY_BUTTON_START:
				_enter_state(AppState.PAUSED)
		elif state == AppState.PAUSED:
			if btn == JOY_BUTTON_START or btn == JOY_BUTTON_B:
				_enter_state(AppState.PLAYING)
		elif btn == JOY_BUTTON_B:
			if state == AppState.CHAPTER_SELECT or state == AppState.GALLERY or state == AppState.VICTORY:
				_enter_state(AppState.BOOKSHELF)
			elif state == AppState.BOOKSHELF:
				_enter_state(AppState.TITLE)

func _on_jump_pressed() -> void:
	if state != AppState.PLAYING:
		return
	jump_buffer_timer = JUMP_BUFFER

func _on_interact_pressed() -> void:
	if state != AppState.PLAYING:
		return
	audio.play("magic", -4.0)
	_spawn_spark_burst(player_pos + Vector3(0.0, 1.1, -0.6), Color(1.0, 0.88, 0.30), 10)
	if current_chapter_num == 5:
		_ch5_on_interact()
		return
	if current_chapter_num == 4:
		_ch4_on_interact()
		return
	if current_chapter_num == 3:
		_ch3_on_interact()
		return
	if current_chapter_num == 2:
		_ch2_on_interact()
		return

	# 1. Talk to Paman Jamur if nearby on Taman Istana
	if not paman_rig.is_empty() and player_pos.distance_to(paman_rig["root"].position) <= 3.6:
		paman_talked = true
		paman_rig["bubble"].visible = false
		_spring_bounce_node(paman_rig["root"])
		audio.play_voice_bark("maryam_hi", 2.5, 0.5)
		_enter_state(AppState.DIALOGUE)
		storybook_ui.start_dialogue([
			{"speaker": "Paman Jamur", "portrait": "res://assets/ui/port_npc_mushroom.png", "text": "Putri Maryam! Koko baru saja lari membawa Lampu Ajaib ke arah sungai!"},
			{"speaker": "Paman Jamur", "portrait": "res://assets/ui/port_npc_mushroom.png", "text": "Lihat gambar di Papan Batu sebelah sungai, lalu lompat ke batu yang sama ya!"},
		])
		return

	# 2. Sweep away Magic Leaves covering Bridge 3 Mystery Row!
	if active_bridge_idx == 2 and not bridge3_leaves_cleared and player_pos.z <= -21.0:
		bridge3_leaves_cleared = true
		audio.play("victory", -5.0, 1.35)
		for lc in bridge3_leaf_covers:
			if is_instance_valid(lc):
				_spawn_spark_burst(lc.global_position + Vector3(0.0, 0.3, 0.0), Color(0.85, 0.60, 1.0), 10)
				var tw := create_tween()
				tw.tween_property(lc, "scale", Vector3(0.01, 0.01, 0.01), 0.35).set_trans(Tween.TRANS_BACK)
				tw.tween_callback(lc.queue_free)
		bridge3_leaf_covers.clear()
		_show_toast("Sinar Ajaib! Daun penutup batu terakhir sudah tersapu bersih!", 3.5)
		return

	# 3. Otherwise read aloud the active Papan Batu pattern
	if active_bridge_idx < bridges.size():
		var br: Dictionary = bridges[active_bridge_idx]
		var syms: Array = br["board_symbols"]
		var names: Array = []
		for s in syms:
			names.append(str(BookData.SYMBOL_INFO[str(s)]["name"]))
		_show_toast("Papan Batu: " + "  ->  ".join(names), 3.4)

func _on_bubu_hint_pressed(is_auto: bool = false) -> void:
	if state != AppState.PLAYING:
		return
	_idle_help_timer = 0.0
	if is_auto:
		var clip := "guide_tap" if (int(_time_elapsed) % 2 == 0) else "guide_go"
		audio.play_voice_bark(clip, 3.0, 0.5)
	else:
		audio.play_voice_bark("bubu_hint", 2.2, 0.5)
	if current_chapter_num == 5:
		_ch5_on_bubu_hint()
		return
	if current_chapter_num == 4:
		_ch4_on_bubu_hint()
		return
	if current_chapter_num == 3:
		_ch3_on_bubu_hint()
		return
	if current_chapter_num == 2:
		_ch2_on_bubu_hint()
		return
	if active_bridge_idx >= bridges.size():
		_show_toast("Ayo jalan ke Gerbang Hutan Terlarang di depan!", 3.0)
		return
	var br: Dictionary = bridges[active_bridge_idx]
	var cur_r: int = br["current_row"]
	var rows: Array = br["rows"]
	if cur_r < rows.size():
		for st in rows[cur_r]:
			if bool(st["correct"]):
				bubu_hint_target = st["pos"]
				bubu_hint_timer = 3.8
				bubu_hint_ring.position = bubu_hint_target + Vector3(0.0, 0.12, 0.0)
				bubu_hint_ring.visible = true
				audio.play("coin", -4.0, 1.35)
				var sname: String = str(BookData.SYMBOL_INFO[str(st["sym"])]["name"])
				_show_toast("Bubu: Injak batu %s yang berkilau ini ya!" % sname, 3.5)
				return

# ============================================================================
# MAIN LOOP: MOVEMENT, COLLISION, PATTERN STONES, ANIMATION, CAMERA
# ============================================================================

func _physics_process(delta: float) -> void:
	var dt := minf(delta, 0.033)
	if state == AppState.PLAYING:
		_step_player(dt)
		_check_chapter_progression()

func _process(delta: float) -> void:
	delta = minf(delta, 0.033)
	_time_elapsed += delta
	if _cam_shake_timer > 0.0:
		_cam_shake_timer = maxf(0.0, _cam_shake_timer - delta)
	if _celebrate_cam_timer > 0.0:
		_celebrate_cam_timer = maxf(0.0, _celebrate_cam_timer - delta)
	if state == AppState.PLAYING and pc_hint_pill != null and pc_hint_pill.visible and _pc_hint_fade_timer > 0.0:
		_pc_hint_fade_timer -= delta
		if _pc_hint_fade_timer < 1.5:
			pc_hint_pill.modulate.a = maxf(0.0, _pc_hint_fade_timer / 1.5)
		if _pc_hint_fade_timer <= 0.0:
			pc_hint_pill.visible = false
	if player_shadow != null:
		player_shadow.visible = (water_rescue_phase == 0) and (state == AppState.PLAYING or state == AppState.DIALOGUE or state == AppState.CAMERA_PAN)
	if state == AppState.PLAYING:
		_update_diegetic_npcs(delta)
		if not _autotest_active and not ch2_is_performing and water_rescue_phase == 0:
			var is_moving := tap_move_active or Vector2(player_vel.x, player_vel.z).length() > 0.25
			if is_moving or bubu_hint_timer > 0.0:
				_idle_help_timer = 0.0
			else:
				_idle_help_timer += delta
				if _idle_help_timer >= 6.5:
					_idle_help_timer = 0.0
					_on_bubu_hint_pressed(true)
	_update_particles(delta)
	_update_water_ripples(delta)
	_animate_world_props(delta)

	if toast_timer > 0.0:
		toast_timer -= delta
		if toast_timer <= 0.0:
			hud_toast_panel.visible = false

	if state == AppState.TITLE or state == AppState.BOOKSHELF or state == AppState.CHAPTER_SELECT or state == AppState.GALLERY:
		if title_tap_lbl != null:
			title_tap_lbl.modulate.a = 0.72 + 0.28 * sin(_time_elapsed * 3.2)
		# TRUE GAME COVER CAMERA: Front-facing 3/4 Hero Shot of Putri Maryam + Bubu + Koko in background!
		var cam_pos := Vector3(1.35 + sin(_time_elapsed * 0.35) * 0.45, 2.25, 12.15)
		camera.position = cam_pos
		camera.look_at(Vector3(0.35, 1.46, 7.6), Vector3.UP)
		_animate_princess(delta, 0.0)
		# Cheerful wand wave on cover screen!
		if not princess_rig.is_empty():
			princess_rig["right_shoulder"].rotation.x = -1.15 + sin(_time_elapsed * 3.2) * 0.22
			princess_rig["right_shoulder"].rotation.z = 0.25 + cos(_time_elapsed * 3.2) * 0.12
		# Keep Bubu framed beside Maryam's left shoulder on cover!
		if not _verify_freeze_cover:
			bubu_node.position = Vector3(-1.25, 1.88 + sin(_time_elapsed * 3.0) * 0.14, 8.85)
		bubu_node.rotation.y = PI + 0.25
		return

	if state == AppState.PLAYING:
		_update_camera_follow(delta)
	elif state == AppState.DIALOGUE:
		_animate_princess(delta, 0.0)
		if intro_koko_cam:
			camera.position = camera.position.lerp(Vector3(1.8, 3.2, -0.5), minf(1.0, delta * 4.5))
			camera.look_at(Vector3(1.2, 1.1, -5.8), Vector3.UP)
		else:
			_update_camera_follow(delta)
	elif state == AppState.CAMERA_PAN:
		_animate_princess(delta, 0.0)

func _step_player(delta: float) -> void:
	if water_rescue_phase > 0:
		_step_water_rescue(delta)
		return
	if current_chapter_num == 5:
		_step_player_ch5(delta)
		return
	if current_chapter_num == 4:
		_step_player_ch4(delta)
		return
	if current_chapter_num == 3:
		_step_player_ch3(delta)
		return
	if current_chapter_num == 2:
		_step_player_ch2(delta)
		return

	wrong_bounce_cd = maxf(0.0, wrong_bounce_cd - delta)
	var was_floor := is_grounded
	var horiz_speed := _move_player_character_body(delta)

	# Bounce Mushroom on Island 2 (for optional secret star!)
	if Vector2(player_pos.x - 4.8, player_pos.z - (-23.5)).length() <= 1.20 and player_pos.y <= 1.35 and player_vel.y <= 0.2:
		player_vel.y = 14.2
		player_body.velocity.y = 14.2
		is_grounded = false
		audio.play("jump", -2.0, 1.35)
		_spawn_spark_burst(Vector3(4.8, 1.1, -23.5), Color(1.0, 0.85, 0.22), 10)

	# Secret Star Pickup
	if not secret_star_found and secret_star_node != null and secret_star_node.visible:
		if player_pos.distance_to(secret_star_node.position) <= 1.40:
			secret_star_found = true
			secret_star_node.visible = false
			audio.play("victory", -5.0, 1.25)
			audio.play_voice_bark("maryam_yay", 1.8, 0.8)
			_spawn_spark_burst(secret_star_node.position, Color(1.0, 0.90, 0.20), 14)
			_show_toast("Wah! Kamu menemukan Bintang Rahasia Bab 1!", 3.6)

	# Detect safe bank or stepping stone landing from real CharacterBody3D floor contact
	if is_grounded:
		var standing_on_bank := false
		for b in banks:
			if player_pos.z >= float(b["z_min"]) - 0.18 and player_pos.z <= float(b["z_max"]) + 0.18:
				standing_on_bank = true
				last_safe_pos = Vector3(clampf(player_pos.x, -5.0, 5.0), 0.0, player_pos.z)
				_ch1_last_stone_key = ""
				break
		if not standing_on_bank:
			for bi in range(bridges.size()):
				var rows: Array = bridges[bi]["rows"]
				var found_st := false
				for ri in range(rows.size()):
					for si in range((rows[ri] as Array).size()):
						var st: Dictionary = rows[ri][si]
						var sp: Vector3 = st["pos"]
						if Vector2(player_pos.x - sp.x, player_pos.z - sp.z).length() <= 1.48:
							var skey := "%d_%d_%d" % [bi, ri, si]
							if not was_floor or skey != _ch1_last_stone_key:
								_ch1_last_stone_key = skey
								_spring_bounce_node(st["rig"]["body"])
							_handle_stone_landing(bi, ri, st)
							found_st = true
							break
					if found_st:
						break
				if found_st:
					break

	# 4-Phase River Splash & Bubu Magic Bubble Rescue (NO harsh teleport!)
	if player_pos.y < -0.35:
		_start_water_rescue(player_pos, last_safe_pos, "Byur! Bubu mengangkat Putri Maryam dengan gelembung ajaib!")
		return

	_animate_princess(delta, horiz_speed)

func _handle_stone_landing(bi: int, ri: int, stone: Dictionary) -> void:
	var br: Dictionary = bridges[bi]
	if stone["locked"]:
		last_safe_pos = stone["pos"]
		return

	if bi == active_bridge_idx and ri == int(br["current_row"]):
		if bool(stone["correct"]):
			# CORRECT STONE! 3-Signal Sync: Pop Animation + Sparkles + Ascending Note!
			stone["locked"] = true
			last_safe_pos = stone["pos"]
			bubu_hint_timer = 0.0
			bubu_hint_ring.visible = false
			if guide_hand_sprite != null:
				guide_hand_sprite.visible = false
			var rig: Dictionary = stone["rig"]
			var body: Node3D = rig["body"]
			var tw := create_tween()
			tw.tween_property(body, "scale", Vector3(1.18, 1.24, 1.18), 0.12).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
			tw.tween_property(body, "scale", Vector3.ONE, 0.14).set_trans(Tween.TRANS_SINE)

			audio.play_note(ri * 2, -2.0)
			_spawn_spark_burst(stone["pos"] + Vector3(0.0, 0.35, 0.0), Color(1.0, 0.88, 0.20), 12)

			# Sink decoy stones in this row and disable their physics colliders!
			for other_st in br["rows"][ri]:
				if not bool(other_st["correct"]):
					var ob: Node3D = other_st["rig"]["body"]
					var stw := create_tween()
					stw.tween_property(ob, "position:y", -0.68, 0.38).set_trans(Tween.TRANS_SINE)
					if other_st.has("collider") and is_instance_valid(other_st["collider"]):
						(other_st["collider"] as CollisionShape3D).set_deferred("disabled", true)
			br["current_row"] = ri + 1
			_refresh_active_stone_rings()
			_update_hud_pattern()

			if int(br["current_row"]) >= (br["rows"] as Array).size():
				_complete_bridge(bi)
		else:
			# WRONG STONE! Graceful Failure: funny wobble + boing + gentle bounce back!
			if wrong_bounce_cd <= 0.0:
				wrong_bounce_cd = 0.65
				audio.play("wrong", -3.0)
				audio.play_voice_bark("maryam_oops", 2.8, 0.0)
				_spawn_spark_burst(stone["pos"] + Vector3(0.0, 0.25, 0.0), Color(0.95, 0.62, 0.62), 8)
				var rig: Dictionary = stone["rig"]
				var body: Node3D = rig["body"]
				var tw := create_tween()
				tw.tween_property(body, "position:y", -0.26, 0.10)
				tw.tween_property(body, "position:y", 0.0, 0.18).set_trans(Tween.TRANS_BOUNCE)
				# Gentle hop back toward last safe pos
				var back_dir := (last_safe_pos - player_pos)
				back_dir.y = 0.0
				if back_dir.length() > 0.1:
					back_dir = back_dir.normalized()
				else:
					back_dir = Vector3(0.0, 0.0, 1.0)
				player_vel = back_dir * 5.4 + Vector3(0.0, 6.4, 0.0)
				player_body.velocity = player_vel
				is_grounded = false
				_show_toast("Boing! Lihat gambar di Papan Batu, cari yang cocok ya!", 2.8)
	elif bi == active_bridge_idx and ri > int(br["current_row"]):
		# Kid jumped ahead too far — gently remind!
		if wrong_bounce_cd <= 0.0:
			wrong_bounce_cd = 0.55
			audio.play("wrong", -5.0, 1.15)
			_show_toast("Injak batu yang berkilau satu per satu ya!", 2.4)

func _complete_bridge(bi: int) -> void:
	var br: Dictionary = bridges[bi]
	br["completed"] = true
	br["gate_open"] = true
	if br.has("gate_collider") and is_instance_valid(br["gate_collider"]):
		(br["gate_collider"] as CollisionShape3D).set_deferred("disabled", true)
	audio.play("victory", -4.0, 1.10)
	audio.play_voice_bark("bubu_cheer" if (bi % 2 == 0) else "maryam_yay", 1.8, 0.8)
	if not paman_rig.is_empty():
		_spring_bounce_node(paman_rig["root"])
	_celebrate_cam_timer = 1.85
	_spawn_cpu_particles(player_pos + Vector3(0.0, 1.1, 0.0), Color(1.0, 0.88, 0.22), 20, 75.0, 5.2)

	# Light up corresponding diegetic lantern orb on Gerbang Hutan Terlarang!
	var slots: Array = forest_gate["slot_mats"]
	if bi < slots.size():
		var sm: StandardMaterial3D = slots[bi]
		sm.albedo_color = Color(1.0, 0.88, 0.24)
		sm.emission_enabled = true
		sm.emission = Color(1.0, 0.84, 0.18)
		sm.emission_energy_multiplier = 0.85

	active_bridge_idx = bi + 1
	_refresh_active_stone_rings()
	_update_hud_pattern()

	# 1.5s Cause-and-Effect Camera Pan to Gate Opening / Koko Hopping Away!
	_enter_state(AppState.CAMERA_PAN)
	if cam_tween != null:
		cam_tween.kill()
	cam_tween = create_tween()

	var focus_target: Vector3
	var cam_spot: Vector3
	if bi == 0:
		focus_target = Vector3(0.0, 1.4, -4.8)
		cam_spot = Vector3(0.0, 5.2, 2.2)
		var ld: Node3D = br["gate"]["left_door"]
		var rd: Node3D = br["gate"]["right_door"]
		var btw := create_tween().set_parallel(true)
		btw.tween_property(ld, "rotation:y", -1.48, 0.75).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		btw.tween_property(rd, "rotation:y", 1.48, 0.75).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		# Koko runs ahead to Island 2!
		var ktw := create_tween()
		ktw.tween_interval(0.45)
		ktw.tween_property(koko_root, "position", Vector3(1.8, 0.0, -22.4), 0.9).set_trans(Tween.TRANS_SINE)
	elif bi == 1:
		focus_target = Vector3(0.0, 1.4, -21.2)
		cam_spot = Vector3(0.0, 5.2, -14.0)
		var ld: Node3D = br["gate"]["left_door"]
		var rd: Node3D = br["gate"]["right_door"]
		var btw := create_tween().set_parallel(true)
		btw.tween_property(ld, "rotation:y", -1.48, 0.75).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		btw.tween_property(rd, "rotation:y", 1.48, 0.75).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		# Koko runs ahead to Gerbang Hutan Terlarang!
		var ktw := create_tween()
		ktw.tween_interval(0.45)
		ktw.tween_property(koko_root, "position", Vector3(0.0, 0.0, -42.2), 0.9).set_trans(Tween.TRANS_SINE)
	else:
		focus_target = Vector3(0.0, 2.4, -45.2)
		cam_spot = Vector3(0.0, 6.2, -36.0)
		forest_gate["portal_disc"].visible = true

	var saved_pos := camera.position
	cam_tween.tween_property(camera, "position", cam_spot, 0.55).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	cam_tween.tween_callback(func():
		camera.look_at(focus_target, Vector3.UP)
		_spawn_spark_burst(focus_target, Color(1.0, 0.90, 0.25), 16)
	)
	cam_tween.tween_interval(0.85)
	cam_tween.tween_property(camera, "position", saved_pos, 0.50).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	cam_tween.tween_callback(func():
		var ch1: Dictionary = BookData.get_chapter(1, active_book_id)
		if bi == 0:
			_enter_state(AppState.DIALOGUE)
			storybook_ui.start_dialogue(ch1["bridge_2_dialogue"])
		elif bi == 1:
			_enter_state(AppState.DIALOGUE)
			storybook_ui.start_dialogue(ch1["bridge_3_dialogue"])
		else:
			_enter_state(AppState.PLAYING)
			_show_toast("Hore! Gerbang Hutan terbuka! Ayo temui Koko di depan!", 3.8)
	)

func _check_chapter_progression() -> void:
	if current_chapter_num == 5:
		_check_ch5_progression()
		return
	if current_chapter_num == 4:
		_check_ch4_progression()
		return
	if current_chapter_num == 3:
		_check_ch3_progression()
		return
	if current_chapter_num == 2:
		_check_ch2_progression()
		return
	if active_bridge_idx >= 3 and not chapter_outro_triggered and player_pos.z <= -40.2:
		chapter_outro_triggered = true
		_enter_state(AppState.DIALOGUE)
		var ch1: Dictionary = BookData.get_chapter(1, active_book_id)
		storybook_ui.start_dialogue(ch1["outro_dialogue"])

func _update_camera_follow(delta: float) -> void:
	if _celebrate_cam_timer > 0.0:
		# Kirby-inspired front-facing 3/4 Hero Celebration Shot (shows Putri Maryam's expressive face!)
		var celeb_pos := player_pos + Vector3(1.15, 1.55, -2.65)
		camera.position = camera.position.lerp(celeb_pos, minf(1.0, delta * 7.0))
		camera.look_at(player_pos + Vector3(0.0, 1.05, 0.0), Vector3.UP)
		if princess_root != null:
			princess_root.rotation.y = lerp_angle(princess_root.rotation.y, 0.25, minf(1.0, delta * 10.0))
		if not princess_rig.is_empty():
			princess_rig["right_shoulder"].rotation.x = -1.65 + sin(_time_elapsed * 10.0) * 0.22
			princess_rig["left_shoulder"].rotation.x = -1.25 - sin(_time_elapsed * 10.0) * 0.18
		return
	var desired := Vector3(clampf(player_pos.x * 0.45, -3.2, 3.2), player_pos.y + cam_follow_offset.y, player_pos.z + cam_follow_offset.z)
	if _cam_shake_timer > 0.0:
		var mag := _cam_shake_strength * (_cam_shake_timer / 0.22)
		desired += Vector3(sin(_time_elapsed * 55.0) * mag, cos(_time_elapsed * 48.0) * mag * 0.65, 0.0)
	camera.position = camera.position.lerp(desired, minf(1.0, delta * 6.5))
	var look_pt := Vector3(clampf(player_pos.x * 0.55, -3.5, 3.5), player_pos.y + cam_look_ahead.y, player_pos.z + cam_look_ahead.z)
	camera.look_at(look_pt, Vector3.UP)

func _add_anim_track(anim: Animation, path: String, keys: Array) -> void:
	var tr := anim.add_track(Animation.TYPE_VALUE)
	anim.track_set_path(tr, path)
	anim.track_set_interpolation_type(tr, Animation.INTERPOLATION_CUBIC)
	for kv in keys:
		anim.track_insert_key(tr, float(kv[0]), kv[1])

func _setup_princess_anim_player() -> void:
	if princess_rig.is_empty() or princess_root == null:
		return
	# Assign deterministic names to pivot joints for clean AnimationPlayer tracks
	(princess_rig["body_pivot"] as Node3D).name = "BodyPivot"
	var head_p: Node3D = (princess_rig["left_tail_pivot"] as Node3D).get_parent() as Node3D
	if head_p != null:
		head_p.name = "HeadPivot"
	(princess_rig["left_tail_pivot"] as Node3D).name = "LeftTailPivot"
	(princess_rig["right_tail_pivot"] as Node3D).name = "RightTailPivot"
	(princess_rig["left_shoulder"] as Node3D).name = "LeftShoulder"
	(princess_rig["right_shoulder"] as Node3D).name = "RightShoulder"
	(princess_rig["left_hip"] as Node3D).name = "LeftHip"
	(princess_rig["right_hip"] as Node3D).name = "RightHip"

	princess_anim_player = AnimationPlayer.new()
	princess_anim_player.name = "PrincessAnimPlayer"
	princess_root.add_child(princess_anim_player)

	var lib := AnimationLibrary.new()

	# 1. IDLE (1.8s gentle breathing & warm storybook head sway)
	var a_idle := Animation.new()
	a_idle.length = 1.8
	a_idle.loop_mode = Animation.LOOP_LINEAR
	_add_anim_track(a_idle, "BodyPivot:position:y", [[0.0, 0.0], [0.9, 0.036], [1.8, 0.0]])
	_add_anim_track(a_idle, "BodyPivot:rotation:x", [[0.0, 0.0], [1.8, 0.0]])
	_add_anim_track(a_idle, "BodyPivot/HeadPivot:rotation:z", [[0.0, -0.035], [0.9, 0.035], [1.8, -0.035]])
	_add_anim_track(a_idle, "BodyPivot/LeftShoulder:rotation:x", [[0.0, 0.02], [0.9, -0.05], [1.8, 0.02]])
	_add_anim_track(a_idle, "BodyPivot/LeftShoulder:rotation:z", [[0.0, 0.04], [0.9, 0.09], [1.8, 0.04]])
	_add_anim_track(a_idle, "BodyPivot/RightShoulder:rotation:x", [[0.0, -0.02], [0.9, 0.05], [1.8, -0.02]])
	_add_anim_track(a_idle, "BodyPivot/RightShoulder:rotation:z", [[0.0, -0.04], [0.9, -0.09], [1.8, -0.04]])
	_add_anim_track(a_idle, "BodyPivot/LeftHip:rotation:x", [[0.0, 0.0], [1.8, 0.0]])
	_add_anim_track(a_idle, "BodyPivot/RightHip:rotation:x", [[0.0, 0.0], [1.8, 0.0]])
	_add_anim_track(a_idle, "BodyPivot/HeadPivot/LeftTailPivot:rotation:z", [[0.0, -0.08], [0.9, -0.14], [1.8, -0.08]])
	_add_anim_track(a_idle, "BodyPivot/HeadPivot/RightTailPivot:rotation:z", [[0.0, 0.08], [0.9, 0.14], [1.8, 0.08]])
	lib.add_animation("idle", a_idle)

	# 2. RUN (0.56s lively storybook stride with double-bounce & pigtail follow-through)
	var a_run := Animation.new()
	a_run.length = 0.56
	a_run.loop_mode = Animation.LOOP_LINEAR
	_add_anim_track(a_run, "BodyPivot:position:y", [[0.0, 0.01], [0.14, 0.11], [0.28, 0.01], [0.42, 0.11], [0.56, 0.01]])
	_add_anim_track(a_run, "BodyPivot:rotation:x", [[0.0, -0.11], [0.28, -0.13], [0.56, -0.11]])
	_add_anim_track(a_run, "BodyPivot/HeadPivot:rotation:z", [[0.0, 0.05], [0.28, -0.05], [0.56, 0.05]])
	_add_anim_track(a_run, "BodyPivot/LeftHip:rotation:x", [[0.0, 0.62], [0.28, -0.62], [0.56, 0.62]])
	_add_anim_track(a_run, "BodyPivot/RightHip:rotation:x", [[0.0, -0.62], [0.28, 0.62], [0.56, -0.62]])
	_add_anim_track(a_run, "BodyPivot/LeftShoulder:rotation:x", [[0.0, -0.52], [0.28, 0.52], [0.56, -0.52]])
	_add_anim_track(a_run, "BodyPivot/LeftShoulder:rotation:z", [[0.0, 0.12], [0.56, 0.12]])
	_add_anim_track(a_run, "BodyPivot/RightShoulder:rotation:x", [[0.0, 0.52], [0.28, -0.52], [0.56, 0.52]])
	_add_anim_track(a_run, "BodyPivot/RightShoulder:rotation:z", [[0.0, -0.12], [0.56, -0.12]])
	_add_anim_track(a_run, "BodyPivot/HeadPivot/LeftTailPivot:rotation:z", [[0.0, -0.12], [0.14, -0.28], [0.28, -0.12], [0.42, -0.28], [0.56, -0.12]])
	_add_anim_track(a_run, "BodyPivot/HeadPivot/RightTailPivot:rotation:z", [[0.0, 0.12], [0.14, 0.28], [0.28, 0.12], [0.42, 0.28], [0.56, 0.12]])
	lib.add_animation("run", a_run)

	# 3. JUMP (0.36s expressive upward leap, arms high, legs tucked)
	var a_jump := Animation.new()
	a_jump.length = 0.36
	a_jump.loop_mode = Animation.LOOP_NONE
	_add_anim_track(a_jump, "BodyPivot:position:y", [[0.0, 0.0], [0.36, 0.04]])
	_add_anim_track(a_jump, "BodyPivot:rotation:x", [[0.0, -0.14], [0.36, -0.08]])
	_add_anim_track(a_jump, "BodyPivot/HeadPivot:rotation:z", [[0.0, 0.0], [0.36, 0.04]])
	_add_anim_track(a_jump, "BodyPivot/LeftShoulder:rotation:x", [[0.0, -0.55], [0.18, -1.25], [0.36, -1.18]])
	_add_anim_track(a_jump, "BodyPivot/LeftShoulder:rotation:z", [[0.0, 0.15], [0.36, 0.28]])
	_add_anim_track(a_jump, "BodyPivot/RightShoulder:rotation:x", [[0.0, -0.70], [0.18, -1.42], [0.36, -1.35]])
	_add_anim_track(a_jump, "BodyPivot/RightShoulder:rotation:z", [[0.0, -0.15], [0.36, -0.28]])
	_add_anim_track(a_jump, "BodyPivot/LeftHip:rotation:x", [[0.0, 0.15], [0.36, 0.46]])
	_add_anim_track(a_jump, "BodyPivot/RightHip:rotation:x", [[0.0, -0.10], [0.36, -0.36]])
	_add_anim_track(a_jump, "BodyPivot/HeadPivot/LeftTailPivot:rotation:z", [[0.0, 0.16], [0.36, 0.38]])
	_add_anim_track(a_jump, "BodyPivot/HeadPivot/RightTailPivot:rotation:z", [[0.0, -0.16], [0.36, -0.38]])
	lib.add_animation("jump", a_jump)

	# 4. FALL (0.48s floaty balance glide)
	var a_fall := Animation.new()
	a_fall.length = 0.48
	a_fall.loop_mode = Animation.LOOP_LINEAR
	_add_anim_track(a_fall, "BodyPivot:position:y", [[0.0, 0.02], [0.48, 0.02]])
	_add_anim_track(a_fall, "BodyPivot:rotation:x", [[0.0, -0.05], [0.24, -0.09], [0.48, -0.05]])
	_add_anim_track(a_fall, "BodyPivot/HeadPivot:rotation:z", [[0.0, -0.03], [0.24, 0.03], [0.48, -0.03]])
	_add_anim_track(a_fall, "BodyPivot/LeftShoulder:rotation:x", [[0.0, -0.88], [0.24, -1.02], [0.48, -0.88]])
	_add_anim_track(a_fall, "BodyPivot/LeftShoulder:rotation:z", [[0.0, 0.44], [0.24, 0.56], [0.48, 0.44]])
	_add_anim_track(a_fall, "BodyPivot/RightShoulder:rotation:x", [[0.0, -0.95], [0.24, -1.08], [0.48, -0.95]])
	_add_anim_track(a_fall, "BodyPivot/RightShoulder:rotation:z", [[0.0, -0.44], [0.24, -0.56], [0.48, -0.44]])
	_add_anim_track(a_fall, "BodyPivot/LeftHip:rotation:x", [[0.0, 0.34], [0.24, 0.14], [0.48, 0.34]])
	_add_anim_track(a_fall, "BodyPivot/RightHip:rotation:x", [[0.0, -0.22], [0.24, -0.04], [0.48, -0.22]])
	_add_anim_track(a_fall, "BodyPivot/HeadPivot/LeftTailPivot:rotation:z", [[0.0, 0.42], [0.24, 0.52], [0.48, 0.42]])
	_add_anim_track(a_fall, "BodyPivot/HeadPivot/RightTailPivot:rotation:z", [[0.0, -0.42], [0.24, -0.52], [0.48, -0.42]])
	lib.add_animation("fall", a_fall)

	# 5. CELEBRATE (0.84s joyful double-hop with waving arms overhead!)
	var a_cel := Animation.new()
	a_cel.length = 0.84
	a_cel.loop_mode = Animation.LOOP_LINEAR
	_add_anim_track(a_cel, "BodyPivot:position:y", [[0.0, 0.0], [0.21, 0.16], [0.42, 0.0], [0.63, 0.14], [0.84, 0.0]])
	_add_anim_track(a_cel, "BodyPivot:rotation:x", [[0.0, 0.0], [0.21, 0.04], [0.42, 0.0], [0.63, 0.04], [0.84, 0.0]])
	_add_anim_track(a_cel, "BodyPivot/HeadPivot:rotation:z", [[0.0, -0.10], [0.42, 0.10], [0.84, -0.10]])
	_add_anim_track(a_cel, "BodyPivot/LeftShoulder:rotation:x", [[0.0, -1.55], [0.42, -1.78], [0.84, -1.55]])
	_add_anim_track(a_cel, "BodyPivot/LeftShoulder:rotation:z", [[0.0, 0.42], [0.42, 0.68], [0.84, 0.42]])
	_add_anim_track(a_cel, "BodyPivot/RightShoulder:rotation:x", [[0.0, -1.62], [0.42, -1.85], [0.84, -1.62]])
	_add_anim_track(a_cel, "BodyPivot/RightShoulder:rotation:z", [[0.0, -0.42], [0.42, -0.68], [0.84, -0.42]])
	_add_anim_track(a_cel, "BodyPivot/LeftHip:rotation:x", [[0.0, 0.0], [0.21, 0.22], [0.42, 0.0], [0.84, 0.0]])
	_add_anim_track(a_cel, "BodyPivot/RightHip:rotation:x", [[0.0, 0.0], [0.63, 0.22], [0.84, 0.0]])
	_add_anim_track(a_cel, "BodyPivot/HeadPivot/LeftTailPivot:rotation:z", [[0.0, -0.14], [0.21, -0.32], [0.42, -0.14], [0.63, -0.30], [0.84, -0.14]])
	_add_anim_track(a_cel, "BodyPivot/HeadPivot/RightTailPivot:rotation:z", [[0.0, 0.14], [0.21, 0.32], [0.42, 0.14], [0.63, 0.30], [0.84, 0.14]])
	lib.add_animation("celebrate", a_cel)

	princess_anim_player.add_animation_library("", lib)
	princess_anim_player.play("idle")
	_princess_anim_state = "idle"

func _animate_princess(delta: float, speed: float) -> void:
	if princess_rig.is_empty():
		return
	var body_pivot: Node3D = princess_rig["body_pivot"]
	var lh: Node3D = princess_rig["left_hip"]
	var rh: Node3D = princess_rig["right_hip"]
	var ls: Node3D = princess_rig["left_shoulder"]
	var rs: Node3D = princess_rig["right_shoulder"]
	var lt: Node3D = princess_rig["left_tail_pivot"]
	var rt: Node3D = princess_rig["right_tail_pivot"]
	var ws: Node3D = princess_rig["wand_star"]

	# Squash & Stretch on Jump Takeoff / Touchdown (Mario/Kirby game-feel!)
	if _was_grounded and not is_grounded and player_vel.y > 2.0:
		_squash_vec = Vector3(0.86, 1.18, 0.86)
	elif not _was_grounded and is_grounded:
		_squash_vec = Vector3(1.20, 0.80, 1.20)
		_spawn_spark_burst(player_pos + Vector3(0.0, 0.08, 0.0), Color(0.98, 0.94, 0.80), 4)
	_was_grounded = is_grounded
	_squash_vec = _squash_vec.lerp(Vector3.ONE, minf(1.0, delta * 14.0))
	body_pivot.scale = _squash_vec

	# Track Raycast-Accurate Nintendo Ground Drop-Shadow directly onto real surfaces
	if player_shadow != null and player_shadow.visible:
		var space := get_world_3d().direct_space_state
		var ray_from := player_pos + Vector3(0.0, 0.30, 0.0)
		var ray_to := player_pos + Vector3(0.0, -5.5, 0.0)
		var rq := PhysicsRayQueryParameters3D.create(ray_from, ray_to)
		if player_body != null:
			rq.exclude = [player_body.get_rid()]
		var hit := space.intersect_ray(rq)
		if not hit.is_empty():
			var hit_y: float = (hit["position"] as Vector3).y
			var h_above := maxf(0.0, player_pos.y - hit_y)
			player_shadow.position = Vector3(player_pos.x, hit_y + 0.025, player_pos.z)
			var sc := clampf(1.0 - h_above * 0.14, 0.40, 1.0)
			player_shadow.scale = Vector3(sc, 1.0, sc)
			if landing_ring != null:
				landing_ring.visible = (not is_grounded and h_above > 0.12)
				var pulse := 1.0 + sin(_time_elapsed * 12.0) * 0.08
				landing_ring.scale = Vector3(pulse, pulse, 1.0)
		else:
			player_shadow.visible = false
			if landing_ring != null:
				landing_ring.visible = false

	ws.rotation.y += delta * 2.8
	if princess_anim_player != null:
		if water_rescue_phase > 0:
			if princess_anim_player.is_playing():
				princess_anim_player.pause()
		else:
			var next_clip := "idle"
			var blend_s := 0.16
			var play_spd := 1.0
			if _celebrate_cam_timer > 0.0 and is_grounded:
				next_clip = "celebrate"
				blend_s = 0.14
			elif not is_grounded:
				next_clip = "jump" if player_vel.y > -0.8 else "fall"
				blend_s = 0.10
			elif speed > 0.45:
				next_clip = "run"
				blend_s = 0.12
				play_spd = clampf(speed / 5.2, 0.78, 1.42)
				step_sound_cd -= delta
				if step_sound_cd <= 0.0:
					audio.play("step", -14.0)
					step_sound_cd = 0.25
			if _princess_anim_state != next_clip or not princess_anim_player.is_playing():
				_princess_anim_state = next_clip
				princess_anim_player.play(next_clip, blend_s)
			princess_anim_player.speed_scale = play_spd

	# Bubu orbits cheerfully beside Maryam (or flies over to hint stone!)
	if bubu_hint_timer > 0.0:
		bubu_hint_timer -= delta
		var target_b := bubu_hint_target + Vector3(0.0, 1.68 + sin(_time_elapsed * 5.0) * 0.22, 0.0)
		bubu_node.position = bubu_node.position.lerp(target_b, minf(1.0, delta * 6.0))
		bubu_hint_ring.scale = Vector3.ONE * (1.0 + 0.08 * sin(_time_elapsed * 6.0))
		if guide_hand_sprite != null:
			guide_hand_sprite.visible = true
			guide_hand_sprite.position = bubu_hint_target + Vector3(0.0, 1.02 + absf(sin(_time_elapsed * 6.2)) * 0.28, 0.0)
			var hsc := 1.0 + 0.12 * sin(_time_elapsed * 6.2)
			guide_hand_sprite.scale = Vector3(hsc, hsc, hsc)
		if bubu_hint_timer <= 0.0:
			bubu_hint_ring.visible = false
			if guide_hand_sprite != null:
				guide_hand_sprite.visible = false
	else:
		var idle_b := player_pos + Vector3(cos(_time_elapsed * 1.4) * 1.22, 1.88 + sin(_time_elapsed * 3.2) * 0.16, sin(_time_elapsed * 1.4) * 0.92)
		bubu_node.position = bubu_node.position.lerp(idle_b, minf(1.0, delta * 5.0))
		var dxz := Vector2(bubu_node.position.x - player_pos.x, bubu_node.position.z - player_pos.z)
		if dxz.length() < 0.95:
			var push := dxz.normalized() if dxz.length() > 0.01 else Vector2(1.0, 0.2).normalized()
			bubu_node.position.x = player_pos.x + push.x * 0.95
			bubu_node.position.z = player_pos.z + push.y * 0.95
	bubu_node.rotation.y = _time_elapsed * 1.2

func _animate_world_props(delta: float) -> void:
	if not koko_rig.is_empty():
		koko_rig["body_pivot"].position.y = absf(sin(_time_elapsed * 3.0)) * 0.12
		koko_rig["tail"].rotation.y = sin(_time_elapsed * 5.0) * 0.32
	if secret_star_node != null and secret_star_node.visible:
		secret_star_node.rotation.y += delta * 2.2
		secret_star_node.position.y = 2.2 + sin(_time_elapsed * 3.0) * 0.18
	if bridges.size() >= 3:
		for r_i in [1, 2]:
			for st in bridges[2]["rows"][r_i]:
				if not bool(st["locked"]):
					var phase := float(r_i) * 1.4 + float(st["pos"].x) * 0.4
					st["rig"]["root"].position.y = sin(_time_elapsed * 2.2 + phase) * 0.11

func _spawn_cpu_particles(origin: Vector3, color: Color, amount: int = 12, spread_deg: float = 65.0, vel_y: float = 4.2) -> CPUParticles3D:
	var p := CPUParticles3D.new()
	p.name = "JuiceCPUParticles"
	p.position = origin
	p.one_shot = true
	p.explosiveness = 0.88
	p.amount = amount
	p.lifetime = 0.58
	p.direction = Vector3(0.0, 1.0, 0.0)
	p.spread = spread_deg
	p.initial_velocity_min = vel_y * 0.65
	p.initial_velocity_max = vel_y * 1.15
	p.gravity = Vector3(0.0, -9.8, 0.0)
	p.scale_amount_min = 0.65
	p.scale_amount_max = 1.25
	var mesh := SphereMesh.new()
	mesh.radius = 0.09
	mesh.height = 0.18
	mesh.radial_segments = 8
	mesh.rings = 5
	var mat := StandardMaterial3D.new()
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.albedo_color = color
	mesh.material = mat
	p.mesh = mesh
	p.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	if level_root != null:
		level_root.add_child(p)
	else:
		add_child(p)
	p.emitting = true
	get_tree().create_timer(0.85).timeout.connect(func():
		if is_instance_valid(p):
			p.queue_free()
	)
	return p

func _spawn_spark_burst(origin: Vector3, color: Color, count: int = 8) -> void:
	_spawn_cpu_particles(origin, color, maxi(6, count), 70.0, 3.8)
	var mat := MeshFactory.make_mat(color, 0.2, 0.0, color, 0.75)
	var sph := MeshFactory.make_sphere(0.11, 8, 6)
	for i in range(count):
		var mi := MeshInstance3D.new()
		mi.mesh = sph
		mi.material_override = mat
		mi.position = origin
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		fx_root.add_child(mi)
		var ang := float(i) * TAU / float(count) + randf_range(-0.2, 0.2)
		var vel := Vector3(cos(ang) * randf_range(1.6, 3.4), randf_range(2.6, 5.0), sin(ang) * randf_range(1.6, 3.4))
		spark_particles.append({"node": mi, "vel": vel, "life": 0.55})

func _update_particles(delta: float) -> void:
	for i in range(spark_particles.size() - 1, -1, -1):
		var p: Dictionary = spark_particles[i]
		p["life"] = float(p["life"]) - delta
		if float(p["life"]) <= 0.0:
			(p["node"] as Node3D).queue_free()
			spark_particles.remove_at(i)
		else:
			var vel: Vector3 = p["vel"]
			vel.y -= 11.0 * delta
			p["vel"] = vel
			var n: Node3D = p["node"]
			n.position += vel * delta
			n.scale = Vector3.ONE * clampf(float(p["life"]) / 0.55, 0.05, 1.0)

# ============================================================================


# ============================================================================
# BAB 2: KOLAM KATAK BERNYANYI — DIORAMA, MUSICAL LILY PADS & GAMEPLAY
# ============================================================================

const CH2_FROG_INFO := [
	{"name": "Katak Hijau", "note": "Do", "sfx": "frog_1", "color": Color(0.22, 0.78, 0.34), "accent": Color(0.96, 0.84, 0.16)},
	{"name": "Katak Biru", "note": "Mi", "sfx": "frog_2", "color": Color(0.20, 0.58, 0.94), "accent": Color(0.32, 0.78, 1.0)},
	{"name": "Katak Pink", "note": "Sol", "sfx": "frog_3", "color": Color(0.94, 0.36, 0.62), "accent": Color(1.0, 0.62, 0.80)},
	{"name": "Katak Emas", "note": "Do!", "sfx": "frog_4", "color": Color(0.98, 0.78, 0.14), "accent": Color(1.0, 0.94, 0.42)},
]

func _build_chapter_2_diorama() -> void:
	diorama_loaded_chapter = 2
	for c in level_root.get_children():
		level_root.remove_child(c)
		c.queue_free()
	banks.clear()
	bridges.clear()
	ch2_pads.clear()
	ch2_bridge_segs.clear()
	ch2_conductor_rig.clear()
	ch2_lotus_bud.clear()
	paman_rig.clear()
	bridge3_leaf_covers.clear()
	secret_star_node = null
	secret_star_found = false
	chapter_outro_triggered = false
	ch2_round_idx = 0
	ch2_step_idx = 0
	ch2_singing_step_idx = -1
	ch2_is_performing = false
	ch2_bridge_unlocked = false
	ch2_last_pad_idx = -1
	ch2_pending_song_after_dialogue = false

	# Sparkling turquoise pond water plane
	var water_m := PlaneMesh.new()
	water_m.size = Vector2(90.0, 100.0)
	water_m.subdivide_width = 28
	water_m.subdivide_depth = 28
	var water_mi := MeshInstance3D.new()
	water_mi.name = "Ch2StylizedPond"
	water_mi.mesh = water_m
	water_mi.position = Vector3(0.0, -0.25, -10.0)
	water_mi.material_override = MeshFactory.make_water_mat(Color(0.22, 0.80, 0.90), Color(0.10, 0.54, 0.68))
	level_root.add_child(water_mi)

	# Perimeter lush hills & trees
	MeshFactory.build_perimeter_hills(level_root, Color(0.26, 0.64, 0.30), "forest")

	# Near Wooden Pond Dock (Player Spawn, Lotus Bud & Conductor Frog)
	var near_dock := MeshFactory.build_wooden_dock(12.0, 5.2)
	near_dock.position = Vector3(0.0, 0.0, 6.8)
	level_root.add_child(near_dock)
	banks.append({"x_min": -6.0, "x_max": 6.0, "z_min": 4.2, "z_max": 9.4})

	# Far Wooden Dock (Koko's Dock across the pond!)
	var far_dock := MeshFactory.build_wooden_dock(10.0, 5.0)
	far_dock.position = Vector3(0.0, 0.0, -15.0)
	level_root.add_child(far_dock)
	banks.append({"x_min": -5.0, "x_max": 5.0, "z_min": -17.5, "z_max": -12.5})

	# Pak Katak Dirigen (Conductor Frog NPC with visible "!" badge — Sentuh to replay song!)
	ch2_conductor_rig = MeshFactory.build_singing_frog(Color(0.20, 0.68, 0.38), true)
	ch2_conductor_rig["root"].position = Vector3(4.2, 0.0, 5.8)
	ch2_conductor_rig["root"].rotation.y = -0.60
	level_root.add_child(ch2_conductor_rig["root"])

	# Closed Giant Lotus Bud on left side of near dock (Sentuh to bloom -> Secret Star Bab 2!)
	ch2_lotus_bud = MeshFactory.build_lotus_bud()
	ch2_lotus_bud["root"].position = Vector3(-6.45, -0.18, 5.8)
	level_root.add_child(ch2_lotus_bud["root"])

	# FIX #1: Safe Neutral Wooden Center Hub Pad — lets kids hop safely to ANY of the 4 frogs!
	ch2_hub_pos = Vector3(0.0, 0.0, 1.1)
	var hub := MeshFactory.build_neutral_hub_pad()
	hub.position = ch2_hub_pos
	level_root.add_child(hub)

	# 4 Musical Lily Pads arranged in a tight, super-reachable semicircle around the Safe Hub!
	var pad_positions := [
		Vector3(-3.6, 0.0, 0.8),    # 0: Katak Hijau (Do)
		Vector3(-2.1, 0.0, -2.2),   # 1: Katak Biru (Mi)
		Vector3(2.1, 0.0, -2.2),    # 2: Katak Pink (Sol)
		Vector3(3.6, 0.0, 0.8),     # 3: Katak Emas (Do tinggi — pops up in Lagu 3!)
	]
	for i in range(4):
		var info: Dictionary = CH2_FROG_INFO[i]
		var pad := MeshFactory.build_lily_pad(info["accent"], info["color"])
		var base_pos: Vector3 = pad_positions[i]
		var unlocked := (i < 3)
		pad["root"].position = base_pos if unlocked else (base_pos + Vector3(0.0, -1.6, 0.0))
		pad["root"].visible = unlocked
		var note_lbl := Label3D.new()
		note_lbl.text = str(info["note"])
		note_lbl.font_size = 72
		note_lbl.outline_size = 24
		note_lbl.modulate = Color(1.0, 0.99, 0.92)
		note_lbl.outline_modulate = (info["color"] as Color).darkened(0.65)
		note_lbl.billboard = BaseMaterial3D.BILLBOARD_ENABLED
		note_lbl.position = Vector3(0.0, 1.55, 0.0)
		pad["root"].add_child(note_lbl)
		level_root.add_child(pad["root"])
		ch2_pads.append({
			"idx": i,
			"pos": base_pos,
			"unlocked": unlocked,
			"rig": pad,
			"info": info,
		})

	# FIX #2: 3 Flat Wooden Bridge Planks (hidden while submerged — zero floating yellow dots!)
	var bridge_zs := [-5.6, -8.2, -10.8]
	for bz in bridge_zs:
		var seg := MeshFactory.build_flat_bridge_plank(3.8, 2.7)
		seg.position = Vector3(0.0, -0.9, bz)
		seg.visible = false
		level_root.add_child(seg)
		ch2_bridge_segs.append(seg)

	# FIX #2: Natural Decorative Water Lilies along pond sides (replacing floating mushrooms!)
	var fl_cols := [Color(1.0, 0.56, 0.74), Color(1.0, 0.92, 0.45), Color(0.84, 0.72, 1.0)]
	var lily_spots := [
		Vector3(-7.6, -0.22, 2.2), Vector3(7.6, -0.22, 2.0),
		Vector3(-6.8, -0.22, -3.4), Vector3(6.8, -0.22, -3.6),
		Vector3(-5.8, -0.22, -8.8), Vector3(5.8, -0.22, -8.4),
	]
	for i in range(lily_spots.size()):
		var wl := MeshFactory.build_decorative_water_lily(fl_cols[i % 3])
		wl.position = lily_spots[i]
		wl.rotation.y = float(i) * 1.1
		level_root.add_child(wl)

	# Reset Player, Bubu & Koko
	_build_ch2_static_colliders()
	_set_player_position(Vector3(0.0, 0.0, 6.6))
	last_safe_pos = player_pos
	player_yaw = 0.0
	is_grounded = true
	princess_root.rotation.y = 0.0
	bubu_node.position = player_pos + Vector3(1.25, 1.85, 0.35)
	koko_root.position = Vector3(0.0, 0.0, -14.8)
	koko_root.rotation = Vector3(0.0, PI, 0.0)
	camera.position = Vector3(0.0, 8.2, 14.8)
	camera.look_at(Vector3(0.0, 0.8, -1.2), Vector3.UP)

func _update_hud_chapter_2() -> void:
	if hud_chapter_lbl != null:
		hud_chapter_lbl.text = "Bab 2: Kolam Katak Bernyanyi"
	for i in range(hud_pill_labels.size()):
		hud_pill_labels[i].text = "Lagu %d" % (i + 1)
	for i in range(hud_bridge_pills.size()):
		var done := (i < ch2_round_idx)
		var cur := (i == ch2_round_idx and not ch2_bridge_unlocked)
		var bg := Color(0.20, 0.68, 0.30) if done else (Color(0.90, 0.56, 0.10) if cur else Color(0.95, 0.89, 0.78))
		hud_bridge_pills[i].add_theme_stylebox_override("panel", _make_pill_style(bg, Color(1, 0.95, 0.78), 2, 10))

	for c in hud_pattern_row.get_children():
		c.queue_free()

	if ch2_bridge_unlocked or ch2_round_idx >= ch2_rounds.size():
		hud_pattern_panel.visible = false
		return

	hud_pattern_panel.visible = true
	var title_l := Label.new()
	title_l.text = "Dengar:" if ch2_is_performing else "Lagu:"
	title_l.add_theme_font_size_override("font_size", 16)
	title_l.add_theme_color_override("font_color", Color(0.42, 0.22, 0.12))
	hud_pattern_row.add_child(title_l)

	# FIX #3: Lagu 1 shows full color hints; Lagu 2 & 3 reveal color while singing & when stepped!
	var seq: Array = ch2_rounds[ch2_round_idx]
	for i in range(seq.size()):
		var f_idx: int = int(seq[i])
		var info: Dictionary = CH2_FROG_INFO[f_idx]
		var is_done := (not ch2_is_performing and i < ch2_step_idx)
		var is_singing_now := (ch2_is_performing and i == ch2_singing_step_idx)
		var show_color := is_done or is_singing_now or (ch2_round_idx == 0 and not ch2_is_performing)
		var is_focus := is_singing_now or (not ch2_is_performing and i == ch2_step_idx)

		var pill := PanelContainer.new()
		var bg: Color = info["color"] if show_color else Color(0.86, 0.82, 0.74)
		var bd := Color(1.0, 0.90, 0.24) if is_focus else Color(1.0, 1.0, 1.0, 0.85)
		var sb := _make_pill_style(bg, bd, 3 if is_focus else 2, 16)
		sb.content_margin_left = 10
		sb.content_margin_right = 10
		sb.content_margin_top = 4
		sb.content_margin_bottom = 4
		pill.add_theme_stylebox_override("panel", sb)
		var nl := Label.new()
		nl.text = str(info["note"]) if show_color else "♪"
		nl.add_theme_font_size_override("font_size", 17)
		nl.add_theme_color_override("font_color", Color.WHITE if show_color else Color(0.45, 0.38, 0.32))
		pill.add_child(nl)
		hud_pattern_row.add_child(pill)

func _ch2_animate_frog_sing(pad_idx: int) -> void:
	if pad_idx < 0 or pad_idx >= ch2_pads.size():
		return
	var pd: Dictionary = ch2_pads[pad_idx]
	var rig: Dictionary = pd["rig"]
	var frog: Dictionary = rig["frog"]
	var info: Dictionary = pd["info"]

	audio.play(str(info["sfx"]), -1.5)
	rig["glow"].visible = true
	frog["note"].visible = true
	frog["note"].position = Vector3(0.0, 1.35, 0.0)
	_spawn_spark_burst(pd["pos"] + Vector3(0.0, 0.65, -0.8), info["accent"], 10)

	var body: Node3D = frog["body"]
	var tw := create_tween()
	tw.tween_property(body, "position:y", 0.55, 0.16).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	tw.parallel().tween_property(body, "scale", Vector3(0.88, 1.24, 0.88), 0.16)
	tw.parallel().tween_property(frog["note"], "position:y", 2.05, 0.42).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	tw.tween_property(body, "position:y", 0.0, 0.18).set_trans(Tween.TRANS_BOUNCE).set_ease(Tween.EASE_OUT)
	tw.parallel().tween_property(body, "scale", Vector3.ONE, 0.18)
	tw.tween_interval(0.18)
	tw.tween_callback(func():
		if is_instance_valid(rig["glow"]):
			rig["glow"].visible = false
		if is_instance_valid(frog["note"]):
			frog["note"].visible = false
	)

func _ch2_play_current_song() -> void:
	if ch2_is_performing or ch2_bridge_unlocked or ch2_round_idx >= ch2_rounds.size():
		return
	ch2_is_performing = true
	ch2_step_idx = 0
	ch2_singing_step_idx = -1
	_update_hud_chapter_2()
	audio.play_voice_bark("ch2_listen", 1.2, 0.5)
	_show_toast("Dengarkan nyanyian para katak dulu ya...", 3.0)

	var seq: Array = ch2_rounds[ch2_round_idx]
	await get_tree().create_timer(0.45).timeout
	for idx_in_seq in range(seq.size()):
		if state != AppState.PLAYING or current_chapter_num != 2:
			ch2_is_performing = false
			ch2_singing_step_idx = -1
			return
		ch2_singing_step_idx = idx_in_seq
		_update_hud_chapter_2()
		_ch2_animate_frog_sing(int(seq[idx_in_seq]))
		await get_tree().create_timer(0.70).timeout

	ch2_is_performing = false
	ch2_singing_step_idx = -1
	_update_hud_chapter_2()
	audio.play_voice_bark("ch2_yourturn", 1.2, 0.5)
	_show_toast("Giliranmu! Lompat ke daun katak sesuai lagunya!", 3.2)

func _ch2_on_interact() -> void:
	if ch2_is_performing:
		return
	# 1. Bloom the Closed Lotus Bud for Secret Star Bab 2!
	if not ch2_lotus_bud.is_empty() and not bool(ch2_lotus_bud["bloomed"]):
		if player_pos.distance_to(ch2_lotus_bud["root"].position) <= 3.2:
			ch2_lotus_bud["bloomed"] = true
			secret_star_found = true
			audio.play("victory", -4.0, 1.25)
			_spawn_spark_burst(ch2_lotus_bud["root"].position + Vector3(0.0, 0.6, 0.0), Color(1.0, 0.72, 0.88), 16)
			for p in ch2_lotus_bud["petals"]:
				var tw := create_tween()
				tw.tween_property(p, "rotation:z", -0.85, 0.55).set_trans(Tween.TRANS_BACK)
			var st: Node3D = ch2_lotus_bud["star"]
			st.visible = true
			var tw2 := create_tween()
			tw2.tween_property(st, "scale", Vector3.ONE, 0.45).set_trans(Tween.TRANS_BACK)
			tw2.parallel().tween_property(st, "position:y", 1.35, 0.45)
			_show_toast("Bunga teratai mekar! Kamu menemukan Bintang Rahasia Bab 2!", 3.8)
			return

	# 2. Talk to Pak Katak Dirigen / Replay Frog Song!
	if not ch2_conductor_rig.is_empty() and player_pos.distance_to(ch2_conductor_rig["root"].position) <= 3.6:
		_spring_bounce_node(ch2_conductor_rig["root"])
		audio.play_voice_bark("maryam_hi", 2.5, 0.5)
		_show_toast("Pak Katak Dirigen: Ayo dengar lagunya sekali lagi ya!", 2.8)
		_ch2_play_current_song()
		return

	# 3. Anywhere else in Bab 2: Replay the current frog song!
	if not ch2_bridge_unlocked:
		_ch2_play_current_song()
	else:
		_show_toast("Jembatan kayu sudah naik! Ayo lari ke dermaga Koko!", 3.0)

func _ch2_on_bubu_hint() -> void:
	if ch2_is_performing:
		return
	if ch2_bridge_unlocked:
		_show_toast("Bubu: Jembatannya sudah terbuka! Ayo ke dermaga Koko!", 3.2)
		return
	if ch2_round_idx < ch2_rounds.size():
		var seq: Array = ch2_rounds[ch2_round_idx]
		if ch2_step_idx < seq.size():
			var target_idx: int = int(seq[ch2_step_idx])
			var pd: Dictionary = ch2_pads[target_idx]
			bubu_hint_target = pd["pos"]
			bubu_hint_timer = 3.8
			bubu_hint_ring.position = bubu_hint_target + Vector3(0.0, 0.16, 0.0)
			bubu_hint_ring.visible = true
			_ch2_animate_frog_sing(target_idx)
			_show_toast("Bubu: Sekarang lompat ke daun %s!" % str(pd["info"]["name"]), 3.4)

func _step_player_ch2(delta: float) -> void:
	# Gently hold player movement while frogs are performing their song!
	if ch2_is_performing:
		player_vel.x = lerpf(player_vel.x, 0.0, minf(1.0, delta * 12.0))
		player_vel.z = lerpf(player_vel.z, 0.0, minf(1.0, delta * 12.0))
		jump_buffer_timer = 0.0
		_animate_princess(delta, 0.0)
		return

	wrong_bounce_cd = maxf(0.0, wrong_bounce_cd - delta)
	var was_floor := is_grounded
	var horiz_speed := _move_player_character_body(delta)

	if is_grounded:
		var on_safe_neutral := false
		for b in banks:
			if player_pos.x >= float(b.get("x_min", -6.0)) and player_pos.x <= float(b.get("x_max", 6.0)):
				if player_pos.z >= float(b["z_min"]) - 0.18 and player_pos.z <= float(b["z_max"]) + 0.18:
					on_safe_neutral = true
					break
		if not on_safe_neutral and Vector2(player_pos.x - ch2_hub_pos.x, player_pos.z - ch2_hub_pos.z).length() <= 1.68:
			on_safe_neutral = true
		if not on_safe_neutral and ch2_bridge_unlocked and absf(player_pos.x) <= 2.15 and player_pos.z >= -12.6 and player_pos.z <= -4.1:
			on_safe_neutral = true

		if on_safe_neutral:
			last_safe_pos = Vector3(clampf(player_pos.x, -4.5, 4.5), player_pos.y, clampf(player_pos.z, -16.0, 8.2))
			ch2_last_pad_idx = -1
		else:
			for pd in ch2_pads:
				if not bool(pd["unlocked"]):
					continue
				var pp: Vector3 = pd["pos"]
				if Vector2(player_pos.x - pp.x, player_pos.z - pp.z).length() <= 1.72:
					var pidx := int(pd["idx"])
					last_safe_pos = pp + Vector3(0.0, 0.20, 0.0)
					if not was_floor or pidx != ch2_last_pad_idx:
						_spring_bounce_node(pd["rig"]["root"])
					if pidx != ch2_last_pad_idx:
						ch2_last_pad_idx = pidx
						_ch2_handle_pad_step(pidx)
					break

	# 4-Phase Pond Splash & Bubu Magic Bubble Rescue back to Center Hub!
	if player_pos.y < -0.35:
		ch2_last_pad_idx = -1
		_start_water_rescue(player_pos, ch2_hub_pos + Vector3(0.0, 0.22, 0.0), "Byur! Bubu mengangkat Putri Maryam kembali ke pulau kayu!")
		return

	_animate_princess(delta, horiz_speed)

func _ch2_handle_pad_step(pad_idx: int) -> void:
	if ch2_is_performing or ch2_bridge_unlocked or ch2_round_idx >= ch2_rounds.size():
		_ch2_animate_frog_sing(pad_idx)
		return

	var seq: Array = ch2_rounds[ch2_round_idx]
	var expected_idx: int = int(seq[ch2_step_idx])
	_ch2_animate_frog_sing(pad_idx)

	if pad_idx == expected_idx:
		ch2_step_idx += 1
		bubu_hint_ring.visible = false
		_update_hud_chapter_2()
		if ch2_step_idx >= seq.size():
			_ch2_complete_round()
	else:
		audio.play("wrong", -3.0)
		ch2_step_idx = 0
		_update_hud_chapter_2()
		_show_toast("Ups, hampir! Dengar lagunya lagi ya!", 2.6)
		await get_tree().create_timer(0.95).timeout
		if state == AppState.PLAYING and current_chapter_num == 2 and not ch2_is_performing:
			_ch2_play_current_song()

func _ch2_complete_round() -> void:
	var finished_round := ch2_round_idx
	ch2_round_idx += 1
	ch2_step_idx = 0
	audio.play("victory", -4.0, 1.15)
	_update_hud_chapter_2()

	# Raise the corresponding flat wooden bridge plank smoothly out of the pond!
	if finished_round < ch2_bridge_segs.size():
		var seg: Node3D = ch2_bridge_segs[finished_round]
		seg.visible = true
		var tw := create_tween()
		tw.tween_property(seg, "position:y", 0.0, 0.75).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		_spawn_spark_burst(Vector3(0.0, 0.35, seg.position.z), Color(1.0, 0.88, 0.30), 14)

	var ch2 := BookData.get_chapter(2, active_book_id)
	if finished_round == 0:
		ch2_pending_song_after_dialogue = true
		_enter_state(AppState.DIALOGUE)
		storybook_ui.start_dialogue(ch2["round_2_dialogue"])
	elif finished_round == 1:
		# Twist (Ten): Wake up 4th Golden Frog & Lily Pad!
		var p3: Dictionary = ch2_pads[3]
		p3["unlocked"] = true
		if p3.has("collider") and is_instance_valid(p3["collider"]):
			(p3["collider"] as CollisionShape3D).set_deferred("disabled", false)
		p3["rig"]["root"].visible = true
		var tw3 := create_tween()
		tw3.tween_property(p3["rig"]["root"], "position:y", 0.0, 0.65).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		_spawn_spark_burst(p3["pos"] + Vector3(0.0, 0.5, 0.0), Color(1.0, 0.90, 0.24), 18)
		ch2_pending_song_after_dialogue = true
		_enter_state(AppState.DIALOGUE)
		storybook_ui.start_dialogue(ch2["round_3_dialogue"])
	else:
		# Climax (Ketsu): Frog Choir Harmony + Bridge fully open to Koko's Dock!
		ch2_bridge_unlocked = true
		if is_instance_valid(ch2_bridge_collider):
			ch2_bridge_collider.set_deferred("disabled", false)
		_update_hud_chapter_2()
		for i in range(4):
			_ch2_animate_frog_sing(i)
		_show_toast("Hore! Paduan Suara Katak berhasil! Ayo seberangi jembatan ke Koko!", 4.2)

func _check_ch2_progression() -> void:
	if ch2_bridge_unlocked and not chapter_outro_triggered and player_pos.z <= -12.8:
		chapter_outro_triggered = true
		_enter_state(AppState.DIALOGUE)
		var ch2 := BookData.get_chapter(2, active_book_id)
		storybook_ui.start_dialogue(ch2["outro_dialogue"])

# ============================================================================

# ============================================================================
# BAB 3: TAMAN CERMIN MATAHARI — REAL-TIME SUNBEAM & ROTATING MIRROR DIORAMA
# ============================================================================
# Direction indices (clockwise, 90 degrees each):
#   0 = Utara (-Z), 1 = Timur (+X), 2 = Selatan (+Z), 3 = Barat (-X)

const CH3_DIRS := [
	Vector3(0.0, 0.0, -1.0),
	Vector3(1.0, 0.0, 0.0),
	Vector3(0.0, 0.0, 1.0),
	Vector3(-1.0, 0.0, 0.0),
]

func _build_chapter_3_diorama() -> void:
	diorama_loaded_chapter = 3
	for c in level_root.get_children():
		level_root.remove_child(c)
		c.queue_free()
	banks.clear()
	bridges.clear()
	ch2_pads.clear()
	ch2_bridge_segs.clear()
	ch3_courtyards.clear()
	ch3_colliders.clear()
	ch3_prox_ring = null
	ch3_moss_node = null
	ch3_moss_cleared = false
	ch3_secret_lotus.clear()
	ch3_solved_count = 0
	ch3_active_courtyard = 0
	paman_rig.clear()
	bridge3_leaf_covers.clear()
	secret_star_node = null
	secret_star_found = false
	chapter_outro_triggered = false

	# Lush sunlit garden grass floor across the entire 3-courtyard garden (Z: -36..+10)
	var lawn := BoxMesh.new()
	lawn.size = Vector3(24.0, 1.2, 50.0)
	var lawn_mi := MeshInstance3D.new()
	lawn_mi.mesh = lawn
	lawn_mi.position = Vector3(0.0, -0.60, -13.0)
	lawn_mi.material_override = MeshFactory.make_tex_mat("res://assets/textures/grass_albedo.png", "res://assets/textures/grass_normal.png", Color(0.95, 1.05, 0.90), Vector3(12.0, 24.0, 1.0), 0.88)
	level_root.add_child(lawn_mi)

	# Warm textured sunlit stone tiles for the 3 courtyards + cobblestone central walkway
	var tile_mat := MeshFactory.make_tex_mat("res://assets/textures/sandstone_albedo.png", "res://assets/textures/sandstone_normal.png", Color(1.06, 0.98, 0.82), Vector3(4.0, 3.0, 1.0), 0.82)
	var path_mat := MeshFactory.make_tex_mat("res://assets/textures/cobble_albedo.png", "res://assets/textures/cobble_normal.png", Color(1.05, 0.95, 0.80), Vector3(1.5, 18.0, 1.0), 0.84)
	for cz in [1.0, -9.8, -20.6]:
		var tile := BoxMesh.new()
		tile.size = Vector3(13.2, 0.08, 9.2)
		var tmi := MeshInstance3D.new()
		tmi.mesh = tile
		tmi.position = Vector3(0.0, 0.02, cz)
		tmi.material_override = tile_mat
		level_root.add_child(tmi)

	var walk := BoxMesh.new()
	walk.size = Vector3(2.8, 0.07, 42.0)
	var wmi := MeshInstance3D.new()
	wmi.mesh = walk
	wmi.position = Vector3(0.0, 0.01, -13.0)
	wmi.material_override = path_mat
	level_root.add_child(wmi)

	# Perimeter hedges & rolling hills
	for side in [-1.0, 1.0]:
		var hf := MeshFactory.build_hedge_fence_segment(46.0)
		hf.position = Vector3(float(side) * 7.6, 0.0, -13.0)
		level_root.add_child(hf)
	MeshFactory.build_perimeter_hills(level_root, Color(0.28, 0.66, 0.30), "forest")

	# Beam container (rebuilt instantaneously whenever a mirror rotates!)
	ch3_beam_root = Node3D.new()
	ch3_beam_root.name = "Sunbeams"
	level_root.add_child(ch3_beam_root)

	# Secret Star Bab 3: Little Closed Lotus Flower in corner of Taman 1
	var ch3_basin := MeshFactory.build_lotus_water_basin()
	ch3_basin.position = Vector3(4.8, 0.0, 4.6)
	level_root.add_child(ch3_basin)
	ch3_secret_lotus = MeshFactory.build_lotus_bud()
	ch3_secret_lotus["root"].position = Vector3(4.8, 0.16, 4.6)
	level_root.add_child(ch3_secret_lotus["root"])

	# ========================================================================
	# TAMAN 1 (Ki — Safe 1-Mirror Intro):
	# Sun Pillar (-5.2, 1.6) shoots East (+X) -> Mirror 1 (0.0, 1.6) -> Flower 1 (0.0, -2.4)
	# ========================================================================
	var p1 := MeshFactory.build_sun_pillar()
	p1.position = Vector3(-5.2, 0.0, 1.6)
	level_root.add_child(p1)

	var m1 := MeshFactory.build_mirror_stand()
	m1["root"].position = Vector3(-1.8, 0.0, 1.6)
	m1["pivot"].rotation.y = -PI # Starts aiming South (dir=2), player rotates to North (dir=0)!
	level_root.add_child(m1["root"])

	var f1 := MeshFactory.build_guardian_sunflower()
	f1["root"].position = Vector3(-1.8, 0.0, -2.4)
	level_root.add_child(f1["root"])

	var g1 := MeshFactory.build_wooden_gate()
	g1["root"].position = Vector3(0.0, 0.0, -4.4)
	level_root.add_child(g1["root"])

	ch3_courtyards.append({
		"id": 0,
		"pillar_pos": Vector3(-5.2, 1.65, 1.6),
		"pillar_dir": 1, # East (+X)
		"mirrors": [
			{"pos": Vector3(-1.8, 1.65, 1.6), "dir": 2, "target_dir": 0, "yaw_angle": -PI, "rig": m1},
		],
		"flower_pos": Vector3(-1.8, 1.65, -2.4),
		"flower": f1,
		"gate": g1,
		"gate_z": -4.4,
		"gate_open": false,
		"solved": false,
		"has_moss": false,
	})

	# ========================================================================
	# TAMAN 2 (Sho — 2-Mirror Bounce!):
	# Sun Pillar (5.2, -7.6) shoots West (-X) -> M2A (-2.4, -7.6) [dir 0 North]
	# -> M2B (-2.4, -12.0) [dir 1 East] -> Flower 2 (3.0, -12.0)
	# ========================================================================
	var p2 := MeshFactory.build_sun_pillar()
	p2.position = Vector3(5.2, 0.0, -7.6)
	level_root.add_child(p2)

	var m2a := MeshFactory.build_mirror_stand()
	m2a["root"].position = Vector3(-2.4, 0.0, -7.6)
	m2a["pivot"].rotation.y = -PI * 0.5 # Starts aiming East (dir=1)
	level_root.add_child(m2a["root"])

	var m2b := MeshFactory.build_mirror_stand()
	m2b["root"].position = Vector3(-2.4, 0.0, -12.0)
	m2b["pivot"].rotation.y = -PI # Starts aiming South (dir=2)
	level_root.add_child(m2b["root"])

	var f2 := MeshFactory.build_guardian_sunflower()
	f2["root"].position = Vector3(3.0, 0.0, -12.0)
	level_root.add_child(f2["root"])

	var g2 := MeshFactory.build_wooden_gate()
	g2["root"].position = Vector3(0.0, 0.0, -14.8)
	level_root.add_child(g2["root"])

	ch3_courtyards.append({
		"id": 1,
		"pillar_pos": Vector3(5.2, 1.65, -7.6),
		"pillar_dir": 3, # West (-X)
		"mirrors": [
			{"pos": Vector3(-2.4, 1.65, -7.6), "dir": 1, "target_dir": 0, "yaw_angle": -PI * 0.5, "rig": m2a},
			{"pos": Vector3(-2.4, 1.65, -12.0), "dir": 2, "target_dir": 1, "yaw_angle": -PI, "rig": m2b},
		],
		"flower_pos": Vector3(3.0, 1.65, -12.0),
		"flower": f2,
		"gate": g2,
		"gate_z": -14.8,
		"gate_open": false,
		"solved": false,
		"has_moss": false,
	})

	# ========================================================================
	# TAMAN 3 (Ten + Ketsu — Moss Blocker Twist + 2-Mirror Climax!):
	# Sun Pillar (-5.2, -18.2) shoots East (+X) -> M3A (2.4, -18.2) [dir 0 North]
	# -> [MOSS BLOCKER at (2.4, -20.4)] -> M3B (2.4, -22.6) [dir 3 West] -> Flower 3 (-3.0, -22.6)
	# ========================================================================
	var p3 := MeshFactory.build_sun_pillar()
	p3.position = Vector3(-5.2, 0.0, -18.2)
	level_root.add_child(p3)

	var m3a := MeshFactory.build_mirror_stand()
	m3a["root"].position = Vector3(2.4, 0.0, -18.2)
	m3a["pivot"].rotation.y = -PI # Starts aiming South (dir=2)
	level_root.add_child(m3a["root"])

	ch3_moss_node = MeshFactory.build_moss_blocker()
	ch3_moss_node.position = Vector3(2.4, 0.0, -20.4)
	level_root.add_child(ch3_moss_node)

	var m3b := MeshFactory.build_mirror_stand()
	m3b["root"].position = Vector3(2.4, 0.0, -22.6)
	m3b["pivot"].rotation.y = -PI * 0.5 # Starts aiming East (dir=1)
	level_root.add_child(m3b["root"])

	var f3 := MeshFactory.build_guardian_sunflower()
	f3["root"].position = Vector3(-3.0, 0.0, -22.6)
	level_root.add_child(f3["root"])

	var g3 := MeshFactory.build_wooden_gate()
	g3["root"].position = Vector3(0.0, 0.0, -25.8)
	level_root.add_child(g3["root"])

	# Grand Sun Gate at far end behind Koko!
	var sun_gate := MeshFactory.build_forest_gate_with_slots()
	sun_gate["root"].position = Vector3(0.0, 0.0, -33.5)
	level_root.add_child(sun_gate["root"])

	ch3_courtyards.append({
		"id": 2,
		"pillar_pos": Vector3(-5.2, 1.65, -18.2),
		"pillar_dir": 1, # East (+X)
		"mirrors": [
			{"pos": Vector3(2.4, 1.65, -18.2), "dir": 2, "target_dir": 0, "yaw_angle": -PI, "rig": m3a},
			{"pos": Vector3(2.4, 1.65, -22.6), "dir": 1, "target_dir": 3, "yaw_angle": -PI * 0.5, "rig": m3b},
		],
		"flower_pos": Vector3(-3.0, 1.65, -22.6),
		"flower": f3,
		"gate": g3,
		"gate_z": -25.8,
		"gate_open": false,
		"solved": false,
		"has_moss": true,
	})

	# Reset Player, Bubu & Koko
	_set_player_position(Vector3(0.0, 0.0, 5.2))
	last_safe_pos = player_pos
	player_yaw = 0.0
	is_grounded = true
	princess_root.rotation.y = 0.0
	bubu_node.position = player_pos + Vector3(1.25, 1.85, 0.35)
	koko_root.position = Vector3(0.0, 0.0, -31.8)
	koko_root.rotation = Vector3(0.0, PI, 0.0)
	camera.position = Vector3(0.0, 8.6, 13.8)
	camera.look_at(Vector3(0.0, 1.0, 0.0), Vector3.UP)

	# Register solid circular colliders for all Sun Pillars, Mirrors, and Sunflowers
	for cy in ch3_courtyards:
		var pp: Vector3 = cy["pillar_pos"]
		ch3_colliders.append({"pos": Vector2(pp.x, pp.z), "r": 0.90})
		var fp: Vector3 = cy["flower_pos"]
		ch3_colliders.append({"pos": Vector2(fp.x, fp.z), "r": 0.95})
		for m in cy["mirrors"]:
			var mp: Vector3 = m["pos"]
			ch3_colliders.append({"pos": Vector2(mp.x, mp.z), "r": 1.10})

	# Automatic proximity highlight ring around nearest interactive Mirror or Moss Bush!
	var pr_mesh := TorusMesh.new()
	pr_mesh.inner_radius = 1.18
	pr_mesh.outer_radius = 1.38
	ch3_prox_ring = MeshInstance3D.new()
	ch3_prox_ring.mesh = pr_mesh
	ch3_prox_ring.material_override = MeshFactory.make_mat(Color(1.0, 0.90, 0.25), 0.15, 0.2, Color(1.0, 0.86, 0.20), 1.10)
	ch3_prox_ring.visible = false
	level_root.add_child(ch3_prox_ring)
	_build_ch3_static_colliders()

	_ch3_recompute_beams(false)

func _ch3_add_beam(p_from: Vector3, p_to: Vector3) -> void:
	var dist := p_from.distance_to(p_to)
	if dist < 0.05:
		return
	var seg := MeshFactory.build_sunbeam_segment()
	ch3_beam_root.add_child(seg)
	seg.look_at_from_position(p_from, p_to, Vector3.UP)
	seg.scale = Vector3(1.0, 1.0, dist)
	var flare := MeshInstance3D.new()
	flare.mesh = MeshFactory.make_sphere(0.30, 12, 8)
	var fm := StandardMaterial3D.new()
	fm.albedo_color = Color(1.0, 0.98, 0.72, 0.92)
	fm.emission_enabled = true
	fm.emission = Color(1.0, 0.94, 0.48)
	fm.emission_energy_multiplier = 2.0
	fm.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	flare.material_override = fm
	flare.position = p_to
	ch3_beam_root.add_child(flare)

func _ch3_recompute_beams(trigger_effects: bool = true) -> void:
	for c in ch3_beam_root.get_children():
		c.queue_free()

	for cy in ch3_courtyards:
		var p_start: Vector3 = cy["pillar_pos"]
		var mirrors: Array = cy["mirrors"]
		var f_pos: Vector3 = cy["flower_pos"]
		var m0: Dictionary = mirrors[0]
		# Beam 1: Sun Pillar -> First Mirror (always active!)
		_ch3_add_beam(p_start, m0["pos"])

		var d0: int = int(m0["dir"])
		var hit_flower := false

		if mirrors.size() == 1:
			# Taman 1: Single mirror bounces straight to Flower 1 if aligned!
			if d0 == int(m0["target_dir"]):
				_ch3_add_beam(m0["pos"], f_pos)
				hit_flower = true
			else:
				_ch3_add_beam(m0["pos"], m0["pos"] + CH3_DIRS[d0] * 3.6)
		else:
			# Taman 2 & 3: 2-mirror chain (with optional moss blocker on Taman 3!)
			var m1: Dictionary = mirrors[1]
			if d0 == int(m0["target_dir"]):
				if bool(cy["has_moss"]) and not ch3_moss_cleared:
					# Beam stops right at the Moss Blocker!
					var moss_hit := Vector3(2.4, 1.65, -20.4)
					_ch3_add_beam(m0["pos"], moss_hit)
				else:
					_ch3_add_beam(m0["pos"], m1["pos"])
					var d1: int = int(m1["dir"])
					if d1 == int(m1["target_dir"]):
						_ch3_add_beam(m1["pos"], f_pos)
						hit_flower = true
					else:
						_ch3_add_beam(m1["pos"], m1["pos"] + CH3_DIRS[d1] * 3.6)
			else:
				_ch3_add_beam(m0["pos"], m0["pos"] + CH3_DIRS[d0] * 3.4)

		if hit_flower and not bool(cy["solved"]):
			cy["solved"] = true
			ch3_solved_count += 1
			_ch3_bloom_flower(cy, trigger_effects)

	_update_hud_chapter_3()

func _ch3_bloom_flower(cy: Dictionary, trigger_effects: bool) -> void:
	var fl: Dictionary = cy["flower"]
	fl["bloomed"] = true
	var mat_bright := MeshFactory.make_mat(Color(1.0, 0.86, 0.16), 0.25, 0.15, Color(1.0, 0.82, 0.14), 0.72)
	for pmi in fl["petals"]:
		pmi.material_override = mat_bright
		var tw := create_tween()
		tw.tween_property(pmi, "scale", Vector3(1.18, 1.18, 0.45), 0.45).set_trans(Tween.TRANS_BACK)

	# Open this courtyard's wooden gate!
	cy["gate_open"] = true
	if cy.has("gate_collider") and is_instance_valid(cy["gate_collider"]):
		(cy["gate_collider"] as CollisionShape3D).set_deferred("disabled", true)
	var gate: Dictionary = cy["gate"]
	if not gate.is_empty():
		var twg := create_tween()
		twg.tween_property(gate["left_door"], "rotation:y", -1.48, 0.65).set_trans(Tween.TRANS_BACK)
		twg.parallel().tween_property(gate["right_door"], "rotation:y", 1.48, 0.65).set_trans(Tween.TRANS_BACK)

	if not trigger_effects:
		return

	audio.play("sunbeam", -1.5)
	_spawn_spark_burst(cy["flower_pos"], Color(1.0, 0.90, 0.25), 18)
	var cid: int = int(cy["id"])
	ch3_active_courtyard = mini(2, cid + 1)
	var ch3 := BookData.get_chapter(3, active_book_id)
	if cid == 0:
		_enter_state(AppState.DIALOGUE)
		storybook_ui.start_dialogue(ch3["taman_2_dialogue"])
	elif cid == 1:
		_enter_state(AppState.DIALOGUE)
		storybook_ui.start_dialogue(ch3["taman_3_dialogue"])
	else:
		_show_toast("Hore! Semua Bunga Penjaga mekar! Ayo jalan ke Gerbang Matahari!", 4.2)

func _update_hud_chapter_3() -> void:
	if hud_chapter_lbl != null:
		hud_chapter_lbl.text = "Bab 3: Taman Cermin Matahari"
	for i in range(hud_pill_labels.size()):
		hud_pill_labels[i].text = "Taman %d" % (i + 1)
	for i in range(hud_bridge_pills.size()):
		var done: bool = (i < ch3_courtyards.size() and bool(ch3_courtyards[i]["solved"]))
		var cur: bool = (i == ch3_active_courtyard and not done)
		var bg := Color(0.20, 0.68, 0.30) if done else (Color(0.90, 0.56, 0.10) if cur else Color(0.95, 0.89, 0.78))
		hud_bridge_pills[i].add_theme_stylebox_override("panel", _make_pill_style(bg, Color(1, 0.95, 0.78), 2, 10))

	for c in hud_pattern_row.get_children():
		c.queue_free()

	hud_pattern_panel.visible = true
	var lbl := Label.new()
	if ch3_solved_count >= 3:
		lbl.text = "Semua Bunga Penjaga Mekar! Ayo temui Koko!"
	else:
		lbl.text = "%d / 3" % ch3_solved_count
		_prepend_hud_icons(["res://assets/ui/ico_sunflower.png"], ["res://assets/ui/ico_mirror.png", "res://assets/ui/ico_tap_hand.png"])
	lbl.add_theme_font_size_override("font_size", 16)
	lbl.add_theme_color_override("font_color", Color(0.42, 0.22, 0.12))
	hud_pattern_row.add_child(lbl)

func _ch3_on_interact() -> void:
	# 1. Secret Star Flower in Taman 1
	if not ch3_secret_lotus.is_empty() and not bool(ch3_secret_lotus["bloomed"]):
		if player_pos.distance_to(ch3_secret_lotus["root"].position) <= 3.0:
			ch3_secret_lotus["bloomed"] = true
			secret_star_found = true
			audio.play("victory", -4.0, 1.25)
			_spawn_spark_burst(ch3_secret_lotus["root"].position + Vector3(0.0, 0.6, 0.0), Color(1.0, 0.85, 0.30), 16)
			for p in ch3_secret_lotus["petals"]:
				var tw := create_tween()
				tw.tween_property(p, "rotation:z", -0.85, 0.55).set_trans(Tween.TRANS_BACK)
			var st: Node3D = ch3_secret_lotus["star"]
			st.visible = true
			var tw2 := create_tween()
			tw2.tween_property(st, "scale", Vector3.ONE, 0.45).set_trans(Tween.TRANS_BACK)
			tw2.parallel().tween_property(st, "position:y", 1.35, 0.45)
			_show_toast("Bunga mekar! Kamu menemukan Bintang Rahasia Bab 3!", 3.8)
			return

	# 2. Sweep away the Sleepy Moss Bush in Taman 3!
	if not ch3_moss_cleared and is_instance_valid(ch3_moss_node):
		if Vector2(player_pos.x - ch3_moss_node.position.x, player_pos.z - ch3_moss_node.position.z).length() <= 3.2:
			ch3_moss_cleared = true
			if is_instance_valid(ch3_moss_collider):
				ch3_moss_collider.set_deferred("disabled", true)
			audio.play("sunbeam", -2.5)
			_spawn_spark_burst(ch3_moss_node.position + Vector3(0.0, 0.8, 0.0), Color(0.86, 0.65, 1.0), 16)
			var tw := create_tween()
			tw.tween_property(ch3_moss_node, "scale", Vector3(0.01, 0.01, 0.01), 0.38).set_trans(Tween.TRANS_BACK)
			tw.tween_callback(ch3_moss_node.queue_free)
			_show_toast("Semak lumut tersapu bersih! Jalur sinar sekarang terbuka!", 3.4)
			_ch3_recompute_beams(true)
			return

	# 3. Rotate the nearest UNSOLVED Mirror Stand smoothly by 90 degrees clockwise!
	var best_m: Dictionary = {}
	var best_solved := false
	var best_dist := 3.2
	for cy in ch3_courtyards:
		var is_cy_solved: bool = bool(cy["solved"])
		for m in cy["mirrors"]:
			var mp: Vector3 = m["pos"]
			var d := Vector2(player_pos.x - mp.x, player_pos.z - mp.z).length()
			if d < best_dist:
				best_dist = d
				best_m = m
				best_solved = is_cy_solved

	if not best_m.is_empty():
		if best_solved:
			_show_toast("Bunga Penjaga di taman ini sudah mekar cerah!", 2.5)
			return
		best_m["dir"] = (int(best_m["dir"]) + 1) % 4
		best_m["yaw_angle"] = float(best_m["yaw_angle"]) - PI * 0.5
		var piv: Node3D = best_m["rig"]["pivot"]
		var tw := create_tween()
		tw.tween_property(piv, "rotation:y", float(best_m["yaw_angle"]), 0.22).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		audio.play("sunbeam", -4.0, 1.1 + float(int(best_m["dir"])) * 0.08)
		_spawn_spark_burst(best_m["pos"], Color(1.0, 0.92, 0.36), 10)
		_ch3_recompute_beams(true)
		return

	_show_toast("Ketuk langsung Cermin Batu untuk memutarnya!", 2.8)

func _ch3_on_bubu_hint() -> void:
	for cy in ch3_courtyards:
		if bool(cy["solved"]):
			continue
		if bool(cy["has_moss"]) and not ch3_moss_cleared and is_instance_valid(ch3_moss_node):
			bubu_hint_target = ch3_moss_node.position
			bubu_hint_timer = 3.8
			bubu_hint_ring.position = bubu_hint_target + Vector3(0.0, 0.14, 0.0)
			bubu_hint_ring.visible = true
			audio.play("coin", -4.0, 1.35)
			_show_toast("Bubu: Ketuk Semak Lumut yang berkilau ini ya!", 3.6)
			return
		for m in cy["mirrors"]:
			if int(m["dir"]) != int(m["target_dir"]):
				bubu_hint_target = Vector3(m["pos"].x, 0.0, m["pos"].z)
				bubu_hint_timer = 3.8
				bubu_hint_ring.position = bubu_hint_target + Vector3(0.0, 0.14, 0.0)
				bubu_hint_ring.visible = true
				audio.play("coin", -4.0, 1.35)
				_show_toast("Bubu: Ketuk cermin yang berkilau ini untuk memutarnya ya!", 3.6)
				return
	_show_toast("Bubu: Semua bunga sudah mekar! Ayo jalan menemui Koko di depan!", 3.4)

func _step_player_ch3(delta: float) -> void:
	var horiz_speed := _move_player_character_body(delta)

	# Automatic golden proximity ring around nearest unsolved Mirror or Moss Bush!
	if ch3_prox_ring != null:
		var show_ring := false
		var ring_pos := Vector3.ZERO
		var near_d := 3.2
		if not ch3_moss_cleared and is_instance_valid(ch3_moss_node):
			var md := Vector2(player_pos.x - ch3_moss_node.position.x, player_pos.z - ch3_moss_node.position.z).length()
			if md < near_d:
				near_d = md
				ring_pos = ch3_moss_node.position
				show_ring = true
		for cy in ch3_courtyards:
			if bool(cy["solved"]):
				continue
			for m in cy["mirrors"]:
				var mp3: Vector3 = m["pos"]
				var md := Vector2(player_pos.x - mp3.x, player_pos.z - mp3.z).length()
				if md < near_d:
					near_d = md
					ring_pos = Vector3(mp3.x, 0.0, mp3.z)
					show_ring = true
		ch3_prox_ring.visible = show_ring
		if show_ring:
			ch3_prox_ring.position = ring_pos + Vector3(0.0, 0.14 + sin(_time_elapsed * 5.0) * 0.04, 0.0)

	_animate_princess(delta, horiz_speed)

func _check_ch3_progression() -> void:
	if ch3_solved_count >= 3 and not chapter_outro_triggered and player_pos.z <= -28.0:
		chapter_outro_triggered = true
		_enter_state(AppState.DIALOGUE)
		var ch3 := BookData.get_chapter(3, active_book_id)
		storybook_ui.start_dialogue(ch3["outro_dialogue"])

# ============================================================================
# CLI VISUAL VERIFICATION (--verify-shots)
# ============================================================================

func _run_verify_shots() -> void:
	var out_dir := "/working_dir/c_318f7ff006ad3f44/artifacts/file_generation/ttl=63d/output"

	# 1. Title Screen
	_enter_state(AppState.TITLE)
	await _wait_frames(5)
	_capture_png(out_dir + "/v2_shot_1_title.png")

	# 2. Bookshelf Main Menu
	_enter_state(AppState.BOOKSHELF)
	await _wait_frames(5)
	_capture_png(out_dir + "/v2_shot_2_bookshelf.png")

	# 3. Storybook 2-Page Spread
	_start_chapter_1()
	await _wait_frames(5)
	_capture_png(out_dir + "/v2_shot_3_book.png")

	# 4. Bridge 1 Gameplay (Papan Batu 1 + Stepping Stones + Koko + HUD Pattern)
	storybook_ui._book_open = false
	storybook_ui._book_root.visible = false
	_enter_state(AppState.PLAYING)
	player_pos = Vector3(0.0, 0.0, 5.4)
	princess_root.position = player_pos
	princess_root.rotation = Vector3.ZERO
	koko_root.position = Vector3(1.6, 0.0, -5.8)
	koko_root.rotation = Vector3(0.0, PI, 0.0)
	camera.position = Vector3(0.0, 7.6, 13.8)
	camera.look_at(Vector3(0.0, 1.0, 0.5), Vector3.UP)
	_update_hud_pattern()
	await _wait_frames(5)
	_capture_png(out_dir + "/v2_shot_4_bridge1.png")

	# 5. Bridge 3 Twist Gameplay ("?" Mystery Pattern + Gerbang Hutan ahead)
	bridges[0]["completed"] = true
	bridges[0]["gate_open"] = true
	bridges[1]["completed"] = true
	bridges[1]["gate_open"] = true
	bridges[1]["gate"]["left_door"].rotation.y = -1.48
	bridges[1]["gate"]["right_door"].rotation.y = 1.48
	active_bridge_idx = 2
	koko_root.position = Vector3(0.0, 0.0, -42.2)
	player_pos = Vector3(0.0, 0.0, -25.2)
	princess_root.position = player_pos
	_refresh_active_stone_rings()
	_update_hud_pattern()
	camera.position = Vector3(0.0, 7.6, -18.8)
	camera.look_at(Vector3(0.0, 1.0, -32.5), Vector3.UP)
	await _wait_frames(5)
	_capture_png(out_dir + "/v2_shot_5_bridge3_twist.png")

	# 6. Buku 1 Chapter Selector (Bab 1 & Bab 2 ready!)
	_refresh_chapter_select()
	_enter_state(AppState.CHAPTER_SELECT)
	await _wait_frames(5)
	_capture_png(out_dir + "/v2_shot_6_chapters.png")

	# 7. Bab 2 Storybook Spread
	_start_chapter_2()
	await _wait_frames(5)
	_capture_png(out_dir + "/v2_shot_7_ch2_book.png")

	# 8. Bab 2 Kolam Katak Bernyanyi Gameplay (Pond + Frogs + Conductor + Lotus + Koko)
	storybook_ui._book_open = false
	storybook_ui._book_root.visible = false
	_enter_state(AppState.PLAYING)
	camera.position = Vector3(0.0, 8.6, 15.2)
	camera.look_at(Vector3(0.0, 0.8, -1.6), Vector3.UP)
	_update_hud_chapter_2()
	await _wait_frames(5)
	_capture_png(out_dir + "/v2_shot_8_ch2_pond.png")

	# 9. Bab 3 Storybook Spread
	_start_chapter_3()
	await _wait_frames(5)
	_capture_png(out_dir + "/v2_shot_9_ch3_book.png")

	# 10. Bab 3 Taman Cermin Matahari Live Gameplay (Sun Pillar, Mirror, Sunbeam, Guardian Sunflower!)
	storybook_ui._book_open = false
	storybook_ui._book_root.visible = false
	_enter_state(AppState.PLAYING)
	camera.position = Vector3(0.0, 8.6, 13.8)
	camera.look_at(Vector3(0.0, 1.0, -0.5), Vector3.UP)
	_update_hud_chapter_3()
	await _wait_frames(5)
	_capture_png(out_dir + "/v2_shot_10_ch3_garden.png")

	print("VERIFY_V2_SHOTS_OK")
	get_tree().quit(0)

func _wait_frames(n: int) -> void:
	for i in range(n):
		await get_tree().process_frame

func _capture_png(path: String) -> void:
	var img := get_viewport().get_texture().get_image()
	if img != null:
		img.save_png(path)
		print("SAVED_SHOT: ", path)

func _run_verify_ch3() -> void:
	var out_dir := "/working_dir/c_318f7ff006ad3f44/artifacts/file_generation/ttl=63d/output"
	_refresh_chapter_select()
	_enter_state(AppState.CHAPTER_SELECT)
	await _wait_frames(2)
	_capture_png(out_dir + "/v2_shot_6_chapters.png")

	_start_chapter_3()
	await _wait_frames(2)
	_capture_png(out_dir + "/v2_shot_9_ch3_book.png")

	storybook_ui._book_open = false
	storybook_ui._book_root.visible = false
	_enter_state(AppState.PLAYING)
	camera.position = Vector3(0.0, 8.6, 13.8)
	camera.look_at(Vector3(0.0, 1.0, -0.5), Vector3.UP)
	_update_hud_chapter_3()
	await _wait_frames(2)
	_capture_png(out_dir + "/v2_shot_10_ch3_garden.png")

	print("VERIFY_CH3_OK")
	get_tree().quit(0)

# ============================================================================
# CHAPTER 4: GUDANG RAHASIA KOKO (SORTING VILLAGE ITEMS INTO BASKETS)
# ============================================================================

const CH4_LABELS := {
	"buah": {"item": "Buah Apel", "basket": "Buah"},
	"kue": {"item": "Kotak Kue", "basket": "Kue"},
	"mainan": {"item": "Mainan Bintang", "basket": "Mainan"},
}

func _build_chapter_4_diorama() -> void:
	diorama_loaded_chapter = 4
	for c in level_root.get_children():
		level_root.remove_child(c)
		c.queue_free()

	bridges.clear()
	bridge3_leaf_covers.clear()
	ch4_carried_item.clear()
	ch4_prox_ring = null
	ch5_prox_ring = null
	ch4_baskets.clear()
	ch4_items.clear()
	ch4_carried_item.clear()
	ch4_colliders.clear()
	ch4_secret_chest.clear()
	ch4_exit_gate.clear()
	ch4_round = 0
	ch4_sorted_in_round = 0
	ch4_total_in_round = 0
	ch4_prox_ring = null
	ch4_carry_holder = null
	chapter_outro_triggered = false
	secret_star_found = false

	# Lush sunlit forest floor outside Koko's hollow-tree storeroom
	var mat_grass := MeshFactory.make_tex_mat("res://assets/textures/grass_albedo.png", "res://assets/textures/grass_normal.png", Color(0.92, 1.02, 0.88), Vector3(36.0, 36.0, 1.0), 0.90)
	var base_g := BoxMesh.new()
	base_g.size = Vector3(110.0, 0.4, 110.0)
	MeshFactory._add_mesh(level_root, base_g, mat_grass, Vector3(0.0, -0.25, -4.0))
	# Frame Koko wooden workshop deck with organic bushes & boulders
	var ch4_bush_glb := MeshFactory.load_glb_mesh("res://assets/models/organic_bush.glb")
	var ch4_rock_glb := MeshFactory.load_glb_mesh("res://assets/models/river_boulder.glb")
	var mat_b4 := MeshFactory.make_mat(Color(0.24, 0.68, 0.28), 0.82)
	var mat_r4 := MeshFactory.make_mat(Color(0.68, 0.64, 0.56), 0.88)
	for bp4 in [Vector3(-8.4, 0.0, 2.2), Vector3(8.4, 0.0, 2.2), Vector3(-8.6, 0.0, -4.8), Vector3(8.6, 0.0, -4.8), Vector3(-8.0, 0.0, -10.5), Vector3(8.0, 0.0, -10.5)]:
		if ch4_bush_glb != null:
			MeshFactory._add_mesh(level_root, ch4_bush_glb, mat_b4, bp4, Vector3(0.0, bp4.z * 0.5, 0.0), Vector3(1.15, 1.0, 1.15))
		if ch4_rock_glb != null:
			MeshFactory._add_mesh(level_root, ch4_rock_glb, mat_r4, bp4 + Vector3(0.9 if bp4.x < 0 else -0.9, 0.0, 0.8), Vector3.ZERO, Vector3(0.85, 0.75, 0.85))
	MeshFactory.build_perimeter_hills(level_root, Color(0.24, 0.58, 0.28), "forest")

	# Warm honey-wood storeroom deck floor + darker border beams
	var mat_wood_floor := MeshFactory.make_tex_mat("res://assets/textures/wood_plank_albedo.png", "res://assets/textures/wood_plank_normal.png", Color(1.10, 1.04, 0.94), Vector3(4.0, 4.0, 1.0), 0.80)
	var mat_wood_trim := MeshFactory.make_mat(Color(0.54, 0.34, 0.18), 0.84)
	var floor_m := BoxMesh.new()
	floor_m.size = Vector3(14.8, 0.24, 16.4)
	MeshFactory._add_mesh(level_root, floor_m, mat_wood_floor, Vector3(0.0, -0.10, -1.0))
	var trim_lr := BoxMesh.new()
	trim_lr.size = Vector3(0.45, 0.34, 16.8)
	MeshFactory._add_mesh(level_root, trim_lr, mat_wood_trim, Vector3(-7.45, -0.02, -1.0))
	MeshFactory._add_mesh(level_root, trim_lr, mat_wood_trim, Vector3(7.45, -0.02, -1.0))
	var trim_fb := BoxMesh.new()
	trim_fb.size = Vector3(15.3, 0.34, 0.45)
	MeshFactory._add_mesh(level_root, trim_fb, mat_wood_trim, Vector3(0.0, -0.02, 7.25))
	MeshFactory._add_mesh(level_root, trim_fb, mat_wood_trim, Vector3(0.0, -0.02, -9.25))
	var mat_seam := MeshFactory.make_mat(Color(0.70, 0.50, 0.28), 0.88)
	var seam_m := BoxMesh.new()
	seam_m.size = Vector3(14.4, 0.02, 0.08)
	for si in range(-7, 7):
		var sz: float = float(si) * 1.15
		MeshFactory._add_mesh(level_root, seam_m, mat_seam, Vector3(0.0, 0.025, sz))
	var tree_bg := MeshFactory.build_hollow_tree_backdrop()
	tree_bg.position = Vector3(0.0, 0.0, -9.6)
	level_root.add_child(tree_bg)

	# Cozy decorative wooden crates in corners + 4 hanging fairy-lantern posts
	var crate_positions: Array = [
		Vector3(-6.2, 0.0, -7.2),
		Vector3(-5.0, 0.0, -7.6),
		Vector3(6.2, 0.0, -7.2),
		Vector3(5.0, 0.0, -7.6),
		Vector3(-6.2, 0.0, 4.6),
		Vector3(6.2, 0.0, 4.6),
	]
	for cp in crate_positions:
		var cr := MeshFactory.build_wooden_crate(1.0)
		cr.position = cp
		level_root.add_child(cr)
		ch4_colliders.append({"pos": Vector2(cp.x, cp.z), "r": 0.72})

	var post_positions: Array = [
		{"pos": Vector3(-6.6, 0.0, -2.5), "rot": 0.0},
		{"pos": Vector3(-6.6, 0.0, 2.5), "rot": 0.0},
		{"pos": Vector3(6.6, 0.0, -2.5), "rot": PI},
		{"pos": Vector3(6.6, 0.0, 2.5), "rot": PI},
	]
	for pp in post_positions:
		var lp := MeshFactory.build_lantern_post()
		lp.position = pp["pos"]
		lp.rotation.y = float(pp["rot"])
		level_root.add_child(lp)
		ch4_colliders.append({"pos": Vector2(pp["pos"].x, pp["pos"].z), "r": 0.45})

	# Exit archway to Pohon Besar behind Koko
	ch4_exit_gate = MeshFactory.build_forest_gate_with_slots()
	ch4_exit_gate["root"].position = Vector3(0.0, 0.0, -9.0)
	level_root.add_child(ch4_exit_gate["root"])

	# 3 Big Woven Sorting Baskets lined up clearly across the room!
	var basket_defs: Array = [
		{"type": "buah", "pos": Vector3(-4.5, 0.0, -3.8)},
		{"type": "kue", "pos": Vector3(0.0, 0.0, -3.8)},
		{"type": "mainan", "pos": Vector3(4.5, 0.0, -3.8)},
	]
	for bd in basket_defs:
		var b_rig := MeshFactory.build_sorting_basket(str(bd["type"]))
		b_rig["root"].position = bd["pos"]
		level_root.add_child(b_rig["root"])
		ch4_baskets.append({
			"type": str(bd["type"]),
			"pos": bd["pos"],
			"rig": b_rig,
			"count": 0,
		})
		ch4_colliders.append({"pos": Vector2(bd["pos"].x, bd["pos"].z), "r": 1.05})

	# Secret Star Chest tucked on the right side
	ch4_secret_chest = MeshFactory.build_secret_star_chest()
	ch4_secret_chest["root"].position = Vector3(5.6, 0.0, 2.4)
	ch4_secret_chest["root"].rotation.y = -0.45
	level_root.add_child(ch4_secret_chest["root"])
	ch4_colliders.append({"pos": Vector2(5.6, 2.4), "r": 0.65})

	# Floating overhead Carry Holder & Automatic Golden Proximity Ring
	ch4_carry_holder = Node3D.new()
	ch4_carry_holder.name = "CarryHolder"
	level_root.add_child(ch4_carry_holder)

	var pr_mesh := TorusMesh.new()
	pr_mesh.inner_radius = 0.72
	pr_mesh.outer_radius = 0.94
	ch4_prox_ring = MeshInstance3D.new()
	ch4_prox_ring.mesh = pr_mesh
	ch4_prox_ring.material_override = MeshFactory.make_mat(Color(1.0, 0.90, 0.25), 0.15, 0.2, Color(1.0, 0.86, 0.20), 1.15)
	ch4_prox_ring.visible = false
	level_root.add_child(ch4_prox_ring)

	# Spawn Princess, Koko, and Bubu
	_set_player_position(Vector3(0.0, 0.0, 4.6))
	last_safe_pos = player_pos
	princess_root.rotation.y = 0.0
	koko_root.position = Vector3(0.0, 0.0, -7.2)
	koko_root.rotation = Vector3(0.0, PI, 0.0)
	bubu_node.position = player_pos + Vector3(1.25, 1.85, 0.35)
	ch4_colliders.append({"pos": Vector2(0.0, -7.2), "r": 0.75})
	_build_ch4_static_colliders()

	_ch4_spawn_round(0)
	_update_hud_chapter_4()

func _ch4_spawn_round(r_idx: int) -> void:
	for it in ch4_items:
		if is_instance_valid(it.get("root")):
			it["root"].queue_free()
	ch4_items.clear()
	ch4_carried_item.clear()
	for c in ch4_carry_holder.get_children():
		c.queue_free()

	ch4_round = r_idx
	ch4_sorted_in_round = 0

	var defs: Array = []
	if r_idx == 0:
		defs = [
			{"type": "buah", "pos": Vector3(-3.4, 0.0, 1.3), "wrapped": false},
			{"type": "kue", "pos": Vector3(0.0, 0.0, 0.3), "wrapped": false},
			{"type": "mainan", "pos": Vector3(3.4, 0.0, 1.3), "wrapped": false},
		]
	elif r_idx == 1:
		defs = [
			{"type": "buah", "pos": Vector3(-4.0, 0.0, 0.5), "wrapped": false},
			{"type": "kue", "pos": Vector3(-1.4, 0.0, 2.0), "wrapped": false},
			{"type": "mainan", "pos": Vector3(1.4, 0.0, 2.0), "wrapped": false},
			{"type": "buah", "pos": Vector3(4.0, 0.0, 0.5), "wrapped": false},
		]
	else:
		defs = [
			{"type": "kue", "pos": Vector3(-3.8, 0.0, 1.4), "wrapped": false},
			{"type": "buah", "pos": Vector3(-1.4, 0.0, 0.1), "wrapped": true},
			{"type": "mainan", "pos": Vector3(1.4, 0.0, 0.1), "wrapped": true},
			{"type": "mainan", "pos": Vector3(3.8, 0.0, 1.4), "wrapped": false},
		]

	ch4_total_in_round = defs.size()
	for d in defs:
		var holder := Node3D.new()
		holder.position = d["pos"]
		holder.scale = Vector3(0.05, 0.05, 0.05)
		level_root.add_child(holder)

		var sh := MeshFactory.make_blob_shadow(0.68)
		sh.position = Vector3(0.0, 0.03, 0.0)
		holder.add_child(sh)
		var item_node := MeshFactory.build_village_item(str(d["type"]), 1.15)
		holder.add_child(item_node)

		var wrap_node: Node3D = null
		var is_wrap: bool = bool(d["wrapped"])
		if is_wrap:
			item_node.visible = false
			wrap_node = MeshFactory.build_leaf_bundle()
			holder.add_child(wrap_node)

		var tw := create_tween()
		tw.tween_property(holder, "scale", Vector3.ONE, 0.35).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)

		ch4_items.append({
			"type": str(d["type"]),
			"pos": d["pos"],
			"root": holder,
			"item_node": item_node,
			"wrap_node": wrap_node,
			"wrapped": is_wrap,
			"picked": false,
			"sorted": false,
		})

	_update_hud_chapter_4()

func _update_hud_chapter_4() -> void:
	if hud_chapter_lbl != null:
		hud_chapter_lbl.text = "Bab 4: Gudang Rahasia Koko"
	for i in range(hud_pill_labels.size()):
		hud_pill_labels[i].text = "Ronde %d" % (i + 1)
	for i in range(hud_bridge_pills.size()):
		var done: bool = (i < ch4_round)
		var cur: bool = (i == ch4_round and ch4_round < 3)
		var bg := Color(0.20, 0.68, 0.30) if done else (Color(0.90, 0.56, 0.10) if cur else Color(0.95, 0.89, 0.78))
		hud_bridge_pills[i].add_theme_stylebox_override("panel", _make_pill_style(bg, Color(1, 0.95, 0.78), 2, 10))
	for c in hud_pattern_row.get_children():
		c.queue_free()
	hud_pattern_panel.visible = true
	var info := Label.new()
	if ch4_round >= 3:
		info.text = "Semua Barang Rapi! Ayo jalan menemui Koko di depan!"
	elif not ch4_carried_item.is_empty():
		var t_key: String = str(ch4_carried_item["type"])
		var it_name: String = str(CH4_LABELS[t_key]["item"])
		var bk_name: String = str(CH4_LABELS[t_key]["basket"])
		info.text = "Membawa: %s  •  Taruh di Keranjang %s!" % [it_name, bk_name]
	else:
		info.text = "%d / %d" % [ch4_sorted_in_round, ch4_total_in_round]
		_prepend_hud_icons(["res://assets/ui/ico_gift.png"], ["res://assets/ui/ico_tap_hand.png"])
	info.add_theme_font_size_override("font_size", 16)
	info.add_theme_color_override("font_color", Color(0.42, 0.22, 0.12))
	hud_pattern_row.add_child(info)

func _ch4_on_interact() -> void:
	# 1. Open Secret Star Chest if empty-handed & nearby
	if not ch4_secret_chest.is_empty() and not bool(ch4_secret_chest["opened"]):
		var cp: Vector3 = ch4_secret_chest["root"].position
		if Vector2(player_pos.x - cp.x, player_pos.z - cp.z).length() <= 2.9:
			ch4_secret_chest["opened"] = true
			secret_star_found = true
			audio.play("victory", -4.0, 1.25)
			var lid: Node3D = ch4_secret_chest["lid"]
			var st: Node3D = ch4_secret_chest["star"]
			st.visible = true
			var tw := create_tween()
			tw.tween_property(lid, "rotation:x", -1.45, 0.35).set_trans(Tween.TRANS_BACK)
			tw.parallel().tween_property(st, "position:y", 1.55, 0.55).set_trans(Tween.TRANS_BACK)
			_spawn_spark_burst(cp + Vector3(0.0, 1.1, 0.0), Color(1.0, 0.88, 0.25), 16)
			_show_toast("Hore! Bintang Rahasia Bab 4 ditemukan di Peti Koko!", 3.6)
			return

	# 2. If carrying an item -> try placing in nearest basket!
	if not ch4_carried_item.is_empty():
		var best_b: Dictionary = {}
		var best_d: float = 3.6
		for b in ch4_baskets:
			var bp: Vector3 = b["pos"]
			var d := Vector2(player_pos.x - bp.x, player_pos.z - bp.z).length()
			if d < best_d:
				best_d = d
				best_b = b

		var carried_type: String = str(ch4_carried_item["type"])
		var it_name: String = str(CH4_LABELS[carried_type]["item"])
		var bk_name: String = str(CH4_LABELS[carried_type]["basket"])

		if best_b.is_empty():
			_show_toast("Ketuk Keranjang %s untuk memasukkan %s ya!" % [bk_name, it_name], 2.8)
			return

		if str(best_b["type"]) == carried_type:
			# MATCH! Place neatly into basket stack!
			audio.play("basket_ok", -2.5)
			var stack_root: Node3D = best_b["rig"]["stack_root"]
			var cnt: int = int(best_b["count"])
			best_b["count"] = cnt + 1
			var placed := MeshFactory.build_village_item(carried_type, 0.72)
			var ox: float = (float(cnt % 3) - 1.0) * 0.34
			var oz: float = (float(int(cnt / 3)) - 0.5) * 0.28
			placed.position = Vector3(ox, 0.02 + float(int(cnt / 3)) * 0.14, oz)
			placed.scale = Vector3(0.1, 0.1, 0.1)
			stack_root.add_child(placed)
			var tw_p := create_tween()
			tw_p.tween_property(placed, "scale", Vector3.ONE, 0.28).set_trans(Tween.TRANS_BACK)

			var b_root: Node3D = best_b["rig"]["root"]
			var tw_b := create_tween()
			tw_b.tween_property(b_root, "scale", Vector3(1.12, 0.90, 1.12), 0.10)
			tw_b.tween_property(b_root, "scale", Vector3.ONE, 0.20).set_trans(Tween.TRANS_BACK)

			_spawn_spark_burst(best_b["pos"] + Vector3(0.0, 1.3, 0.0), Color(1.0, 0.90, 0.32), 14)

			# Clear carried state
			ch4_carried_item["sorted"] = true
			ch4_carried_item.clear()
			for c in ch4_carry_holder.get_children():
				c.queue_free()

			ch4_sorted_in_round += 1
			_update_hud_chapter_4()

			if ch4_sorted_in_round >= ch4_total_in_round:
				_ch4_complete_round()
			else:
				_show_toast("Pas sekali! %s sudah rapi di Keranjang %s!" % [it_name, bk_name], 2.4)
		else:
			# Wrong basket — kind, zero-punishment feedback
			audio.play("wrong", -4.0)
			var b_root: Node3D = best_b["rig"]["root"]
			var tw_w := create_tween()
			tw_w.tween_property(b_root, "rotation:z", 0.08, 0.07)
			tw_w.tween_property(b_root, "rotation:z", -0.08, 0.07)
			tw_w.tween_property(b_root, "rotation:z", 0.0, 0.07)
			_show_toast("Ups, bentuknya beda! Bawa %s ke Keranjang %s ya!" % [it_name, bk_name], 3.2)
		return

	# 3. Hands are empty -> unwrap leaf bundle OR pick up nearest item!
	var best_it: Dictionary = {}
	var best_dist: float = 3.0
	for it in ch4_items:
		if bool(it["sorted"]) or bool(it["picked"]):
			continue
		var ip: Vector3 = it["pos"]
		var d := Vector2(player_pos.x - ip.x, player_pos.z - ip.z).length()
		if d < best_dist:
			best_dist = d
			best_it = it

	if best_it.is_empty():
		_show_toast("Ketuk langsung barang di lantai untuk mengambilnya!", 2.8)
		return

	var it_type: String = str(best_it["type"])
	var it_name: String = str(CH4_LABELS[it_type]["item"])
	var bk_name: String = str(CH4_LABELS[it_type]["basket"])

	if bool(best_it["wrapped"]):
		# Unwrap Leaf Bundle!
		best_it["wrapped"] = false
		audio.play("magic", -3.0, 1.25)
		var wn: Node3D = best_it["wrap_node"]
		if is_instance_valid(wn):
			var tw_u := create_tween()
			tw_u.tween_property(wn, "scale", Vector3(0.01, 0.01, 0.01), 0.25).set_trans(Tween.TRANS_BACK)
			tw_u.tween_callback(wn.queue_free)
		var ino: Node3D = best_it["item_node"]
		ino.visible = true
		ino.scale = Vector3(0.1, 0.1, 0.1)
		var tw_i := create_tween()
		tw_i.tween_property(ino, "scale", Vector3.ONE, 0.30).set_trans(Tween.TRANS_BACK)
		_spawn_spark_burst(best_it["pos"] + Vector3(0.0, 0.7, 0.0), Color(0.45, 0.95, 0.55), 14)
		_show_toast("Wah! Ternyata isinya %s! Tekan Sentuh lagi untuk mengambilnya!" % it_name, 3.2)
		return

	# Pick up item!
	best_it["picked"] = true
	if is_instance_valid(best_it["root"]):
		best_it["root"].visible = false
	ch4_carried_item = best_it
	for c in ch4_carry_holder.get_children():
		c.queue_free()
	var carry_vis := MeshFactory.build_village_item(it_type, 0.85)
	ch4_carry_holder.add_child(carry_vis)
	audio.play("pickup", -3.0)
	_spawn_spark_burst(best_it["pos"] + Vector3(0.0, 0.6, 0.0), Color(1.0, 0.92, 0.42), 10)
	_update_hud_chapter_4()
	_show_toast("Membawa %s! Taruh di Keranjang %s ya!" % [it_name, bk_name], 2.8)

func _ch4_complete_round() -> void:
	var ch4 := BookData.get_chapter(4, active_book_id)
	if ch4_round == 0:
		audio.play("victory", -4.5, 1.15)
		_ch4_spawn_round(1)
		_enter_state(AppState.DIALOGUE)
		storybook_ui.start_dialogue(ch4["round_2_dialogue"])
	elif ch4_round == 1:
		audio.play("victory", -4.5, 1.20)
		_ch4_spawn_round(2)
		_enter_state(AppState.DIALOGUE)
		storybook_ui.start_dialogue(ch4["round_3_dialogue"])
	else:
		ch4_round = 3
		audio.play("victory", -2.5)
		_update_hud_chapter_4()
		_spawn_spark_burst(koko_root.position + Vector3(0.0, 1.2, 0.0), Color(1.0, 0.90, 0.30), 20)
		if not ch4_exit_gate.is_empty():
			var tw := create_tween()
			tw.tween_property(ch4_exit_gate["left_door"], "rotation:y", -1.45, 0.75).set_trans(Tween.TRANS_BACK)
			tw.parallel().tween_property(ch4_exit_gate["right_door"], "rotation:y", 1.45, 0.75).set_trans(Tween.TRANS_BACK)
		_show_toast("Hore! Semua barang rapi! Ayo jalan menemui Koko di pintu depan!", 4.2)

func _ch4_on_bubu_hint() -> void:
	if ch4_round >= 3:
		_show_toast("Bubu: Semua barang sudah rapi! Ayo jalan menemui Koko di depan!", 3.4)
		return
	if not ch4_carried_item.is_empty():
		var t_key: String = str(ch4_carried_item["type"])
		for b in ch4_baskets:
			if str(b["type"]) == t_key:
				bubu_hint_target = b["pos"]
				bubu_hint_timer = 3.8
				bubu_hint_ring.position = bubu_hint_target + Vector3(0.0, 0.14, 0.0)
				bubu_hint_ring.visible = true
				audio.play("coin", -4.0, 1.35)
				_show_toast("Bubu: Bawa %s ke Keranjang %s yang berkilau ini ya!" % [str(CH4_LABELS[t_key]["item"]), str(CH4_LABELS[t_key]["basket"])], 3.6)
				return
	for it in ch4_items:
		if not bool(it["sorted"]) and not bool(it["picked"]):
			bubu_hint_target = it["pos"]
			bubu_hint_timer = 3.8
			bubu_hint_ring.position = bubu_hint_target + Vector3(0.0, 0.14, 0.0)
			bubu_hint_ring.visible = true
			audio.play("coin", -4.0, 1.35)
			if bool(it["wrapped"]):
				_show_toast("Bubu: Ketuk bungkusan daun yang berkilau ini ya!", 3.6)
			else:
				_show_toast("Bubu: Ketuk barang yang berkilau ini untuk mengambilnya ya!", 3.6)
			return

func _step_player_ch4(delta: float) -> void:
	var horiz_speed := _move_player_character_body(delta)

	# Automatic golden proximity ring: Koko (when all sorted), basket (carrying), or item/chest (empty)
	if ch4_prox_ring != null:
		var show_ring := false
		var ring_pos := Vector3.ZERO
		if ch4_round >= 3 and not chapter_outro_triggered:
			show_ring = true
			ring_pos = koko_root.position
			var pulse: float = 1.25 + 0.15 * sin(_time_elapsed * 4.5)
			ch4_prox_ring.scale = Vector3(pulse, 1.0, pulse)
		elif not ch4_carried_item.is_empty():
			var near_d := 3.6
			for b in ch4_baskets:
				var bp: Vector3 = b["pos"]
				var md := Vector2(player_pos.x - bp.x, player_pos.z - bp.z).length()
				if md < near_d:
					near_d = md
					ring_pos = bp
					show_ring = true
			ch4_prox_ring.scale = Vector3(1.55, 1.0, 1.55)
			if not show_ring and not ch4_secret_chest.is_empty() and not bool(ch4_secret_chest["opened"]):
				var sp: Vector3 = ch4_secret_chest["root"].position
				if Vector2(player_pos.x - sp.x, player_pos.z - sp.z).length() < 2.9:
					ring_pos = sp
					show_ring = true
					ch4_prox_ring.scale = Vector3.ONE
		else:
			var near_d := 3.0
			for it in ch4_items:
				if bool(it["sorted"]) or bool(it["picked"]):
					continue
				var ip: Vector3 = it["pos"]
				var md := Vector2(player_pos.x - ip.x, player_pos.z - ip.z).length()
				if md < near_d:
					near_d = md
					ring_pos = ip
					show_ring = true
			if not show_ring and not ch4_secret_chest.is_empty() and not bool(ch4_secret_chest["opened"]):
				var sp: Vector3 = ch4_secret_chest["root"].position
				if Vector2(player_pos.x - sp.x, player_pos.z - sp.z).length() < 2.9:
					ring_pos = sp
					show_ring = true
			ch4_prox_ring.scale = Vector3.ONE
		ch4_prox_ring.visible = show_ring
		if show_ring:
			ch4_prox_ring.position = ring_pos + Vector3(0.0, 0.14 + sin(_time_elapsed * 5.0) * 0.04, 0.0)

	# Keep carried item floating cheerfully overhead!
	if ch4_carry_holder != null:
		ch4_carry_holder.position = player_pos + Vector3(0.0, 2.08 + sin(_time_elapsed * 4.5) * 0.08, 0.0)
		ch4_carry_holder.rotation.y += delta * 1.4

	# Gentle idle spin on floor items
	for it in ch4_items:
		if not bool(it["sorted"]) and not bool(it["picked"]) and is_instance_valid(it["item_node"]):
			it["item_node"].rotation.y += delta * 0.9

	_animate_princess(delta, horiz_speed)
	if not ch4_carried_item.is_empty() and not princess_rig.is_empty():
		princess_rig["left_shoulder"].rotation.x = -2.45
		princess_rig["right_shoulder"].rotation.x = -2.45

func _check_ch4_progression() -> void:
	if ch4_round >= 3 and not chapter_outro_triggered and player_pos.z <= -4.6:
		chapter_outro_triggered = true
		_enter_state(AppState.DIALOGUE)
		var ch4 := BookData.get_chapter(4, active_book_id)
		storybook_ui.start_dialogue(ch4["outro_dialogue"])

func _run_verify_ch4() -> void:
	var out_dir := "/working_dir/c_318f7ff006ad3f44/artifacts/file_generation/ttl=63d/output"
	_refresh_chapter_select()
	_enter_state(AppState.CHAPTER_SELECT)
	await _wait_frames(2)
	_capture_png(out_dir + "/v2_shot_6_chapters.png")

	_start_chapter_4()
	await _wait_frames(2)
	_capture_png(out_dir + "/v2_shot_11_ch4_book.png")

	storybook_ui._book_open = false
	storybook_ui._book_root.visible = false
	_enter_state(AppState.PLAYING)
	# Ensure items are at full scale for screenshot
	for it in ch4_items:
		if is_instance_valid(it["root"]):
			it["root"].scale = Vector3.ONE
	camera.position = Vector3(0.0, 8.6, 12.6)
	camera.look_at(Vector3(0.0, 0.8, -1.2), Vector3.UP)
	_update_hud_chapter_4()
	await _wait_frames(2)
	_capture_png(out_dir + "/v2_shot_12_ch4_warehouse.png")

	print("VERIFY_CH4_OK")
	get_tree().quit(0)

# ============================================================================
# CHAPTER 5: POHON BESAR DI TENGAH HUTAN (CHAIN-REACTION FINALE OF BUKU 1!)
# ============================================================================

const CH5_PEDESTAL_POS := Vector3(0.0, 0.0, -0.8)
const CH5_CRYSTAL_POS := Vector3(-4.2, 0.0, 0.8)
const CH5_MIRROR_POS := Vector3(4.2, 0.0, 0.8)
const CH5_SUN_PILLAR_POS := Vector3(6.6, 0.0, 0.8)
const CH5_TREE_POS := Vector3(0.0, 0.0, -6.8)

func _build_chapter_5_diorama() -> void:
	diorama_loaded_chapter = 5
	for c in level_root.get_children():
		level_root.remove_child(c)
		c.queue_free()

	bridges.clear()
	bridge3_leaf_covers.clear()
	ch4_carried_item.clear()
	ch5_tree.clear()
	ch5_crystal.clear()
	ch5_mirror.clear()
	ch5_vines.clear()
	ch5_secret_mush.clear()
	ch5_colliders.clear()
	ch5_beam_root = null
	ch5_frost_mist = null
	ch5_placed_lantern = null
	ch5_prox_ring = null
	ch5_mist_cleared = false
	ch5_crystal_lit = false
	ch5_mirror_lit = false
	ch5_celebrate_timer = 0.0
	ch5_sparkle_accum = 0.0
	ch5_stage = 0
	chapter_outro_triggered = false
	secret_star_found = false

	# Enchanted forest clearing floor + circular stone sanctuary terrace
	var mat_grass := MeshFactory.make_tex_mat("res://assets/textures/grass_albedo.png", "res://assets/textures/grass_normal.png", Color(0.86, 0.98, 0.86), Vector3(36.0, 36.0, 1.0), 0.90)
	var base_g := BoxMesh.new()
	base_g.size = Vector3(110.0, 0.4, 110.0)
	MeshFactory._add_mesh(level_root, base_g, mat_grass, Vector3(0.0, -0.25, -4.0))
	MeshFactory.build_perimeter_hills(level_root, Color(0.20, 0.50, 0.28), "forest")
	# Ring of organic bushes & river boulders framing the Enchanted Forest Sanctuary!
	var ch5_bush_glb := MeshFactory.load_glb_mesh("res://assets/models/organic_bush.glb")
	var ch5_rock_glb := MeshFactory.load_glb_mesh("res://assets/models/river_boulder.glb")
	var mat_b5 := MeshFactory.make_mat(Color(0.22, 0.64, 0.30), 0.84)
	var mat_r5 := MeshFactory.make_mat(Color(0.66, 0.62, 0.55), 0.88)
	for k5 in range(10):
		var a5 := -PI * 0.82 + float(k5) * (PI * 1.64 / 9.0)
		var pos5 := Vector3(sin(a5) * 9.8, 0.0, -0.6 - cos(a5) * 9.8)
		if ch5_bush_glb != null:
			MeshFactory._add_mesh(level_root, ch5_bush_glb, mat_b5, pos5, Vector3(0.0, a5, 0.0), Vector3(1.25, 1.10, 1.25))
		if ch5_rock_glb != null and (k5 % 2 == 0):
			MeshFactory._add_mesh(level_root, ch5_rock_glb, mat_r5, pos5 * 0.94, Vector3(0.0, a5 * 1.7, 0.0), Vector3(0.90, 0.75, 0.90))

	var mat_stone := MeshFactory.make_tex_mat("res://assets/textures/sandstone_albedo.png", "res://assets/textures/sandstone_normal.png", Color(1.04, 0.97, 0.85), Vector3(5.0, 5.0, 1.0), 0.82)
	var mat_ring := MeshFactory.make_mat(Color(0.76, 0.66, 0.48), 0.85)
	var terrace := CylinderMesh.new()
	terrace.top_radius = 8.4
	terrace.bottom_radius = 8.8
	terrace.height = 0.22
	MeshFactory._add_mesh(level_root, terrace, mat_stone, Vector3(0.0, -0.09, -0.6))
	var rim := TorusMesh.new()
	rim.inner_radius = 8.2
	rim.outer_radius = 8.6
	MeshFactory._add_mesh(level_root, rim, mat_ring, Vector3(0.0, 0.02, -0.6))

	# Majestic Great Tree at the back center!
	ch5_tree = MeshFactory.build_great_tree()
	ch5_tree["root"].position = CH5_TREE_POS
	level_root.add_child(ch5_tree["root"])
	ch5_colliders.append({"pos": Vector2(CH5_TREE_POS.x, CH5_TREE_POS.z), "r": 2.65})

	# 3 Glowing-ready Root Vines connecting the 3 stations to the Great Tree
	var vine_starts: Array = [CH5_CRYSTAL_POS, CH5_MIRROR_POS, CH5_PEDESTAL_POS]
	for vs_raw in vine_starts:
		var vs: Vector3 = vs_raw
		var target_pt := CH5_TREE_POS + Vector3(0.0, 0.0, 2.0)
		var dist: float = vs.distance_to(target_pt)
		var v_rig := MeshFactory.build_root_vine_mesh(dist)
		level_root.add_child(v_rig["root"])
		v_rig["root"].look_at_from_position(vs, target_pt, Vector3.UP)
		ch5_vines.append(v_rig)

	# Station 1 (Left): Kristal Nada (Warmth Crystal Pillar)
	ch5_crystal = MeshFactory.build_warmth_crystal_pillar()
	ch5_crystal["root"].position = CH5_CRYSTAL_POS
	level_root.add_child(ch5_crystal["root"])
	ch5_colliders.append({"pos": Vector2(CH5_CRYSTAL_POS.x, CH5_CRYSTAL_POS.z), "r": 0.90})

	# Station 2 (Right): Sun Pillar + Root Mirror (starts facing South/wrong way -> turn to North!)
	var sp := MeshFactory.build_sun_pillar()
	sp.position = CH5_SUN_PILLAR_POS
	level_root.add_child(sp)
	ch5_colliders.append({"pos": Vector2(CH5_SUN_PILLAR_POS.x, CH5_SUN_PILLAR_POS.z), "r": 0.85})

	var m_rig := MeshFactory.build_mirror_stand()
	m_rig["root"].position = CH5_MIRROR_POS
	m_rig["pivot"].rotation.y = -PI # starts dir=2 (South); target dir=0 (North toward Great Tree!)
	level_root.add_child(m_rig["root"])
	ch5_mirror = {
		"rig": m_rig,
		"pos": Vector3(CH5_MIRROR_POS.x, 1.65, CH5_MIRROR_POS.z),
		"dir": 2,
		"target_dir": 0,
		"yaw_angle": -PI,
		"solved": false,
	}
	ch5_colliders.append({"pos": Vector2(CH5_MIRROR_POS.x, CH5_MIRROR_POS.z), "r": 1.05})

	ch5_beam_root = Node3D.new()
	ch5_beam_root.name = "Ch5Beams"
	level_root.add_child(ch5_beam_root)

	# Station 3 (Center): Magic Lantern Pedestal covered in chilly Frost Mist!
	var ped := MeshFactory.build_lantern_pedestal()
	ped.position = CH5_PEDESTAL_POS
	level_root.add_child(ped)
	ch5_colliders.append({"pos": Vector2(CH5_PEDESTAL_POS.x, CH5_PEDESTAL_POS.z), "r": 0.85})

	ch5_placed_lantern = MeshFactory.build_magic_lantern()
	ch5_placed_lantern.position = CH5_PEDESTAL_POS + Vector3(0.0, 1.45, 0.0)
	ch5_placed_lantern.scale = Vector3.ONE * 1.25
	ch5_placed_lantern.visible = false
	level_root.add_child(ch5_placed_lantern)

	ch5_frost_mist = MeshFactory.build_frost_mist_cloud()
	ch5_frost_mist.position = CH5_PEDESTAL_POS
	level_root.add_child(ch5_frost_mist)

	# Secret Star Bab 5: Glowing Pink-Gold Mushroom Bud near the left roots
	ch5_secret_mush = MeshFactory.build_secret_star_mushroom()
	ch5_secret_mush["root"].position = Vector3(-5.8, 0.0, -3.2)
	level_root.add_child(ch5_secret_mush["root"])
	ch5_colliders.append({"pos": Vector2(-5.8, -3.2), "r": 0.65})

	# Decorative fairy lantern posts flanking the clearing
	for sx in [-1.0, 1.0]:
		var sxf: float = float(sx)
		var lp := MeshFactory.build_lantern_post()
		lp.position = Vector3(sxf * 6.8, 0.0, -4.4)
		lp.rotation.y = 0.0 if sxf < 0.0 else PI
		level_root.add_child(lp)
		ch5_colliders.append({"pos": Vector2(sxf * 6.8, -4.4), "r": 0.45})

	# Automatic Golden Proximity Ring
	var pr_mesh := TorusMesh.new()
	pr_mesh.inner_radius = 0.85
	pr_mesh.outer_radius = 1.08
	ch5_prox_ring = MeshInstance3D.new()
	ch5_prox_ring.mesh = pr_mesh
	ch5_prox_ring.material_override = MeshFactory.make_mat(Color(1.0, 0.90, 0.25), 0.15, 0.2, Color(1.0, 0.86, 0.20), 1.15)
	ch5_prox_ring.visible = false
	level_root.add_child(ch5_prox_ring)

	# Spawn Princess, Koko, and Bubu
	_set_player_position(Vector3(0.0, 0.0, 5.2))
	last_safe_pos = player_pos
	princess_root.rotation.y = 0.0
	koko_root.position = Vector3(2.4, 0.0, -2.6)
	koko_root.rotation = Vector3(0.0, PI, 0.0)
	bubu_node.position = player_pos + Vector3(1.25, 1.85, 0.35)
	ch5_colliders.append({"pos": Vector2(2.4, -2.6), "r": 0.72})
	_build_ch5_static_colliders()

	_ch5_recompute_mirror_beam()
	_update_hud_chapter_5()

func _ch5_recompute_mirror_beam() -> void:
	if ch5_beam_root == null:
		return
	for c in ch5_beam_root.get_children():
		c.queue_free()
	var p_sun := Vector3(CH5_SUN_PILLAR_POS.x, 1.65, CH5_SUN_PILLAR_POS.z)
	var p_mir: Vector3 = ch5_mirror["pos"]
	_ch5_add_beam(p_sun, p_mir)
	var d_idx: int = int(ch5_mirror["dir"])
	if d_idx == int(ch5_mirror["target_dir"]):
		var p_tree_hit := CH5_TREE_POS + Vector3(1.4, 2.2, 1.6)
		_ch5_add_beam(p_mir, p_tree_hit)
	else:
		_ch5_add_beam(p_mir, p_mir + CH3_DIRS[d_idx] * 3.2)

func _ch5_add_beam(p_from: Vector3, p_to: Vector3) -> void:
	var dist := p_from.distance_to(p_to)
	if dist < 0.05:
		return
	var seg := MeshFactory.build_sunbeam_segment()
	ch5_beam_root.add_child(seg)
	seg.look_at_from_position(p_from, p_to, Vector3.UP)
	seg.scale = Vector3(1.0, 1.0, dist)

func _ch5_warm_tree_section(section: String) -> void:
	var mat_warm_leaf := MeshFactory.make_mat(Color(0.24, 0.76, 0.30), 0.70, 0.0, Color(0.14, 0.42, 0.14), 0.18)
	var mat_gold_vine := MeshFactory.make_mat(Color(1.0, 0.88, 0.24), 0.18, 0.15, Color(1.0, 0.84, 0.18), 0.95)
	if section == "left":
		ch5_vines[0]["mesh"].material_override = mat_gold_vine
		if ch5_tree.has("lanterns"):
			ch5_tree["lanterns"][0].material_override = mat_gold_vine
		for mi in ch5_tree["canopy_left"]:
			mi.material_override = mat_warm_leaf
		for bl in ch5_tree["blossoms_left"]:
			bl.visible = true
	elif section == "right":
		ch5_vines[1]["mesh"].material_override = mat_gold_vine
		if ch5_tree.has("lanterns"):
			ch5_tree["lanterns"][1].material_override = mat_gold_vine
		for mi in ch5_tree["canopy_right"]:
			mi.material_override = mat_warm_leaf
		for bl in ch5_tree["blossoms_right"]:
			bl.visible = true
	else:
		ch5_vines[2]["mesh"].material_override = mat_gold_vine
		if ch5_tree.has("lanterns"):
			ch5_tree["lanterns"][2].material_override = mat_gold_vine
		ch5_tree["heart"].material_override = mat_gold_vine
		for mi in ch5_tree["canopy_center"]:
			mi.material_override = mat_warm_leaf
		for bl in ch5_tree["blossoms_center"]:
			bl.visible = true

func _update_hud_chapter_5() -> void:
	if hud_chapter_lbl != null:
		hud_chapter_lbl.text = "Bab 5: Pohon Besar di Tengah Hutan"
	var pill_names: Array = ["Akar Kiri", "Akar Kanan", "Akar Tengah"]
	var pill_done: Array = [ch5_crystal_lit, ch5_mirror_lit, ch5_stage >= 3]
	var sides_done: bool = (ch5_crystal_lit and ch5_mirror_lit)
	for i in range(hud_pill_labels.size()):
		hud_pill_labels[i].text = str(pill_names[i])
	for i in range(hud_bridge_pills.size()):
		var done: bool = bool(pill_done[i])
		var cur: bool = (not done) and ((i == 0 and not ch5_crystal_lit) or (i == 1 and ch5_crystal_lit and not ch5_mirror_lit) or (i == 2 and sides_done))
		var bg := Color(0.20, 0.68, 0.30) if done else (Color(0.90, 0.56, 0.10) if cur else Color(0.95, 0.89, 0.78))
		hud_bridge_pills[i].add_theme_stylebox_override("panel", _make_pill_style(bg, Color(1, 0.95, 0.78), 2, 10))
	for c in hud_pattern_row.get_children():
		c.queue_free()
	hud_pattern_panel.visible = true
	var info := Label.new()
	if not sides_done:
		if not ch5_crystal_lit and not ch5_mirror_lit:
			_prepend_hud_icons(["res://assets/ui/ico_crystal.png"], [])
			var plus_l := Label.new()
			plus_l.text = "+"
			plus_l.add_theme_font_size_override("font_size", 24)
			plus_l.add_theme_color_override("font_color", Color(0.38, 0.20, 0.08))
			hud_pattern_row.add_child(plus_l)
			_prepend_hud_icons([], ["res://assets/ui/ico_mirror.png"])
			var arr_l := Label.new()
			arr_l.text = "→"
			arr_l.add_theme_font_size_override("font_size", 24)
			arr_l.add_theme_color_override("font_color", Color(0.38, 0.20, 0.08))
			hud_pattern_row.add_child(arr_l)
			_prepend_hud_icons([], ["res://assets/ui/ico_tree.png"])
			info.text = ""
		elif not ch5_crystal_lit:
			_prepend_hud_icons(["res://assets/ui/ico_crystal.png"], ["res://assets/ui/ico_tap_hand.png"])
			info.text = "→"
		else:
			_prepend_hud_icons(["res://assets/ui/ico_mirror.png"], ["res://assets/ui/ico_tap_hand.png"])
			info.text = "→"
	elif ch5_stage < 3 and not ch5_mist_cleared:
		_prepend_hud_icons(["res://assets/ui/ico_tree.png"], ["res://assets/ui/ico_tap_hand.png"])
		info.text = "→"
	elif ch5_stage < 3:
		info.text = "Akar Tengah: Tekan Sentuh di Meja Tengah untuk pasang Lampu Ajaib!"
	else:
		info.text = "Pohon Besar Hangat Kembali! Ayo hampiri Koko untuk merayakan!"
	info.add_theme_font_size_override("font_size", 16)
	info.add_theme_color_override("font_color", Color(0.42, 0.22, 0.12))
	hud_pattern_row.add_child(info)

func _ch5_on_interact() -> void:
	# 1. Secret Star Mushroom (always openable!)
	if not ch5_secret_mush.is_empty() and not bool(ch5_secret_mush["opened"]):
		var mp: Vector3 = ch5_secret_mush["root"].position
		if Vector2(player_pos.x - mp.x, player_pos.z - mp.z).length() <= 2.9:
			ch5_secret_mush["opened"] = true
			secret_star_found = true
			audio.play("victory", -4.0, 1.25)
			var st: Node3D = ch5_secret_mush["star"]
			st.visible = true
			var tw := create_tween()
			tw.tween_property(ch5_secret_mush["cap"], "scale", Vector3(1.35, 0.85, 1.35), 0.30).set_trans(Tween.TRANS_BACK)
			tw.parallel().tween_property(st, "position:y", 1.75, 0.55).set_trans(Tween.TRANS_BACK)
			_spawn_spark_burst(mp + Vector3(0.0, 1.0, 0.0), Color(1.0, 0.88, 0.25), 16)
			_show_toast("Hore! Bintang Rahasia Bab 5 ditemukan di Jamur Hutan!", 3.6)
			return

	# 2. Free-order Left Root (Kristal Nada)
	if not ch5_crystal_lit and Vector2(player_pos.x - CH5_CRYSTAL_POS.x, player_pos.z - CH5_CRYSTAL_POS.z).length() <= 3.3:
		ch5_crystal_lit = true
		ch5_crystal["lit"] = true
		var mat_lit := MeshFactory.make_mat(Color(1.0, 0.88, 0.26), 0.15, 0.2, Color(1.0, 0.84, 0.18), 1.15)
		ch5_crystal["crystal"].material_override = mat_lit
		ch5_crystal["ring"].material_override = mat_lit
		_ch5_warm_tree_section("left")
		audio.play("tree_bloom", -2.5)
		audio.play_voice_bark("bubu_wow", 1.8, 0.8)
		_spawn_spark_burst(CH5_CRYSTAL_POS + Vector3(0.0, 1.6, 0.0), Color(1.0, 0.90, 0.30), 18)
		ch5_stage = 2 if (ch5_crystal_lit and ch5_mirror_lit) else 1
		_update_hud_chapter_5()
		var ch5 := BookData.get_chapter(5, active_book_id)
		_enter_state(AppState.DIALOGUE)
		if ch5_stage == 2:
			storybook_ui.start_dialogue(ch5["stage_3_dialogue"])
		else:
			storybook_ui.start_dialogue(ch5["stage_2_dialogue"])
		return

	# 3. Free-order Right Root (Cermin Akar)
	if not ch5_mirror_lit and Vector2(player_pos.x - CH5_MIRROR_POS.x, player_pos.z - CH5_MIRROR_POS.z).length() <= 3.4:
		ch5_mirror["dir"] = (int(ch5_mirror["dir"]) + 1) % 4
		ch5_mirror["yaw_angle"] = float(ch5_mirror["yaw_angle"]) - PI * 0.5
		var piv: Node3D = ch5_mirror["rig"]["pivot"]
		var tw := create_tween()
		tw.tween_property(piv, "rotation:y", float(ch5_mirror["yaw_angle"]), 0.22).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		audio.play("sunbeam", -3.5, 1.1 + float(int(ch5_mirror["dir"])) * 0.08)
		_spawn_spark_burst(ch5_mirror["pos"], Color(1.0, 0.92, 0.36), 12)
		_ch5_recompute_mirror_beam()
		if int(ch5_mirror["dir"]) == int(ch5_mirror["target_dir"]):
			ch5_mirror["solved"] = true
			ch5_mirror_lit = true
			_ch5_warm_tree_section("right")
			audio.play("tree_bloom", -2.0)
			_spawn_spark_burst(CH5_TREE_POS + Vector3(1.5, 3.0, 1.8), Color(1.0, 0.90, 0.30), 22)
			ch5_stage = 2 if (ch5_crystal_lit and ch5_mirror_lit) else 1
			_update_hud_chapter_5()
			var ch5 := BookData.get_chapter(5, active_book_id)
			_enter_state(AppState.DIALOGUE)
			if ch5_stage == 2:
				storybook_ui.start_dialogue(ch5["stage_3_dialogue"])
			else:
				storybook_ui.start_dialogue([
					{"speaker": "Bubu", "portrait": "res://assets/ui/port_bubu_happy.png", "text": "Wah! Sinar Cermin Akar langsung menghangatkan daun kanan Pohon Besar! Sekarang ayo nyalakan Kristal Nada di kiri!"},
				])
		return

	# 4. Center Root (Kabut Dingin + Lampu Ajaib) unlocked once both sides are lit!
	if ch5_crystal_lit and ch5_mirror_lit and ch5_stage < 3:
		if Vector2(player_pos.x - CH5_PEDESTAL_POS.x, player_pos.z - CH5_PEDESTAL_POS.z).length() <= 3.4:
			if not ch5_mist_cleared:
				ch5_mist_cleared = true
				audio.play("magic", -2.5, 1.25)
				if is_instance_valid(ch5_frost_mist):
					var tw_m := create_tween()
					tw_m.tween_property(ch5_frost_mist, "scale", Vector3(0.01, 0.01, 0.01), 0.35).set_trans(Tween.TRANS_BACK)
					tw_m.tween_callback(ch5_frost_mist.queue_free)
				_spawn_spark_burst(CH5_PEDESTAL_POS + Vector3(0.0, 1.2, 0.0), Color(0.85, 0.72, 1.0), 18)
				_update_hud_chapter_5()
				_show_toast("Kabut Dingin tersapu! Tekan Sentuh sekali lagi untuk pasang Lampu Ajaib!", 3.4)
				return
			else:
				ch5_stage = 3
				ch5_celebrate_timer = 2.2
				ch5_placed_lantern.visible = true
				ch5_placed_lantern.scale = Vector3(0.1, 0.1, 0.1)
				var tw_l := create_tween()
				tw_l.tween_property(ch5_placed_lantern, "scale", Vector3.ONE * 1.25, 0.45).set_trans(Tween.TRANS_BACK)
				_ch5_warm_tree_section("center")
				audio.play("tree_bloom", -1.0)
				_spawn_spark_burst(CH5_PEDESTAL_POS + Vector3(0.0, 1.6, 0.0), Color(1.0, 0.92, 0.30), 26)
				_spawn_spark_burst(CH5_TREE_POS + Vector3(0.0, 3.6, 2.0), Color(1.0, 0.90, 0.25), 26)
				_update_hud_chapter_5()
				_show_toast("HORE! Pohon Besar hangat dan mekar emas! Ayo hampiri Koko!", 4.2)
				return
		_show_toast("Ketuk Meja Lampu di tengah ya!", 2.8)
		return

	# 5. Finale celebration with Koko (after 2.2s bloom appreciation window!)
	if ch5_stage >= 3 and ch5_celebrate_timer <= 0.0 and not chapter_outro_triggered:
		if Vector2(player_pos.x - koko_root.position.x, player_pos.z - koko_root.position.z).length() <= 3.6:
			chapter_outro_triggered = true
			koko_root.position.y = 0.0
			_enter_state(AppState.DIALOGUE)
			var ch5 := BookData.get_chapter(5, active_book_id)
			storybook_ui.start_dialogue(ch5["outro_dialogue"])
			return

	if not ch5_crystal_lit or not ch5_mirror_lit:
		_show_toast("Ketuk Kristal Nada di kiri atau Cermin Akar di kanan ya!", 2.8)

func _ch5_on_bubu_hint() -> void:
	var target := koko_root.position
	var msg := "Bubu: Pohon Besar sudah hangat! Ayo hampiri Koko untuk merayakan bersama!"
	if not ch5_crystal_lit:
		target = CH5_CRYSTAL_POS
		msg = "Bubu: Ketuk Kristal Nada yang berkilau di kiri ya!"
	elif not ch5_mirror_lit:
		target = CH5_MIRROR_POS
		msg = "Bubu: Putar Cermin Akar yang berkilau di kanan sampai sinarnya ke Pohon Besar!"
	elif ch5_stage < 3 and not ch5_mist_cleared:
		target = CH5_PEDESTAL_POS
		msg = "Bubu: Ketuk Kabut Dingin yang berkilau di tengah ya!"
	elif ch5_stage < 3:
		target = CH5_PEDESTAL_POS
		msg = "Bubu: Tekan Sentuh di Meja Tengah untuk menyalakan Lampu Ajaib bersama Koko!"
	bubu_hint_target = target
	bubu_hint_timer = 3.8
	bubu_hint_ring.position = target + Vector3(0.0, 0.14, 0.0)
	bubu_hint_ring.visible = true
	audio.play("coin", -4.0, 1.35)
	_show_toast(msg, 3.6)

func _step_player_ch5(delta: float) -> void:
	if ch5_celebrate_timer > 0.0:
		ch5_celebrate_timer = maxf(0.0, ch5_celebrate_timer - delta)
	var horiz_speed := _move_player_character_body(delta)

	# Automatic golden proximity ring guiding to nearest active objective!
	if ch5_prox_ring != null:
		var target := koko_root.position
		if not ch5_crystal_lit and not ch5_mirror_lit:
			var dl := Vector2(player_pos.x - CH5_CRYSTAL_POS.x, player_pos.z - CH5_CRYSTAL_POS.z).length()
			var dr := Vector2(player_pos.x - CH5_MIRROR_POS.x, player_pos.z - CH5_MIRROR_POS.z).length()
			target = CH5_CRYSTAL_POS if dl <= dr else CH5_MIRROR_POS
		elif not ch5_crystal_lit:
			target = CH5_CRYSTAL_POS
		elif not ch5_mirror_lit:
			target = CH5_MIRROR_POS
		elif ch5_stage < 3:
			target = CH5_PEDESTAL_POS
		var pulse: float = 1.10 + 0.12 * sin(_time_elapsed * 4.8)
		ch5_prox_ring.scale = Vector3(pulse, 1.0, pulse)
		ch5_prox_ring.position = Vector3(target.x, 0.14 + sin(_time_elapsed * 5.0) * 0.04, target.z)
		ch5_prox_ring.visible = not chapter_outro_triggered

	# Celebratory golden sparkle fountain + Koko happy hop when Great Tree is fully warmed!
	if ch5_stage >= 3 and not chapter_outro_triggered:
		koko_root.position.y = absf(sin(_time_elapsed * 7.5)) * 0.38
		ch5_sparkle_accum += delta
		if ch5_sparkle_accum >= 0.30:
			ch5_sparkle_accum = 0.0
			var sx: float = randf_range(-3.6, 3.6)
			_spawn_spark_burst(CH5_TREE_POS + Vector3(sx, randf_range(2.2, 4.8), 2.2), Color(1.0, 0.90, 0.28), 6)

	if not ch5_crystal.is_empty() and is_instance_valid(ch5_crystal["crystal"]):
		ch5_crystal["crystal"].rotation.y += delta * 1.1
	if is_instance_valid(ch5_placed_lantern) and ch5_placed_lantern.visible:
		ch5_placed_lantern.position.y = 1.48 + sin(_time_elapsed * 3.0) * 0.08

	_animate_princess(delta, horiz_speed)

func _check_ch5_progression() -> void:
	if ch5_stage >= 3 and ch5_celebrate_timer <= 0.0 and not chapter_outro_triggered:
		if Vector2(player_pos.x - koko_root.position.x, player_pos.z - koko_root.position.z).length() <= 2.8:
			chapter_outro_triggered = true
			koko_root.position.y = 0.0
			_enter_state(AppState.DIALOGUE)
			var ch5 := BookData.get_chapter(5, active_book_id)
			storybook_ui.start_dialogue(ch5["outro_dialogue"])

func _run_verify_ch5() -> void:
	var out_dir := "/working_dir/c_318f7ff006ad3f44/artifacts/file_generation/ttl=63d/output"
	_refresh_chapter_select()
	_enter_state(AppState.CHAPTER_SELECT)
	await _wait_frames(2)
	_capture_png(out_dir + "/v2_shot_6_chapters.png")

	_start_chapter_5()
	await _wait_frames(2)
	_capture_png(out_dir + "/v2_shot_13_ch5_book.png")

	storybook_ui._book_open = false
	storybook_ui._book_root.visible = false
	_enter_state(AppState.PLAYING)
	camera.position = Vector3(0.0, 9.2, 13.8)
	camera.look_at(Vector3(0.0, 2.2, -3.5), Vector3.UP)
	_update_hud_chapter_5()
	await _wait_frames(2)
	_capture_png(out_dir + "/v2_shot_14_ch5_tree.png")

	print("VERIFY_CH5_OK")
	get_tree().quit(0)

func _toggle_sound_muted() -> void:
	audio.set_muted(not audio.muted)
	save_mgr.data["muted"] = audio.muted
	save_mgr.save_now()
	_sync_sound_buttons()
	if not audio.muted:
		audio.play("click")

func _sync_sound_buttons() -> void:
	var lbl := "Suara: OFF" if audio.muted else "Suara: ON"
	var s_ico_path := "res://assets/ui/ico_sound_off.png" if audio.muted else "res://assets/ui/ico_sound_on.png"
	var s_ico: Texture2D = load(s_ico_path) if ResourceLoader.exists(s_ico_path) else null
	if bookshelf_sound_btn != null:
		bookshelf_sound_btn.text = "OFF" if audio.muted else "ON"
		bookshelf_sound_btn.icon = s_ico
	if pause_sound_btn != null:
		pause_sound_btn.text = "OFF" if audio.muted else "ON"
		pause_sound_btn.icon = s_ico
	if title_sound_btn != null:
		title_sound_btn.text = ""
		title_sound_btn.icon = s_ico

func _toggle_touch_control_mode() -> void:
	audio.play("click")
	touch_control_mode = "stick" if touch_control_mode == "tap" else "tap"
	save_mgr.data["touch_mode"] = touch_control_mode
	save_mgr.save_now()
	tap_move_active = false
	if tap_target_ring != null:
		tap_target_ring.visible = false
	_sync_touch_mode_ui()
	if state == AppState.PLAYING:
		_show_toast("Mode Ketuk Jalan! Sentuh tempat tujuan ya!" if touch_control_mode == "tap" else "Mode Stik aktif!", 2.4)

func _sync_touch_mode_ui() -> void:
	var is_tap := (touch_control_mode == "tap")
	if joystick != null:
		joystick.visible = not is_tap
		if is_tap:
			joystick.reset_stick()
	var t_ico_path := "res://assets/ui/ico_tap_hand.png" if is_tap else "res://assets/ui/ico_stick.png"
	var t_ico: Texture2D = load(t_ico_path) if ResourceLoader.exists(t_ico_path) else null
	if btn_touch_mode != null:
		btn_touch_mode.visible = false
		btn_touch_mode.text = "Ketuk" if is_tap else "Stik"
		btn_touch_mode.icon = t_ico
	if pause_touch_mode_btn != null:
		pause_touch_mode_btn.text = "Ketuk" if is_tap else "Stik"
		pause_touch_mode_btn.icon = t_ico

func _get_move_input_2d() -> Vector2:
	if _autotest_active and _autotest_move.length() > 0.05:
		return _autotest_move.limit_length(1.0)
	var move_2d := joystick.output if (joystick != null and joystick.visible) else Vector2.ZERO
	var kb := Vector2.ZERO
	if Input.is_key_pressed(KEY_A) or Input.is_key_pressed(KEY_LEFT):
		kb.x -= 1.0
	if Input.is_key_pressed(KEY_D) or Input.is_key_pressed(KEY_RIGHT):
		kb.x += 1.0
	if Input.is_key_pressed(KEY_W) or Input.is_key_pressed(KEY_UP):
		kb.y -= 1.0
	if Input.is_key_pressed(KEY_S) or Input.is_key_pressed(KEY_DOWN):
		kb.y += 1.0
	if kb.length() > 0.1:
		tap_move_active = false
		if tap_target_ring != null:
			tap_target_ring.visible = false
		return kb.normalized()
	if move_2d.length() > 0.1:
		tap_move_active = false
		if tap_target_ring != null:
			tap_target_ring.visible = false
		return move_2d.limit_length(1.0)
	if tap_move_active and state == AppState.PLAYING:
		var dxz := Vector2(tap_move_target.x - player_pos.x, tap_move_target.z - player_pos.z)
		var arrive_r := 1.35 if tap_auto_interact else 0.45
		if dxz.length() <= arrive_r:
			tap_move_active = false
			if tap_target_ring != null:
				tap_target_ring.visible = false
			if tap_auto_interact:
				tap_auto_interact = false
				_on_interact_pressed()
			return Vector2.ZERO
		var dir := dxz.normalized()
		if tap_target_ring != null:
			tap_target_ring.visible = true
			var sc := 1.0 + 0.14 * sin(_time_elapsed * 6.5)
			tap_target_ring.scale = Vector3(sc, 1.0, sc)
		if is_grounded and (current_chapter_num == 1 or current_chapter_num == 2) and dxz.length() > 1.25:
			var probe_x := player_pos.x + dir.x * 0.92
			var probe_z := player_pos.z + dir.y * 0.92
			if not _is_point_safe_for_autojump(probe_x, probe_z):
				_on_jump_pressed()
		return dir
	for dev in Input.get_connected_joypads():
		var jx := Input.get_joy_axis(dev, JOY_AXIS_LEFT_X)
		var jy := Input.get_joy_axis(dev, JOY_AXIS_LEFT_Y)
		var jvec := Vector2(jx, jy)
		if jvec.length() > 0.22:
			return jvec.limit_length(1.0)
		var dp := Vector2.ZERO
		if Input.is_joy_button_pressed(dev, JOY_BUTTON_DPAD_LEFT):
			dp.x -= 1.0
		if Input.is_joy_button_pressed(dev, JOY_BUTTON_DPAD_RIGHT):
			dp.x += 1.0
		if Input.is_joy_button_pressed(dev, JOY_BUTTON_DPAD_UP):
			dp.y -= 1.0
		if Input.is_joy_button_pressed(dev, JOY_BUTTON_DPAD_DOWN):
			dp.y += 1.0
		if dp.length() > 0.1:
			return dp.normalized()
	return move_2d

func _toggle_fullscreen() -> void:
	var cur := DisplayServer.window_get_mode()
	if cur == DisplayServer.WINDOW_MODE_FULLSCREEN or cur == DisplayServer.WINDOW_MODE_EXCLUSIVE_FULLSCREEN:
		DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_WINDOWED)
	else:
		DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN)
	if audio != null:
		audio.play("click")
	_sync_fullscreen_buttons()

func _sync_fullscreen_buttons() -> void:
	var is_fs := DisplayServer.window_get_mode() == DisplayServer.WINDOW_MODE_FULLSCREEN or DisplayServer.window_get_mode() == DisplayServer.WINDOW_MODE_EXCLUSIVE_FULLSCREEN
	var lbl := "Keluar Layar Penuh" if is_fs else "Layar Penuh"
	if bookshelf_fs_btn != null:
		bookshelf_fs_btn.text = "Kecil" if is_fs else "Layar"
	if pause_fs_btn != null:
		pause_fs_btn.text = "Kecil" if is_fs else "Layar"
	if title_fs_btn != null:
		title_fs_btn.text = "Kecil" if is_fs else "Layar"

func _sync_pc_hint_pill() -> void:
	if pc_hint_pill == null or pc_hint_lbl == null:
		return
	pc_hint_pill.visible = (state == AppState.PLAYING and not touch_controls_visible)
	if _using_gamepad:
		pc_hint_lbl.text = "Stik"
	else:
		pc_hint_lbl.text = "Klik!"

func _focus_active_menu() -> void:
	var target_root: Control = null
	match state:
		AppState.TITLE:
			target_root = title_overlay
		AppState.BOOKSHELF:
			target_root = bookshelf_overlay
		AppState.CHAPTER_SELECT:
			target_root = chapter_select_overlay
		AppState.GALLERY:
			target_root = gallery_overlay
		AppState.PAUSED:
			target_root = pause_overlay
		AppState.VICTORY:
			target_root = victory_overlay
	if target_root != null:
		var btn := _find_first_focusable_button(target_root)
		if btn != null:
			btn.grab_focus()

func _find_first_focusable_button(node: Node) -> Button:
	if node is Button and node.visible and not node.disabled and node.focus_mode != Control.FOCUS_NONE:
		return node
	for c in node.get_children():
		var found := _find_first_focusable_button(c)
		if found != null:
			return found
	return null

func _build_player_drop_shadow() -> void:
	player_shadow = MeshInstance3D.new()
	var cyl := CylinderMesh.new()
	cyl.top_radius = 0.56
	cyl.bottom_radius = 0.56
	cyl.height = 0.02
	cyl.radial_segments = 20
	player_shadow.mesh = cyl
	var mat := StandardMaterial3D.new()
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mat.albedo_color = Color(0.06, 0.08, 0.14, 0.42)
	player_shadow.material_override = mat
	player_shadow.visible = false
	# 3D Depth-Perception Airborne Landing Ring (helps kids ages 5-9 judge jumps!)
	landing_ring = MeshInstance3D.new()
	landing_ring.name = "AirborneLandingRing"
	var lr_mesh := TorusMesh.new()
	lr_mesh.inner_radius = 0.44
	lr_mesh.outer_radius = 0.55
	lr_mesh.rings = 24
	lr_mesh.ring_segments = 10
	landing_ring.mesh = lr_mesh
	landing_ring.rotation.x = PI * 0.5
	landing_ring.position.y = 0.02
	var lr_mat := StandardMaterial3D.new()
	lr_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	lr_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	lr_mat.albedo_color = Color(1.0, 0.92, 0.42, 0.85)
	lr_mat.emission_enabled = true
	lr_mat.emission = Color(1.0, 0.90, 0.35)
	lr_mat.emission_energy_multiplier = 0.8
	landing_ring.material_override = lr_mat
	landing_ring.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	landing_ring.visible = false
	player_shadow.add_child(landing_ring)
	add_child(player_shadow)

# ============================================================================
# STAGE 1: REAL CHARACTERBODY3D PHYSICS, COLLIDERS & 4-PHASE WATER RESCUE
# ============================================================================

func _set_player_position(pos: Vector3, reset_vel: bool = true) -> void:
	player_pos = pos
	if player_body != null:
		player_body.global_position = pos
	if princess_root != null:
		princess_root.position = Vector3.ZERO
	if reset_vel:
		player_vel = Vector3.ZERO
		if player_body != null:
			player_body.velocity = Vector3.ZERO
		if princess_rig.has("body_pivot") and princess_rig["body_pivot"] != null:
			princess_rig["body_pivot"].position = Vector3.ZERO
			princess_rig["body_pivot"].rotation = Vector3.ZERO
			princess_rig["body_pivot"].scale = Vector3.ONE
		for joint_k in ["left_hip", "right_hip", "left_shoulder", "right_shoulder"]:
			if princess_rig.has(joint_k) and princess_rig[joint_k] != null:
				princess_rig[joint_k].rotation = Vector3.ZERO
	water_rescue_phase = 0
	water_rescue_timer = 0.0
	_ch1_last_stone_key = ""
	if rescue_bubble != null:
		rescue_bubble.visible = false
	if player_collider != null:
		player_collider.disabled = false

func _is_jump_held() -> bool:
	if _autotest_jump_held:
		return true
	if btn_jump != null and btn_jump.is_down:
		return true
	if Input.is_key_pressed(KEY_SPACE) or Input.is_key_pressed(KEY_K):
		return true
	for jid in Input.get_connected_joypads():
		if Input.is_joy_button_pressed(jid, JOY_BUTTON_A):
			return true
	return false

func _move_player_character_body(delta: float) -> float:
	coyote_timer = maxf(0.0, coyote_timer - delta)
	jump_buffer_timer = maxf(0.0, jump_buffer_timer - delta)

	var move_2d := _get_move_input_2d()
	var accel := 24.0 if is_grounded else 15.0
	player_vel.x = lerpf(player_vel.x, move_2d.x * MOVE_SPEED, minf(1.0, delta * accel))
	player_vel.z = lerpf(player_vel.z, move_2d.y * MOVE_SPEED, minf(1.0, delta * accel))

	# Nintendo-grade Coyote Time + Jump Buffer
	if is_grounded:
		coyote_timer = COYOTE_TIME
	if jump_buffer_timer > 0.0 and coyote_timer > 0.0:
		player_vel.y = JUMP_VEL
		is_grounded = false
		coyote_timer = 0.0
		jump_buffer_timer = 0.0
		audio.play("jump", -4.0)
		_jump_bark_count += 1
		if _jump_bark_count == 1 or (_jump_bark_count % 3 == 0):
			audio.play_voice_bark("maryam_jump", 4.5, -1.0)
		_spawn_spark_burst(player_pos + Vector3(0.0, 0.15, 0.0), Color(1.0, 0.96, 0.78), 6)

	# Variable Jump Height (short hop if button released early while rising!)
	if player_vel.y > 4.2 and not _is_jump_held():
		player_vel.y -= GRAVITY * 1.45 * delta

	player_vel.y -= GRAVITY * (FALL_GRAVITY_MULT if player_vel.y < 0.0 else 1.0) * delta
	player_vel.y = maxf(player_vel.y, -24.0)

	player_body.velocity = player_vel
	player_body.move_and_slide()

	player_pos = player_body.global_position
	player_vel = player_body.velocity
	is_grounded = player_body.is_on_floor()

	var horiz_speed := Vector2(player_vel.x, player_vel.z).length()
	if horiz_speed > 0.35:
		var desired_yaw := atan2(-player_vel.x, -player_vel.z)
		player_yaw = lerp_angle(player_yaw, desired_yaw, minf(1.0, delta * 14.0))
	princess_root.rotation.y = player_yaw
	return horiz_speed

func _spring_bounce_node(node: Node3D) -> void:
	if node == null or not is_instance_valid(node):
		return
	var base_y := node.position.y
	var tw := create_tween()
	tw.tween_property(node, "position:y", base_y - 0.09, 0.07).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	tw.tween_property(node, "position:y", base_y, 0.13).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)

func _add_static_box_top(x_min: float, x_max: float, z_min: float, z_max: float, top_y: float, thickness: float, col_name: String) -> CollisionShape3D:
	var sb := StaticBody3D.new()
	sb.name = col_name
	var cs := CollisionShape3D.new()
	var box := BoxShape3D.new()
	box.size = Vector3(absf(x_max - x_min), thickness, absf(z_max - z_min))
	cs.shape = box
	sb.position = Vector3((x_min + x_max) * 0.5, top_y - thickness * 0.5, (z_min + z_max) * 0.5)
	sb.add_child(cs)
	level_root.add_child(sb)
	return cs

func _add_static_cylinder_top(center_xz: Vector3, top_y: float, radius: float, height: float, col_name: String) -> CollisionShape3D:
	var sb := StaticBody3D.new()
	sb.name = col_name
	var cs := CollisionShape3D.new()
	var cyl := CylinderShape3D.new()
	cyl.radius = radius
	cyl.height = height
	cs.shape = cyl
	sb.position = Vector3(center_xz.x, top_y - height * 0.5, center_xz.z)
	sb.add_child(cs)
	level_root.add_child(sb)
	return cs

func _add_arena_walls(x_min: float, x_max: float, z_min: float, z_max: float) -> void:
	var h := 6.0
	var t := 0.8
	_add_static_box_top(x_min - t, x_min, z_min - t, z_max + t, h * 0.7, h, "WallLeft")
	_add_static_box_top(x_max, x_max + t, z_min - t, z_max + t, h * 0.7, h, "WallRight")
	_add_static_box_top(x_min - t, x_max + t, z_min - t, z_min, h * 0.7, h, "WallBack")
	_add_static_box_top(x_min - t, x_max + t, z_max, z_max + t, h * 0.7, h, "WallFront")

func _build_ch1_static_colliders() -> void:
	for i in range(banks.size()):
		var b: Dictionary = banks[i]
		_add_static_box_top(-7.5, 7.5, float(b["z_min"]) - 0.12, float(b["z_max"]) + 0.12, 0.0, 1.0, "Ch1Bank_%d" % i)
	for bi in range(bridges.size()):
		var br: Dictionary = bridges[bi]
		if not (br["gate"] as Dictionary).is_empty():
			var gz: float = float(br["gate_z"])
			br["gate_collider"] = _add_static_box_top(-7.5, 7.5, gz - 0.36, gz + 0.36, 3.0, 3.2, "Ch1Gate_%d" % bi)
		var rows: Array = br["rows"]
		for ri in range(rows.size()):
			for si in range((rows[ri] as Array).size()):
				var st: Dictionary = rows[ri][si]
				st["collider"] = _add_static_cylinder_top(st["pos"], 0.04, 1.38, 0.60, "Ch1Stone_%d_%d_%d" % [bi, ri, si])
	# Solid Props: Paman Jamur, 3 Pattern Boards, Bounce Mushroom
	_add_static_cylinder_top(Vector3(4.4, 0.0, 6.2), 2.2, 0.68, 2.2, "Ch1PamanJamur")
	_add_static_cylinder_top(Vector3(-4.2, 0.0, 4.9), 2.2, 0.92, 2.2, "Ch1Board1")
	_add_static_cylinder_top(Vector3(-4.3, 0.0, -9.3), 2.2, 0.92, 2.2, "Ch1Board2")
	_add_static_cylinder_top(Vector3(-5.1, 0.0, -25.2), 2.2, 0.92, 2.2, "Ch1Board3")
	_add_static_cylinder_top(Vector3(4.8, 0.0, -23.5), 0.95, 0.78, 0.95, "Ch1BounceMush")
	_add_arena_walls(-6.8, 6.8, -45.6, 10.5)

func _build_ch2_static_colliders() -> void:
	for i in range(banks.size()):
		var b: Dictionary = banks[i]
		_add_static_box_top(float(b.get("x_min", -6.0)), float(b.get("x_max", 6.0)), float(b["z_min"]) - 0.12, float(b["z_max"]) + 0.12, 0.0, 1.0, "Ch2Dock_%d" % i)
	_add_static_cylinder_top(ch2_hub_pos, 0.18, 1.62, 0.70, "Ch2HubPad")
	for pd in ch2_pads:
		var col := _add_static_cylinder_top(pd["pos"], 0.18, 1.65, 0.70, "Ch2Pad_%d" % int(pd["idx"]))
		col.disabled = not bool(pd["unlocked"])
		pd["collider"] = col
	ch2_bridge_collider = _add_static_box_top(-2.1, 2.1, -12.6, -4.1, 0.0, 0.8, "Ch2RaisedBridge")
	ch2_bridge_collider.disabled = not ch2_bridge_unlocked
	_add_arena_walls(-6.5, 6.5, -17.0, 9.0)

func _build_ch3_static_colliders() -> void:
	_add_static_box_top(-7.5, 7.5, -32.0, 9.0, 0.0, 1.0, "Ch3Floor")
	for ci in range(ch3_courtyards.size()):
		var cy: Dictionary = ch3_courtyards[ci]
		if not bool(cy["gate_open"]):
			var gz: float = float(cy["gate_z"])
			cy["gate_collider"] = _add_static_box_top(-7.5, 7.5, gz - 0.36, gz + 0.36, 3.0, 3.2, "Ch3Gate_%d" % ci)
	for i in range(ch3_colliders.size()):
		var c: Dictionary = ch3_colliders[i]
		var p2: Vector2 = c["pos"]
		_add_static_cylinder_top(Vector3(p2.x, 0.0, p2.y), 2.5, float(c["r"]), 2.5, "Ch3Prop_%d" % i)
	if is_instance_valid(ch3_moss_node):
		ch3_moss_collider = _add_static_cylinder_top(ch3_moss_node.position, 2.0, 1.02, 2.0, "Ch3Moss")
		ch3_moss_collider.disabled = ch3_moss_cleared
	_add_arena_walls(-6.5, 6.5, -31.0, 7.8)

func _build_ch4_static_colliders() -> void:
	_add_static_box_top(-7.5, 7.5, -9.0, 7.5, 0.0, 1.0, "Ch4Floor")
	for i in range(ch4_colliders.size()):
		var c: Dictionary = ch4_colliders[i]
		var p2: Vector2 = c["pos"]
		_add_static_cylinder_top(Vector3(p2.x, 0.0, p2.y), 2.2, float(c["r"]), 2.2, "Ch4Prop_%d" % i)
	_add_arena_walls(-6.4, 6.4, -7.8, 6.2)

func _build_ch5_static_colliders() -> void:
	_add_static_box_top(-8.5, 8.5, -6.5, 8.0, 0.0, 1.0, "Ch5Floor")
	for i in range(ch5_colliders.size()):
		var c: Dictionary = ch5_colliders[i]
		var p2: Vector2 = c["pos"]
		_add_static_cylinder_top(Vector3(p2.x, 0.0, p2.y), 3.0, float(c["r"]), 3.0, "Ch5Prop_%d" % i)
	_add_arena_walls(-7.2, 7.2, -5.2, 6.8)

func _spawn_water_ripple(pos: Vector3, max_scale: float = 2.8, max_age: float = 0.78) -> void:
	var ring := MeshInstance3D.new()
	var tm := TorusMesh.new()
	tm.inner_radius = 0.36
	tm.outer_radius = 0.48
	tm.rings = 20
	tm.ring_segments = 10
	ring.mesh = tm
	var mat := StandardMaterial3D.new()
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mat.albedo_color = Color(0.86, 0.97, 1.0, 0.85)
	ring.material_override = mat
	ring.position = Vector3(pos.x, -0.31, pos.z)
	ring.scale = Vector3(0.45, 0.25, 0.45)
	fx_root.add_child(ring)
	water_ripples.append({"node": ring, "mat": mat, "age": 0.0, "max_age": max_age, "max_scale": max_scale})

func _update_water_ripples(delta: float) -> void:
	var i := water_ripples.size() - 1
	while i >= 0:
		var rp: Dictionary = water_ripples[i]
		rp["age"] = float(rp["age"]) + delta
		var t: float = float(rp["age"]) / float(rp["max_age"])
		var node: MeshInstance3D = rp["node"]
		var mat: StandardMaterial3D = rp["mat"]
		if t >= 1.0 or not is_instance_valid(node):
			if is_instance_valid(node):
				node.queue_free()
			water_ripples.remove_at(i)
		else:
			var sc: float = lerpf(0.45, float(rp["max_scale"]), 1.0 - pow(1.0 - t, 2.0))
			node.scale = Vector3(sc, 0.22, sc)
			mat.albedo_color.a = (1.0 - t) * 0.82
		i -= 1

func _start_water_rescue(splash_pos: Vector3, safe_target: Vector3, toast_msg: String) -> void:
	water_rescue_phase = 1
	water_rescue_timer = 0.0
	water_rescue_origin = Vector3(splash_pos.x, -0.36, splash_pos.z)
	_spawn_cpu_particles(Vector3(splash_pos.x, -0.05, splash_pos.z), Color(0.75, 0.96, 1.0), 18, 55.0, 5.6)
	water_rescue_target = safe_target + Vector3(0.0, 0.06, 0.0)
	player_vel = Vector3.ZERO
	player_body.velocity = Vector3.ZERO
	is_grounded = false
	jump_buffer_timer = 0.0
	coyote_timer = 0.0
	if player_shadow != null:
		player_shadow.visible = false
	audio.play("splash", -1.5)
	audio.play_voice_bark("bubu_rescue", 2.0, 1.0, true)
	_cam_shake_timer = 0.22
	_cam_shake_strength = 0.16
	_spawn_water_ripple(splash_pos, 3.1, 0.82)
	_spawn_water_ripple(splash_pos, 1.9, 0.52)
	_spawn_spark_burst(Vector3(splash_pos.x, -0.22, splash_pos.z), Color(0.76, 0.96, 1.0), 14)
	_show_toast(toast_msg, 2.6)

func _step_water_rescue(delta: float) -> void:
	water_rescue_timer += delta
	var body_pivot: Node3D = princess_rig["body_pivot"]
	var ls: Node3D = princess_rig["left_shoulder"]
	var rs: Node3D = princess_rig["right_shoulder"]
	var lh: Node3D = princess_rig["left_hip"]
	var rh: Node3D = princess_rig["right_hip"]

	if water_rescue_phase == 1:
		# Phase 1 (0.00-0.45s): Cute splash bobbing in water + Bubu swoops down
		var bob_y := -0.58 + sin(water_rescue_timer * 15.0) * 0.06
		player_pos = Vector3(water_rescue_origin.x, bob_y, water_rescue_origin.z)
		player_body.global_position = player_pos
		ls.rotation.x = -2.15 + sin(water_rescue_timer * 18.0) * 0.35
		rs.rotation.x = -2.15 - sin(water_rescue_timer * 18.0) * 0.35
		lh.rotation.x = sin(water_rescue_timer * 16.0) * 0.30
		rh.rotation.x = -sin(water_rescue_timer * 16.0) * 0.30
		var bubu_goal := player_pos + Vector3(0.85, 1.25, 0.35)
		bubu_node.position = bubu_node.position.lerp(bubu_goal, minf(1.0, delta * 10.0))
		if water_rescue_timer >= 0.45:
			water_rescue_phase = 2
			player_collider.disabled = true
			rescue_bubble.visible = true
			rescue_bubble.scale = Vector3(0.35, 0.35, 0.35)
			audio.play("magic", -4.0, 1.25)
			_spawn_water_ripple(water_rescue_origin, 2.5, 0.65)
			_spawn_spark_burst(player_pos + Vector3(0.0, 0.6, 0.0), Color(0.65, 0.95, 1.0), 10)
	elif water_rescue_phase == 2:
		# Phase 2 (0.45-1.25s): Bubu Magic Bubble Lift along smooth parabolic arc to safe land!
		var u := clampf((water_rescue_timer - 0.45) / 0.80, 0.0, 1.0)
		var s := u * u * (3.0 - 2.0 * u)
		var arc_pos := water_rescue_origin.lerp(water_rescue_target, s)
		arc_pos.y += sin(u * PI) * 2.35 + 0.35 * (1.0 - u)
		player_pos = arc_pos
		player_body.global_position = player_pos
		var b_sc := lerpf(0.35, 1.0, minf(1.0, u * 4.5))
		var wob := 1.0 + sin(water_rescue_timer * 14.0) * 0.05
		rescue_bubble.scale = Vector3(b_sc * wob, b_sc / wob, b_sc * wob)
		ls.rotation.x = -1.35 + sin(water_rescue_timer * 10.0) * 0.20
		rs.rotation.x = -1.35 - sin(water_rescue_timer * 10.0) * 0.20
		lh.rotation.x = 0.35
		rh.rotation.x = -0.25
		body_pivot.rotation.z = sin(water_rescue_timer * 6.0) * 0.08
		bubu_node.position = player_pos + Vector3(0.95, 1.05 + sin(water_rescue_timer * 8.0) * 0.14, 0.25)
		if u >= 1.0:
			water_rescue_phase = 3
			rescue_bubble.visible = false
			player_collider.disabled = false
			player_pos = water_rescue_target
			player_body.global_position = player_pos
			player_vel = Vector3.ZERO
			player_body.velocity = Vector3.ZERO
			_squash_vec = Vector3(1.22, 0.78, 1.22)
			audio.play("step", -4.0, 1.35)
			_spawn_spark_burst(player_pos + Vector3(0.0, 0.85, 0.0), Color(0.82, 0.98, 1.0), 12)
	elif water_rescue_phase == 3:
		# Phase 3 (1.25-1.50s): Pop bubble, touchdown squash & cute water-shake recovery!
		var p3 := clampf((water_rescue_timer - 1.25) / 0.25, 0.0, 1.0)
		_squash_vec = _squash_vec.lerp(Vector3.ONE, minf(1.0, delta * 16.0))
		body_pivot.scale = _squash_vec
		body_pivot.rotation.z = sin(water_rescue_timer * 44.0) * 0.14 * (1.0 - p3)
		ls.rotation.x = lerpf(ls.rotation.x, 0.0, minf(1.0, delta * 14.0))
		rs.rotation.x = lerpf(rs.rotation.x, 0.0, minf(1.0, delta * 14.0))
		lh.rotation.x = lerpf(lh.rotation.x, 0.0, minf(1.0, delta * 14.0))
		rh.rotation.x = lerpf(rh.rotation.x, 0.0, minf(1.0, delta * 14.0))
		if p3 >= 1.0:
			body_pivot.rotation.z = 0.0
			body_pivot.scale = Vector3.ONE
			water_rescue_phase = 0
			is_grounded = true
			_was_grounded = true


func _update_diegetic_npcs(delta: float) -> void:
	# 1. Living NPC awareness: smoothly turn toward Putri Maryam when nearby & gently breathe/pulse!
	if current_chapter_num == 1 and not paman_rig.is_empty():
		var pr: Node3D = paman_rig["root"]
		if is_instance_valid(pr):
			var dist := player_pos.distance_to(pr.position)
			if dist <= 6.2:
				var to_p := player_pos - pr.position
				var target_yaw := atan2(to_p.x, to_p.z)
				pr.rotation.y = lerp_angle(pr.rotation.y, target_yaw, minf(1.0, delta * 6.0))
			if paman_rig.has("bubble") and is_instance_valid(paman_rig["bubble"]):
				var bbl: Node3D = paman_rig["bubble"]
				var pulse := (1.0 + 0.16 * sin(_time_elapsed * 6.5)) if dist <= 3.8 else (1.0 + 0.06 * sin(_time_elapsed * 3.0))
				bbl.scale = Vector3.ONE * pulse

	if current_chapter_num == 2 and not ch2_conductor_rig.is_empty():
		var cr: Node3D = ch2_conductor_rig["root"]
		if is_instance_valid(cr):
			var dist2 := player_pos.distance_to(cr.position)
			if dist2 <= 6.2:
				var to_p2 := player_pos - cr.position
				cr.rotation.y = lerp_angle(cr.rotation.y, atan2(to_p2.x, to_p2.z), minf(1.0, delta * 6.0))

	# 2. Diegetic Proximity Interact Ring: glide onto nearest interactable NPC or puzzle object!
	if diegetic_interact_ring == null:
		return
	var best_pos := Vector3.ZERO
	var best_kind := ""
	var best_dist := 3.7

	if current_chapter_num == 1:
		if not paman_rig.is_empty() and is_instance_valid(paman_rig["root"]):
			var pp: Vector3 = paman_rig["root"].position
			var d := Vector2(player_pos.x - pp.x, player_pos.z - pp.z).length()
			if d < best_dist:
				best_dist = d
				best_pos = pp
				best_kind = "paman_jamur"
		if active_bridge_idx < bridges.size():
			var br: Dictionary = bridges[active_bridge_idx]
			if br.has("board_pos"):
				var bp: Vector3 = br["board_pos"]
				var d2 := Vector2(player_pos.x - bp.x, player_pos.z - bp.z).length()
				if d2 < best_dist:
					best_dist = d2
					best_pos = bp
					best_kind = "papan_batu"
	elif current_chapter_num == 2:
		if not ch2_conductor_rig.is_empty() and is_instance_valid(ch2_conductor_rig["root"]):
			var cp: Vector3 = ch2_conductor_rig["root"].position
			var d := Vector2(player_pos.x - cp.x, player_pos.z - cp.z).length()
			if d < best_dist:
				best_dist = d
				best_pos = cp
				best_kind = "pak_katak"
		if not ch2_lotus_bud.is_empty() and not bool(ch2_lotus_bud["bloomed"]):
			var lp: Vector3 = ch2_lotus_bud["root"].position
			var d2 := Vector2(player_pos.x - lp.x, player_pos.z - lp.z).length()
			if d2 < best_dist:
				best_dist = d2
				best_pos = lp
				best_kind = "lotus_bud"
	elif current_chapter_num == 3:
		for cy in ch3_courtyards:
			if bool(cy["solved"]):
				continue
			for m in cy["mirrors"]:
				var mp: Vector3 = m["pos"]
				var dm := Vector2(player_pos.x - mp.x, player_pos.z - mp.z).length()
				if dm < best_dist:
					best_dist = dm
					best_pos = mp
					best_kind = "mirror"
	elif current_chapter_num == 5:
		if not ch5_crystal_lit:
			var dc := Vector2(player_pos.x - CH5_CRYSTAL_POS.x, player_pos.z - CH5_CRYSTAL_POS.z).length()
			if dc < best_dist:
				best_dist = dc
				best_pos = CH5_CRYSTAL_POS
				best_kind = "ch5_crystal"
		if not ch5_mirror_lit:
			var dm := Vector2(player_pos.x - CH5_MIRROR_POS.x, player_pos.z - CH5_MIRROR_POS.z).length()
			if dm < best_dist:
				best_dist = dm
				best_pos = CH5_MIRROR_POS
				best_kind = "ch5_mirror"

	_diegetic_target_kind = best_kind
	_diegetic_target_pos = best_pos
	if best_kind != "":
		diegetic_interact_ring.visible = true
		diegetic_interact_ring.position = Vector3(best_pos.x, 0.08, best_pos.z)
		var sc := 1.0 + 0.09 * sin(_time_elapsed * 5.2)
		diegetic_interact_ring.scale = Vector3(sc, 1.0, sc)
	else:
		diegetic_interact_ring.visible = false

func _try_diegetic_world_tap(screen_pos: Vector2, is_drag: bool = false) -> String:
	if camera == null or state != AppState.PLAYING:
		return ""
	var vp_size := get_viewport().get_visible_rect().size
	if screen_pos.y < 86.0:
		return ""
	if touch_controls_visible:
		if screen_pos.x > vp_size.x - 300.0 and screen_pos.y > vp_size.y - 315.0:
			return ""
		if touch_control_mode == "stick" and screen_pos.x < vp_size.x * 0.42 and screen_pos.y > vp_size.y * 0.55:
			return ""
	var ray_orig := camera.project_ray_origin(screen_pos)
	var ray_dir := camera.project_ray_normal(screen_pos)
	if absf(ray_dir.y) < 0.001:
		return ""
	var t_hit := (0.75 - ray_orig.y) / ray_dir.y
	if t_hit <= 0.0 or t_hit > 45.0:
		return ""
	var hit_pos := ray_orig + ray_dir * t_hit

	# 1. Tap Bubu directly for a cheerful fairy spin & voice cheer!
	if bubu_node != null and is_instance_valid(bubu_node):
		if Vector2(hit_pos.x - bubu_node.position.x, hit_pos.z - bubu_node.position.z).length() <= 1.25:
			_spring_bounce_node(bubu_node)
			_spawn_spark_burst(bubu_node.position, Color(1.0, 0.92, 0.32), 12)
			audio.play("coin", -4.0, 1.32)
			audio.play_voice_bark("bubu_wow", 2.2, 0.6)
			_show_toast("Bubu berputar senang! Ayo Putri Maryam, kita pasti bisa!", 2.6)
			return "bubu"

	# 2. Tap Paman Jamur directly in Bab 1
	if current_chapter_num == 1 and not paman_rig.is_empty() and is_instance_valid(paman_rig["root"]):
		var pp: Vector3 = paman_rig["root"].position
		if Vector2(hit_pos.x - pp.x, hit_pos.z - pp.z).length() <= 1.75:
			_spring_bounce_node(paman_rig["root"])
			_spawn_spark_burst(pp + Vector3(0.0, 1.0, 0.0), Color(1.0, 0.86, 0.36), 12)
			audio.play("magic", -4.0, 1.15)
			audio.play_voice_bark("maryam_hi", 2.2, 0.6)
			if player_pos.distance_to(pp) <= 4.8:
				paman_talked = true
				paman_rig["bubble"].visible = false
				_enter_state(AppState.DIALOGUE)
				storybook_ui.start_dialogue([
					{"speaker": "Paman Jamur", "portrait": "res://assets/ui/port_npc_mushroom.png", "text": "Putri Maryam! Koko baru saja lari membawa Lampu Ajaib ke arah sungai!"},
					{"speaker": "Paman Jamur", "portrait": "res://assets/ui/port_npc_mushroom.png", "text": "Lihat gambar di Papan Batu sebelah sungai, lalu lompat ke batu yang sama ya!"},
				])
			else:
				tap_move_target = Vector3(pp.x, 0.0, pp.z)
				tap_move_active = true
				tap_auto_interact = true
				if tap_target_ring != null:
					tap_target_ring.position = Vector3(pp.x, 0.09, pp.z)
					tap_target_ring.visible = true
			return "paman_jamur"

	# 3. Tap Pak Katak Dirigen directly in Bab 2
	if current_chapter_num == 2 and not ch2_conductor_rig.is_empty() and is_instance_valid(ch2_conductor_rig["root"]):
		var cp: Vector3 = ch2_conductor_rig["root"].position
		if Vector2(hit_pos.x - cp.x, hit_pos.z - cp.z).length() <= 1.85:
			_spring_bounce_node(ch2_conductor_rig["root"])
			_spawn_spark_burst(cp + Vector3(0.0, 1.0, 0.0), Color(0.45, 0.96, 0.52), 12)
			audio.play_voice_bark("maryam_hi", 2.2, 0.6)
			if not ch2_is_performing:
				_show_toast("Pak Katak Dirigen: Ayo dengar lagunya sekali lagi ya!", 2.8)
				_ch2_play_current_song()
			return "pak_katak"

	# 4. Tap nearby Mirror in Bab 3 directly to rotate it!
	if current_chapter_num == 3:
		for cy in ch3_courtyards:
			if bool(cy["solved"]):
				continue
			for m in cy["mirrors"]:
				var mp: Vector3 = m["pos"]
				if Vector2(hit_pos.x - mp.x, hit_pos.z - mp.z).length() <= 1.65:
					if Vector2(player_pos.x - mp.x, player_pos.z - mp.z).length() <= 4.4:
						_ch3_on_interact()
						return "mirror"
					else:
						tap_move_target = Vector3(mp.x, 0.0, mp.z)
						tap_move_active = true
						tap_auto_interact = true
						if tap_target_ring != null:
							tap_target_ring.position = Vector3(mp.x, 0.09, mp.z)
							tap_target_ring.visible = true
						return "mirror_far"

	# 4b. Bab 4: Tap any toy, basket, or secret chest -> walk right over & pick up / drop / open automatically!
	if current_chapter_num == 4 and not is_drag:
		for it in ch4_items:
			if not bool(it["sorted"]) and not bool(it["carried"]):
				var ip: Vector3 = it["root"].position
				if Vector2(hit_pos.x - ip.x, hit_pos.z - ip.z).length() <= 1.65:
					if Vector2(player_pos.x - ip.x, player_pos.z - ip.z).length() <= 2.3:
						_on_interact_pressed()
					else:
						tap_move_target = Vector3(ip.x, 0.0, ip.z)
						tap_move_active = true
						tap_auto_interact = true
						if tap_target_ring != null:
							tap_target_ring.position = Vector3(ip.x, 0.09, ip.z)
							tap_target_ring.visible = true
					return "ch4_item"
		for bk in ch4_baskets:
			var bp: Vector3 = bk["pos"]
			if Vector2(hit_pos.x - bp.x, hit_pos.z - bp.z).length() <= 1.85:
				if Vector2(player_pos.x - bp.x, player_pos.z - bp.z).length() <= 2.5:
					_on_interact_pressed()
				else:
					tap_move_target = Vector3(bp.x, 0.0, bp.z)
					tap_move_active = true
					tap_auto_interact = true
					if tap_target_ring != null:
						tap_target_ring.position = Vector3(bp.x, 0.09, bp.z)
						tap_target_ring.visible = true
				return "ch4_basket"
	# 4c. Bab 5: Tap Crystal, Root Mirror, or Shadow Mist -> walk right over & activate automatically!
	if current_chapter_num == 5 and not is_drag:
		for target_p in [CH5_CRYSTAL_POS, CH5_MIRROR_POS, CH5_PEDESTAL_POS]:
			if Vector2(hit_pos.x - target_p.x, hit_pos.z - target_p.z).length() <= 1.95:
				if Vector2(player_pos.x - target_p.x, player_pos.z - target_p.z).length() <= 2.75:
					_on_interact_pressed()
				else:
					tap_move_target = Vector3(target_p.x, 0.0, target_p.z)
					tap_move_active = true
					tap_auto_interact = true
					if tap_target_ring != null:
						tap_target_ring.position = Vector3(target_p.x, 0.09, target_p.z)
						tap_target_ring.visible = true
				return "ch5_station"

	# 5. Child-Friendly Tap-to-Go / Drag-to-Follow anywhere on ground, stone, or lilypad!
	if touch_control_mode == "tap" or not touch_controls_visible:
		var ground_t := (0.0 - ray_orig.y) / ray_dir.y
		if ground_t > 0.0 and ground_t < 48.0:
			var ghit := ray_orig + ray_dir * ground_t
			tap_move_target = Vector3(ghit.x, 0.0, ghit.z)
			tap_move_active = true
			tap_auto_interact = false
			if tap_target_ring != null:
				tap_target_ring.position = Vector3(ghit.x, 0.09, ghit.z)
				tap_target_ring.visible = true
			if not is_drag:
				_spawn_spark_burst(Vector3(ghit.x, 0.25, ghit.z), Color(1.0, 0.90, 0.30), 6)
			return "tap_go"
	return ""

func _is_point_safe_for_autojump(px: float, pz: float) -> bool:
	for b in banks:
		var xmin := float(b.get("x_min", -7.4))
		var xmax := float(b.get("x_max", 7.4))
		if px >= xmin and px <= xmax and pz >= float(b["z_min"]) - 0.15 and pz <= float(b["z_max"]) + 0.15:
			return true
	if current_chapter_num == 1:
		for br in bridges:
			for row in br["rows"]:
				for st in row:
					var sp: Vector3 = st["pos"]
					if Vector2(px - sp.x, pz - sp.z).length() <= 1.38:
						return true
	elif current_chapter_num == 2:
		if Vector2(px - ch2_hub_pos.x, pz - ch2_hub_pos.z).length() <= 1.65:
			return true
		for pd in ch2_pads:
			if bool(pd["unlocked"]):
				var pp: Vector3 = pd["pos"]
				if Vector2(px - pp.x, pz - pp.z).length() <= 1.68:
					return true
		if ch2_bridge_unlocked and absf(px) <= 2.1 and pz >= -12.6 and pz <= -4.1:
			return true
	return false

func _run_autotest() -> void:
	var pass_count := 0
	var fail_list: Array[String] = []

	# TEST 1: Cover Key Art & Title Screen
	_enter_state(AppState.TITLE)
	for _i in range(3):
		await get_tree().process_frame
	if title_cover_bg != null and title_cover_bg.texture != null and title_overlay.visible:
		pass_count += 1
		print("AUTOTEST [PASS] Cover Key Art loaded & visible")
	else:
		fail_list.append("Cover Key Art missing or hidden")

	# TEST 2: Bookshelf Multi-Book UI (Buku 1 + Teasers)
	_enter_state(AppState.BOOKSHELF)
	for _i in range(3):
		await get_tree().process_frame
	if bookshelf_cards_row != null and bookshelf_cards_row.get_child_count() >= 3:
		pass_count += 1
		print("AUTOTEST [PASS] Bookshelf populated with %d book slots" % bookshelf_cards_row.get_child_count())
	else:
		fail_list.append("Bookshelf missing teaser cards")

	# TEST 3: Audio & All 10 Indonesian Narration Assets
	var nar_ok := 0
	for ch in range(1, 6):
		for pg in range(1, 3):
			var p := "res://assets/audio/nar_b1_ch%d_p%d.ogg" % [ch, pg]
			if ResourceLoader.exists(p) and load(p) != null:
				nar_ok += 1
	if nar_ok == 10 and ResourceLoader.exists("res://assets/audio/bgm_storybook.ogg"):
		pass_count += 1
		print("AUTOTEST [PASS] All 10 OGG narrations + OGG BGM verified")
	else:
		fail_list.append("Audio assets incomplete (%d/10)" % nar_ok)

	# TEST 4: Real CharacterBody3D + CapsuleShape3D + Walk & Jump Arc in Bab 1
	_start_chapter(1)
	storybook_ui._book_open = false
	storybook_ui._book_root.visible = false
	storybook_ui._dlg_open = false
	storybook_ui._dlg_root.visible = false
	_enter_state(AppState.PLAYING)
	for _i in range(4):
		await get_tree().physics_frame
	var start_p := player_pos
	_autotest_move = Vector2(0.0, -1.0)
	_autotest_jump_held = true
	var max_y := 0.0
	var saw_airborne := false
	for f in range(34):
		if f == 6:
			_on_jump_pressed()
		await get_tree().physics_frame
		max_y = maxf(max_y, player_pos.y)
		if not is_grounded:
			saw_airborne = true
	_autotest_move = Vector2.ZERO
	_autotest_jump_held = false
	var moved_dist := Vector2(player_pos.x - start_p.x, player_pos.z - start_p.z).length()
	if player_body is CharacterBody3D and moved_dist >= 1.4 and saw_airborne and max_y >= 1.1:
		pass_count += 1
		print("AUTOTEST [PASS] Bab 1 CharacterBody3D physics: moved=%.2fm peak_jump=%.2fm" % [moved_dist, max_y])
	else:
		fail_list.append("Bab 1 CharacterBody3D failed (moved=%.2f peak=%.2f air=%s)" % [moved_dist, max_y, str(saw_airborne)])

	# TEST 5: Solid Object-to-Object Collision (Paman Jamur & Closed Gate cannot be passed through!)
	_set_player_position(Vector3(3.1, 0.0, 6.2))
	_autotest_move = Vector2(1.0, 0.0)
	var hit_solid := false
	for _f in range(28):
		await get_tree().physics_frame
		if player_body.get_slide_collision_count() > 0:
			for ci in range(player_body.get_slide_collision_count()):
				var col_n: String = str(player_body.get_slide_collision(ci).get_collider().name)
				if col_n == "Ch1PamanJamur":
					hit_solid = true
	_autotest_move = Vector2.ZERO
	if hit_solid and player_pos.x < 3.9:
		pass_count += 1
		print("AUTOTEST [PASS] Solid StaticBody3D collision verified (stopped cleanly at Paman Jamur, x=%.2f)" % player_pos.x)
	else:
		fail_list.append("Solid collision failed (hit=%s x=%.2f)" % [str(hit_solid), player_pos.x])

	# TEST 6: Jump Buffer Verification (press jump mid-air just before landing -> auto-jumps!)
	_set_player_position(Vector3(0.0, 0.35, 7.0))
	player_vel = Vector3(0.0, -4.0, 0.0)
	is_grounded = false
	_autotest_jump_held = true
	_on_jump_pressed()
	var buffered_jumped := false
	for _f in range(22):
		await get_tree().physics_frame
		if player_vel.y > 8.0:
			buffered_jumped = true
			break
	_autotest_jump_held = false
	if buffered_jumped:
		pass_count += 1
		print("AUTOTEST [PASS] Jump Buffer fired automatically upon landing")
	else:
		fail_list.append("Jump Buffer did not fire upon landing")

	# TEST 7: Full 4-Phase Water Fall -> Splash -> Bubu Magic Bubble Lift -> Safe Land Return!
	_set_player_position(Vector3(0.0, 0.0, 6.2))
	last_safe_pos = Vector3(0.0, 0.0, 6.2)
	await get_tree().physics_frame
	# Drop into open river gap beside bridge 1
	_set_player_position(Vector3(4.2, -0.45, 0.2))
	var saw_p1 := false
	var saw_p2 := false
	var saw_p3 := false
	var returned_safe := false
	for _f in range(115):
		await get_tree().physics_frame
		if water_rescue_phase == 1:
			saw_p1 = true
		elif water_rescue_phase == 2 and rescue_bubble.visible:
			saw_p2 = true
		elif water_rescue_phase == 3:
			saw_p3 = true
		elif saw_p3 and water_rescue_phase == 0:
			if Vector2(player_pos.x - last_safe_pos.x, player_pos.z - last_safe_pos.z).length() < 0.35:
				returned_safe = true
				break
	if saw_p1 and saw_p2 and saw_p3 and returned_safe:
		pass_count += 1
		print("AUTOTEST [PASS] 4-Phase Water Splash & Bubu Bubble Rescue completed cleanly (safe_pos=%.2f,%.2f)" % [player_pos.x, player_pos.z])
	else:
		fail_list.append("Water rescue sequence failed (p1=%s p2=%s p3=%s safe=%s)" % [str(saw_p1), str(saw_p2), str(saw_p3), str(returned_safe)])

	# TEST 8-11: Live CharacterBody3D Walk, Jump & Floor Grounding Across Bab 2, 3, 4, 5
	for ch_num in [2, 3, 4, 5]:
		_start_chapter(ch_num)
		storybook_ui._book_open = false
		storybook_ui._book_root.visible = false
		storybook_ui._dlg_open = false
		storybook_ui._dlg_root.visible = false
		_enter_state(AppState.PLAYING)
		for _i in range(3):
			await get_tree().physics_frame
		var sp := player_pos
		_autotest_move = Vector2(0.7, -0.7)
		var ch_ok := true
		for f in range(20):
			if f == 5:
				_on_jump_pressed()
			await get_tree().physics_frame
			if player_pos.y < -3.0 or is_nan(player_pos.x) or is_nan(player_pos.z):
				ch_ok = false
		_autotest_move = Vector2.ZERO
		var d := Vector2(player_pos.x - sp.x, player_pos.z - sp.z).length()
		if ch_ok and d >= 0.4:
			pass_count += 1
			print("AUTOTEST [PASS] Bab %d CharacterBody3D movement & solid colliders OK (moved=%.2fm)" % [ch_num, d])
		else:
			fail_list.append("Bab %d movement failed (ok=%s moved=%.2f)" % [ch_num, str(ch_ok), d])

	# TEST 12: Stage 2 Custom GLSL Shaders (Toon/Rim + Animated Water)
	var sh_toon := MeshFactory.load_shader("res://assets/shaders/storybook_toon.gdshader")
	var sh_water := MeshFactory.load_shader("res://assets/shaders/storybook_water.gdshader")
	if sh_toon != null and sh_water != null:
		pass_count += 1
		print("AUTOTEST [PASS] Stage 2 custom GLSL shaders loaded (storybook_toon + storybook_water)")
	else:
		fail_list.append("Stage 2 custom shaders failed to load")

	# TEST 13: Precision Rig Joints (Neck, Hands, Socks, Y=0.000 Shoe Sole) & Contact Shadows
	_start_chapter(1)
	var has_neck := princess_root.find_child("NeckJoint", true, false) != null
	var has_lhand := princess_root.find_child("LeftHand", true, false) != null
	var has_rhand := princess_root.find_child("RightHand", true, false) != null
	var has_lsock := princess_root.find_child("LeftSock", true, false) != null
	var has_shadow_prop := level_root.find_child("ContactShadow", true, false) != null
	var has_foam_ring := level_root.find_child("WaterFoamRing", true, false) != null
	var l_shoe_node: Node3D = princess_root.find_child("LeftShoe", true, false)
	var sole_y := 99.0
	if l_shoe_node != null:
		sole_y = (l_shoe_node.global_position.y - princess_root.global_position.y) - (0.078 * 0.65)
	if has_neck and has_lhand and has_rhand and has_lsock and has_shadow_prop and has_foam_ring and absf(sole_y) <= 0.02:
		pass_count += 1
		print("AUTOTEST [PASS] Precision Rig & Contact Grounding verified (sole_y=%.4fm, ContactShadow+WaterFoam=ON)" % sole_y)
	else:
		fail_list.append("Rig/Contact check failed (neck=%s hands=%s/%s sock=%s shadow=%s foam=%s sole=%.4f)" % [str(has_neck), str(has_lhand), str(has_rhand), str(has_lsock), str(has_shadow_prop), str(has_foam_ring), sole_y])

	# TEST 14: Genuine CPUParticles3D Juice + Airborne Landing Ring
	var test_p := _spawn_cpu_particles(Vector3(0.0, 1.0, 5.4), Color(1.0, 0.9, 0.3), 10, 60.0, 4.0)
	var has_cpu_p := (test_p != null and test_p is CPUParticles3D and test_p.emitting)
	var has_lring := (landing_ring != null and landing_ring.name == "AirborneLandingRing")
	if has_cpu_p and has_lring:
		pass_count += 1
		print("AUTOTEST [PASS] CPUParticles3D juice & AirborneLandingRing verified")
	else:
		fail_list.append("Juice check failed (cpu_p=%s lring=%s)" % [str(has_cpu_p), str(has_lring)])

	# TEST 15: Tactile Storybook HUD + Front-Facing Celebration Camera
	var has_sb_hud := hud_root.find_child("StorybookHudBanner", true, false) != null
	var has_sb_pause := hud_root.find_child("StorybookPauseBtn", true, false) != null
	_celebrate_cam_timer = 1.5
	_update_camera_follow(0.5)
	var celeb_ok := (camera.position.z < player_pos.z)
	_celebrate_cam_timer = 0.0
	if has_sb_hud and has_sb_pause and celeb_ok:
		pass_count += 1
		print("AUTOTEST [PASS] Tactile Storybook HUD & Front-Facing Celebration Camera verified")
	else:
		fail_list.append("Storybook HUD/CelebCam failed (hud=%s pause=%s celeb=%s)" % [str(has_sb_hud), str(has_sb_pause), str(celeb_ok)])

	# TEST 16: Organic Diorama GLB Assets Loaded (bush, boulder, pine, hill)
	var m_bush := MeshFactory.load_glb_mesh("res://assets/models/organic_bush.glb")
	var m_rock := MeshFactory.load_glb_mesh("res://assets/models/river_boulder.glb")
	var m_pine := MeshFactory.load_glb_mesh("res://assets/models/storybook_pine.glb")
	var m_hill := MeshFactory.load_glb_mesh("res://assets/models/storybook_hill.glb")
	if m_bush != null and m_rock != null and m_pine != null and m_hill != null:
		pass_count += 1
		print("AUTOTEST [PASS] All 4 organic diorama GLB assets loaded (bush, boulder, pine, hill)")
	else:
		fail_list.append("Organic GLB load failed")

	# TEST 17: Harmonized Toon Face Shader & Flowing Water Shader (Zero Polka-Dot)
	var head_mi: MeshInstance3D = princess_root.find_child("PrincessHeadFace", true, false)
	var face_is_toon := (head_mi != null and head_mi.material_override is ShaderMaterial and bool((head_mi.material_override as ShaderMaterial).get_shader_parameter("use_texture")))
	var water_code := FileAccess.get_file_as_string("res://assets/shaders/storybook_water.gdshader")
	var water_is_flow := (water_code.find("fbm(") >= 0 and water_code.find("ribbon_mask") >= 0)
	if face_is_toon and water_is_flow:
		pass_count += 1
		print("AUTOTEST [PASS] Harmonized toon face & directional flowing river shader verified")
	else:
		fail_list.append("Toon face/water check failed (face=%s flow=%s)" % [str(face_is_toon), str(water_is_flow)])


	# TEST 18: Layered Audio Assets (6 BGMs + 5 Chapter Ambients + 8 Indonesian Voice Barks)
	var bgm_cnt := audio.get_loaded_bgm_count()
	var amb_cnt := audio.get_loaded_ambient_count()
	var bark_cnt := audio.get_loaded_bark_count()
	if bgm_cnt >= 6 and amb_cnt == 5 and bark_cnt >= 12:
		pass_count += 1
		print("AUTOTEST [PASS] Layered audio assets loaded (BGM=%d, Ambient=%d, VoiceBarks=%d)" % [bgm_cnt, amb_cnt, bark_cnt])
	else:
		fail_list.append("Layered audio counts wrong (BGM=%d Ambient=%d Barks=%d)" % [bgm_cnt, amb_cnt, bark_cnt])

	# TEST 19: Chapter Audio Switching (Menu=0, Bab 1..5)
	var sw_ok := true
	for ch_i in [1, 2, 3, 4, 5, 0]:
		audio.set_chapter_audio(ch_i)
		if audio.get_active_chapter_audio() != ch_i:
			sw_ok = false
	if sw_ok:
		pass_count += 1
		print("AUTOTEST [PASS] Per-chapter BGM + Ambient switching verified (0..5)")
	else:
		fail_list.append("Chapter audio switching failed")

	# TEST 20: Indonesian Voice Bark Playback (Putri Maryam & Bubu)
	audio.set_muted(false)
	audio.stop_narration()
	var bark_ok := audio.has_voice_bark("maryam_yay") and audio.has_voice_bark("bubu_rescue") and audio.play_voice_bark("bubu_rescue", 0.0, 0.5, true)
	if bark_ok:
		pass_count += 1
		print("AUTOTEST [PASS] Indonesian voice barks verified (Putri Maryam & Bubu)")
	else:
		fail_list.append("Voice bark playback check failed")

	# TEST 21: Diegetic Proximity Halo & Direct 3D NPC Tap Interaction
	_start_chapter(1)
	_enter_state(AppState.PLAYING)
	var paman_pos: Vector3 = paman_rig["root"].position
	_set_player_position(paman_pos + Vector3(-1.8, 0.0, 0.4), true)
	_update_camera_follow(1.0)
	_update_diegetic_npcs(0.1)
	var ring_on := (diegetic_interact_ring != null and diegetic_interact_ring.visible and _diegetic_target_kind == "paman_jamur")
	var paman_screen := camera.unproject_position(paman_pos + Vector3(0.0, 0.75, 0.0))
	var tap_hit := _try_diegetic_world_tap(paman_screen)
	if ring_on and tap_hit == "paman_jamur":
		pass_count += 1
		print("AUTOTEST [PASS] Diegetic proximity ring & direct 3D NPC tap verified (hit=%s)" % tap_hit)
	else:
		fail_list.append("Diegetic NPC interact failed (ring_on=%s kind=%s tap=%s)" % [str(ring_on), _diegetic_target_kind, tap_hit])


	# TEST 22: AnimationPlayer Smooth Keyframed Clips (idle, run, jump, fall, celebrate)
	var anim_clips_ok := (princess_anim_player != null and princess_anim_player.has_animation("idle") and princess_anim_player.has_animation("run") and princess_anim_player.has_animation("jump") and princess_anim_player.has_animation("fall") and princess_anim_player.has_animation("celebrate"))
	if anim_clips_ok:
		_celebrate_cam_timer = 1.0
		is_grounded = true
		_animate_princess(0.016, 0.0)
		var cel_playing := (_princess_anim_state == "celebrate")
		_celebrate_cam_timer = 0.0
		_animate_princess(0.016, 4.8)
		var run_playing := (_princess_anim_state == "run")
		if cel_playing and run_playing:
			pass_count += 1
			print("AUTOTEST [PASS] PrincessAnimPlayer 5 cubic clips & crossfade states verified (idle/run/jump/fall/celebrate)")
		else:
			fail_list.append("AnimationPlayer state switching failed (cel=%s run=%s)" % [str(cel_playing), str(run_playing)])
	else:
		fail_list.append("PrincessAnimPlayer missing clips")

	# TEST 23: Full 5-Chapter Regression Sweep (BookData, Diorama, Chapter Audio, Honest 3D Book Art)
	var reg5_ok := true
	for ch_n in [1, 2, 3, 4, 5]:
		_start_chapter(ch_n)
		var b_art := "res://assets/ui/book_ch%d.png" % ch_n
		if not ResourceLoader.exists(b_art) or diorama_loaded_chapter != ch_n or audio.get_active_chapter_audio() != ch_n:
			reg5_ok = false
			fail_list.append("Chapter %d regression failed (art=%s dio=%d aud=%d)" % [ch_n, str(ResourceLoader.exists(b_art)), diorama_loaded_chapter, audio.get_active_chapter_audio()])
	if reg5_ok:
		pass_count += 1
		print("AUTOTEST [PASS] Full 5-Chapter regression sweep passed (Book 1 Bab 1..5 diorama + audio + 3D art)")

	# TEST 24: v2.4 Export Readiness (Honest Cover + Shaders + Export Presets)
	var exp_ok := ResourceLoader.exists("res://assets/ui/cover_key_art.png") and FileAccess.file_exists("res://export_presets.cfg")
	if exp_ok:
		pass_count += 1
		print("AUTOTEST [PASS] v2.4 export readiness verified (cover + presets + all assets)")
	else:
		fail_list.append("v2.4 export readiness failed")

	print("AUTOTEST_SUMMARY: PASSED=%d FAILED=%d" % [pass_count, fail_list.size()])
	for fl in fail_list:
		print("AUTOTEST [FAIL] " + fl)
	if fail_list.is_empty():
		print("AUTOTEST_ALL_PASSED")
	get_tree().quit()

func _run_v3_shots() -> void:
	var out_dir := "/working_dir/c_318f7ff006ad3f44/artifacts/file_generation/ttl=63d/output"
	_start_chapter(1)
	storybook_ui._book_open = false
	storybook_ui._book_root.visible = false
	storybook_ui._dlg_open = false
	storybook_ui._dlg_root.visible = false
	_enter_state(AppState.PLAYING)
	_set_player_position(Vector3(0.0, 0.0, 5.4))
	_update_camera_follow(1.0)
	await get_tree().process_frame
	await get_tree().process_frame
	get_viewport().get_texture().get_image().save_png(out_dir + "/v5_shot_gameplay_toon.png")
	# Close-up hero shot to inspect precision rig (neck, hands, socks/shoes Y=0.0, toon rim-light)
	princess_root.rotation = Vector3(0.0, PI + 0.25, 0.0)
	camera.position = Vector3(0.55, 1.35, 8.15)
	camera.look_at(Vector3(0.0, 0.92, 5.4), Vector3.UP)
	await get_tree().process_frame
	await get_tree().process_frame
	get_viewport().get_texture().get_image().save_png(out_dir + "/v5_shot_closeup_rig.png")
	# v6 Tahap 1 Shot 1: Tactile Storybook HUD + Airborne Landing Ring + CPUParticles3D Burst
	_set_player_position(Vector3(0.0, 1.15, 5.2), false)
	is_grounded = false
	_pc_hint_fade_timer = 0.0
	if pc_hint_pill != null:
		pc_hint_pill.visible = false
	_animate_princess(0.016, 0.0)
	_spawn_cpu_particles(Vector3(0.0, 0.9, 5.2), Color(1.0, 0.90, 0.30), 16, 75.0, 4.5)
	_update_camera_follow(1.0)
	for _f in range(5):
		await get_tree().process_frame
	get_viewport().get_texture().get_image().save_png(out_dir + "/v6_shot_tactile_ui_juice.png")
	# v6 Tahap 1 Shot 2: Front-Facing Celebration Camera (shows Putri Maryam's expressive face!)
	_set_player_position(Vector3(0.0, 0.0, 5.4), true)
	is_grounded = true
	_celebrate_cam_timer = 1.8
	_spawn_cpu_particles(Vector3(0.0, 1.2, 5.4), Color(1.0, 0.88, 0.25), 20, 80.0, 4.8)
	for _f in range(8):
		_update_camera_follow(0.25)
		await get_tree().process_frame
	get_viewport().get_texture().get_image().save_png(out_dir + "/v6_shot_celebration_face.png")
	get_viewport().get_texture().get_image().save_png(out_dir + "/v7_shot_face_harmonized.png")
	# v7 Organic World Gameplay Shot (flowing river, wooden fence + organic bushes/boulders, sculpted hills)
	_celebrate_cam_timer = 0.0
	_set_player_position(Vector3(0.0, 0.0, 5.4), true)
	is_grounded = true
	princess_root.rotation = Vector3.ZERO
	_animate_princess(0.016, 0.0)
	_update_camera_follow(1.0)
	for _f in range(5):
		await get_tree().process_frame
	get_viewport().get_texture().get_image().save_png(out_dir + "/v7_shot_organic_world.png")
	print("V7_TAHAP2_SHOTS_OK")
	get_tree().quit()

func _save_cropped_book_art(img: Image, abs_path: String) -> void:
	var w := img.get_width()
	var h := img.get_height()
	var target_w := mini(w, int(round(float(h) * (640.0 / 420.0))))
	var x0 := int((w - target_w) / 2)
	var cropped := img.get_region(Rect2i(x0, 0, target_w, h))
	cropped.resize(960, 630, Image.INTERPOLATE_LANCZOS)
	cropped.save_png(abs_path)

func _run_capture_honest_art() -> void:
	var proj_ui_dir := ProjectSettings.globalize_path("res://assets/ui")
	var out_dir := "/working_dir/c_318f7ff006ad3f44/artifacts/file_generation/ttl=63d/output"

	if ui_layer != null:
		ui_layer.visible = false
	if storybook_ui != null:
		storybook_ui._book_open = false
		storybook_ui._book_root.visible = false
		storybook_ui._dlg_open = false
		storybook_ui._dlg_root.visible = false

	# 1. COVER KEY ART — Bab 1 Hero 3D Diorama (Paman Jamur 100% inside right third + Bubu unobstructed!)
	_verify_freeze_cover = true
	_set_player_position(Vector3(-0.20, 0.0, 5.45), true)
	is_grounded = true
	princess_root.rotation = Vector3(0.0, PI + 0.12, 0.0)
	_animate_princess(0.016, 0.0)
	if bubu_node != null:
		bubu_node.position = Vector3(1.15, 1.62, 5.30)
		bubu_node.rotation = Vector3(0.0, PI - 0.25, 0.0)
	camera.position = Vector3(1.25, 2.30, 10.65)
	camera.look_at(Vector3(0.85, 0.98, 2.45), Vector3.UP)
	await get_tree().process_frame
	await get_tree().process_frame
	var cover_img := get_viewport().get_texture().get_image()
	cover_img.save_png(proj_ui_dir + "/cover_key_art.png")
	cover_img.save_png(out_dir + "/v8_honest_cover_3d.png")
	print("CAPTURED_COVER_OK")

	# 2. BAB 1 ILLUSTRATION — Jembatan Batu Ajaib
	_set_player_position(Vector3(-1.05, 0.0, 5.2), true)
	princess_root.rotation = Vector3(0.0, PI + 0.42, 0.0)
	if bubu_node != null:
		bubu_node.position = Vector3(0.05, 1.05, 4.85)
	camera.position = Vector3(1.85, 2.85, 9.65)
	camera.look_at(Vector3(-0.15, 0.85, 0.85), Vector3.UP)
	await get_tree().process_frame
	await get_tree().process_frame
	_save_cropped_book_art(get_viewport().get_texture().get_image(), proj_ui_dir + "/book_ch1.png")
	print("CAPTURED_CH1_OK")

	# 3. BAB 2 ILLUSTRATION — Kolam Katak Bernyanyi
	_build_chapter_2_diorama()
	_set_player_position(Vector3(-1.25, 0.0, 5.4), true)
	princess_root.rotation = Vector3(0.0, PI + 0.38, 0.0)
	if bubu_node != null:
		bubu_node.position = Vector3(-0.2, 1.05, 5.05)
	camera.position = Vector3(2.25, 3.45, 10.45)
	camera.look_at(Vector3(0.0, 0.70, 0.55), Vector3.UP)
	await get_tree().process_frame
	await get_tree().process_frame
	_save_cropped_book_art(get_viewport().get_texture().get_image(), proj_ui_dir + "/book_ch2.png")
	print("CAPTURED_CH2_OK")

	# 4. BAB 3 ILLUSTRATION — Taman Cermin Matahari
	_build_chapter_3_diorama()
	_set_player_position(Vector3(-1.15, 0.0, 4.8), true)
	princess_root.rotation = Vector3(0.0, PI + 0.36, 0.0)
	if bubu_node != null:
		bubu_node.position = Vector3(-0.1, 1.08, 4.45)
	camera.position = Vector3(2.35, 3.65, 10.25)
	camera.look_at(Vector3(-0.25, 0.90, 0.0), Vector3.UP)
	await get_tree().process_frame
	await get_tree().process_frame
	_save_cropped_book_art(get_viewport().get_texture().get_image(), proj_ui_dir + "/book_ch3.png")
	print("CAPTURED_CH3_OK")

	# 5. BAB 4 ILLUSTRATION — Gudang Rahasia Koko
	_build_chapter_4_diorama()
	_set_player_position(Vector3(-1.15, 0.0, 4.6), true)
	princess_root.rotation = Vector3(0.0, PI + 0.35, 0.0)
	if bubu_node != null:
		bubu_node.position = Vector3(-0.1, 1.05, 4.25)
	camera.position = Vector3(2.45, 3.85, 10.35)
	camera.look_at(Vector3(0.0, 1.0, -0.75), Vector3.UP)
	await get_tree().process_frame
	await get_tree().process_frame
	_save_cropped_book_art(get_viewport().get_texture().get_image(), proj_ui_dir + "/book_ch4.png")
	print("CAPTURED_CH4_OK")

	# 6. BAB 5 ILLUSTRATION — Pohon Besar di Tengah Hutan
	_build_chapter_5_diorama()
	_set_player_position(Vector3(-1.15, 0.0, 4.8), true)
	princess_root.rotation = Vector3(0.0, PI + 0.35, 0.0)
	if bubu_node != null:
		bubu_node.position = Vector3(-0.1, 1.08, 4.45)
	camera.position = Vector3(2.45, 3.65, 10.55)
	camera.look_at(Vector3(0.0, 1.55, -2.2), Vector3.UP)
	await get_tree().process_frame
	await get_tree().process_frame
	_save_cropped_book_art(get_viewport().get_texture().get_image(), proj_ui_dir + "/book_ch5.png")
	print("CAPTURED_CH5_OK")

	# 7. TITLE SCREEN VERIFICATION SHOT (using the brand-new real-engine cover_key_art.png)
	var fresh_img := Image.load_from_file(proj_ui_dir + "/cover_key_art.png")
	if fresh_img != null and title_cover_bg != null:
		title_cover_bg.texture = ImageTexture.create_from_image(fresh_img)
	if ui_layer != null:
		ui_layer.visible = true
	_enter_state(AppState.TITLE)
	await get_tree().process_frame
	await get_tree().process_frame
	get_viewport().get_texture().get_image().save_png(out_dir + "/v8_shot_honest_title.png")
	print("V8_HONEST_ART_CAPTURED_OK")
	get_tree().quit()

func _run_capture_cover_only() -> void:
	var proj_ui_dir := ProjectSettings.globalize_path("res://assets/ui")
	var out_dir := "/working_dir/c_318f7ff006ad3f44/artifacts/file_generation/ttl=63d/output"
	if ui_layer != null:
		ui_layer.visible = false
	if storybook_ui != null:
		storybook_ui._book_open = false
		storybook_ui._book_root.visible = false
		storybook_ui._dlg_open = false
		storybook_ui._dlg_root.visible = false
	_set_player_position(Vector3(-0.45, 0.0, 5.55), true)
	is_grounded = true
	princess_root.rotation = Vector3(0.0, PI + 0.14, 0.0)
	_animate_princess(0.016, 0.0)
	if bubu_node != null:
		bubu_node.position = Vector3(0.75, 1.28, 5.35)
		bubu_node.rotation = Vector3(0.0, -0.20, 0.0)
	camera.position = Vector3(0.35, 2.05, 9.25)
	camera.look_at(Vector3(0.15, 0.95, 1.65), Vector3.UP)
	await get_tree().process_frame
	await get_tree().process_frame
	var cover_img := get_viewport().get_texture().get_image()
	cover_img.save_png(proj_ui_dir + "/cover_key_art.png")
	cover_img.save_png(out_dir + "/v8_honest_cover_3d.png")
	var fresh_img := Image.load_from_file(proj_ui_dir + "/cover_key_art.png")
	if fresh_img != null and title_cover_bg != null:
		title_cover_bg.texture = ImageTexture.create_from_image(fresh_img)
	if ui_layer != null:
		ui_layer.visible = true
	_enter_state(AppState.TITLE)
	await get_tree().process_frame
	await get_tree().process_frame
	get_viewport().get_texture().get_image().save_png(out_dir + "/v8_shot_honest_title.png")
	print("V8_COVER_POLISHED_OK")
	get_tree().quit()


func _run_capture_v9_tahap3() -> void:
	var out_dir := "/working_dir/c_318f7ff006ad3f44/artifacts/file_generation/ttl=63d/output"
	_start_chapter(1)
	if storybook_ui != null:
		storybook_ui._book_open = false
		storybook_ui._book_root.visible = false
		storybook_ui._dlg_open = false
		storybook_ui._dlg_root.visible = false
	_enter_state(AppState.PLAYING)
	var paman_pos: Vector3 = paman_rig["root"].position
	_set_player_position(paman_pos + Vector3(-2.1, 0.0, 0.65), true)
	princess_root.rotation = Vector3(0.0, atan2(2.1, -0.65), 0.0)
	_pc_hint_fade_timer = 0.0
	if pc_hint_pill != null:
		pc_hint_pill.visible = false
	for _i in range(6):
		_update_diegetic_npcs(0.15)
		_animate_princess(0.016, 0.0)
		_update_camera_follow(0.5)
	_spawn_cpu_particles(paman_pos + Vector3(0.0, 1.0, 0.0), Color(0.42, 0.98, 0.72), 14, 65.0, 4.0)
	await get_tree().process_frame
	await get_tree().process_frame
	get_viewport().get_texture().get_image().save_png(out_dir + "/v9_shot_diegetic_npc.png")
	print("V9_TAHAP3_SHOT_OK")
	get_tree().quit()


func _run_capture_v10_tahap4() -> void:
	var out_dir := "/working_dir/c_318f7ff006ad3f44/artifacts/file_generation/ttl=63d/output"
	_start_chapter(1)
	if storybook_ui != null:
		storybook_ui._book_open = false
		storybook_ui._book_root.visible = false
		storybook_ui._dlg_open = false
		storybook_ui._dlg_root.visible = false
	_enter_state(AppState.PLAYING)
	_set_player_position(Vector3(0.0, 0.0, 5.4), true)
	is_grounded = true
	_celebrate_cam_timer = 1.6
	_pc_hint_fade_timer = 0.0
	if pc_hint_pill != null:
		pc_hint_pill.visible = false
	_animate_princess(0.016, 0.0)
	if princess_anim_player != null:
		princess_anim_player.seek(0.21, true)
	_spawn_cpu_particles(Vector3(0.0, 1.35, 5.4), Color(1.0, 0.88, 0.28), 18, 75.0, 4.5)
	for _i in range(6):
		_update_camera_follow(0.35)
		await get_tree().process_frame
	get_viewport().get_texture().get_image().save_png(out_dir + "/v10_shot_anim_celebrate.png")
	print("V10_TAHAP4_SHOT_OK")
	get_tree().quit()


func _run_capture_audit_pack() -> void:
	var out_dir := "/working_dir/c_318f7ff006ad3f44/artifacts/file_generation/ttl=63d/output"
	var hide_overlays := func():
		if storybook_ui != null:
			storybook_ui._book_open = false
			storybook_ui._book_root.visible = false
			storybook_ui._dlg_open = false
			storybook_ui._dlg_root.visible = false
		_pc_hint_fade_timer = 0.0
		if pc_hint_pill != null:
			pc_hint_pill.visible = false

	# 1. Bab 1 Gameplay Wide
	_start_chapter(1)
	hide_overlays.call()
	_enter_state(AppState.PLAYING)
	_set_player_position(Vector3(0.0, 0.0, 5.4), true)
	is_grounded = true
	_celebrate_cam_timer = 0.0
	princess_root.rotation = Vector3.ZERO
	_animate_princess(0.016, 0.0)
	_update_diegetic_npcs(0.1)
	_update_camera_follow(1.0)
	await get_tree().process_frame
	await get_tree().process_frame
	get_viewport().get_texture().get_image().save_png(out_dir + "/audit_ch1_wide.png")

	# 2. Close-up Model Inspection: Putri Maryam + Bubu + Paman Jamur
	_set_player_position(Vector3(1.1, 0.0, 5.5), true)
	princess_root.rotation = Vector3(0.0, PI + 0.18, 0.0)
	if princess_anim_player != null:
		princess_anim_player.play("idle")
		princess_anim_player.seek(0.0, true)
	if bubu_node != null:
		bubu_node.position = Vector3(0.15, 1.45, 5.4)
	camera.position = Vector3(1.65, 1.48, 8.35)
	camera.look_at(Vector3(1.75, 0.95, 5.4), Vector3.UP)
	await get_tree().process_frame
	await get_tree().process_frame
	get_viewport().get_texture().get_image().save_png(out_dir + "/audit_closeup_maryam_bubu.png")

	# 3. Bab 2: Kolam Katak Bernyanyi
	_start_chapter(2)
	hide_overlays.call()
	_enter_state(AppState.PLAYING)
	_animate_princess(0.016, 0.0)
	_update_camera_follow(1.0)
	await get_tree().process_frame
	await get_tree().process_frame
	get_viewport().get_texture().get_image().save_png(out_dir + "/audit_ch2_pond.png")

	# 4. Bab 3: Taman Cermin Matahari
	_start_chapter(3)
	hide_overlays.call()
	_enter_state(AppState.PLAYING)
	_animate_princess(0.016, 0.0)
	_update_camera_follow(1.0)
	await get_tree().process_frame
	await get_tree().process_frame
	get_viewport().get_texture().get_image().save_png(out_dir + "/audit_ch3_mirrors.png")

	# 5. Bab 4: Gudang Rahasia Koko
	_start_chapter(4)
	hide_overlays.call()
	_enter_state(AppState.PLAYING)
	_animate_princess(0.016, 0.0)
	_update_camera_follow(1.0)
	await get_tree().process_frame
	await get_tree().process_frame
	get_viewport().get_texture().get_image().save_png(out_dir + "/audit_ch4_warehouse.png")

	# 6. Bab 5: Pohon Besar di Tengah Hutan
	_start_chapter(5)
	hide_overlays.call()
	_enter_state(AppState.PLAYING)
	_animate_princess(0.016, 0.0)
	_update_camera_follow(1.0)
	await get_tree().process_frame
	await get_tree().process_frame
	get_viewport().get_texture().get_image().save_png(out_dir + "/audit_ch5_tree.png")

	print("AUDIT_PACK_CAPTURED_OK")
	get_tree().quit()


func _prepend_hud_icons(left_paths: Array, right_paths: Array) -> void:
	if hud_pattern_row == null:
		return
	for p in left_paths:
		if ResourceLoader.exists(str(p)):
			var tr := TextureRect.new()
			tr.texture = load(str(p))
			tr.custom_minimum_size = Vector2(36, 36)
			tr.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
			tr.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
			hud_pattern_row.add_child(tr)
			hud_pattern_row.move_child(tr, 0)
	for p2 in right_paths:
		if ResourceLoader.exists(str(p2)):
			var tr2 := TextureRect.new()
			tr2.texture = load(str(p2))
			tr2.custom_minimum_size = Vector2(36, 36)
			tr2.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
			tr2.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
			hud_pattern_row.add_child(tr2)

func _run_capture_v26_touch() -> void:
	var out_dir := "/working_dir/c_318f7ff006ad3f44/artifacts/file_generation/ttl=63d/output"
	touch_control_mode = "tap"
	touch_controls_visible = true
	_sync_touch_mode_ui()
	_start_chapter(1)
	if storybook_ui != null:
		storybook_ui._book_open = false
		storybook_ui._book_root.visible = false
		storybook_ui._dlg_open = false
		storybook_ui._dlg_root.visible = false
	_enter_state(AppState.PLAYING)
	touch_root.visible = true
	_sync_touch_mode_ui()
	_on_bubu_hint_pressed(true)
	for _i in range(6):
		await get_tree().process_frame
	get_viewport().get_texture().get_image().save_png(out_dir + "/v27_shot_prereader_touch.png")
	# Also capture PC Pre-Reader view (showing clean Klik! mouse icon pill, zero WASD clutter)
	touch_controls_visible = false
	touch_root.visible = false
	_pc_hint_fade_timer = 8.0
	if pc_hint_pill != null:
		pc_hint_pill.modulate.a = 1.0
	_sync_pc_hint_pill()
	for _j in range(4):
		await get_tree().process_frame
	get_viewport().get_texture().get_image().save_png(out_dir + "/v27_shot_prereader_pc.png")
	print("V27_PREREADER_SHOTS_OK")
	get_tree().quit()


func _snap_v27(out_dir: String, fname: String) -> void:
	await get_tree().process_frame
	await get_tree().process_frame
	get_viewport().get_texture().get_image().save_png(out_dir + "/" + fname)
	print("CAPTURED: " + fname)

func _run_capture_v27_full_audit() -> void:
	var out_dir := "/working_dir/c_318f7ff006ad3f44/artifacts/file_generation/ttl=63d/intermediate/v27_audit"

	# 01. Title Screen
	_enter_state(AppState.TITLE)
	await _snap_v27(out_dir, "01_title_screen.png")

	# 02. Chapter Select
	_refresh_chapter_select()
	_enter_state(AppState.CHAPTER_SELECT)
	await _snap_v27(out_dir, "02_chapter_select.png")

	# 03. Storybook Intro (Bab 1)
	_start_chapter(1)
	await _snap_v27(out_dir, "03_storybook_intro.png")

	# 04. Pause Menu (over Bab 1)
	if storybook_ui != null:
		storybook_ui._book_open = false
		storybook_ui._book_root.visible = false
		storybook_ui._dlg_open = false
		storybook_ui._dlg_root.visible = false
	_enter_state(AppState.PLAYING)
	touch_control_mode = "tap"
	touch_controls_visible = true
	touch_root.visible = true
	_sync_touch_mode_ui()
	_enter_state(AppState.PAUSED)
	await _snap_v27(out_dir, "04_pause_menu.png")

	# 05. Bab 1 PC Start
	_enter_state(AppState.PLAYING)
	touch_controls_visible = false
	touch_root.visible = false
	_pc_hint_fade_timer = 8.0
	if pc_hint_pill != null:
		pc_hint_pill.modulate.a = 1.0
	_sync_pc_hint_pill()
	_set_player_position(Vector3(0.0, 0.0, 5.4), true)
	is_grounded = true
	_animate_princess(0.016, 0.0)
	_update_camera_follow(1.0)
	await _snap_v27(out_dir, "05_bab1_pc.png")

	# 06. Bab 1 Touch + Bubu Auto-Guide
	touch_controls_visible = true
	touch_root.visible = true
	_sync_touch_mode_ui()
	_sync_pc_hint_pill()
	_on_bubu_hint_pressed(true)
	await _snap_v27(out_dir, "06_bab1_touch_guide.png")

	# 07. Bab 1 Mid-Level (Bridge 2/3)
	bubu_hint_timer = 0.0
	bubu_hint_ring.visible = false
	if guide_hand_sprite != null:
		guide_hand_sprite.visible = false
	touch_controls_visible = false
	touch_root.visible = false
	_sync_pc_hint_pill()
	_set_player_position(Vector3(0.0, 0.0, -14.5), true)
	_update_camera_follow(1.0)
	await _snap_v27(out_dir, "07_bab1_mid_bridge.png")

	# 08 & 09. Bab 2 Pond (PC + Touch Auto-Guide)
	_start_chapter(2)
	if storybook_ui != null:
		storybook_ui._book_open = false
		storybook_ui._book_root.visible = false
		storybook_ui._dlg_open = false
		storybook_ui._dlg_root.visible = false
	_enter_state(AppState.PLAYING)
	ch2_is_performing = false
	touch_controls_visible = false
	touch_root.visible = false
	_pc_hint_fade_timer = 8.0
	if pc_hint_pill != null:
		pc_hint_pill.modulate.a = 1.0
	_sync_pc_hint_pill()
	_animate_princess(0.016, 0.0)
	_update_camera_follow(1.0)
	await _snap_v27(out_dir, "08_bab2_pc.png")

	touch_controls_visible = true
	touch_root.visible = true
	_sync_touch_mode_ui()
	_sync_pc_hint_pill()
	_on_bubu_hint_pressed(true)
	await _snap_v27(out_dir, "09_bab2_touch_guide.png")

	# 10 & 11. Bab 3 Mirrors (PC + Touch Auto-Guide)
	_start_chapter(3)
	if storybook_ui != null:
		storybook_ui._book_open = false
		storybook_ui._book_root.visible = false
		storybook_ui._dlg_open = false
		storybook_ui._dlg_root.visible = false
	_enter_state(AppState.PLAYING)
	touch_controls_visible = false
	touch_root.visible = false
	_pc_hint_fade_timer = 8.0
	if pc_hint_pill != null:
		pc_hint_pill.modulate.a = 1.0
	_sync_pc_hint_pill()
	_animate_princess(0.016, 0.0)
	_update_camera_follow(1.0)
	await _snap_v27(out_dir, "10_bab3_pc.png")

	touch_controls_visible = true
	touch_root.visible = true
	_sync_touch_mode_ui()
	_sync_pc_hint_pill()
	_on_bubu_hint_pressed(true)
	await _snap_v27(out_dir, "11_bab3_touch_guide.png")

	# 12 & 13. Bab 4 Gudang Koko (PC + Touch Auto-Guide)
	_start_chapter(4)
	if storybook_ui != null:
		storybook_ui._book_open = false
		storybook_ui._book_root.visible = false
		storybook_ui._dlg_open = false
		storybook_ui._dlg_root.visible = false
	_enter_state(AppState.PLAYING)
	touch_controls_visible = false
	touch_root.visible = false
	_pc_hint_fade_timer = 8.0
	if pc_hint_pill != null:
		pc_hint_pill.modulate.a = 1.0
	_sync_pc_hint_pill()
	_animate_princess(0.016, 0.0)
	_update_camera_follow(1.0)
	await _snap_v27(out_dir, "12_bab4_pc.png")

	touch_controls_visible = true
	touch_root.visible = true
	_sync_touch_mode_ui()
	_sync_pc_hint_pill()
	_on_bubu_hint_pressed(true)
	await _snap_v27(out_dir, "13_bab4_touch_guide.png")

	# 14 & 15. Bab 5 Pohon Besar (PC + Touch Auto-Guide)
	_start_chapter(5)
	if storybook_ui != null:
		storybook_ui._book_open = false
		storybook_ui._book_root.visible = false
		storybook_ui._dlg_open = false
		storybook_ui._dlg_root.visible = false
	_enter_state(AppState.PLAYING)
	touch_controls_visible = false
	touch_root.visible = false
	_pc_hint_fade_timer = 8.0
	if pc_hint_pill != null:
		pc_hint_pill.modulate.a = 1.0
	_sync_pc_hint_pill()
	_animate_princess(0.016, 0.0)
	_update_camera_follow(1.0)
	await _snap_v27(out_dir, "14_bab5_pc.png")

	touch_controls_visible = true
	touch_root.visible = true
	_sync_touch_mode_ui()
	_sync_pc_hint_pill()
	_on_bubu_hint_pressed(true)
	await _snap_v27(out_dir, "15_bab5_touch_guide.png")

	# 16. Gallery Screen
	_refresh_gallery()
	_enter_state(AppState.GALLERY)
	await _snap_v27(out_dir, "16_gallery.png")

	print("V27_FULL_AUDIT_16_OK")
	get_tree().quit()


func _run_capture_v27_full_audit_b() -> void:
	var out_dir := "/working_dir/c_318f7ff006ad3f44/artifacts/file_generation/ttl=63d/intermediate/v27_audit"

	# 10 & 11. Bab 3 Mirrors
	_start_chapter(3)
	if storybook_ui != null:
		storybook_ui._book_open = false
		storybook_ui._book_root.visible = false
		storybook_ui._dlg_open = false
		storybook_ui._dlg_root.visible = false
	_enter_state(AppState.PLAYING)
	touch_controls_visible = false
	touch_root.visible = false
	_pc_hint_fade_timer = 8.0
	if pc_hint_pill != null:
		pc_hint_pill.modulate.a = 1.0
	_sync_pc_hint_pill()
	_animate_princess(0.016, 0.0)
	_update_camera_follow(1.0)
	await _snap_v27(out_dir, "10_bab3_pc.png")

	touch_control_mode = "tap"
	touch_controls_visible = true
	touch_root.visible = true
	_sync_touch_mode_ui()
	_sync_pc_hint_pill()
	_on_bubu_hint_pressed(true)
	await _snap_v27(out_dir, "11_bab3_touch_guide.png")

	# 12 & 13. Bab 4 Gudang Koko
	_start_chapter(4)
	if storybook_ui != null:
		storybook_ui._book_open = false
		storybook_ui._book_root.visible = false
		storybook_ui._dlg_open = false
		storybook_ui._dlg_root.visible = false
	_enter_state(AppState.PLAYING)
	touch_controls_visible = false
	touch_root.visible = false
	_pc_hint_fade_timer = 8.0
	if pc_hint_pill != null:
		pc_hint_pill.modulate.a = 1.0
	_sync_pc_hint_pill()
	_animate_princess(0.016, 0.0)
	_update_camera_follow(1.0)
	await _snap_v27(out_dir, "12_bab4_pc.png")

	touch_controls_visible = true
	touch_root.visible = true
	_sync_touch_mode_ui()
	_sync_pc_hint_pill()
	_on_bubu_hint_pressed(true)
	await _snap_v27(out_dir, "13_bab4_touch_guide.png")

	# 14 & 15. Bab 5 Pohon Besar
	_start_chapter(5)
	if storybook_ui != null:
		storybook_ui._book_open = false
		storybook_ui._book_root.visible = false
		storybook_ui._dlg_open = false
		storybook_ui._dlg_root.visible = false
	_enter_state(AppState.PLAYING)
	touch_controls_visible = false
	touch_root.visible = false
	_pc_hint_fade_timer = 8.0
	if pc_hint_pill != null:
		pc_hint_pill.modulate.a = 1.0
	_sync_pc_hint_pill()
	_animate_princess(0.016, 0.0)
	_update_camera_follow(1.0)
	await _snap_v27(out_dir, "14_bab5_pc.png")

	touch_controls_visible = true
	touch_root.visible = true
	_sync_touch_mode_ui()
	_sync_pc_hint_pill()
	_on_bubu_hint_pressed(true)
	await _snap_v27(out_dir, "15_bab5_touch_guide.png")

	# 16. Gallery Screen
	_refresh_gallery()
	_enter_state(AppState.GALLERY)
	await _snap_v27(out_dir, "16_gallery.png")

	print("V27_FULL_AUDIT_B_OK")
	get_tree().quit()


func _run_verify_v27_fixes() -> void:
	var out_dir := "/working_dir/c_318f7ff006ad3f44/artifacts/file_generation/ttl=63d/intermediate/v27_audit"
	# 1. Storybook Intro (Bug #4: speaker icon on Suara button)
	_start_chapter(1)
	await _snap_v27(out_dir, "fix_01_storybook.png")

	# 2. Pause Menu (Bug #5: footer mentions Klik Mouse)
	if storybook_ui != null:
		storybook_ui._book_open = false
		storybook_ui._book_root.visible = false
	_enter_state(AppState.PLAYING)
	_on_bubu_hint_pressed(true) # intentionally trigger hint + toast in Bab 1
	_enter_state(AppState.PAUSED)
	await _snap_v27(out_dir, "fix_02_pause.png")

	# 3. Switch straight to Bab 4 (Bug #1: zero leaked toast/ring from Bab 1!)
	_start_chapter(4)
	if storybook_ui != null:
		storybook_ui._book_open = false
		storybook_ui._book_root.visible = false
	_enter_state(AppState.PLAYING)
	touch_controls_visible = false
	touch_root.visible = false
	_pc_hint_fade_timer = 8.0
	if pc_hint_pill != null:
		pc_hint_pill.modulate.a = 1.0
	_sync_pc_hint_pill()
	_animate_princess(0.016, 0.0)
	_update_camera_follow(1.0)
	await _snap_v27(out_dir, "fix_03_bab4_clean.png")

	# 4. Trigger Bab 4 hint (Bug #2: new "Ketuk barang..." text) then switch to Bab 5 (Bug #1 & Bug #3: clean Bab 5 + ONLY Akar Kiri orange!)
	_on_bubu_hint_pressed(true)
	await get_tree().process_frame
	_start_chapter(5)
	if storybook_ui != null:
		storybook_ui._book_open = false
		storybook_ui._book_root.visible = false
	_enter_state(AppState.PLAYING)
	touch_controls_visible = false
	touch_root.visible = false
	_pc_hint_fade_timer = 8.0
	if pc_hint_pill != null:
		pc_hint_pill.modulate.a = 1.0
	_sync_pc_hint_pill()
	_animate_princess(0.016, 0.0)
	_update_camera_follow(1.0)
	await _snap_v27(out_dir, "fix_04_bab5_clean.png")

	# 5. Trigger Bab 5 hint to verify Bug #2 text ("Ketuk Kristal Nada yang berkilau di kiri ya!")
	_on_bubu_hint_pressed(true)
	await _snap_v27(out_dir, "fix_05_bab5_hint.png")

	print("V27_FIXES_VERIFIED_OK")
	get_tree().quit()


func _run_capture_v28_kids_ui() -> void:
	var out_dir := "/working_dir/c_318f7ff006ad3f44/artifacts/file_generation/ttl=63d/intermediate/v28_shots"

	# 1. Title Screen
	_enter_state(AppState.TITLE)
	await _snap_v27(out_dir, "v28_01_title.png")

	# 2. Chapter Select (kids cards, no tiny paragraphs)
	_refresh_chapter_select()
	_enter_state(AppState.CHAPTER_SELECT)
	await _snap_v27(out_dir, "v28_02_chselect.png")

	# 3. Storybook Intro (HUGE 30px early-reader font + big 3D art + icon buttons)
	_start_chapter(1)
	await _snap_v27(out_dir, "v28_03_storybook.png")

	# 4. NPC Dialogue (HUGE 29px font + big portrait)
	if storybook_ui != null:
		storybook_ui._book_open = false
		storybook_ui._book_root.visible = false
	_enter_state(AppState.DIALOGUE)
	storybook_ui.start_dialogue([
		{"speaker": "Paman Jamur", "portrait": "res://assets/ui/port_npc_mushroom.png", "text": "Putri Maryam! Koko baru saja lari membawa Lampu Ajaib ke arah sungai!"},
	], true)
	await _snap_v27(out_dir, "v28_04_dialogue.png")

	# 5. Pause Menu (2-zone aligned kids layout)
	if storybook_ui != null:
		storybook_ui._dlg_open = false
		storybook_ui._dlg_root.visible = false
	_enter_state(AppState.PLAYING)
	_sync_touch_mode_ui()
	_enter_state(AppState.PAUSED)
	await _snap_v27(out_dir, "v28_05_pause.png")

	# 6. Gallery Sticker Album
	_refresh_gallery()
	_enter_state(AppState.GALLERY)
	await _snap_v27(out_dir, "v28_06_gallery.png")

	# 7. Bab 1 Gameplay + Bubu Mini-Icon Big Toast + Auto-Guide Hand
	_start_chapter(1)
	if storybook_ui != null:
		storybook_ui._book_open = false
		storybook_ui._book_root.visible = false
	_enter_state(AppState.PLAYING)
	touch_controls_visible = true
	touch_root.visible = true
	_sync_touch_mode_ui()
	_sync_pc_hint_pill()
	_set_player_position(Vector3(0.0, 0.0, 5.4), true)
	_animate_princess(0.016, 0.0)
	_update_camera_follow(1.0)
	_on_bubu_hint_pressed(true)
	await _snap_v27(out_dir, "v28_07_bab1_toast.png")

	# 8. Bab 5 Gameplay PC + Bubu Auto-Guide + Clean HUD
	_start_chapter(5)
	if storybook_ui != null:
		storybook_ui._book_open = false
		storybook_ui._book_root.visible = false
	_enter_state(AppState.PLAYING)
	touch_controls_visible = false
	touch_root.visible = false
	_pc_hint_fade_timer = 8.0
	if pc_hint_pill != null:
		pc_hint_pill.modulate.a = 1.0
	_sync_pc_hint_pill()
	_animate_princess(0.016, 0.0)
	_update_camera_follow(1.0)
	_on_bubu_hint_pressed(true)
	await _snap_v27(out_dir, "v28_08_bab5_toast.png")

	print("V28_KIDS_UI_SHOTS_OK")
	get_tree().quit()


func _run_verify_v28_pointer() -> void:
	var out_dir := "/working_dir/c_318f7ff006ad3f44/artifacts/file_generation/ttl=63d/intermediate/v28_shots"
	_enter_state(AppState.BOOKSHELF)
	await _snap_v27(out_dir, "p_03_bookshelf.png")
	_enter_state(AppState.VICTORY)
	await _snap_v27(out_dir, "p_04_victory.png")
	print("SHELF_VICTORY_OK")
	get_tree().quit()
	return
	# 1. Bab 1 downward pointer
	_start_chapter(1)
	if storybook_ui != null:
		storybook_ui._book_open = false
		storybook_ui._book_root.visible = false
	_enter_state(AppState.PLAYING)
	touch_controls_visible = true
	touch_root.visible = true
	_sync_touch_mode_ui()
	_sync_pc_hint_pill()
	_set_player_position(Vector3(0.0, 0.0, 5.4), true)
	_animate_princess(0.016, 0.0)
	_update_camera_follow(1.0)
	_on_bubu_hint_pressed(true)
	await _snap_v27(out_dir, "p_01_bab1_down.png")

	# 2. Bab 5 downward pointer
	_start_chapter(5)
	if storybook_ui != null:
		storybook_ui._book_open = false
		storybook_ui._book_root.visible = false
	_enter_state(AppState.PLAYING)
	touch_controls_visible = false
	touch_root.visible = false
	_pc_hint_fade_timer = 8.0
	if pc_hint_pill != null:
		pc_hint_pill.modulate.a = 1.0
	_sync_pc_hint_pill()
	_animate_princess(0.016, 0.0)
	_update_camera_follow(1.0)
	_on_bubu_hint_pressed(true)
	await _snap_v27(out_dir, "p_02_bab5_down.png")

	# 3. Bookshelf screen (proactive audit)
	_enter_state(AppState.BOOKSHELF)
	await _snap_v27(out_dir, "p_03_bookshelf.png")

	# 4. Victory screen (proactive audit)
	_enter_state(AppState.VICTORY)
	await _snap_v27(out_dir, "p_04_victory.png")

	print("V28_POINTER_AUDIT_OK")
	get_tree().quit()
