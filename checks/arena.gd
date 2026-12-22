extends SceneTree
# Run with --path game --script ../checks/arena.gd -- --verify
var g
var a
var failed=false
var output
var clips={}

func _initialize():
	call_deferred("run")

func check(ok,what):
	if !ok:
		printerr("FAIL: ",what)
		failed=true

func shot(id):
	if DisplayServer.get_name()=="headless": return
	g.queue_redraw()
	if g.arena: g.arena.queue_redraw()
	await process_frame
	await RenderingServer.frame_post_draw
	check(root.get_texture().get_image().save_png(output+"/arena_"+id+".png")==OK,id)

func note_clip(id,_volume,_pitch):
	if !clips.has(id):
		var audio=load("res://audio/"+id+".wav")
		check(audio!=null and audio.get_length()>0,"Sound "+id)
		clips[id]=true

func run():
	if !"--verify" in OS.get_cmdline_user_args():
		quit(2)
		return
	output=ProjectSettings.globalize_path("res://").path_join("../checks")
	g=load("res://main.tscn").instantiate()
	root.add_child(g)
	await process_frame
	g.save_file="user://verify-ride.json"
	g.arena_profile="user://verify-breakwater.cfg"
	check(!g.menu_items().has("Headcrab Frenzy"),"Locked before ending")
	g.enter_arena()
	check(!g.arena,"No early entry")
	g.begin()
	g.mode="play"
	g.travel("ride",347,144)
	g.flags.board=true
	g.flags.finished=false
	g.checkpoint()
	if FileAccess.file_exists(g.arena_profile): DirAccess.remove_absolute(ProjectSettings.globalize_path(g.arena_profile))
	g.load_arena_profile()
	check(!g.arena_unlocked,"Boarding alone is not completion")
	g.keypress(KEY_E)
	check(g.mode=="end" and g.arena_unlocked,"Final window unlock")
	g.final_time=25
	await shot("unlock")
	g.keypress(KEY_ENTER)
	g.arena_unlocked=false
	g.load_arena_profile()
	check(g.arena_unlocked,"Unlock survives reload")
	g.menu_idx=g.menu_items().find("Headcrab Frenzy")
	await shot("menu")
	var saved=FileAccess.get_file_as_string(g.save_file)
	g.keypress(KEY_ENTER)
	a=g.arena
	if !a:
		quit(1)
		return
	a.rng.seed=12344
	a.sound.connect(note_clip)
	await shot("ready")
	a.advance(0.9,Vector2.ZERO,false,false)
	check(a.wave==0 and a.mobs.is_empty(),"Countdown")
	await shot("set")
	a.advance(0.8,Vector2.ZERO,false,false)
	check(a.wave==1 and a.state=="fight","Automatic start")
	await shot("go")
	a.advance(1.45,Vector2.ZERO,false,false)
	check(a.music.playing and a.track==0,"Song 16 on first run")
	await shot("first")
	g.keypress(KEY_ESCAPE)
	var frozen=a.t
	a.advance(0.7,Vector2.RIGHT,true,true)
	check(a.t==frozen and a.paused and a.music.stream_paused,"Pause")
	await shot("pause")
	g.keypress(KEY_ESCAPE)
	var e=InputEventMouseButton.new()
	e.position=Vector2(350,131)
	e.button_index=MOUSE_BUTTON_LEFT
	e.pressed=true
	g._input(e)
	a.advance(0.04,Vector2.ZERO,false,false)
	check(a.mag[1]==11 and a.mouse_aim,"Mouse click fires")
	await shot("pistol")
	g.keypress(KEY_R)
	check(a.reload_left>0,"Manual reload")
	a.advance(1.1,Vector2.ZERO,false,false)
	check(a.mag[1]==12,"Pistol full")
	g.keypress(KEY_3)
	a.advance(0.2,Vector2.ZERO,false,false)
	g.keypress(KEY_SPACE)
	a.advance(0.04,Vector2.ZERO,false,false)
	check(a.mag[2]==5 and !a.mouse_aim,"Space fire")
	await shot("shotgun")
	a.advance(0.8,Vector2.ZERO,false,false)
	g.keypress(KEY_R)
	a.advance(0.49,Vector2.ZERO,false,false)
	check(a.mag[2]==6 and a.spare[2]==11,"Shell inserted")
	g.keypress(KEY_4)
	a.advance(0.6,Vector2.ZERO,false,true)
	await shot("smg")
	g.keypress(KEY_1)
	a.advance(0.3,Vector2.ZERO,false,true)
	await shot("bar")
	a.advance(55,Vector2.ZERO,false,false)
	check(a.state=="dead","Defeat")
	await shot("dead")
	g.keypress(KEY_ENTER)
	check(a.state=="ready","Retry countdown")
	a.advance(1.7,Vector2.ZERO,false,false)
	check(a.life==100 and a.wave==1 and a.kills==0,"Retry")
	check(a.music.playing and a.track==1,"Alternate music on retry")
	a.music.finished.emit()
	check(a.track==0 and a.music.playing,"Playlist wraps")
	var seen={}
	for i in 2000:
		if a.state=="dead" or a.wave>=7: break
		if a.state=="break":
			if !seen.has("clear"): await shot("clear")
			seen.clear=true
			a.advance(3.0,Vector2.ZERO,false,false)
			g.keypress(KEY_ENTER)
		var d=Vector2(cos(i*0.097),sin(i*0.19))
		var slot=1 if a.wave<3 else (3 if a.wave%2==1 else 2)
		if a.mag[slot]+a.spare[slot]==0 and slot>1: slot=1
		a.equip(slot)
		a.advance(0.1,d,true,true)
		if a.wave==5 and i%7==0 and !seen.has("heavy"):
			for m in a.mobs:
				if m.kind==a.BRUTE and m.phase!=a.ARRIVE:
					seen.heavy=true
					await shot("heavy")
		if a.mobs.size()>=4 and !seen.has("swarm"):
			seen.swarm=true
			await shot("swarm")
		if a.pools and !seen.has("venom"):
			seen.venom=true
			await shot("venom")
	print("Survival: wave ",a.wave," | ",a.kills," kills | ",a.score," score | ",a.life," HP")
	check(a.wave>=4 and a.score>0 and seen.has("clear"),"Wave progression")
	if a.state=="dead": g.keypress(KEY_ESCAPE)
	else:
		g.keypress(KEY_ESCAPE)
		g.keypress(KEY_Q)
	check(g.mode=="menu" and !g.arena,"Back to menu")
	g.load_arena_profile()
	check(g.arena_records[0]>=4 and g.arena_records[1]>0,"Persistent records")
	check(FileAccess.get_file_as_string(g.save_file)==saved,"Campaign untouched")
	g.menu_idx=0
	g.keypress(KEY_ENTER)
	check(g.area=="ride" and g.mode=="play","Continue still works")
	g.begin()
	check(g.arena_unlocked,"New game keeps arena")
	var real="user://terminus.json"
	if FileAccess.file_exists(real):
		var old=JSON.parse_string(FileAccess.get_file_as_string(real))
		if old is Dictionary and old.get("area")=="ride" and !old.flags.has("finished") and absf(old.x-347)<10:
			DirAccess.remove_absolute(ProjectSettings.globalize_path(g.arena_profile))
			g.save_file=real
			g.arena_unlocked=false
			g.load_arena_profile()
			check(g.arena_unlocked,"Older final checkpoint recognized")
			print("Existing window checkpoint unlocked: ",g.arena_unlocked)
			g.save_file="user://verify-ride.json"
	for f in [g.save_file,g.arena_profile]:
		DirAccess.remove_absolute(ProjectSettings.globalize_path(f))
	print("ARENA: ","FAILED" if failed else "PASS"," / ",clips.size()," clips")
	quit(1 if failed else 0)
