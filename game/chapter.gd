extends "res://direction.gd"

# Timers are part of the save. The swarm itself is transient and never leaves the hall.
const CUT=10.4
const SURGE=14.5
const SAFE=30.5
const MAX_HP=5
var swarm=[]
var sparks=[]
var health=MAX_HP
var immunity=0.0
var strike=0.0
var next_bug=0.0
var bug_index=0
var aim=Vector2.LEFT
var hit_dir=Vector2.LEFT
var held_attack=false
const STASIS_END=24.0
var final_time=0.0
# Permanent rewards never share the campaign checkpoint or get reset by New Game.
var arena_unlocked=false
var arena_records=[0,0,0] # highest wave reached, best score, most kills
var arena_profile="user://breakwater.cfg"

func load_arena_profile():
	var data=ConfigFile.new()
	if data.load(arena_profile)==OK:
		arena_unlocked=data.get_value("arena","unlocked",false)
		arena_records=data.get_value("arena","records",[0,0,0])
	# Older builds checkpointed at the window without a completion flag.
	if arena_unlocked or !FileAccess.file_exists(save_file): return
	var old=JSON.parse_string(FileAccess.get_file_as_string(save_file))
	if !(old is Dictionary) or old.get("area")!="ride": return
	var past=old.get("flags",{})
	var window=Vector2(old.get("x",0),old.get("y",0))-Vector2(347,144)
	window.y*=0.81
	if past.get("finished",false) or (past.get("board",false) and !past.has("finished") and window.length()<41):
		unlock_arena()

func save_arena_profile():
	var data=ConfigFile.new()
	data.set_value("arena","unlocked",arena_unlocked)
	data.set_value("arena","records",arena_records)
	if data.save(arena_profile)!=OK: push_warning("Unable to save arena records")

func unlock_arena():
	if arena_unlocked: return
	arena_unlocked=true
	save_arena_profile()

func record_arena(wave,score,kills):
	var updated=[maxi(arena_records[0],wave),maxi(arena_records[1],score),maxi(arena_records[2],kills)]
	if updated!=arena_records:
		arena_records=updated
		save_arena_profile()
var cue_player: AudioStreamPlayer
var cue_id=""

func setup_audio():
	super.setup_audio()
	cue_player=AudioStreamPlayer.new()
	add_child(cue_player)

func mix_beds(delta):
	super.mix_beds(delta)
	if !cue_player: return
	var at=0.0
	var cue=""
	var gain=-65.0
	if mode=="end":
		cue="HL2_song32.mp3"
		at=final_time
		gain=-12+3*smoothstep(19.5,21.0,at)
	elif cue_id=="HL2_song32.mp3" and cue_player.playing and cue_player.volume_db>-55:
		cue_player.volume_db=move_toward(cue_player.volume_db,-60,delta*50)
		return
	elif danger() and mode in ["play","notes","pause"]:
		cue="surge_score.wav"
		at=clock_at("failure")-SURGE
		gain=-18-32*smoothstep(8.7,11.2,at)
	if cue!=cue_id:
		cue_player.stop()
		cue_id=cue
		if cue!="":
			var clip=load("res://audio/"+cue).duplicate()
			if clip is AudioStreamWAV: clip.loop_mode=AudioStreamWAV.LOOP_DISABLED
			cue_player.stream=clip
			cue_player.volume_db=gain if mode=="end" else -50
			if at<clip.get_length(): cue_player.play(maxf(0,at))
	cue_player.stream_paused=mode in ["pause","notes"]
	cue_player.volume_db=move_toward(cue_player.volume_db,gain,delta*45)


func clock_at(id):
	return float(clocks.get(id,-1.0))

func chapter_no():
	if area in ["conduit","stairs","pumps","sluice"]: return "03"
	if area=="station": return "05" if done("cancelled") else "04"
	if area in ["south","ride"]: return "05"
	return "02" if done("across") else "01"

func late_game():
	return area in ["conduit","pumps","sluice","station","south","ride"]

