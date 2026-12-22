extends "res://rooms.gd"
# This scene owns a whole run. It never advances the campaign clock or calls checkpoint.
signal leave
signal sound(clip, volume, pitch)
signal result(wave, score, kills)

enum { BAR, PISTOL, SHOTGUN, SMG }
enum { COMMON, RUNNER, VENOM, BRUTE }
enum { ARRIVE, STALK, COIL, FLY, REST }
const BEAT=0.8
const CAP=[0,12,6,30]
const DELAY=[0.39,0.245,0.79,0.092]
const LOAD=[0.0,1.02,0.46,1.5]
const FIRE=["swing","pistol","shotgun","smg"]
const LOAD_FX=["","pistol_reload","shell_in","smg_reload"]
const BARREL=[0,18,33,26]
const SIZE=[1.0,0.86,1.12,1.72]
const RED=0xff593f
const MINT=0x5df4ce
const ACID=0xb3ec62
const PORTS=[Vector2(12,101),Vector2(372,169),Vector2(117,78),Vector2(372,101),Vector2(12,169),Vector2(267,78)]
const MAX_LIFE=100
const DT=1.0/90
var records=[0,0,0]
var state="ready"
var paused=false
var timer=0.0
var accumulated=0.0
var wave=0
var kills=0
var score=0
var chain=0
var combo_time=0.0
var todo=[]
var spawn_in=0.0
var mobs=[]
var pools=[]
var drops=[]
var effects=[]
var traces=[]
var player=Vector2(192,139)
var look=Vector2.RIGHT
var facing=1
var walk=0.0
var stride=0.0
var life=MAX_LIFE
var immune=0.0
var gun=PISTOL
var mag=CAP.duplicate()
var spare=[0,0,12,90]
var cooldown=0.0
var reload_left=0.0
var pump_left=0.0
var flash=0.0
var hit_ping=0.0
var last_hit=Vector2.ZERO
var kick=0.0
var swap=0.0
var swing=0.0
var impact_index=0
var swing_axis=Vector2.RIGHT
var swing_face=1
var cursor=Vector2.ZERO
var mouse_aim=false
var buffered=0.0
var message=""
var hint_time=0.0
var rng=RandomNumberGenerator.new()
var opening_best=0
var shake=0.0

const MUSIC=[preload("res://audio/HL2_song16.mp3"),preload("res://audio/HL2_song20_submix4.mp3")]
const TRACK_GAIN=[-7.0,-5.0]
var music=AudioStreamPlayer.new()
var track=-1

func next_track(opening=false):
	if state not in ["fight","break"]: return
	track=(track+1)%MUSIC.size()
	music.stream=MUSIC[track]
	var on_go=opening and track==0
	music.volume_db=TRACK_GAIN[track] if on_go else -30.0
	music.play()
	music.stream_paused=paused

func _ready():
	add_child(music)
	music.finished.connect(next_track)
	make_ink()
	rng.randomize()
	start_run()

func fx(clip,db=-10.0,pitch=1.0):
	sound.emit(clip,db,pitch)

func pause_run():
	if state in ["ready","dead"]: return
	paused=true
	music.stream_paused=true
	buffered=0
	queue_redraw()

func finish_run():
	if wave>0:
		records=[maxi(records[0],wave),maxi(records[1],score),maxi(records[2],kills)]
		result.emit(wave,score,kills)

func start_run():
	opening_best=records[1]
	wave=0
	kills=0
	score=0
	chain=0
	combo_time=0
	life=MAX_LIFE
	immune=0
	player=Vector2(192,139)
	look=Vector2.RIGHT
	facing=1
	walk=0
	stride=0
	mag=CAP.duplicate()
	spare=[0,0,12,90]
	reload_left=0
	cooldown=0
	pump_left=0
	swap=0
	swing=0
	buffered=0
	shake=0
	kick=0
	flash=0
	hit_ping=0
	hint_time=0
	mobs.clear()
	effects.clear()
	traces.clear()
	drops.clear()
	pools.clear()
	paused=false
	state="ready"
	timer=2*BEAT
	todo.clear()

