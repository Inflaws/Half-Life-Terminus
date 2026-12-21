extends SceneTree
# Run with --path game --script ../checks/route.gd -- --verify
var game
var failed=false
var output
var elapsed=0.0
var sprint=false
func _initialize():
	call_deferred("run")

func check(ok,what):
	if !ok:
		printerr("FAIL: ",what)
		failed=true

func shot(id):
	if DisplayServer.get_name()=="headless": return
	game.queue_redraw()
	await process_frame
	await RenderingServer.frame_post_draw
	var img=root.get_texture().get_image()
	check(img.save_png(output+"/"+id+".png")==OK,"Save "+id)

func advance(n,dir=Vector2.ZERO):
	for i in roundi(n*30):
		if game.mode!="play": break
		elapsed+=1.0/30
		game.t+=1.0/30
		game.tick(1.0/30,dir,sprint)

func walk_to(x):
	var duration=absf(x-game.pos.x)/game.move_speed(sprint)
	advance(duration,Vector2(sign(x-game.pos.x),0))
	game.walking=0

func street_detour(pictures=false):
	walk_to(1160)
	check(game.pos.x<=1100 and game.pos.x>1100-game.move_speed(sprint)/30-0.01,"Raised span blocks walking straight through")
	if pictures:
		await shot("detour")
		game.keypress(KEY_TAB)
		await shot("route_hint")
		game.keypress(KEY_TAB)
	advance(150/game.move_speed(sprint),Vector2.DOWN)
	if pictures: await shot("quay")
	walk_to(1161)
	if pictures: await shot("scan")
	walk_to(1201)
	if pictures: await shot("bridge")
	walk_to(1360)
	advance(162/game.move_speed(sprint),Vector2.UP)
	check(game.pos.y<=185,"Climb to Mill Street")

func depot_detour(pictures=false):
	walk_to(958)
	check(game.pos.x<=850 and game.pos.x>850-game.move_speed(sprint)/30-0.01,"Open pit blocks lower path")
	if pictures: await shot("repair")
	if pictures:
		advance(0.55)
		await shot("weld")
	advance(0.6,Vector2.UP)
	walk_to(1040)
	check(game.pos.x>1010,"Pass repair pit on walkway")

func use_spot(id):
	var spot=game.nearby()
	check(spot.size()>0 and spot[0]==id,"Expected "+id+" near "+str(game.pos)+", got "+str(spot))
	game.keypress(KEY_E)

func vertical(y):
	advance(absf(y-game.pos.y)/game.move_speed(sprint),Vector2(0,sign(y-game.pos.y)))
	game.walking=0

