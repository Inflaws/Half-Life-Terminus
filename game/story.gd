extends "res://rooms.gd"

var legacy_save=OS.get_data_dir().path_join("CityWithoutNames/river-v1.json")
var save_file = "user://terminus.json"
var handoff=-1.0
var scan_time=-1.0
var weld_time=-1.0
# World width and the outer limits for the player's feet.
const MAPS={
	"tram":[673,20,652,140,182],"street":[2590,20,2565,117,320],
	"yard":[1580,19,1558,117,185],"flat":[700,20,680,119,182],
	"stairs":[384,122,258,68,181],"conduit":[960,20,940,112,343],
	"pumps":[676,20,654,98,186],"sluice":[800,20,780,108,338],
	"station":[2590,20,2565,117,320],"south":[886,19,850,117,185],
	"ride":[673,20,652,140,182]
}
var clocks={}
const SPOTS = {
	"tram":[["passenger",261,140,"Passenger"],["line",350,137,"Line map"],["exit",553,141,"Exit tram"],["driver",450,142,"Conductor"],["window",117,138,"Traveller"]],
	"street":[["car",121,116,"Tram 207"],["clerk",392,116,"Register"],["heat",547,116,"Notice board"],["porter",635,131,"Porter"],["kate",790,130,"Kate"],["directions",912,116,"Street sign"],["watch",1210,274,"Bridge patrol"],["neighbor",1570,129,"Resident"],["list",1764,116,"Registry"],["home",1850,116,"14 Mill St"],["schedule",2187,116,"Yard map"],["arch",2430,116,"Enter tram yard"]],
	"flat":[["leave",61,118,"Mill Street"],["coat",209,118,"Wet jacket"],["tools",349,118,"Tools"],["plan",507,118,"Survey plan"],["bed",630,135,"Bunk"]],
	"yard":[["back",73,116,"Mill Street"],["repair",453,131,"Fitter"],["wheel",519,114,"Handwheel"],["worker",557,131,"Mechanic"],["order",767,116,"Work order"],["workshop",1046,116,"Workshop"],["hatch",1394,116,"Service door"]],
	"stairs":[]
}
var mode="menu"
var area="tram"
var pos=Vector2(183,166)
var face=1
var back_facing=false
var walking=0.0
var pace=0.0
var age=0.0
var tram_age=0.0
var stamp_time=-1.0
var gate_time=-1.0
var gate_open=0.0
var fade=0.0
var flags={}
var lines=[]
var remaining=0.0
var prompt=[]
var muted=false
var beds={}
var pa: AudioStreamPlayer
var pa_clip=""
var step_i=0
var save_age=0.0
var test_mode=false
var menu_idx=0
var has_save=false
var saved_flash=0.0
var diagram_time=0.0
var inspect_id=""
const CAST={
	"street":[[635,114,1,-1],[790,114,2,-1],[1210,261,3,1],[1570,114,4,1],[865,113,3,-1]],
	"yard":[[453,115,5,1],[557,115,1,-1],[535,114,3,-1]],
	"tram":[[117,133,4,1],[261,133,1,-1],[450,134,5,-1]]
}


func done(id):
	return flags.has(id)

func ready_for_yard():
	# A later milestone remains valid even when optional encounters were skipped.
	return done("plan") or done("arch") or done("hatch")

func objective():
	match area:
		"tram":
			if tram_age>=24.5: return "Leave the tram"
			return "Ride to River Stop" if done("passenger") else "Talk to the passenger"
		"street":
			if ready_for_yard(): return "Follow the mark  /  Tram yard"
			if done("kate") or done("home"): return "Find Terry  /  14 Mill St"
			if done("clerk"): return "Meet Kate at River Stop"
			return "Register at the booth"
		"flat":
			if !ready_for_yard(): return "Search Terry's apartment"
			return "Return to Mill Street"
		"yard":
			if done("hatch"): return "Go downstairs"
			return "Follow the Resistance mark"
		_: return "Below street level"

func route_hint():
	if area=="street" and done("kate") and !done("across") and !ready_for_yard():
		if pos.x>=1300: return "Climb to Mill Street."
		if pos.y>=275: return "Follow the quay east."
		if pos.x>=940: return "Go down to the quay."
	if area=="yard" and pos.x>=720 and pos.x<=1080:
		return "Use the north walkway."
	if area=="stairs": return "Walk down the stairs."
	return ""