func begin_wave():
	wave+=1
	timer=0.0
	state="fight"
	if wave==1: next_track(true)
	todo.clear()
	var count=mini(5+wave*2,36)
	for i in count:
		var species=COMMON
		if wave>=3 and (i+wave)%5==0: species=VENOM
		elif wave>=2 and i%3==1: species=RUNNER
		todo.append(species)
	if wave%5==0: todo.push_front(BRUTE)
	spawn_in=0.38
	fx("gong",-16,0.9 if wave%5 else 0.63)
	if wave%5==0: fx("crab_heavy",-13,0.84)
	finish_run()

func cleared():
	state="break"
	timer=4.5
	score+=wave*100
	life=mini(MAX_LIFE,life+15)
	spare[SHOTGUN]=mini(30,spare[SHOTGUN]+4)
	spare[SMG]=mini(150,spare[SMG]+18)
	pools.clear()
	fx("supply",-12)
	start_reload()
	finish_run()

func on_key(key):
	if paused:
		if key==KEY_Q: leave.emit()
		elif key in [KEY_ESCAPE,KEY_ENTER,KEY_KP_ENTER,KEY_SPACE]:
			paused=false
			music.stream_paused=false
			fx("switch")
		return
	if key==KEY_ESCAPE:
		if state in ["ready","dead"]: leave.emit()
		else: pause_run()
		return
	if key in [KEY_ENTER,KEY_KP_ENTER]:
		if state=="dead" and timer<=0: start_run()
		elif state=="break": begin_wave()
		return
	if state=="dead": return
	if key>=KEY_1 and key<=KEY_4: equip(key-KEY_1)
	if key==KEY_Q: equip((gun+1)%4)
	if state=="ready": return
	if key==KEY_R: start_reload()
	if key==KEY_SPACE:
		mouse_aim=false
		buffered=0.13

func pointer_input(event):
	if paused or state=="dead": return
	cursor=event.position
	if event is InputEventMouseButton and event.pressed:
		if event.button_index==MOUSE_BUTTON_WHEEL_UP: equip(posmod(gun-1,4))
		if event.button_index==MOUSE_BUTTON_WHEEL_DOWN: equip((gun+1)%4)
		if event.button_index==MOUSE_BUTTON_LEFT and state!="ready":
			mouse_aim=true
			buffered=0.13
	elif event is InputEventMouseMotion and event.relative.length_squared()>0.0:
		mouse_aim=true

func update_input(delta):
	var move=Vector2.ZERO
	for pair in [[KEY_A,KEY_LEFT,Vector2.LEFT],[KEY_D,KEY_RIGHT,Vector2.RIGHT],[KEY_W,KEY_UP,Vector2.UP],[KEY_S,KEY_DOWN,Vector2.DOWN]]:
		if Input.is_physical_key_pressed(pair[0]) or Input.is_physical_key_pressed(pair[1]):
			move+=pair[2]
	var space=Input.is_physical_key_pressed(KEY_SPACE)
	var click=Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT)
	if space: mouse_aim=false
	elif click: mouse_aim=true
	advance(delta,move,Input.is_key_pressed(KEY_SHIFT),space or click)

func advance(delta,move,fast,fire):
	if paused: return
	if music.playing:
		var gain=TRACK_GAIN[track]
		if state=="break": gain-=6.0
		if state=="dead": gain=-65.0
		music.volume_db=move_toward(music.volume_db,gain,delta*(42 if state=="dead" else 19))
		if music.volume_db<=-64: music.stop()
	accumulated+=delta
	while accumulated>=DT:
		accumulated-=DT
		t+=DT
		if state=="ready":
			timer-=DT
			if timer<=0:
				begin_wave()
				timer=0.55
			continue
		if state=="fight": timer=maxf(0,timer-DT)
		if state=="dead":
			timer=maxf(0,timer-DT)
			continue
		step_run(move,fast,fire)
	queue_redraw()

func hint(text):
	message=text
	hint_time=1.25

func equip(slot):
	if slot==gun: return
	gun=slot
	reload_left=0
	pump_left=0
	swing=0
	kick=0
	flash=0
	swap=0.18
	buffered=0
	fx("select_gun",-11)
	if state!="ready" and gun>PISTOL and mag[gun]+spare[gun]==0:
		hint("Empty  /  2  Pistol")

