extends "res://arena_rules.gd"

# Side views share the same grip and barrel axis in the loadout and during play.
func draw_gun(id,slide=0,feed=0,loading=0.0):
	var metal=0x6a808a
	var high=0xb5c6c3
	var dark=0x202c3b
	var black=0x070b14
	if id==PISTOL:
		poly([2,0,9,0,6,10,0,10],black)
		b(3,3,3,5,0x684338)
		for y in [4,6]: b(3,y,3,1,0xc17a45)
		b(2,7,4,2+round(loading*5),dark)
		b(1,8+round(loading*5),5,2,metal)
		b(5,1,6,5,black)
		b(7,2,3,2,0x606468)
		b(0,-3,18,6,black)
		b(1,-2,16,2,metal)
		b(0-slide,-4,17,5,black)
		b(1-slide,-3,15,3,metal)
		b(1-slide,-3,15,1,high)
		for i in 3: b(2-slide+i*2,-2,1,2,dark)
		b(9-slide,-3,4,1,dark)
		b(14-slide,-5,2,1,GOLD)
		b(2-slide,-5,3,1,black)
		b(12,1,4,1,0x926142)
	elif id==SHOTGUN:
		# Walnut butt, steel receiver, tube magazine and ribbed sliding fore-end.
		poly([-11,0,1,-2,6,1,0,5,-11,8],black)
		poly([-9,1,2,-1,4,1,-9,6],0x954324)
		l(-9,1,0,0,0xe68b48)
		b(-12,0,3,8,black)
		b(-11,1,1,6,metal)
		b(3,-2,30,4,black)
		b(9,-1,23,1,high)
		b(30,-3,2,1,RED)
		b(11,2,19,3,black)
		b(12,2,17,1,metal)
		b(0,-3,12,8,black)
		b(1,-2,10,5,0x586776)
		b(1,-2,10,1,high)
		b(3,-1,6,2,black)
		b(5,0,4,1,0xd18c52)
		# Narrow wrist of the stock behind the trigger guard.
		poly([-4,2,2,2,1,7,-5,9],black)
		b(-3,3,4,4,0x91482d)
		b(2,4,6,3,black)
		b(3,4,4,2,0x977260)
		b(14-feed,1,12,6,black)
		b(15-feed,2,10,4,0xba5e2a)
		for i in 5: b(15-feed+i*2,3,1,3,0x69312a)
		b(15-feed,2,10,1,0xffac56)
		if loading>0:
			b(6,5+5*loading,7,3,0xea4532)
			b(6,5+5*loading,2,3,GOLD)
	elif id==SMG:
		b(-9,-2,12,3,black)
		b(-9,-1,10,1,metal)
		b(-10,-2,3,8,black)
		l(-8,4,1,0,metal)
		b(0,-4,23,9,black)
		b(1,-3,14,5,0x415867)
		b(2,-3,12,1,high)
		b(3,-2,6,2,black)
		b(4-slide,-2,3,1,metal)
		b(2,-6,9,2,black)
		b(4,-7,4,2,0x748688)
		b(5,-6,3,1,MINT)
		b(16,-3,5,6,dark)
		for i in 3: b(15+2*i,-2,1,3,metal)
		b(17,4,5,5,black)
		b(18,4,3,4,metal)
		b(21,-2,5,4,black)
		b(22,-1,3,1,high)
		b(20,-5,2,1,high)
		b(2,3,5,7,black)
		b(3,4,2,5,0x624b3c)
		var dy=round(8*loading)
		poly([9,3+dy,15,3+dy,18,11+dy,12,12+dy],black)
		l(11,4+dy,13,10+dy,metal)
		b(12,9+dy,4,1,GOLD)
		b(1,1,5,1,0xd96532)

# Thumb and fingers are drawn in weapon space, just like the moving parts.
func trigger_hand(x,y):
	b(x-4,y-2,7,6,0x080f19)
	b(x-3,y-1,5,4,0x303d48)
	b(x-3,y-2,4,2,0x687883)
	b(x-4,y,2,3,0xdc712c)
	b(x+1,y-2,4,1,0x9ca9a2)
	for dy in [0,2]: b(x,y+dy,3,1,0x71818b)

func palm_under(x,y):
	b(x-4,y-1,8,5,DARK)
	b(x-3,y,6,3,0x45535e)
	b(x-4,y+1,2,2,0xef8638)
	for dx in [-2,0,2]:
		b(x+dx,y-2,2,4,0x1d2831)
		b(x+dx,y-2,1,3,0x99a59d)