func blackout():
	return done("cut")

func danger():
	return area=="pumps" and done("surge") and !done("escaped")

func drain_level():
	if !blackout(): return 0.0
	if done("drained"): return 0.0
	if done("valve"): return 1.0-smoothstep(0.7,5.6,clock_at("drain"))
	return smoothstep(CUT+1.3,SURGE+3.0,clock_at("failure"))

func escape_car_x():
	return roundi(240+183*smoothstep(1.7,5.0,clock_at("crossing")))

func spots():
	match area:
		"conduit":
			return [["depot",64,114,"Depot stairs"],["dial",257,117,"Pressure gauge"],["blankets",612,285,"Bedrolls"],["intake",874,286,"Pump hall"]]
		"pumps":
			if done("drained"):
				return [["surface",140,112,"River Stop"],["grid",495,110,"Grid status"]]
			if done("terry"):
				if done("bypass"): return [["escape",609,110,"Enter bypass"]]
				return []
			return [["return_pipe",46,111,"Inlet walk"],["refuge",140,116,"Traveller"],["turbine",339,111,"Pump 03"],["terry",438,122,"Terry"],["grid",495,110,"Grid status"],["sealed",609,110,"Bypass"]]
		"sluice":
			var list=[["outlet",646,110,"Flow diagram"]]
			if !done("valve"): list.append(["valve",172,284,"Turn sluice wheel"])
			if done("drained"): list.append(["ladder",374,284,"Pump hall"])
			return list
		"station":
			var list=[["platform",812,116,"Service board"],["archive",392,116,"Registry"],["link",2430,116,"South crossing"]]
			if done("air"):
				list.append(["guard",1210,274,"Bridge patrol"])
				list.append(["neighbors",1850,121,"No. 14"])
			if !done("air"):
				list.append(["radio",728,117,"PA backup power"])
				list.append(["driver_kate",157,146,"Kate"])
			return list
		"south":
			var list=[["south_gate",519,114,"Handwheel"]]
			if !done("manual"): list.append(["boarding",390,128,"Terry"])
			if done("manual") and clock_at("crossing")>=5.0: list.append(["board",escape_car_x(),146,"Board tram"])
			return list
		"ride":
			return [["glass",347,144,"Look outside"],["rider",125,143,"Passenger"]]
	return super.spots()

func objective():
	match area:
		"conduit": return "Find Terry  /  Pump hall"
		"pumps":
			if done("drained"): return "Take the stairs to River Stop"
			if done("bypass"): return "Leave through the east bypass"
			if danger(): return "Hold out while Terry opens the bypass"
			if done("cut"): return "Stay clear of the flooded nest"
			if done("terry"): return "Stay with Terry at Pump 03"
			return "Find Terry at Pump 03"
		"sluice":
			if done("drained"): return "Return to the pump hall"
			if done("valve"): return "Wait for the water to recede"
			return "Open the gravity drain with Terry"
		"station":
			if done("cancelled"): return "Open the south crossing"
			if done("air"): return "Get the passengers aboard"
			if done("driver_kate"): return "Restore the station loudspeaker"
			return "Find Kate by tram 207"
		"south": return "Board the tram" if done("manual") else "Open the south crossing by hand"
		"ride": return "Look through the middle window"
	return super.objective()

func route_hint():
	match area:
		"conduit": return "East, down the steps, past the bunks."
		"pumps":
			if done("drained"): return "Follow the people to the west stairs."
			if danger(): return "Hold SPACE to swing. Dodge with SHIFT."
			return "Look for the amber hard hat."
		"sluice":
			if done("drained"): return "The ladder is east of the wheel."
			return "Down the steps, then west along the pipe."
		"station":
			if done("air"): return "Head east across the bridge to the tram yard."
			return "Backup power is by the River Stop sign."
		"south": return "Board by the door." if done("manual") else "The red wheel is beside the gate."
		"ride": return "Walk left to the empty middle window."
	return super.route_hint()