func start_reload():
	if gun==BAR or reload_left>0 or mag[gun]>=CAP[gun]: return
	if gun!=PISTOL and spare[gun]<=0: return
	if gun==SHOTGUN and cooldown>0.15: return
	reload_left=LOAD[gun]
	fx(LOAD_FX[gun],-12)

func load_round():
	var n=CAP[gun]-mag[gun]
	if gun!=PISTOL:
		if gun==SHOTGUN: n=1
		n=mini(spare[gun],n)
		spare[gun]-=n
	mag[gun]+=n
	if gun==SHOTGUN: start_reload()

func limit(p,edge=14.0):
	return p.clamp(Vector2(edge,80),Vector2(384-edge,187))

func step_run(move,fast,fire):
	var prev=player
	player=limit(player+move.normalized()*(129.0 if fast else 85.0)*DT)
	if player!=prev:
		var before=floori(stride/PI)
		stride+=prev.distance_to(player)*0.143
		walk=sin(stride)
		if floori(stride/PI)!=before: fx("metal"+str(1+before%4),-21)
	else: walk=0
	immune=maxf(0,immune-DT)
	shake=maxf(0,shake-DT*19)
	flash=maxf(0,flash-DT)
	hit_ping=maxf(0,hit_ping-DT)
	kick=maxf(0,kick-DT*7.0)
	swing=maxf(0,swing-DT)
	swap=maxf(0,swap-DT)
	cooldown=maxf(0,cooldown-DT)
	hint_time=maxf(0,hint_time-DT)
	combo_time=maxf(0,combo_time-DT)
	if combo_time<=0: chain=0
	if pump_left>0:
		pump_left-=DT
		if pump_left<=0: fx("pump_action",-10,1.16)
	if reload_left>0:
		reload_left=maxf(0,reload_left-DT)
		if reload_left<=0: load_round()
	if state=="break":
		timer-=DT
		if timer<=0: begin_wave()
	if state=="fight":
		spawn_in-=DT
		if spawn_in<=0 and todo and mobs.size()<mini(4+wave,16): spawn()
	var target=auto_target()
	var held=fire or buffered>0
	# Keep the muzzle on the victim through recoil, even if the shot killed it.
	if flash>0 or swing>0.15:
		pass
	elif mouse_aim:
		look=(cursor-origin()).normalized()
		if look==Vector2.ZERO: look=Vector2.RIGHT
	elif target!=null:
		look=origin().direction_to(body(target))
		if look==Vector2.ZERO: look=Vector2.RIGHT
	elif move!=Vector2.ZERO: look=move.normalized()
	if absf(look.x)>0.05: facing=1 if look.x>0 else -1
	if held and cooldown<=0 and swap<=0:
		if gun==SHOTGUN and mag[gun]>0 and reload_left>0 and state=="fight" and (mouse_aim or target!=null):
			reload_left=0
		if reload_left<=0 and (mouse_aim or target!=null or gun==BAR or buffered>0):
			shoot()
	buffered=maxf(0,buffered-DT)
	if gun!=BAR and cooldown<=0 and (mag[gun]==0 or state=="break"): start_reload()
	update_effects()
	update_pickups()
	for m in mobs:
		think(m)
		if state=="dead": return
	for pool in pools:
		pool.life-=DT
		if pool.life>0.25 and player.distance_to(pool.p)<pool.radius and immune<=0:
			wound(9)
			if state=="dead": return
	pools=pools.filter(func(pool):return pool.life>0)
	if state=="fight" and !todo and !mobs: cleared()

func origin():
	return player+Vector2(0,-18)

func body(m):
	return m.p-Vector2(0,8*SIZE[m.kind]+m.z)

func auto_target():
	var best=null
	var distance=INF
	for m in mobs:
		if m.phase==ARRIVE: continue
		var d=player.distance_to(m.p)
		if gun!=BAR and m.phase==FLY: d*=0.65
		if d<distance:
			distance=d
			best=m
	return best

