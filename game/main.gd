extends "res://last_service.gd"

var menu_logo: ImageTexture
var arena

func menu_items():
	var items=["Continue","New game"] if has_save else ["New game"]
	if arena_unlocked: items.append("Headcrab Frenzy")
	items.append("Quit")
	return items

func enter_arena():
	if !arena_unlocked or arena!=null: return
	mode="arena"
	arena=preload("res://arena.gd").new()
	arena.records=arena_records.duplicate()
	arena.sound.connect(play)
	arena.result.connect(record_arena)
	arena.leave.connect(leave_arena)
	add_child(arena)
	play("gate",-18,1.1)

func leave_arena():
	arena.finish_run()
	arena.hide()
	arena.queue_free()
	arena=null
	mode="menu"
	menu_idx=menu_items().find("Headcrab Frenzy")
	cam=0
	queue_redraw()

func _ready():
	make_ink()
	var logo=preload("res://terminus.png").get_image()
	logo.resize(216,54,Image.INTERPOLATE_LANCZOS)
	menu_logo=ImageTexture.create_from_image(logo)
	test_mode="--verify" in OS.get_cmdline_user_args()
	if test_mode:
		save_file="user://automated-test.json"
		arena_profile="user://automated-arena.cfg"
	else:
		# Copy an earlier build's checkpoint once, keeping the original intact.
		var old_dir=OS.get_data_dir().path_join("Half-Life 3")
		var previous=old_dir.path_join("half-life-3.json")
		if !FileAccess.file_exists(save_file) and FileAccess.file_exists(previous):
			DirAccess.copy_absolute(previous,ProjectSettings.globalize_path(save_file))
			if FileAccess.file_exists(old_dir.path_join("mute")):
				FileAccess.open("user://mute",FileAccess.WRITE).close()
		load_arena_profile()
		setup_audio()
		has_save=FileAccess.file_exists(save_file) or FileAccess.file_exists(legacy_save)
		if has_save and !FileAccess.file_exists(save_file): menu_idx=1
		muted=FileAccess.file_exists("user://mute")
		AudioServer.set_bus_mute(0,muted)
		Input.mouse_mode=Input.MOUSE_MODE_HIDDEN
	get_tree().auto_accept_quit=false

func _notification(what):
	if what==NOTIFICATION_WM_CLOSE_REQUEST:
		quit_game()
	elif what==NOTIFICATION_APPLICATION_FOCUS_OUT and mode=="arena" and !test_mode:
		arena.pause_run()
	elif what==NOTIFICATION_APPLICATION_FOCUS_OUT and mode=="play" and !test_mode:
		mode="pause"
		checkpoint()

func quit_game():
	if mode=="arena": arena.finish_run()
	if mode in ["play","notes","pause"]: checkpoint()
	set_process(false)
	for child in get_children():
		if child is AudioStreamPlayer: child.stop()
	await get_tree().create_timer(0.12).timeout
	get_tree().quit()

func _input(event):
	if mode=="arena" and event is InputEventMouse:
		arena.pointer_input(event)
	if event is InputEventKey and event.pressed and !event.echo:
		keypress(event.physical_keycode)