func spots():
	return SPOTS.get(area,[])

func nearby():
	var best=[]
	var dist=41.0
	for spot in spots():
		var d=Vector2(pos.x-spot[1],(pos.y-spot[2])*0.81).length()
		if d<dist:
			best=spot
			dist=d
	return best

func setup_audio():
	pa=AudioStreamPlayer.new()
	add_child(pa)
	pa.volume_db=-6.0
	for id in ["rain","motor","wheels","street","room","pump","water","field","pulse","city","vault","torrent"]:
		var p=AudioStreamPlayer.new()
		add_child(p)
		p.stream=load("res://audio/"+id+".wav")
		p.volume_db=-65
		beds[id]=p

func play(id,vol=-8.0,pitch=1.0):
	if muted or test_mode: return
	var p=AudioStreamPlayer.new()
	add_child(p)
	p.stream=load("res://audio/"+id+".wav")
	p.volume_db=vol
	p.pitch_scale=pitch
	p.finished.connect(p.queue_free)
	p.play()

func scene_audio():
	return {}

func sync_pa():
	if !pa: return
	var id=""
	if lines and lines[0].size()>3 and mode in ["play","notes","pause"]:
		# Older saves may still reference retired voice clips.
		if lines[0][3] in ["dispatch","evac","cancel"]: id=lines[0][3]
	if pa_clip!=id:
		pa.stop()
		pa_clip=id
		if id!="":
			pa.stream=load("res://audio/"+id+".wav")
			var position=maxf(0,lines[0][2]-remaining)
			if position<pa.stream.get_length(): pa.play(position)
	pa.stream_paused=mode in ["pause","notes"]

func mix_beds(delta):
	sync_pa()
	var volumes={}
	if mode=="menu" or mode=="confirm":
		volumes={"rain":-11,"street":-14}
	elif mode=="arena":
		volumes={"rain":-18,"water":-19,"vault":-23,"motor":-28}
	elif mode=="intro":
		volumes={"pulse":-18,"field":-25,"wheels":-57+smoothstep(24,33,age)*44}
	elif area=="tram":
		var slow=clampf((tram_age-20)/4,0,1)
		volumes={"rain":-21+slow*7,"motor":-14-35*slow,"wheels":-9-56*slow,"street":-40+30*slow,"city":-65+43*slow}
		beds.motor.pitch_scale=1.0-0.44*slow
	elif area=="street":
		volumes={"rain":-11,"street":-10,"city":-19,"water":-60+smoothstep(0,123,lift)*48}
	elif area=="flat":
		volumes={"rain":-20,"room":-16,"city":-34}
	elif area=="yard":
		volumes={"rain":-12,"street":-15,"city":-22,"pump":-55+clampf((pos.x-950)/430,0,1)*32}
		if done("hatch"): volumes.pump+=9
	elif area=="stairs":
		volumes={"pump":-12,"rain":-45}
	else:
		volumes=scene_audio()
	for id in beds:
		var p=beds[id]
		var vol=volumes.get(id,-65)
		if mode in ["pause","notes","retry"]: vol-=8
		if pa_clip!="": vol-=3
		if vol> -63 and !p.playing: p.play()
		p.volume_db=move_toward(p.volume_db,vol,delta*(140 if id=="pump" and vol<=-63 else 41))
		if p.volume_db<=-63 and p.playing: p.stop()

func say(who,words,clear=true,duration=4.8,clip=""):
	if clear:
		lines.clear()
		remaining=0.0
	lines.append([who,words,duration,clip])
	if lines.size()==1: remaining=duration

func travel(where,x,y):
	area=where
	pos=Vector2(x,y)
	age=0.0
	fade=0.38
	diagram_time=0
	handoff=-1
	scan_time=-1
	weld_time=-1
	inspect_id=""
	lines.clear()
	remaining=0
	walking=0
	pace=0
	face=1
	back_facing=false
	refresh()