func shoot():
	buffered=0
	if gun!=BAR and mag[gun]==0:
		start_reload()
		if reload_left<=0:
			fx("empty",-13)
			hint("Empty  /  2  Pistol")
			cooldown=0.42
		return
	cooldown=DELAY[gun]
	fx(FIRE[gun],[-8,-12,-15,-17][gun],rng.randf_range(0.96,1.04))
	if gun==BAR:
		swing=DELAY[BAR]
		swing_axis=look
		swing_face=facing
		var connected=false
		for m in mobs.duplicate():
			var off=body(m)-origin()
			if m.phase!=ARRIVE and off.length()<43+SIZE[m.kind]*7 and (off.length()<19 or off.dot(look)>off.length()*0.16):
				hit(m,5,off.normalized())
				connected=true
		if connected:
			fx(["bar_hit","bar_hit2","bar_hit3"][impact_index],-8,0.93)
			impact_index=(impact_index+1)%3
		return
	mag[gun]-=1
	kick=1.0
	flash=0.074
	shake=[0,0.65,2.4,0.85][gun]
	if gun==SHOTGUN: pump_left=0.29
	var muzzle=origin()+look*(BARREL[gun]+2)
	var eject=origin()+look*8
	particle(eject,Vector2(-facing*rng.randf_range(30,80),-rng.randf_range(39,77)),0.48,0xffcb6d,2)
	var rays=7 if gun==SHOTGUN else 1
	for i in rays:
		var spread=(i-3)*0.085 if gun==SHOTGUN else (rng.randf_range(-0.032,0.032) if gun==SMG else 0.0)
		var d=look.rotated(spread)
		var distance=198.0 if gun==SHOTGUN else 450.0
		var victim=null
		for m in mobs:
			if m.phase==ARRIVE: continue
			var off=body(m)-origin()
			var front=off.dot(d)
			var radius=10*SIZE[m.kind]
			if front>=-radius*0.3 and front<distance and absf(off.cross(d))<=radius:
				victim=m
				distance=front
		var end=origin()+d*distance
		if distance>BARREL[gun]: traces.append({"a":muzzle,"b":end,"life":0.074})
		if victim:
			hit(victim,3 if gun==PISTOL else 2,d)

func particle(p,v,duration,color,size):
	effects.append({"p":p,"v":v,"life":duration,"color":color,"size":size})

func burst(p,color,n):
	for i in n:
		particle(p,Vector2(rng.randf_range(-79,79),rng.randf_range(-110,25)),rng.randf_range(0.13,0.38),color,rng.randi_range(1,3))

func update_effects():
	for i in range(traces.size()-1,-1,-1):
		traces[i].life-=DT
		if traces[i].life<=0: traces.remove_at(i)
	for i in range(effects.size()-1,-1,-1):
		var e=effects[i]
		e.life-=DT
		e.p+=e.v*DT
		e.v.y+=300*DT
		if e.life<=0: effects.remove_at(i)

func spawn():
	var kind=todo.pop_front()
	var choices=[]
	for port in PORTS:
		if player.distance_to(port)<105: continue
		var free=true
		for other in mobs:
			if port.distance_to(other.p)<32: free=false
		if free: choices.append(port)
	if !choices:
		todo.push_front(kind)
		spawn_in=0.15
		return
	var p=choices[rng.randi_range(0,choices.size()-1)]
	var hp=[4,3,7,36][kind]+mini(4,floori(wave/6.0))
	if kind==BRUTE: hp+=wave*2
	mobs.append({"kind":kind,"p":p,"start":p,"end":p,"hp":hp,"max_hp":hp,"z":0.0,
		"phase":ARRIVE,"wait":0.65,"step":0.0,"hit":0.0,"connected":false})
	# Gates open in staggered groups so that even a fast gun has to pick a side.
	var group=mini(5,2+floori(wave/3.0))
	var beat=maxf(0.61,1.52-0.085*wave)
	spawn_in=beat*rng.randf_range(0.84,1.16) if todo.size()%group==0 else maxf(0.13,0.27-wave*0.014)
	if kind==BRUTE: spawn_in=0.72
	fx("crab_venom" if kind==VENOM else "crab_call",-18,rng.randf_range(0.84,1.18))

