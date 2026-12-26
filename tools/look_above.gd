extends SceneTree
## Heroes from the camera of a match, enlarged: what of the face is left under hats, roofs and umbrellas?
## tools/screen.sh godot --path . --resolution 1600x900 -s tools/look_above.gd -- shot=/file.png [keys=a,b,c] [turn=-40: which way they look, 0 = right, -90 = towards us] [pitch=56: 0 = from the side] [chin=0: heads as in the drawings] [set=beckoning,listening: what the match says about them]
func _initialize() -> void:
	var o := {"shot": "", "keys": "eusebio,zoraida,pelejo,shapi,bufeo,aurelia,lorita,casimiro,bea,kapi,signal,dieudonne,merveille,tonton,ngubu", "turn": "-40", "pitch": "56", "chin": "1", "set": ""}
	for a in OS.get_cmdline_user_args():
		var kv := a.split("=", true, 1)
		o[kv[0]] = kv[1]
	seed(1)          # two pictures of the same moment
	await process_frame
	var pitch := float(o.pitch)
	var keys: PackedStringArray = o.keys.split(",")
	var cols := mini(5, keys.size())
	@warning_ignore("integer_division")
	var rows := (keys.size() + cols - 1) / cols
	var w := Node3D.new()
	root.add_child(w)
	Scenery.light(w, 1)
	var cam := Camera3D.new()
	w.add_child(cam)
	cam.projection = Camera3D.PROJECTION_ORTHOGONAL
	var step := 2.7
	cam.size = maxf(rows * 2.75, cols * step * root.size.y / root.size.x)
	cam.rotation_degrees.x = -pitch
	cam.position = Vector3(0, 0.9, 0) + cam.basis.z * 30.0
	for i in keys.size():
		var m := Rig.make(keys[i], false)
		w.add_child(m)
		@warning_ignore("integer_division")
		m.position = Vector3((i % cols - (cols - 1) * 0.5) * step, 0, (i / cols - (rows - 1) * 0.5) * 2.75 / sin(deg_to_rad(maxf(pitch, 20.0))))
		m.rotation_degrees.y = float(o.turn)
		m.from_above = o.chin == "1"          # as in a match
		for flag: String in o.set.split(",", false):
			m.set(flag, true)
		for k in 40:
			m.animate(0.03)
	var fl := MeshInstance3D.new()
	var pm := PlaneMesh.new()
	pm.size = Vector2(60, 60)
	fl.mesh = pm
	var sm := StandardMaterial3D.new()
	sm.albedo_color = Color(0.42, 0.39, 0.37)
	fl.material_override = sm
	w.add_child(fl)
	for i in 6:
		await process_frame
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png(o.shot)
	quit()