func refresh():
	var width=MAPS[area][0]
	cam=clampi(roundi(pos.x)-192,0,width-384)
	lift=clampi(roundi((pos.y-145)*smoothstep(935,992,pos.x)*(1-smoothstep(1408,1465,pos.x))),0,158) if area in ["street","station"] else 0
	if area=="conduit": lift=clampi(roundi(pos.y)-160,0,180)
	if area=="sluice": lift=clampi(roundi(pos.y)-161,0,146)
	prompt=nearby()
	if !prompt or prompt[0]!=inspect_id: inspect_id=""

func checkpoint(signal_save=false):
	if mode in ["intro","end","retry"] or area=="stairs": return
	var f=FileAccess.open(save_file,FileAccess.WRITE)
	if f==null: return
	f.store_string(JSON.stringify({"area":area,"x":pos.x,"y":pos.y,"flags":flags,"tram":tram_age,"lines":lines,"left":remaining,"gate":gate_time,"stamp":stamp_time,"clocks":clocks,"age":age}))
	f.close()
	has_save=true
	save_age=0
	if signal_save: saved_flash=1.3

func resume_save():
	var path=save_file if FileAccess.file_exists(save_file) else legacy_save
	var data=JSON.parse_string(FileAccess.get_file_as_string(path))
	if !(data is Dictionary) or !data.get("area","") in MAPS or !data.has_all(["x","y","flags","lines","left","tram","gate","stamp"]):
		has_save=false
		menu_idx=0
		return
	flags=data.flags
	clocks=data.get("clocks",{})
	tram_age=data.tram
	travel(data.area,data.x,data.y)
	age=data.get("age",0.0)
	lines=data.lines
	remaining=data.left
	# Older saves may contain an obsolete instruction to return to the registry.
	if ready_for_yard() and lines and lines[0][0] in ["14 Mill Street","Yard attendant"] and "board" in lines[0][1]:
		lines.clear()
		remaining=0.0
	if path==legacy_save:
		if area=="tram" and !done("passenger"):
			lines=[]
			remaining=0.0
		if area=="street" and pos.x>1100 and pos.x<1300: pos.y=303
		if area=="yard" and pos.x>850 and pos.x<1010: pos.y=129
		refresh()
	gate_time=data.gate
	stamp_time=data.stamp
	mode="play"

func begin():
	clocks={}
	flags={}
	tram_age=0
	stamp_time=-1
	gate_time=-1
	gate_open=0
	travel("tram",183,166)
	mode="intro"
	play("thunder",-4,0.82)

func enter_tram():
	mode="play"
	age=0
	fade=0.25
	play("arc",-10,0.65)
	checkpoint()