func firearm_pose():
	var loading=sin(PI*reload_left/LOAD[gun])
	var rack=roundi(5*sin(PI*clampf((0.52-cooldown)/0.31,0,1))) if gun==SHOTGUN else 0
	var recoil=kick*(1.0-flash/0.074)
	var angle=look.angle()+facing*(loading*0.36+swap*3.1-recoil*[0,0.20,0.24,0.09][gun])
	var reach=5.0-3*kick
	var grip:Vector2
	var brace:Vector2
	var feed:Vector2
	var bend=5.0
	match gun:
		PISTOL:
			# Both hands wrap the grip, with the off hand bracing the heel.
			reach+=4-3*loading
			grip=Vector2(4,5)
			brace=Vector2(5,8)
			feed=Vector2(3,9+loading*5)
			bend=3.0
		SHOTGUN:
			grip=Vector2(-1,4)
			brace=Vector2(19-rack,6)
			feed=Vector2(8,7+5*loading)
			bend=6.0
		SMG:
			grip=Vector2(4,5)
			brace=Vector2(19,6)
			feed=Vector2(14,9+8*loading)
			bend=4.0
	brace=brace.lerp(feed,smoothstep(0,0.72,loading)).round()
	var pivot=(origin()+look*reach-Vector2(0,round(absf(walk))+2)).round()
	var pose=Transform2D(angle,Vector2(1,facing),0,pivot)
	weapon_arm(player,walk,facing,pose*(brace+Vector2(-2,1)),bend)
	weapon_arm(player,walk,-facing,pose*(grip+Vector2(-2,1)),bend+1)
	draw_set_transform(pivot,angle,Vector2(1,facing))
	draw_gun(gun,roundi(kick*3),rack,loading)
	trigger_hand(grip.x,grip.y)
	if gun==PISTOL and loading<0.25:
		b(1,7,7,3,DARK)
		b(2,7,5,2,0x61717a)
		b(5,6,3,1,0xacb7aa)
	else:
		palm_under(brace.x,brace.y)
	if flash>0:
		var muzzle=BARREL[gun]
		var flare=(18 if gun==SHOTGUN else 10)*flash/0.074
		glow(muzzle,0,70,50,0xff9023,1)
		poly([muzzle,-1,muzzle+4,-5,muzzle+4,-2,muzzle+flare,0,muzzle+5,2,muzzle+6,5,muzzle,2],0xffb335)
		b(muzzle,0,flare*0.8,1,0xfffcdd)
	draw_set_transform(jitter)

func draw_fighter():
	var x=round(player.x)
	var y=round(player.y)
	var back=look.y< -0.78
	if !back or gun==BAR: player_sprite(x,y,facing,walk,back,1,true)
	if gun==BAR:
		var rot=-PI/2+0.32*facing
		var h=player+Vector2(9*facing,-15)
		if swing>0:
			var p=smoothstep(0,0.27,DELAY[BAR]-swing)
			var angle=swing_axis.angle()+swing_face*lerpf(-1.22,1.21,p)
			var weight=smoothstep(0,0.12,swing)
			rot=lerp_angle(rot,angle,weight)
			h=h.lerp(origin()+Vector2.from_angle(angle)*13,weight)
			if p>0.08 and p<0.98:
				draw_arc(origin(),40,angle-swing_face*0.91,angle,13,c(PAPER,0.65),1.5)
		bar_pose(player,walk,facing,h,rot,jitter)
	else:
		firearm_pose()
		if back: player_sprite(x,y,facing,walk,true,1,true)
	if immune>0.0:
		glow(x,y-17,45,58,RED,0.39+0.25*sin(t*39))
		if sin(t*31)>0: b(x-6,y-38,13,1,PAPER)

var jitter=Vector2.ZERO