func chapter_facts():
	var facts=["Kate's brother went below the depot."]
	if done("terry"):
		facts=["Terry left to guide the missing families.","A dry nest keeps the passage open."]
	if blackout(): facts.append("The hospital took the pump's power.")
	if done("surge"): facts.append("The flood drove the swarm out.")
	if done("drained"): facts.append("The gravity drain works without power.")
	if done("surface"):
		facts=["The families made it out with Terry.","The hospital still has power.","The city claims the evacuation is over."]
	if done("driver_kate") and !done("air"): facts.append("Kate has a tram but no way to call people.")
	if done("air"): facts.append("Kate called everyone to River Stop.")
	if done("cancelled"): facts.append("The city cut power to South Crossing.")
	if done("manual"): facts.append("The rails are clear. Tram 207 is waiting.")
	if area=="ride": facts=["The last tram is clear of the gates.","The city still lists the service as cancelled."]
	return facts

func tram_position():
	var moving=clampf(clock_at("call")-10.2,0.0,13.0)
	return 124+roundi(208*moving*minf(1.0,moving/3.2))

func scene_audio():
	if mode=="end" and final_time>=2.7:
		if final_time>=21.0: return {}
		return {"field":-23,"pulse":-18 if final_time<17.5 else -55}
	match area:
		"conduit": return {"vault":-14,"water":-19,"pump":-21+pos.x/100}
		"pumps":
			if !blackout(): return {"vault":-17,"pump":-13,"water":-23}
			return {"vault":-18,"torrent":-60+drain_level()*53,"water":-25 if done("drained") else -52}
		"sluice": return {"vault":-16,"torrent":-30+drain_level()*23,"water":-14}
		"station":
			var near_car=clampf(1-absf(pos.x-tram_position())/390,0,1)
			return {"rain":-11,"city":-21,"street":-17,"motor":-44+near_car*28,"water":-60+smoothstep(0,123,lift)*48,"wheels":-57+near_car*40 if clock_at("call")>10.2 else -60}
		"south": return {"rain":-12,"street":-14,"city":-21,"motor":-15 if done("manual") else -31}
		"ride": return {"rain":-20,"motor":-16,"wheels":-10,"city":-26}
	return {}

func floor_at(x,y):
	match area:
		"conduit": return (x<=484 and y<=169) or (x>=392 and x<=484) or (x>=392 and y>=280)
		"sluice": return (x>=473 and y<=166) or (x>=473 and x<=557) or (x<=557 and y>=278)
		"south": return x<714 and (x<590 or y<157)
	return super.floor_at(x,y)

func keep_clear():
	var car_center=-1000
	match area:
		"street": car_center=121
		"yard": car_center=282
		"station": car_center=tram_position()
		"south": car_center=escape_car_x()
	var apron=1.0-smoothstep(121,151,absf(pos.x-car_center))
	if apron>0: pos.y=maxf(pos.y,lerpf(117,RAIL_TOP+8,apron))
	var people=[]
	match area:
		"pumps":
			if !done("terry"): people=[[438,105],[115,107],[83,116]]
			elif done("drained"): people=[[190,111]]
			elif danger(): people=[[578,105]]
		"sluice":
			if pos.y>270: people=[[105,276]]
		"station":
			if !done("air"): people=[[157,146],[654,110]]
			else: people=[[1580,117],[1853,117],[2126,117]]
			if pos.y>=275: people.append([1210,261])
		"south":
			if !done("manual"): people=[[390,116]]
			if pos.x>562: pos.y=maxf(pos.y,139)
		"ride": people=[[66,134],[125,134],[214,134],[263,134],[451,134],[625,134]]
	for person in people:
		var w=clampf((31-absf(pos.x-person[0]))/14.0,0,1)
		if w>0: pos.y=maxf(pos.y,person[1]+35*w)

func to_area(destination,x,y,clip="steel"):
	travel(destination,x,y)
	play(clip,-10)
	checkpoint(true)