func take_action():
	if mode!="play" or area=="stairs": return
	var spot=nearby()
	if !spot: return
	var id=spot[0]
	if inspect_id==id and lines and id not in ["exit","home","leave","hatch","arch","back"]:
		remaining=0.01
		return
	inspect_id=id
	var first=!done(id)
	face=1 if pos.x<spot[1] else -1
	back_facing=pos.y>spot[2]+9
	match id:
		"window": say("Traveller","They put the windows back in last week.\nBefore that, we rode in the rain.")
		"passenger":
			say("Passenger","I remember that patch.",true,2.6)
			say("Passenger","You made it back. The last garrison\nsurrendered three months ago.",false,5.4)
			say("Passenger","The Combine lost. Three months now.\nAnd you're still dressed for war.",false,5.6)
		"driver": say("Conductor","River Stop. Register at the booth\nto the east. They have the house keys.")
		"line": say("Line 07","River Stop  >  Mill Street  >  Tram Yard\nSouth Crossing - suspended")
		"exit":
			if tram_age<24.5:
				say("Door","Locked until the next stop.",true,2.4)
				return
			travel("street",121,RAIL_TOP+8)
			play("metal1")
		"car": say("Service 07","The conductor is checking the list.\nA row of seats has been crossed out.")
		"clerk":
			if first:
				stamp_time=0
				say("Registrar","Your presence has been noted.",true,4.2)
				if !done("kate") and !ready_for_yard():
					say("Registrar","Someone is waiting by the stop.\nRed coat. Just past the post office.",false)
			else: say("Registrar","Your card is valid. Keep it dry.")
		"heat": say("District notice","Heat restored to all registered homes.\nBring your card to collect a blanket.")
		"porter": say("Porter","Last winter we slept here in shifts.\nThe office got the pipes working again.")
		"kate":
			if first:
				handoff=0.0
				play("key",-4)
				say("Kate","Here. Take my brother Terry's key.\n14 Mill Street, across the bridge.")
				say("Kate","I know that patch. Terry carried messages\nfor the Resistance. He hasn't come home.",false)
				say("Kate","Please find him. I'll stay with the tram.",false)
			else: say("Kate","Terry lives at 14 Mill Street, across\nthe bridge. You have his key.")
		"directions": say("Eastbound","Across the river  /  Mill Street 10 - 16\nTram yard beyond the last house")
		"watch": say("Patrol","I'm supposed to turn people away without\na card. Yesterday it was my own father.")
		"neighbor": say("Resident","Terry fixed my radiator himself. I asked\nfor him today. They said, 'Who?'")
		"list":
			play("switch")
			say("Municipal registry","10  OCCUPIED      12  OCCUPIED\n14  VACANT        16  OCCUPIED",true,6)
			say("Municipal registry","14 MILL STREET  /  VACANT\nNo resident. Heat allocation withdrawn.",false,5.2)
		"home":
			if !done("kate") and !done("home"):
				say("Door","Locked.")
				return
			if first: play("key")
			play("door",-8)
			travel("flat",61,142)
			if first: say("14 Mill Street","The key fits. The radiator is still warm.")
		"leave":
			play("door",-10,0.89)
			travel("street",1850,147)
		"coat": say("Work jacket","Wet cuffs. A pocket full of tram tickets.\nDifferent names, all struck through.")
		"tools": say("Workbench","One spanner missing. A fresh brass seal\nstill smells of oil. Stamped PUMP 03.")
		"bed": say("Bunk","A second pillow. A child's mittens are\ndrying on the bedpost.")
		"plan":
			diagram_time=6.5
			play("switch")
			play("thunder",-14,0.93)
			say("Terry's survey","Mill Street > Tram yard > Pump access.\nThe Resistance mark is drawn by hand.",true,6.5)
		"schedule": say("Tram yard","Through the arch to the east.\nRepairs 02  /  Pump access 03")
		"arch":
			if !ready_for_yard():
				say("Yard attendant","Looking for Terry? He left his survey\nat home. Try 14 Mill Street.")
				return
			travel("yard",73,148)
			say("Tram yard","The mark on Terry's plan should be here.")
		"back": travel("street",2430,147)
		"repair": say("Fitter","We stripped the old barricades. They're\nkeeping half the trams on the rails.")
		"wheel","worker":
			if gate_time<0 or gate_time>7:
				gate_time=0.0
				play("gate",-13)
			say("Mechanic","Power's out at South Crossing. Watch.\nThis wheel still opens the gate.")
		"order": say("Work order","Keep the hospital line live at all costs.\nPump circuit may be disconnected.")
		"workshop": say("Repairs 02","Closed for the night. Pump access is\nat the far end of the yard.")
		"hatch":
			if first:
				play("steel",-5)
				say("Pump access","The latch lifts. Somewhere below,\na pump is still running.")
			else:
				checkpoint()
				travel("stairs",192,78)
				play("metal3")
				return
	flags[id]=true
	checkpoint(first)
	refresh()

func floor_at(x,y):
	if area in ["street","station"]:
		if y<=185: return x<=1100 or x>=1300 or (area=="station" and y<=157)
		if y>=275: return x>=992 and x<=1408
		return (x>=992 and x<=1100) or (x>=1300 and x<=1408)
	if area=="yard": return x<=850 or x>=1010 or y<=137
	return true

func keep_clear():
	pass

func move_speed(sprint=false):
	var base=60.0 if area in ["tram","flat","stairs","ride"] else 72.0
	return base*5.0/3.0 if sprint else base