func crab_sprite(m):
	var k=m.kind
	var air=m.phase==FLY
	var priming=m.phase==COIL
	var s=SIZE[k]
	var flip=1 if player.x>=m.p.x else -1
	if air: flip=1 if m.end.x>=m.start.x else -1
	var x=round(m.p.x)
	var y=round(m.p.y)
	var above=y-round(m.z)
	var skin=[0xc78a58,0xb64527,0x38414d,0x7d5952][k]
	var ridge=[0xffd69a,0xff874c,0x98b873,0xf4bc63][k]
	var shade=[0x794130,0x702935,0x242239,0x462d36][k]
	var accent=[0xf76f36,0xffbe55,ACID,RED][k]
	if m.hit>0.052:
		skin=PAPER
		ridge=PAPER
		shade=GOLD
	if m.phase==ARRIVE:
		var emerge=clampf(1-m.wait/0.65,0,1)
		s*=smoothstep(0.1,0.86,emerge)
		if s<0.05: return
	var wavelet=sin(m.step) if m.phase==STALK else sin(t*6+x)*0.27
	var h=-9+round(wavelet)+(3 if priming else 0)
	if air: h=-7
	if k==RUNNER: h-=2
	glow(x,y,38*s,12*s,0x020611,0.91)
	b(x-9*s,y-1,18*s,2,DARK,0.65)
	draw_set_transform(Vector2(x,above)+jitter,0,Vector2(flip*s,s))
	# Rear limbs and the underside are visible through the gaps between talons.
	for side in [-1,1]:
		var a=Vector2(side*4,h+1)
		var j=Vector2(side*10,h+round(side*wavelet)-1)
		var tip=Vector2(side*12+round(side*wavelet*3),-2 if !air else h+1)
		limb(a,j,4,DARK)
		limb(j,tip,3,DARK)
		limb(a,j,2,shade)
	b(-7,h-1,15,7,0x260f19)
	b(-5,h+2,11,3,0x8e3030)
	if air or priming:
		b(-4,h+2,9,5,0x360f1d)
		for i in 4: b(-3+i*2,h+2,1,2,0xffcf96)
		b(-2,h+6,6,1,RED)
	for side in [-1,1]:
		var foot=round(wavelet*side*3)
		var reach=13 if k==RUNNER else 11
		var hip=Vector2(side*5,h)
		var joint=Vector2(side*reach+foot,h+1 if !priming else h-2)
		var tip=Vector2(side*(reach+1)+foot,mini(0,foot))
		if air:
			joint=Vector2(side*(reach+2),h-2)
			tip=Vector2(side*reach+5,h+5)
		limb(hip,joint,5,DARK)
		limb(hip,joint,3,skin)
		limb(hip-Vector2.UP,joint-Vector2.UP,1,shade)
		limb(joint,tip,3,0x180f1c)
		limb(joint,tip-Vector2(0,2),1,0xb3523d if k!=VENOM else ACID)
		b(joint.x-1,joint.y-1,3,2,ridge)
		b(tip.x-1,tip.y,3,1,INK)
	# Chunky asymmetric dome, abdominal folds and small breathing slits.
	b(-9,h-3,18,6,DARK)
	b(-7,h-6,14,10,DARK)
	b(-4,h-7,8,3,DARK)
	b(-8,h-2,16,4,shade)
	b(-6,h-5,12,6,skin)
	b(-7,h-3,15,3,skin)
	b(-3,h-6,7,2,ridge)
	b(-6,h-4,5,2,ridge)
	b(-7,h-2,2,2,ridge)
	b(3,h-3,3,2,shade)
	b(6,h-2,2,2,ridge)
	for dx in [-4,-1,2]:
		b(dx,h+1,2,2,shade)
		b(dx,h+1,1,1,accent)
	if k==VENOM:
		for dx in [-5,0,4]:
			b(dx-1,h-7,4,4,0x1d2822)
			b(dx,h-7,2,3,ACID)
		glow(0,h,29,25,ACID,0.28)
	elif k==RUNNER:
		l(-8,h-6,0,h-4,GOLD)
		l(-9,h-8,-4,h-5,RED)
		b(-2,h-4,2,4,RED)
	elif k==BRUTE:
		for dx in [-7,-2,3]:
			b(dx,h-6,5,6,0x282736)
			b(dx,h-7,4,6,0x596473)
			b(dx,h-7,4,1,0xa7bab6)
			b(dx+1,h-4,2,1,GOLD)
		b(-5,h,10,2,0x2d1414)
		b(-4,h,8,1,RED)
	if priming: glow(1,h,39,26,accent,0.66)
	draw_set_transform(jitter)
	if k==BRUTE:
		b(x-18,above-33,37,5,INK)
		b(x-17,above-32,35*m.hp/m.max_hp,3,RED)

func shadow_and_warning(m):
	if m.phase==ARRIVE:
		var p=m.p
		var radius=9+sin(t*22)*3
		glow(p.x,p.y-3,51,33,RED,0.65)
		draw_arc(p,radius,0,TAU,24,c(GOLD),1)
		for i in [-1,1]: b(p.x+i*13-1,p.y-4,2,7,RED)
	if m.phase in [COIL,FLY]:
		var color=ACID if m.kind==VENOM else RED
		var radius=39 if m.kind==BRUTE else 14
		var p=m.end
		draw_circle(p,radius,c(color,0.14))
		draw_arc(p,radius,0,TAU,32,c(color,0.93),1)
		if m.phase==COIL:
			for i in range(1,11,2):
				var u=m.start.lerp(m.end,i/11.0)
				b(u.x,u.y,2,2,color,0.76)
		for i in [-1,1]:
			b(p.x+radius*i-2,p.y,5,1,PAPER)
			b(p.x,p.y+radius*i-2,1,5,PAPER)
