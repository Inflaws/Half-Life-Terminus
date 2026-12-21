extends SceneTree
# Accelerated visual sweep. Run with a real renderer, --audio-driver Dummy and -- --verify.
var game
var frames=0

func _initialize():
	call_deferred("run")

func frame(dt):
	# Background window focus changes must not stop the scripted run.
	if game.mode=="pause": game.keypress(KEY_ESCAPE)
	game.t+=dt
	game.mix_beds(dt)
	game.queue_redraw()
	await RenderingServer.frame_post_draw
	frames+=1

func press(code,down):
	var key=InputEventKey.new()
	key.keycode=code
	key.physical_keycode=code
	key.pressed=down
	Input.parse_input_event(key)
	Input.flush_buffered_events()

func run():
	if !"--verify" in OS.get_cmdline_user_args() or DisplayServer.get_name()=="headless":
		quit(2)
		return
	game=load("res://main.tscn").instantiate()
	root.add_child(game)
	await process_frame
	game.set_process(false)
	game.set_process_input(false)
	game.setup_audio()
	game.save_file="user://motion-test.json"
	game.test_mode=false
	if FileAccess.file_exists(game.legacy_save) and !FileAccess.file_exists(game.save_file):
		game.resume_save()
		await frame(0.1)
		print("Legacy import: ",game.area," ",game.mode)
	# Load the previous build's depot checkpoint read-only. All writes still go to motion-test.
	var current="user://terminus.json"
	if FileAccess.file_exists(current):
		var raw=FileAccess.get_file_as_string(current)
		var data=JSON.parse_string(raw)
		if data is Dictionary and data.get("area")=="yard" and data.flags.has("hatch"):
			var copy=FileAccess.open(game.save_file,FileAccess.WRITE)
			copy.store_string(raw)
			copy.close()
			game.resume_save()
			if game.nearby() and game.nearby()[0]=="hatch":
				game.keypress(KEY_E)
				for i in 22:
					game.tick(0.1,Vector2.DOWN)
					await frame(0.1)
				print("Open hatch checkpoint leads to ",game.area)
				if game.area!="conduit":
					quit(1)
					return
	game.travel("street",200,140)
	game.mode="play"
	press(KEY_D,true)
	var success=true
	for fast in [false,true,false]:
		press(KEY_SHIFT,fast)
		var start=game.pos.x
		for i in 12: game._process(1.0/60)
		var speed=(game.pos.x-start)*5.0
		print("Shift ",fast,", measured speed: ",speed)
		if absf(speed-(120.0 if fast else 72.0))>0.1: success=false
	press(KEY_D,false)
	if !game.beds.city.playing: success=false
	game.begin()
	for i in 342:
		if game.mode=="intro": game.intro_tick(0.1)
		await frame(0.1)
	for i in 150:
		game.tick(1.0/60,Vector2.ZERO)
		await frame(1.0/60)
	game.travel("street",780,150)
	game.flags.clerk=true
	game.take_action()
	for i in 48:
		game.tick(1.0/60,Vector2.RIGHT)
		await frame(1.0/60)
	game.travel("street",1080,180)
	for move in [[20,Vector2.DOWN],[40,Vector2.RIGHT],[22,Vector2.UP]]:
		for i in move[0]:
			game.tick(0.1,move[1])
			await frame(0.1)
	game.travel("yard",730,128)
	for i in 80:
		game.tick(0.1,Vector2.RIGHT)
		await frame(0.1)
	game.travel("flat",500,135)
	game.take_action()
	for i in 68:
		game.tick(0.1,Vector2.ZERO)
		await frame(0.1)
	if !await journey(): success=false
	game.test_mode=true
	if FileAccess.file_exists(game.save_file):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(game.save_file))
	for child in game.get_children():
		if child is AudioStreamPlayer: child.stop()
	await create_timer(0.2).timeout
	game.queue_free()
	await process_frame
	print("Visual sweep finished, frames: ",frames)
	quit(0 if success else 1)


func render_for(n,dir=Vector2.ZERO):
	for i in n:
		if game.mode=="play": game.tick(0.1,dir,true)
		if game.mode=="end": game.final_time+=0.1
		await frame(0.1)

func journey():
	game.travel("conduit",120,128)
	await render_for(26,Vector2.RIGHT)
	await render_for(14,Vector2.DOWN)
	await render_for(35,Vector2.RIGHT)
	game.travel("pumps",110,140)
	await render_for(28,Vector2.RIGHT)
	game.keypress(KEY_E)
	await render_for(110)
	if game.pa_clip!="dispatch" or !game.blackout(): return false
	game.keypress(KEY_TAB)
	await render_for(3)
	if !game.pa.stream_paused: return false
	game.keypress(KEY_TAB)
	await render_for(37)
	if game.beds.pump.playing or !game.danger(): return false
	game.held_attack=true
	for i in 6:
		await render_for(25,Vector2.LEFT if i%2==0 else Vector2.RIGHT)
	await render_for(14,Vector2.RIGHT)
	if !game.done("bypass") or game.mode!="play": return false
	game.checkpoint()
	game.resume_save()
	if !game.danger() or !game.done("bypass"): return false
	game.keypress(KEY_E)
	if game.area!="sluice": return false
	await render_for(18,Vector2.LEFT)
	await render_for(14,Vector2.DOWN)
	await render_for(28,Vector2.LEFT)
	game.keypress(KEY_E)
	await render_for(66)
	if !game.done("drained"): return false
	await render_for(17,Vector2.RIGHT)
	game.keypress(KEY_E)
	await render_for(22,Vector2.LEFT)
	game.keypress(KEY_E)
	await render_for(13)
	if game.pa_clip!="evac": return false
	game.keypress(KEY_E)
	await render_for(19)
	if game.pa_clip!="" or game.lines.is_empty() or !game.lines[0][1].begins_with("This is Kate"): return false
	await render_for(40)
	if game.pa_clip!="" or game.lines.is_empty() or !game.lines[0][1].begins_with("Forget the list"): return false
	await render_for(44)
	if game.pa_clip!="cancel": return false
	await render_for(29,Vector2.RIGHT)
	await render_for(14,Vector2.DOWN)
	if game.pa_clip!="" or game.lines.is_empty() or game.lines[0][0]!="Kate  /  Radio": return false
	await render_for(25,Vector2.RIGHT)
	await render_for(14,Vector2.UP)
	await render_for(89,Vector2.RIGHT)
	game.keypress(KEY_E)
	if game.area!="south": return false
	await render_for(37,Vector2.RIGHT)
	game.keypress(KEY_E)
	await render_for(54)
	await render_for(8,Vector2.LEFT)
	game.keypress(KEY_E)
	if game.area!="ride": return false
	await render_for(21,Vector2.LEFT)
	game.keypress(KEY_E)
	await render_for(97)
	if game.beds.wheels.playing or !game.beds.field.playing: return false
	if !game.cue_player.playing or game.cue_id!="HL2_song32.mp3": return false
	if game.cue_player.stream.loop or game.cue_player.stream.get_length()<42: return false
	await render_for(146)
	if game.mode!="end" or game.beds.field.playing or game.beds.pulse.playing: return false
	print("Final shot: ",game.mode)
	game.keypress(KEY_ENTER)
	await render_for(14)
	return game.mode=="menu" and !game.cue_player.playing