func move_player(dir:Vector2,delta,sprint=false):
	var old=pos
	var speed=move_speed(sprint)
	var motion=dir.normalized()*delta*speed
	var bounds=MAPS[area].slice(1)
	# Resolve each axis independently to slide along the canal and the repair pit.
	var dx=clampf(pos.x+motion.x,bounds[0],bounds[1])
	if floor_at(dx,pos.y): pos.x=dx
	var dy=clampf(pos.y+motion.y,bounds[2],bounds[3])
	if floor_at(pos.x,dy): pos.y=dy
	# Guide the player around the near side of a person in this shallow cutaway.
	for person in CAST.get(area,[]):
		var clearance=clampf((32-absf(pos.x-person[0]))/16.0,0,1)
		if clearance>0: pos.y=maxf(pos.y,lerpf(bounds[2],person[1]+35,clearance))
	keep_clear()
	if area=="street" and !done("kate") and !done("home") and !ready_for_yard() and pos.x>957:
		pos.x=957
		if !done("blocked"):
			flags.blocked=true
			say("Patrol","Hold on. Someone at the stop is trying\nto get your attention.")
	if area=="flat" and pos.x>581 and pos.y<131:
		if old.x<=581: pos.x=581
		else: pos.y=131
	var distance=old.distance_to(pos)
	if distance>0.001:
		if dir.x!=0: face=sign(dir.x)
		back_facing=dir.y<0 and dir.x==0
		# A full gait cycle has two footfalls. Switching speeds keeps the current phase.
		var old_step=floori(pace)
		pace+=distance/(27.0 if sprint else 21.0)
		var footfall=floori(pace)!=old_step
		pace=fposmod(pace,2.0)
		walking=sin(pace*PI)*(1.26 if sprint else 1.0)
		if footfall:
			step_i=(step_i+1)%4
			var mat="concrete"
			if area in ["street","station"] and pos.y>185: mat="metal"
			if area in ["tram","stairs","conduit","pumps","sluice","ride"]: mat="metal"
			if area=="flat": mat="wood"
			play(mat+str(step_i+1),-5 if mat!="concrete" else 0)
	else: walking=0
	refresh()

func tick(delta,dir,sprint=false):
	age+=delta
	fade=maxf(0,fade-delta)
	diagram_time=maxf(0,diagram_time-delta)
	saved_flash=maxf(0,saved_flash-delta)
	if lines:
		remaining-=delta
		if remaining<=0:
			lines.pop_front()
			if lines: remaining=lines[0][2]
	if area=="tram":
		var prev=tram_age
		tram_age+=delta
		if prev<20 and tram_age>=20: play("brake",-17)
		if prev<23.2 and tram_age>=23.2: play("bell",-12)
		if prev<24 and tram_age>=24:
			play("slide",-15)
	if handoff>=0:
		handoff+=delta
		if handoff>=0.68: handoff=-1
	if area=="street" and scan_time<0 and pos.y>=230 and absf(pos.x-1210)<165:
		scan_time=0.0
	if scan_time>=0 and scan_time<5.8:
		var before=scan_time
		scan_time+=delta
		if before<2.3 and scan_time>=2.3: play("switch",-8,0.7)
	if area=="yard":
		var previous=weld_time
		weld_time=maxf(weld_time,0)+delta
		if pos.x>690 and pos.x<1110 and floori(previous/3.2)!=floori(weld_time/3.2):
			play("arc",-14)
	if stamp_time>=0:
		if stamp_time<0.42 and stamp_time+delta>=0.42: play("stamp",-2,0.82)
		stamp_time+=delta
	if area=="street" and pos.x>1440 and !done("across"):
		flags.across=true
		if !ready_for_yard(): say("Mill Street","No. 14 is past the tenants' board.")
	if area=="yard" and pos.x>450 and gate_time<0:
		gate_time=0
		play("gate",-13)
		play("steam",-17,0.8)
	if gate_time>=0:
		var prev=gate_time
		gate_time+=delta
		gate_open=smoothstep(0,2.1,gate_time)*(1-smoothstep(4.5,6.6,gate_time))
		if prev<4.5 and gate_time>=4.5 and area=="yard": play("gate",-15,0.9)
	move_player(dir,delta,sprint)
	save_age+=delta
	if area=="stairs":
		if pos.y>=162:
			travel("conduit",68,133)
			play("metal2")
			checkpoint(true)
	elif save_age>6: checkpoint()