func keypress(key):
	var accept=key in [KEY_ENTER,KEY_KP_ENTER,KEY_SPACE,KEY_E]
	if key==KEY_F11:
		var full=DisplayServer.window_get_mode()==DisplayServer.WINDOW_MODE_FULLSCREEN
		DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_WINDOWED if full else DisplayServer.WINDOW_MODE_FULLSCREEN)
		return
	if key==KEY_M:
		muted=!muted
		AudioServer.set_bus_mute(0,muted)
		if !test_mode:
			if muted: FileAccess.open("user://mute",FileAccess.WRITE).close()
			elif FileAccess.file_exists("user://mute"): DirAccess.remove_absolute(ProjectSettings.globalize_path("user://mute"))
		play("switch")
		return
	match mode:
		"menu":
			var items=menu_items()
			var count=items.size()
			if key in [KEY_W,KEY_UP,KEY_DOWN,KEY_S]:
				menu_idx=posmod(menu_idx+(1 if key in [KEY_S,KEY_DOWN] else -1),count)
				play("switch")
			if accept:
				if items[menu_idx]=="Headcrab Frenzy": enter_arena()
				elif menu_idx==count-1: quit_game()
				elif has_save and menu_idx==0: resume_save()
				elif has_save and FileAccess.file_exists(save_file): mode="confirm"
				else: begin()
		"arena": arena.on_key(key)
		"confirm":
			if key==KEY_ESCAPE: mode="menu"
			if accept: begin()
		"intro":
			if key==KEY_ESCAPE: enter_tram()
		"retry":
			if accept: retry()
			if key==KEY_ESCAPE:
				mode="menu"
				cam=0
				menu_idx=0
		"play":
			if key==KEY_SPACE and danger():
				attack()
			elif key==KEY_ESCAPE:
				mode="pause"
				checkpoint()
			elif key==KEY_TAB:
				mode="notes"
				play("switch")
			elif accept: take_action()
		"notes":
			if key in [KEY_ESCAPE,KEY_TAB] or accept: mode="play"
		"pause":
			if key==KEY_ESCAPE or accept: mode="play"
			if key==KEY_Q:
				mode="menu"
				cam=0
				menu_idx=0
				age=0
		"end":
			if key==KEY_ESCAPE or (accept and final_time>=STASIS_END):
				mode="menu"
				cam=0
				menu_idx=0

func _process(delta):
	if test_mode: return
	if mode=="arena":
		arena.update_input(minf(delta,0.1))
		mix_beds(delta)
		queue_redraw()
		return
	if !mode in ["pause","notes","retry"]:
		t+=delta
		if mode=="end":
			final_time+=delta
		elif mode=="intro":
			intro_tick(delta)
		elif mode=="play":
			var dir=Vector2.ZERO
			for binding in [[KEY_A,KEY_LEFT,Vector2.LEFT],[KEY_D,KEY_RIGHT,Vector2.RIGHT],[KEY_W,KEY_UP,Vector2.UP],[KEY_S,KEY_DOWN,Vector2.DOWN]]:
				if Input.is_physical_key_pressed(binding[0]) or Input.is_physical_key_pressed(binding[1]):
					dir+=binding[2]
			held_attack=Input.is_physical_key_pressed(KEY_SPACE)
			tick(minf(delta,0.1),dir,Input.is_key_pressed(KEY_SHIFT))
	mix_beds(delta)
	queue_redraw()

func title():
	opening_view()
	glow(198,46,99,66,0x050e1d,0.84)
	draw_texture(menu_logo,Vector2(10,22),c(0x040a14,0.8))
	draw_texture(menu_logo,Vector2(10,21))
	var items=menu_items()
	for i in items.size():
		var y=83+i*16
		if menu_idx==i:
			poly([21,y,26,y+3,21,y+7],GOLD)
		txt(34,y,items[i],GOLD if i==menu_idx else 0xc3cfd0,1,2)
	var controls=[["W/S","SELECT"],["ENTER","START"],["M","SOUND OFF" if muted else "SOUND ON"],["F11","FULLSCREEN"]]
	for i in controls.size():
		var y=156+i*12
		txt(20,y,controls[i][0],0xd4e1e4)
		txt(58,y,controls[i][1],GOLD if i==2 and muted else 0x94acbb)
	if mode=="confirm":
		b(0,0,384,216,INK,0.85)
		center(192,89,"Replace your checkpoint?",PAPER)
		center(192,112,"Enter  New game     Esc  Back",GOLD)

func pin_y(item):
	var offset=44
	if item[0] in ["kate","porter","passenger","driver","worker","watch","neighbor","window","repair","wheel"]: offset=57
	return item[2]-offset-lift

func label_y(item):
	# A fixed world-space anchor. Only the camera moves it.
	if item[0] in ["radio","platform","driver_kate","board","boarding","link","south_gate"]: return 12
	if item[0] in ["terry","grid","turbine","refuge"]: return 4
	return pin_y(item)-21