func finish_route(pics):
	check(game.area=="conduit" and game.mode=="play","Continued from the old stairs")
	if pics: await shot("inlet")
	walk_to(433)
	vertical(215)
	if pics: await shot("flight")
	vertical(307)
	walk_to(621)
	if pics: await shot("bunks")
	walk_to(874)
	use_spot("intake")
	walk_to(238)
	if pics: await shot("hive")
	walk_to(438)
	if pics: await shot("before_cut")
	use_spot("terry")
	advance(6)
	if pics: await shot("terry")
	advance(4.7)
	check(game.blackout() and game.drain_level()==0,"Power cuts before water")
	if pics: await shot("power")
	advance(3)
	if pics: await shot("warning")
	advance(1.7)
	check(game.danger(),"Swarm active")
	if pics: await shot("crowbar")
	if pics:
		advance(19)
		check(game.mode=="retry","Idle player overwhelmed")
		await shot("retry")
		game.keypress(KEY_ENTER)
		advance(3)
		check(game.health==5 and game.danger(),"Restart in hall")
	var usual_speed=sprint
	sprint=true
	game.held_attack=pics
	for index in 6:
		walk_to(194 if index%2==0 else 597)
		if pics and index==0: await shot("swarm")
		if pics and index==1:
			game.keypress(KEY_TAB)
			await shot("fight_notes")
			game.keypress(KEY_TAB)
		if game.mode=="retry": break
	print("Survival: ",game.health," hp, phase ",game.clock_at("failure")," insects ",game.swarm.size())
	check(game.mode=="play" and game.done("bypass"),"Escape with no kill requirement")
	if failed: return
	game.held_attack=false
	walk_to(609)
	if pics: await shot("escape")
	use_spot("escape")
	check(game.area=="sluice" and game.swarm.is_empty(),"Swarm contained")
	sprint=usual_speed
	advance(0.8)
	if pics: await shot("sluice")
	walk_to(513)
	vertical(309)
	walk_to(172)
	if pics: await shot("wheel")
	use_spot("valve")
	advance(2.4)
	if pics: await shot("drain")
	game.checkpoint()
	game.resume_save()
	advance(4)
	check(game.done("drained") and game.blackout() and game.drain_level()==0,"Drained without restarting pump")
	walk_to(374)
	use_spot("ladder")
	walk_to(240)
	if pics: await shot("dry")
	walk_to(140)
	use_spot("surface")
	advance(0.8)
	if pics:
		await shot("station")
		walk_to(181)
		use_spot("driver_kate")
		await shot("tram_ready")
	walk_to(728)
	use_spot("radio")
	check(game.done("air") and game.done("driver_kate")==pics,"Radio before or after Kate")
	advance(3.2)
	if pics: await shot("call")
	advance(7.1)
	check(game.done("cancelled"),"South crossing objective")
	game.checkpoint()
	game.resume_save()
	check(game.chapter_no()=="05","Reload after radio")
	if pics:
		advance(2.9)
		await shot("on_tracks")
	walk_to(1142)
	if pics:
		await shot("bridge_return")
		walk_to(1360)
		vertical(300)
		walk_to(1210)
		use_spot("guard")
		await shot("passage_return")
		walk_to(1360)
		vertical(143)
	if pics:
		walk_to(1630)
		await shot("rails_before")
		walk_to(1638)
		await shot("rails_after")
	walk_to(2430)
	use_spot("link")
	walk_to(519)
	if pics: await shot("locked_gate")
	use_spot("south_gate")
	advance(1.2)
	if pics: await shot("opening_gate")
	game.checkpoint()
	game.resume_save()
	advance(8)
	walk_to(423)
	check(game.area=="south" and game.mode=="play","Tram waits for player")
	if pics: await shot("boarding")
	use_spot("board")
	check(game.area=="ride","Voluntary boarding")
	walk_to(347)
	if pics: await shot("ride")
	use_spot("glass")
	for cue in game.RETURN_LINES:
		for row in cue[2].split("\n"): check(game.tw(row,1,2)<374,"Ending caption fits")
	game.final_time=6.0
	game.keypress(KEY_ENTER)
	if pics:
		for frame in [[2,"last_glass"],[7,"ending"],[12,"stasis"],[17,"return"],[20,"shut"],[22,"again"],[24,"end"]]:
			game.final_time=frame[0]
			await shot(frame[1])
	check(game.mode=="end","Ending reached")