func hit(m,damage,direction):
	m.hp-=damage
	hit_ping=0.105
	last_hit=body(m)
	m.hit=0.1
	var blood=ACID if m.kind==VENOM else 0xff9749
	burst(body(m),blood,3)
	if m.hp>0:
		if m.phase in [STALK,REST] and m.kind!=BRUTE:
			m.p=limit(m.p+direction*(9 if gun==BAR else 2),11*SIZE[m.kind])
		return
	kills+=1
	chain+=1
	combo_time=2.1
	score+=[100,140,200,1000][m.kind]*multiplier()
	mobs.erase(m)
	burst(body(m),blood,13)
	fx("crab_dead",-14,0.65 if m.kind==BRUTE else rng.randf_range(0.93,1.2))
	if m.kind==VENOM: acid(m.p)
	if m.kind==BRUTE or kills%7==0:
		var med=m.kind==BRUTE or (kills%14==0 and life<100)
		drops.append({"med":med,"p":limit(m.p,21),"life":10.0})

func multiplier():
	return mini(5,1+floori(chain/3.0))

func acid(p):
	pools.append({"p":p,"life":3.35,"radius":15.0})
	fx("hiss",-19,1.36)

func update_pickups():
	for i in range(drops.size()-1,-1,-1):
		var item=drops[i]
		item.life-=DT
		if item.life<=0:
			drops.remove_at(i)
		elif player.distance_to(item.p)<19:
			if item.med:
				if life>=MAX_LIFE: continue
				life=mini(MAX_LIFE,life+30)
				hint("+30 HP")
				fx("heal")
			else:
				spare[SHOTGUN]=mini(30,spare[SHOTGUN]+4)
				spare[SMG]=mini(150,spare[SMG]+15)
				hint("+4 SHELLS   +15 SMG")
				fx("supply",-15,1.34)
			drops.remove_at(i)

func think(m):
	m.hit=maxf(0,m.hit-DT)
	m.wait-=DT
	var k=m.kind
	match m.phase:
		ARRIVE,REST:
			if m.wait<=0: m.phase=STALK
		STALK:
			var dir=m.p.direction_to(player)
			var speed=[41,83,37,35][k]+minf(37,wave*2.7)
			for other in mobs:
				if other==m or other.phase==FLY: continue
				var diff=m.p-other.p
				var dist=diff.length()
				var space=12*(SIZE[k]+SIZE[other.kind])
				if dist>0 and dist<space: dir+=diff.normalized()*(space-dist)*0.065
			m.p=limit(m.p+dir.limit_length(1)*speed*DT,11*SIZE[m.kind])
			m.step+=speed*DT*0.27
			if m.p.distance_to(player)<[78,94,105,117][k]:
				m.phase=COIL
				m.wait=[0.49,0.34,0.59,0.88][k]
				m.start=m.p
				m.end=limit(player+m.p.direction_to(player)*6,12)
				fx("crab_fast" if k==RUNNER else "crab_jump",-14,0.59 if k==BRUTE else 1.0+k*0.11)
		COIL:
			if m.wait<=0:
				m.phase=FLY
				m.wait=flight(k)
				m.connected=false
		FLY:
			var f=clampf(1-m.wait/flight(k),0,1)
			m.p=m.start.lerp(m.end,f)
			m.z=sin(f*PI)*(34 if k==BRUTE else 23)
			if f>0.38 and !m.connected and k!=BRUTE and player.distance_to(m.p)<16:
				m.connected=true
				wound([17,12,22][k])
			if m.wait<=0:
				m.z=0
				m.phase=REST
				m.wait=[0.71,0.48,1.03,1.3][k]
				if k==VENOM: acid(m.p)
				if k==BRUTE:
					shake=3.0
					fx("gate",-10,1.6)
					burst(m.p,0xf2bc76,22)
					if player.distance_to(m.p)<39: wound(35)

func flight(kind):
	return [0.34,0.25,0.41,0.56][kind]

func wound(amount):
	if immune>0 or state!="fight": return
	life=maxi(0,life-amount)
	immune=0.85
	shake=2.7
	chain=0
	fx("crab_bite",-8)
	fx("hurt",-11)
	if life<=0:
		state="dead"
		timer=0.55
		shake=0
		finish_run()
		fx("relay",-10,0.71)
