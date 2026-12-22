extends SceneTree
# Controlled fifth-wave replay. No campaign or personal records are touched.
var game
var a


func _initialize():
	call_deferred("start")

func start():
	if !"--verify" in OS.get_cmdline_user_args():
		quit(2)
		return
	game=load("res://main.tscn").instantiate()
	root.add_child(game)
	game.set_process(false)
	game.set_process_input(false)
	game.setup_audio()
	game.arena_profile="user://arena-movie.cfg"
	game.test_mode=false
	game.arena_unlocked=true
	game.enter_arena()
	a=game.arena
	a.rng.seed=40123
	game.keypress(KEY_3)
	for i in 630:
		if i==54:
			a.wave=4
			a.begin_wave()
		if i==185: game.keypress(KEY_4)
		if i==304: game.keypress(KEY_1)
		if i==369: game.keypress(KEY_2)
		if i==447: game.keypress(KEY_3)
		if i==494: game.keypress(KEY_4)
		if a.paused: game.keypress(KEY_ESCAPE)
		if a.state=="break" and a.timer<2.8: game.keypress(KEY_ENTER)
		var d=Vector2(cos((i-60)*0.024),sin((i-90)*0.043))
		var dt=1.0/30
		a.advance(dt,d,i>130,i>85)
		game.mix_beds(dt)
		if i%45==0: print(i," ",a.music.get_playback_position()," ",a.music.volume_db," ",a.state," wave ",a.wave," HP ",a.life," kills ",a.kills)
		if a.state=="dead" and a.timer<=0: break
		await process_frame
	a.music.stop()
	game.test_mode=true
	for child in game.get_children():
		if child is AudioStreamPlayer: child.stop()
	await create_timer(0.2).timeout
	if FileAccess.file_exists(game.arena_profile):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(game.arena_profile))
	game.queue_free()
	await process_frame
	quit()