func hud():
	if muted: badge(258,5,"MUTED",BLUE)
	if saved_flash>0: badge(326,5,"SAVED",BLUE)
	if area=="stairs":
		return
	combat_hud()
	for item in spots():
		if done(item[0]) or (prompt and prompt[0]==item[0]): continue
		var sx=item[1]-cam
		if sx<0 or sx>384: continue
		var sy=pin_y(item)
		if sy<24 or sy>187: continue
		glow(sx,sy,19,18,BLUE,0.55)
		b(sx-2,sy-2,5,5,DARK)
		b(sx-1,sy-1,3,3,BLUE)
	if prompt and (prompt[0]!=inspect_id or !lines or prompt[0]=="hatch"):
		var label=prompt[3]
		if prompt[0]=="hatch" and done("hatch"): label="Go downstairs"
		if prompt[0]=="exit" and tram_age<24.5: label="Doors closed"
		if prompt[0]=="home" and !done("home"): label="Unlock No. 14"
		if prompt[0]=="clerk" and done("clerk"): label="Registrar"
		var w=tw(label)+25
		var x=clampi(prompt[1]-cam-w/2,4,380-w)
		var y=label_y(prompt)
		b(x,y,w,14,DARK,0.94)
		b(x+1,y+1,13,12,GOLD)
		txt(x+5,y+4,"E",INK)
		txt(x+18,y+4,label)
	if lines:
		var line=lines[0]
		var body=line[1]
		if line[0]=="Registrar" and body=="Your presence has been noted.":
			body=echo_phrase(stamp_time)
		var parts=body.split("\n")
		var y=209-parts.size()*10-17
		if danger() and pos.y>=171: y=33
		var w=maxi(183,tw(line[0])+20)
		for s in parts: w=maxi(w,tw(s)+22)
		var x=192-w/2
		var h=parts.size()*10+17
		b(x,y,w,h,DARK,0.94)
		b(x,y,2,h,GOLD)
		txt(x+10,y+5,line[0],GOLD)
		for i in parts.size(): txt(x+10,y+16+i*10,parts[i])
	elif area=="tram" and tram_age<24:
		b(46,190,292,17,INK,0.91)
		center(192,195,"WASD / ARROWS  MOVE     E  USE     ESC  PAUSE",PAPER)
	if diagram_time>0: diagram(11,30)
	if area=="street" and lines:
		if stamp_time>=0 and stamp_time<4.2 and lines[0][0]=="Registrar":
			document(9,34,false)
		if lines[0][0]=="Municipal registry":
			document(9,34,true)

func document(x,y,vacant):
	b(x-2,y-2,128,63,DARK,0.8)
	b(x,y,124,59,0xd7bd8e)
	b(x,y,124,13,0x263745)
	txt(x+5,y+3,"HOUSING" if vacant else "TRANSIT OFFICE",PAPER)
	txt(x+5,y+18,"14 MILL STREET" if vacant else "RIVER STOP   07",0x362b2d)
	for i in 3: b(x+6,y+32+i*5,34-i*6,1,0x826b50)
	for i in 21: b(x+1+i*6,y+54,3,1,0x846d57)
	if vacant or stamp_time>0.42:
		var col=0x9b3227 if vacant else 0x275144
		b(x+48,y+31,69,18,col)
		b(x+50,y+33,65,14,0xd7bd8e)
		center(x+82,y+36,"VACANT" if vacant else "REGISTERED",col)

func diagram(x,y):
	b(x-2,y-2,131,69,INK)
	b(x,y,127,65,0xd7b781)
	for i in 9: b(x+3,y+3+i*7,121,1,0x795940,0.2)
	txt(x+6,y+6,"14  MILL ST",0x523528)
	b(x+9,y+18,108,3,0x594334)
	b(x+25,y+18,3,19,0x594334)
	b(x+25,y+36,80,3,0x594334)
	b(x+77,y+22,3,27,0x594334)
	b(x+93,y+26,23,23,INK)
	mark(x+104,y+37)
	txt(x+6,y+53,"YARD  /  PUMP 03",0x523528)

