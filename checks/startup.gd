extends SceneTree

func _initialize():
	call_deferred("verify")

func verify():
	if !"--verify" in OS.get_cmdline_user_args():
		quit(2)
		return
	var game=load("res://main.tscn").instantiate()
	root.add_child(game)
	await process_frame
	var ok=ProjectSettings.get_setting("application/boot_splash/show_image")==false
	print("Splash hidden: ",ok)
	for i in 3:
		var expected=Window.MODE_WINDOWED if i==1 else Window.MODE_FULLSCREEN
		await create_timer(0.3).timeout
		print("Window mode: ",root.mode," expected: ",expected)
		ok=ok and root.mode==expected
		if i==2: break
		game.keypress(KEY_F11)
	quit(0 if ok else 1)