func take_action():
	if !late_game():
		super.take_action()
		return
	var spot=nearby()
	if !spot: return
	var id=spot[0]
	if inspect_id==id and lines:
		remaining=0.01
		return
	inspect_id=id
	face=1 if pos.x<spot[1] else -1
	back_facing=pos.y>spot[2]+10
	match id:
		"depot":
			to_area("yard",1394,140,"metal1")
			return
		"dial": say("Intake gauge","Pump 03  /  Water below the red line.\nSomeone has been oiling the bearings.")
		"blankets": say("Dry ledge","Six bedrolls. Tram tickets pinned to\neach one. Every name is crossed out.")
		"intake":
			to_area("pumps",49,145)
			return
		"return_pipe":
			to_area("conduit",874,313)
			return
		"refuge": say("Traveller","They took our keys. Terry got us past\nthe nest. We sleep above the waterline.")
		"turbine": say("Pump 03","A brass seal and the missing spanner\nfrom Terry's workbench.")
		"grid": say("Power distribution","Hospital  /  Steady supply\nPump 03   /  Disconnected" if blackout() else "Hospital  /  Intermittent supply\nPump 03   /  Running")
		"sealed": say("Bypass","The release chain is padlocked.\nThe operator has the key.")
		"terry":
			clocks.failure=0.0
			say("Terry","Kate sent you? I left by choice.\nThey struck me off for helping people.",true,4.8)
			say("Terry","I keep the water below the nest.\nThey let our people through.",false,5.4)
		"escape":
			flags.escaped=true
			reset_fight()
			to_area("sluice",723,139)
			say("Terry","The old sluice is below us. Gravity.\nWe can drain this without cutting power.")
			checkpoint()
			return
		"valve":
			clocks.drain=0.0
			play("ratchet",-13,0.83)
			say("Terry","I've got the other wheel. Now!")
		"ladder":
			to_area("pumps",400,147,"metal1")
			say("Terry","The stairs are clear. The hospital's\nstill lit. Get everyone up to River Stop.")
			checkpoint()
			return
		"surface":
			flags.surface=true
			to_area("station",711,144,"door")
			say("City office","Evacuation complete. All remaining\ntram services have been cancelled.",true,4.6,"evac")
			play("speaker",-22)
			checkpoint()
			return
		"platform": say("River Stop","07  /  SERVICE CANCELLED\nNo further departures.")
		"guard": say("Patrol","There's no list tonight. I sent my father\nup to the tram. Go on.")
		"neighbors": say("14 Mill Street","A family is leaving the vacant building.\nOne of them has Terry's jacket.")
		"archive": say("Registry","District cleared.\nResidents awaiting transfer  /  0")
		"driver_kate":
			say("Kate","Terry's alive? Good. I've got a tram.\nNobody knows we're still running.")
			say("Kate","The loudspeaker has a backup switch.\nUnder the sign at River Stop.",false)
		"radio":
			clocks.call=0.0
			flags.air=true
			play("lever",-6)
			say("Kate  /  River Stop","This is Kate on line seven. Tram 207\nis waiting at River Stop.",true,4.9)
			say("Kate  /  River Stop","Forget the list. If you can hear me,\ncome down. We'll take everyone.",false,4.25)
		"link":
			if !done("air"):
				say("Yard attendant","Nobody can hear the tram. The local PA\nswitch is back under the stop sign.")
				return
			if !done("cancelled"):
				say("Terry","The last passengers are still boarding.")
				return
			to_area("south",74,145,"metal1")
			say("Kate","They've cut the gate motor.\nCan you get the crossing open?")
			checkpoint()
			return
		"boarding": say("Terry","Everyone's here. The old handwheel\nstill works. You saw them use it.")
		"south_gate":
			if done("manual"):
				say("South crossing","Locked open. The tram is waiting.")
				return
			flags.manual=true
			clocks.crossing=0.0
			play("gate",-10)
			say("Kate","That's it. I'll pull up beside you.")
		"board":
			flags.board=true
			flags.finished=false
			to_area("ride",553,165,"slide")
			play("depart",-15)
			checkpoint()
			return
		"rider": say("Passenger","My daughter's asleep. It's the first\ntime she hasn't needed the light on.")
		"glass":
			flags.finished=true
			unlock_arena()
			checkpoint()
			final_time=0.0
			mode="end"
			play("bell",-19,0.77)
			return
	flags[id]=true
	refresh()
	checkpoint(true)