func notes():
	b(0,0,384,216,0x050e19,0.93)
	txt(22,18,"Field notes",GOLD,2,2)
	txt(279,22,"TAB  CLOSE",BLUE)
	b(22,41,340,1,0x445462)
	var chapter=chapter_no()
	txt(22,51,chapter+"  /  "+objective(),PAPER)
	var hint=route_hint()
	if hint!="": txt(22,154,hint,BLUE)
	if late_game():
		var entry=chapter_facts()
		for i in entry.size(): txt(22,69+i*12,entry[i],BLUE if i%2 else 0xd4ddda)
		txt(22,174,"WASD  MOVE   E  INTERACT    SHIFT  SPRINT",GOLD)
		txt(22,188,"SPACE  CROWBAR    ESC  PAUSE" if danger() else "ESC  PAUSE    M  SOUND",GOLD)
		return
	var facts=[]
	if done("passenger"): facts.append("The Combine surrendered three months ago.")
	if done("clerk"): facts.append("Registered at River Stop.")
	if done("kate"):
		facts.append("Kate gave me her brother Terry's key.")
		facts.append("14 Mill Street. East across the bridge.")
	if done("home"): facts.append("The key fits. Someone lives here.")
	if done("list"): facts.append("Registry  /  14 Mill Street - VACANT.")
	if done("plan"):
		facts.append("Terry marked the pump entrance.")
		diagram(233,144)
	if !facts: facts.append("The tram is heading to River Stop.")
	for i in facts.size(): txt(22,69+i*12,facts[i],BLUE if i%2 else 0xd4ddda)
	txt(22,174,"WASD  MOVE   E  INTERACT",GOLD)
	txt(22,188,"SHIFT  SPRINT   ESC  PAUSE",GOLD)

func _draw():
	if mode=="arena": return
	if mode in ["menu","confirm"]:
		title()
		return
	if mode=="intro":
		intro()
		return
	if mode=="end":
		last_window()
		return
	draw_set_transform(Vector2(0,-lift))
	match area:
		"tram": car(tram_age,tram_age>=24.5)
		"street":
			street(stamp_time,done("home"))

			quay_scene()
		"yard":
			yard(gate_open,done("hatch"))
			repair_scene()

		"flat": flat()
		"stairs": below()
		"conduit": conduit_view()
		"pumps": pump_view()
		"sluice": sluice_view()
		"station": service_view()
		"south": south_view()
		"ride": ride_view()
	for person in CAST.get(area,[]):
		var x=person[0]
		var look=person[3] if absf(x-pos.x)>51 else sign(pos.x-x)
		if x==1210 and scan_time>=0 and scan_time<3.6: look=-1
		var gesture=sin(gate_open*TAU) if x==535 else 0.0
		actor(x-cam,person[1],person[2],look if look else 1,gesture)
	if area=="tram" and tram_age<2.1:
		materialize(pos.x-cam,pos.y,face,walking,back_facing,tram_age)
	else:
		if danger(): player_sprite(round(pos.x)-cam,round(pos.y),face,walking,back_facing,1,true)
		else: actor(pos.x-cam,pos.y,0,face,walking,back_facing)
	if late_game(): after_player()
	if area=="street" and handoff>=0: give_key()
	if area=="flat" and diagram_time>0: apartment_signal()
	draw_set_transform(Vector2.ZERO)
	if area in ["street","yard","station","south"]: rain()
	hud()
	if fade>0: b(0,0,384,216,DARK,fade/0.5)
	if mode=="notes": notes()
	if mode=="pause":
		b(0,0,384,216,DARK,0.9)
		center(192,55,"PAUSED",PAPER,2,3)
		center(192,89,"ESC  RESUME      Q  MAIN MENU",GOLD)
		center(192,117,"WASD / ARROWS  MOVE    SHIFT  SPRINT    E  USE",BLUE)
		center(192,131,"TAB  JOURNAL     M  SOUND     F11  FULLSCREEN",BLUE)
		if danger(): center(192,148,"HOLD SPACE  CROWBAR",GOLD)
	if mode=="retry":
		b(0,0,384,216,DARK,0.86)
		center(192,59,"PUMP 03",PAPER,2,2)
		center(192,97,"Stay clear of the red strikes.",BLUE)
		center(192,111,"Hold SPACE to swing. Keep moving.",BLUE)
		center(192,151,"ENTER   RETRY     ESC   MENU",GOLD)