func run():
	if !"--verify" in OS.get_cmdline_user_args():
		quit(2)
		return
	output=ProjectSettings.globalize_path("res://").path_join("../checks")
	game=load("res://main.tscn").instantiate()
	root.add_child(game)
	await process_frame
	for id in ["rain","room","wheels","street","pump","motor","field","pulse","water","city","vault","torrent"]:
		check(load("res://audio/"+id+".wav").loop_mode==AudioStreamWAV.LOOP_FORWARD,"Loop "+id)
	await shot("title")
	if FileAccess.file_exists(game.legacy_save):
		print("Legacy checkpoint available")
	game.has_save=true
	game.menu_idx=1
	await shot("first_launch")
	game.has_save=false
	game.menu_idx=0
	game.keypress(KEY_ENTER)
	game.intro_tick(4)
	for key in [KEY_ENTER,KEY_KP_ENTER,KEY_SPACE,KEY_E,KEY_W,KEY_SHIFT,KEY_TAB]:
		game.keypress(key)
		check(game.mode=="intro","Only Escape skips the intro")
	await shot("intro")
	game.intro_tick(8)
	await shot("ghost")
	game.intro_tick(12)
	await shot("record")
	game.intro_tick(6.6)
	await shot("echo")
	check(game.mode=="intro","Long intro")
	game.intro_tick(3.5)
	check(game.mode=="play","Automatic transition")
	advance(1)
	await shot("arrival")
	advance(6)
	check(game.lines.is_empty() and !game.done("passenger"),"No automatic conversation")
	await shot("tram")
	walk_to(261)
	check(game.lines.is_empty(),"No proximity trigger")
	await shot("passenger")
	use_spot("passenger")
	check(game.lines.size()==3 and game.done("passenger"),"Passenger conversation on use")
	advance(3.3)
	await shot("conversation")
	walk_to(553)
	use_spot("exit")
	check(game.area=="tram","Exit before stop")
	advance(9)
	await shot("stop")
	use_spot("exit")
	advance(1)
	await shot("platform")
	walk_to(392)
	use_spot("clerk")
	advance(0.5)
	await shot("stamp")
	walk_to(793)
	var anchor=game.label_y(game.prompt)
	advance(0.25,Vector2.DOWN)
	check(game.label_y(game.prompt)==anchor,"Label pinned to Kate")
	advance(0.25,Vector2.UP)
	use_spot("kate")
	advance(0.33)
	await shot("transfer")
	advance(0.67)
	check(game.handoff<0,"Key no longer drawn")
	await shot("kate")
	game.keypress(KEY_TAB)
	await shot("journal")
	game.keypress(KEY_ESCAPE)
	game.keypress(KEY_ESCAPE)
	game.keypress(KEY_Q)
	game.keypress(KEY_ENTER)
	check(game.done("kate") and game.area=="street" and game.lines.size()==3,"Resume after key pickup")
	await street_detour(true)
	walk_to(1850)
	await shot("house")
	use_spot("home")
	advance(1)
	await shot("apartment")
	walk_to(507)
	use_spot("plan")
	advance(1)
	await shot("plan")
	advance(1.33)
	await shot("spotlight")
	check(game.ready_for_yard() and !game.done("list"),"Survey alone unlocks the route")
	walk_to(61)
	use_spot("leave")
	check(game.lines.is_empty() and "Tram yard" in game.objective(),"No registry detour")
	game.checkpoint()
	game.resume_save()
	check(game.ready_for_yard() and !game.done("list"),"Reload without registry")
	game.keypress(KEY_TAB)
	await shot("notes")
	game.keypress(KEY_TAB)
	walk_to(2430)
	use_spot("arch")
	check(game.area=="yard" and !game.done("list"),"Entered yard without board")
	walk_to(562)
	check(game.gate_open>0.8,"Gate demo")
	await shot("crossing")
	await depot_detour(true)
	walk_to(1346)
	await shot("mark")
	walk_to(1394)
	use_spot("hatch")
	advance(0.7)
	check(game.done("hatch") and game.area=="yard","Open hatch before stairs")
	await shot("door")
	use_spot("hatch")
	advance(1,Vector2.DOWN)
	await shot("stairs")
	advance(1.5,Vector2.DOWN)
	await finish_route(true)
	if failed:
		quit(1)
		return
	print("Direct route, seconds: ",elapsed)
	game.keypress(KEY_ENTER)
	game.keypress(KEY_ENTER)
	check(game.area=="ride" and game.done("board"),"Continue inside last tram")
	game.begin()
	sprint=true
	game.keypress(KEY_ESCAPE)
	check(game.mode=="play","Skip intro")
	advance(25)
	check(!game.done("passenger") and game.lines.is_empty(),"Silent to arrival without interacting")
	walk_to(553)
	use_spot("exit")
	walk_to(790)
	use_spot("kate")
	check(game.done("kate") and !game.done("clerk") and "14 Mill St" in game.objective(),"Kate before registration")
	await street_detour()
	walk_to(1764)
	use_spot("list")
	await shot("registry")
	check(!game.ready_for_yard(),"Registry still optional and does not replace the survey")
	walk_to(1850)
	use_spot("home")
	walk_to(507)
	use_spot("plan")
	check(game.ready_for_yard(),"Registry first")
	walk_to(61)
	use_spot("leave")
	walk_to(2430)
	use_spot("arch")
	await depot_detour()
	walk_to(1394)
	use_spot("hatch")
	use_spot("hatch")
	advance(2.5,Vector2.DOWN)
	await finish_route(false)
	game.mode="play"
	sprint=false
	game.flags={"arch":true}
	game.travel("street",2430,147)
	check(game.ready_for_yard() and "Tram yard" in game.objective(),"Later milestones take priority")
	for fast in [false,true]:
		game.travel("street",200,140)
		game.mode="play"
		for j in 60: game.tick(1.0/60,Vector2.RIGHT,fast)
		check(absf(game.pos.x-200-(120 if fast else 72))<0.01,"Speed in one second")
	game.travel("street",1090,280)
	advance(0.1)
	advance(1.0,Vector2.LEFT)
	check(game.scan_time>1.0,"Quay scanner continues outside trigger")
	# Check every optional hotspot, including its text footprint.
	game.begin()
	game.enter_tram()
	for area in game.SPOTS:
		for spot in game.SPOTS[area]:
			game.travel(area,spot[1],spot[2]+13)
			game.move_player(Vector2.ZERO,1.0/30)
			use_spot(spot[0])
			for line in game.lines:
				for row in line[1].split("\n"):
					check(game.tw(row)<360,"Subtitle overflow at "+spot[0])
	for clip in DirAccess.get_files_at("res://audio"):
		if clip.ends_with(".wav"):
			var stream=load("res://audio/"+clip)
			check(stream!=null and stream.get_length()>0,clip)
	print("ROUTE CHECK: ", "FAILED" if failed else "PASS")
	if game.save_file=="user://automated-test.json":
		DirAccess.remove_absolute(ProjectSettings.globalize_path(game.save_file))
	game.queue_free()
	await process_frame
	quit(1 if failed else 0)