func advance_clock(id,delta):
	var old=clock_at(id)
	clocks[id]=maxf(old,0.0)+delta
	return old

func tick(delta,dir,sprint=false):
	super.tick(delta,dir,sprint)
	if !late_game(): return
	if area=="pumps":
		pump_tick(delta,dir)
	if area=="sluice" and done("valve") and !done("drained"):
		var before=advance_clock("drain",delta)
		if before<1.6 and clocks.drain>=1.6: play("splash",-3,0.8)
		if clocks.drain>=5.6:
			flags.drained=true
			play("gong",-16)
			say("Terry","The level's falling. Take the ladder\nback to the pump hall.")
			checkpoint(true)
	if area=="station" and done("air"):
		var before=advance_clock("call",delta)
		if before<0.7 and clocks.call>=0.7: play("speaker",-20)
		if pos.x>970 and pos.x<1430: advance_clock("let_pass",delta)
		if pos.x>1460: advance_clock("families",delta)
		if before<10.0 and clocks.call>=10.0:
			flags.cancelled=true
			play("relay",-10)
			play("bell",-19,1.08)
			say("City office","Service cancelled. South Crossing\nhas been disconnected.",true,3.8,"cancel")
			say("Kate  /  Radio","We're full. Meet us past Mill Street,\nat the handwheel in the tram yard.",false,4.8)
			checkpoint(true)
	if area=="south" and done("manual"):
		var before=advance_clock("crossing",delta)
		if before<1.7 and clocks.crossing>=1.7: play("depart",-14)
		if before<5.0 and clocks.crossing>=5.0:
			play("bell",-13)
			say("Kate","Get in. I'll wait for you.")
			checkpoint(true)
	refresh()


func reset_fight():
	swarm.clear()
	sparks.clear()
	health=MAX_HP
	immunity=0.0
	next_bug=0.0
	bug_index=0
	strike=0
	aim=Vector2.LEFT
	hit_dir=aim
	held_attack=false

func begin():
	reset_fight()
	super.begin()

func resume_save():
	reset_fight()
	super.resume_save()
	if danger():
		# Never restore an insect on top of a freshly loaded player.
		immunity=2.0
		next_bug=0.6
	refresh()

func retry():
	reset_fight()
	mode="play"
	travel("pumps",432,146)
	if done("bypass"):
		immunity=2.0
		next_bug=1.0
		say("Terry","The bypass is open! Get to the east door.")
	else:
		clocks.failure=SURGE-2.7
		flags.erase("surge")
		say("Terry","I'll get the bypass open.\nKeep them back!",true,2.7)
	checkpoint()

func pump_tick(delta,dir):
	if done("drained"): return
	if !done("terry"):
		if pos.x>78:
			var last=advance_clock("passage",delta)
			if last<1.3 and clocks.passage>=1.3: play("chitter",-2)
		return
	var before=advance_clock("failure",delta)
	var now=clock_at("failure")
	if before<CUT and now>=CUT:
		flags.cut=true
		play("relay",-10,0.8)
		say("Grid control","Diverting pump power to the hospital.\nLower passage declared vacant.",true,3.9,"dispatch")
		checkpoint()
	if before<CUT+1.6 and now>=CUT+1.6:
		play("splash",-3)
		play("warning",-14)
	if before<SURGE and now>=SURGE:
		flags.surge=true
		reset_fight()
		play("hiss",-6)
		say("Terry","The nest is flooding! Hold them off.\nI'll open the east bypass.",true,3.2)
		checkpoint()
	if before<SAFE-2.3 and now>=SAFE-2.3: play("ratchet",-16)
	if before<SAFE and now>=SAFE:
		flags.bypass=true
		play("gong",-11)
		say("Terry","East door! Leave them. Come through!",true,2.6)
		checkpoint()
	if danger(): swarm_tick(delta,dir)

func spawn_bug():
	# Tendrils appear at the wet edge before an insect commits to its leap.
	var y=105+(bug_index*37)%77
	var x=clampf(pos.x-159,24,380)
	if bug_index%3==2 or pos.x<146: x=clampf(pos.x+148,216,650)
	swarm.append({"p":Vector2(x,y),"state":"rise","wait":0.55,"v":Vector2.ZERO,"seed":bug_index})
	bug_index+=1
	play("scrape",-18,0.9+0.07*(bug_index%4))

func attack():
	if !danger() or strike>0 or mode!="play": return
	strike=0.43
	hit_dir=aim
	play("swing",-10)
	for bug in swarm:
		if bug.state in ["fall","rise"]: continue
		var d=bug.p-pos
		if d.length()<=51 and (d.dot(hit_dir)>=d.length()*0.32 or d.length()<18):
			bug.state="fall"
			bug.v=hit_dir*110
			bug.wait=0.34
			play("shell",-15)
			for i in 6:
				sparks.append([bug.p+Vector2(0,-6),Vector2.from_angle(i*TAU/6)*48,0.24])

func swarm_tick(delta,dir):
	immunity=maxf(0,immunity-delta)
	strike=maxf(0,strike-delta)
	next_bug-=delta
	if dir!=Vector2.ZERO:
		aim=Vector2(sign(dir.x),0) if absf(dir.x)>=absf(dir.y) else Vector2(0,sign(dir.y))
	if next_bug<=0 and swarm.size()<5:
		spawn_bug()
		next_bug=1.55 if !done("bypass") else 2.8
	if held_attack:
		if dir==Vector2.ZERO and strike<=0:
			var closest=58.0
			for bug in swarm:
				if bug.state in ["fall","rise"]: continue
				var offset=bug.p-pos
				if offset.length()<closest:
					closest=offset.length()
					aim=Vector2(sign(offset.x),0) if absf(offset.x)>=absf(offset.y) else Vector2(0,sign(offset.y))
					if aim.x!=0: face=sign(aim.x)
		attack()
	for i in range(sparks.size()-1,-1,-1):
		var s=sparks[i]
		s[0]+=s[1]*delta
		s[2]-=delta
		if s[2]<=0: sparks.remove_at(i)
	for i in range(swarm.size()-1,-1,-1):
		var bug=swarm[i]
		bug.wait-=delta
		var d=pos-bug.p
		match bug.state:
			"rise","rest":
				if bug.wait<=0: bug.state="hunt"
			"hunt":
				var step=d.normalized()*(34+bug.seed%4*4)
				for other in swarm:
					var gap=bug.p-other.p
					if gap.length()>0.01 and gap.length()<20: step+=gap.normalized()*23
				bug.p+=step*delta
				if d.length()<52:
					bug.state="warn"
					bug.wait=0.65
					bug.v=d.normalized()*216
					if bug.v.is_zero_approx(): bug.v=Vector2.RIGHT*216
			"warn":
				if bug.wait<=0:
					bug.state="leap"
					bug.wait=0.3
					play("scrape",-16,1.3)
			"leap":
				bug.p+=bug.v*delta
				var contact=bug.p.distance_to(pos)<17
				if contact and immunity<=0:
					health-=1
					immunity=1.35
					play("hurt",-10)
					if health<=0:
						mode="retry"
						return
				if contact or bug.wait<=0:
					bug.state="rest"
					bug.wait=1.05
			"fall":
				bug.p+=bug.v*delta
				if bug.wait<=0:
					swarm.remove_at(i)
					continue
		bug.p=bug.p.clamp(Vector2(19,98),Vector2(656,186))

