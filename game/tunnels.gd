extends "res://chapter.gd"

const AQUA=0x5ef2d4
const RUST=0xd5783a
const ALERT=0xff6142

func disc(x,y,r,col,a=1.0):
	draw_circle(Vector2(round(x),round(y)),r,c(col,a))

func tank_water(x,y,w,h,opacity=1.0):
	if h<2 or w<2: return
	b(x,y,w,h,0x0b2532,opacity)
	b(x,y,w,h*0.42,0x18505b,opacity*0.35)
	for i in range(0,int(h),3):
		var length=4+noise_i(13*i,27)
		for j in range(0,int(w),54):
			var u=x+posmod(j+noise_i(i*31+j,43)+roundi(6*sin(t*1.6+i*7)),int(w))
			b(u,y+i,minf(x+w-u,length),1,0x6bb9c2,(0.08+noise_i(i+j,17)*0.012)*opacity)
	for i in range(0,int(w),8):
		var v=y+round(sin(t*3+i*0.05))
		b(x+i,v,minf(8,w-i),1,0x99ecda,0.69*opacity)
		if i%40==0: b(x+i,v+2,5,1,0xc0ebe4,0.6*opacity)

func duct(x,y,w,d=9,warm=false):
	if x>390 or x+w<0: return
	b(x,y-1,w,d+3,DARK)
	b(x,y,w,d,0x633e31 if warm else 0x294350)
	b(x,y+1,w,d*0.45,0xa3613a if warm else 0x405e6a)
	b(x,y+2,w,1,0xd78c53 if warm else 0x77989a)
	for u in range(int(x)+6,int(x+w)-5,52):
		b(u,y-1,5,d+2,INK)
		b(u+1,y-1,2,d+1,0x90735e if warm else 0x54737a)
		b(u+1,y,2,2,0x9ca392)

func tiled_wall(top,bottom,warm=false):
	b(0,top,384,bottom-top,0x0e1926)
	for j in range(0,bottom-top,11):
		for i in range(-1,18):
			var wx=i+floori(cam/24.0)
			var x=wx*24-cam+12*(j%2)
			var dark=noise_i(wx*631+j,12)*0.021
			b(x,top+j,23,10,0x6b5144 if warm else 0x395969,0.33+dark)
			b(x,top+j,23,1,0x799291,0.15)
			if dark>0.17: b(x+3,top+j,3,16,DARK,0.18)
	for i in range(floori(cam/160.0),floori(cam/160.0)+3):
		var x=i*160-cam
		b(x,top,13,bottom-top,DARK)
		b(x+1,top,9,bottom-top,0x253444)
		b(x+2,top,2,bottom-top,0x42545b)
		for y in range(top+7,bottom,26):
			b(x,y,12,4,0x18202d)
			b(x+2,y,2,2,0x748489)
	duct(-posmod(cam,52),top+1,448,11,warm)
	duct(-posmod(cam,52),top+16,448,6)
	b(0,bottom-5,384,5,DARK)

func utility_lamp(x,y,col=GOLD,power=1.0):
	if x< -90 or x>474: return
	b(x-11,y-3,23,7,INK)
	b(x-9,y,19,3,col,power)
	for i in [-6,0,6]: b(x+i,y,1,3,INK,0.68)
	glow(x,y,86,52,col,power*0.57)
	glow(x,y+29,169,152,col,power*0.23)
	poly([x-9,y+3,x+10,y+3,x+44,y+76,x-41,y+76],col,0.047*power)

func catwalk(left,right,y,h):
	if right<cam or left>cam+384: return
	b(left-cam,y,right-left,h,0x131e29)
	for i in range(left,right,24):
		var x=i-cam
		if x>384 or x< -25: continue
		var nw=mini(24,right-i)
		for k in range(0,h-2,14):
			b(x,y+k,nw-1,13,0x344751 if (i+k)%3 else 0x384850)
			b(x,y+k,nw-1,1,0x5c6e71)
			b(x+2,y+k+2,2,1,0x939788)
			for j in 3: b(x+5,y+k+3+j*3,14,2,0x20323d)
			if noise_i(i+k,5)==2: b(x+4,y+k+7,17,1,0x8dbab5,0.6)
	b(left-cam,y+h-3,right-left,6,0x0d1521)
	b(left-cam,y+h-4,right-left,2,0x846451)
	for i in range(left,right,27):
		b(i-cam,y+h-4,2,2,0xc8b791)

func rail(left,right,y):
	b(left-cam,y-14,right-left,2,0xaf6138)
	b(left-cam,y-12,right-left,1,DARK)
	b(left-cam,y-7,right-left,2,0x464044)
	for i in range(left,right+1,28):
		b(i-cam,y-15,4,18,0x15222e)
		b(i-cam,y-15,2,18,0x925439)
		b(i-cam,y-15,3,2,GOLD)

func stair_flight(wx,w,y,rows):
	var x=wx-cam
	b(x,y,w,rows*9,DARK)
	for j in rows:
		var v=y+j*9
		b(x+3,v,w-6,7,0x384956)
		b(x+3,v,w-6,3,0x6e8385)
		b(x+3,v,w-6,1,0x95a3a2)
		for k in 6: b(x+8+k*13,v+2,3,1,0x344249)
	for u in [x,x+w-5]:
		b(u,y-7,5,rows*9+10,0x653c32)
		b(u+1,y-7,1,rows*9+10,0xe29354)
		for j in range(0,rows,3): b(u-1,y+j*9,7,3,0x9c5d3b)

func bulkhead(x,y,label,opening=1.0,col=BLUE):
	b(x-28,y-64,57,65,0x0b121e)
	b(x-25,y-61,51,60,0x3e5760)
	b(x-20,y-52,41,52,0x050e18)
	if opening>0:
		for i in 6:
			b(x-17,y-5-5*i,35,2,col,(6-i)*0.099)
		glow(x,y-12,44,55,col,0.23)
	var h=roundi(50*(1-opening))
	if h>0:
		b(x-19,y-h,39,h,0x2a343b)
		for i in range(0,h,6): b(x-19,y-i,39,2,0x6c7070)
		b(x-19,y-h,39,3,0xc47438)
	for s in [-23,21]:
		for i in 5: b(x+s,y-45+i*10,3,2,0x849391)
	b(x-12,y-56,24,3,col)
	glow(x,y-55,65,29,col,0.51)
	b(x-28,y,57,2,0xb7a177)
	panel(x,y-77,label,col)

func fan(x,y,r,angle,col):
	disc(x,y,r+5,DARK)
	ring(x,y,r+3,0x517078)
	disc(x,y,r,0x11202b)
	for i in 8:
		var f=i*PI/4+angle
		var dx=cos(f)*(r-1)
		var dy=sin(f)*(r-1)
		draw_line(Vector2(x,y),Vector2(x+dx,y+dy),c(col),3)
		b(x+dx-1,y+dy-1,3,3,0xd2c198)
	ring(x,y,r,col)
	ring(x,y,r-2,col)
	disc(x,y,6,0x3c3536)
	disc(x,y,3,0xc48e62)
	b(x-1,y-1,2,2,DARK)

func drops(left,y):
	for i in 13:
		var x=left-cam+noise_i(i*381,380)
		var p=fposmod(t*1.06+i*0.217,1.0)
		if p<0.72:
			b(x,y-99+round(p*p*187),1,5,BLUE,0.62)
		else:
			var r=(p-0.72)*20
			b(x-r,y,r*2+1,1,BLUE,(1-p)*2.8)

func conduit_view():
	tiled_wall(0,104)
	b(0,104,384,347,0x091823)
	tank_water(0,198,384,230)
	for i in 3:
		var x=i*157-cam
		b(x+19,168,18,239,INK)
		b(x+22,168,3,230,0x374852)
		l(x+19,177,x+106,259,0x415159)
		l(x+20,177,x+107,259,0x415159)
	if cam<402:
		duct(0-cam,67,392,17,true)
		bulkhead(64-cam,103,"Depot 03")
		panel(220-cam,33,"Pump hall  >",PAPER)
		fan(159-cam,78,19,t*0.72,0x4c7576)
		var x=257-cam
		disc(x,79,17,DARK)
		disc(x,79,14,0xbac8ad)
		ring(x,79,11,0x4a4b46)
		b(x+7,69,4,5,0x933f32)
		l(x,79,x-4+sin(t*5)*2,71,DARK)
		b(x-1,78,3,3,INK)
		utility_lamp(100-cam,34)
		utility_lamp(296-cam,37,AQUA)
		mark(344-cam,52)
		shimmer(177-cam,205,20,97,BLUE)
		rail(0,372,179)
	if cam>82:
		for wx in [528,562,908]:
			var x=wx-cam
			b(x-14,0,28,246,INK)
			b(x-12,0,24,246,0x24414b)
			b(x-9,0,4,240,0x476166)
			for i in 7: b(x-14,i*32,28,5,0x694838)
		tiled_lower_wall()
		bulkhead(874-cam,268,"Pump hall",1,AQUA)
		utility_lamp(816-cam,210)
		utility_lamp(584-cam,201)
		for i in 3:
			var x=576+26*i-cam
			b(x,256,26,12,0x3a2830)
			b(x,254,24,9,[0x79645b,0x85634a,0x656467][i])
			b(x+3,252,11,5,0xd5b58c)
			b(x+16,254,1,8,0x40303a)
		box(689-cam,269)
		catwalk(379,960,270,82)
		rail(503,960,356)
		shimmer(768-cam,357,18,65,GOLD)
	catwalk(0,494,104,75)
	stair_flight(378,117,175,12)
	utility_lamp(438-cam,78,BLUE)
	drops(95,154)
	drops(543,322)

func tiled_lower_wall():
	var x=494-cam
	b(x,92,478,177,0x11232f)
	for i in 18:
		b(x+i*26,95,24,161,0x203341)
		b(x+i*26,100,2,148,0x41535c)
	duct(x,137,473,18)
	duct(x,164,472,12,true)
	duct(x,225,467,11)
	wire(x,154,x+389,169,51,DARK)
	wire(x+30,91,x+323,153,39,DARK)

func insect(x,y,f,phase,angry=false,tell=false):
	var shell=0xbf462f if angry else 0x709a72
	var shine=0xff9960 if angry else 0xacc984
	x=round(x)
	y=round(y)
	b(x-10,y-2,21,3,INK,0.7)
	for s in [-1,1]:
		for j in 3:
			var u=x-6+j*6
			var stride=round(2.0*sin(phase+j*PI+s))
			var v=y-7+s*4
			l(u,y-7,u+stride,v+s*4,0xb38a5a)
			l(u+stride,v+s*4,u+stride+(j-1)*4,v+s*6,0xe7bd7d)
	disc(x-3*f,y-7,7,INK)
	disc(x-3*f,y-8,5,shell)
	b(x-3*f-3,y-11,6,1,shine)
	b(x-3*f,y-12,1,9,0x372b2a)
	disc(x+5*f,y-7,5,0x312c29)
	for side in [-1,1]:
		l(x+6*f,y-7+side*2,x+12*f,y-7+side*(4 if tell else 2),shine)
		b(x+6*f,y-8+side*2,2,2,PAPER if angry else AQUA)
	if angry: glow(x+6*f,y-8,27,19,ALERT,0.5)

func hive(x):
	for j in 37:
		var u=x+noise_i(123*j,97)-48
		var y=31+noise_i(57*j,68)
		var r=4+j%6
		disc(u,y,r+2,0x3e3426)
		disc(u,y,r,0x9a6b32)
		disc(u,y,r-2,0x362b21)
		if j%4==0:
			disc(u,y,r-3,0xe49d48)
			glow(u,y,39,37,0xfcb543,0.44+0.15*sin(t+j))
	disc(x,80,27,0x0f171c)
	b(x-26,82,52,20,0x0f171c)
	for j in 9:
		var u=x-21+j*5
		l(u,59+abs(j-4)*3,u+1,65+abs(j-4)*3,0xc49353)
	glow(x,97,98,57,0xffab39,0.24)
	var p=clock_at("passage")
	if !blackout():
		var spread=smoothstep(0.55,1.45,p)*(1-smoothstep(2.9,3.8,p))
		for s in [-1,1]: insect(x+s*(13+25*spread),107+6*spread,-s,t*4)
		if p>=0:
			var u=smoothstep(0.4,4.0,p)
			actor(x+66-u*144,110,4,-1,sin(u*PI*10))
	elif done("drained"):
		insect(x+19,98,1,t*1.1)

func pump_unit(x):
	duct(x-54,52,105,19,true)
	b(x-42,53,85,46,INK)
	b(x-38,56,77,39,0x294855)
	for dx in [-34,-25,19,28]:
		b(x+dx,58,4,34,0x588184)
	b(x-46,95,93,7,0x101b22)
	b(x-46,96,93,1,0x89aba6)
	fan(x,74,25,0.0 if blackout() else t*2.1,0x76513b if blackout() else 0xc07d44)
	panel(x,21,"PUMP 03",0x879594 if blackout() else AQUA)
	for j in 2:
		var u=x-33+66*j
		disc(u,65,3,ALERT if blackout() else AQUA)
		glow(u,65,21,26,ALERT if blackout() else AQUA,0.55)
	if !blackout():
		glow(x,85,114,94,AQUA,0.16)
		for i in 9:
			var drift=fmod(t*0.58+i*0.112,1.0)
			glow(x+26+sin(t+i)*4,60-31*drift,13+17*drift,17,0xaee3d6,(1-drift)*0.35)

func distribution(x):
	var live=blackout() or fposmod(t,1.7)>0.88
	var ward=BLUE if live else 0x495767
	var motor=0x46525b if blackout() else AQUA
	b(x-75,17,151,72,INK)
	b(x-73,19,147,68,0x1d303d)
	b(x-67,53,39,3,motor)
	b(x-29,53,3,14,motor)
	b(x-29,65,32,3,motor)
	b(x,65,34,3,ward)
	b(x+31,53,3,13,ward)
	b(x+31,53,39,3,ward)
	b(x-2,68,5,17,GOLD)
	disc(x,66,8,DARK)
	l(x,66,x+(9 if blackout() else -9),60,GOLD)
	txt(x-64,30,"P03",motor)
	txt(x+9,30,"HOSPITAL",ward)
	b(x+48,40,4,11,ward)
	b(x+44,44,12,3,ward)
	for dx in [-55,50]:
		var color=motor if dx<0 else ward
		disc(x+dx,54,4,color)
		glow(x+dx,54,39,42,color,0.38)


func pump_view():
	tiled_wall(0,93)
	catwalk(0,676,93,105)
	b(0,198,384,18,DARK)
	duct(-posmod(cam,52),200,440,13)
	duct(0-cam,41,395,10)
	duct(233-cam,71,401,13,true)
	bulkhead(46-cam,92,"Inlet",0 if done("terry") else 1)
	bulkhead(140-cam,92,"River Stop",1,BLUE)
	for i in 6:
		b(108-cam,91+i*4,64,4,0x334553)
		b(108-cam,91+i*4,64,1,0x88aaab)
	hive(236-cam)
	pump_unit(339-cam)
	distribution(466-cam)
	var openness=1.0 if done("bypass") else smoothstep(SAFE-2.3,SAFE,clock_at("failure"))
	bulkhead(609-cam,92,"Bypass",openness,AQUA if done("bypass") else ALERT)
	wire(21-cam,0,238-cam,12,22,INK)
	utility_lamp(83-cam,26,GOLD)
	utility_lamp(565-cam,16,ALERT if blackout() else GOLD)
	var depth=drain_level()
	if blackout():
		var red=(0.45+0.29*sin(t*5)) if !done("drained") else 0.06
		glow(277-cam,65,283,162,ALERT,red)
		glow(565-cam,83,194,163,ALERT,red*0.68)
		if depth>0.0:
			var width=minf(676,depth*1200)
			tank_water(-cam,158-depth*86,width,41+depth*86,0.82)
			if width>340: shimmer(333-cam,109,14,79,ALERT)
	if !done("drained"):
		# A raised landing keeps the families above the rising water.
		var step=smoothstep(CUT-0.8,CUT+1.6,clock_at("failure"))
		if step>0:
			b(66-cam,86,59,8,0x263645)
			b(66-cam,85,59,2,0x9a7962)
		actor(115-cam,107-23*step,1,1,sin(step*TAU))
		actor(83-cam,116-31*step,7,1,sin(step*TAU))
		if step>0.6: rail(66,124,86)
		var walk=smoothstep(CUT+1,SURGE+1,clock_at("failure"))
		var crank=sin(t*6) if danger() and !done("bypass") else 0
		var u=round(438+140*walk)-cam
		actor(u,105,6,1 if walk>0 else -1,sin(walk*PI*11))
		if walk>=1 and !done("bypass"):
			for j in 9: b(590-cam,59+j*4+crank*2,2,3,0xe9c887)
			b(u+7,93+crank*3,7,3,0xd39869)
	else:
		# People merge into the stairwell. The insects stay by their nest.
		for i in 4:
			var progress=smoothstep(i*0.9,i*0.9+3.0,age)
			if progress>=1: continue
			var x=lerpf([227,102,77,270][i],140,progress)
			var y=116+i%2*9-44*pow(progress,4)
			actor(x-cam,y,[4,1,7,5][i],-1,sin(progress*PI*9),progress>0.75)
		actor(190-cam,111,6,-1)
	if !blackout():
		glow(338-cam,137,147,94,AQUA,0.12)
		glow(229-cam,126,133,91,GOLD,0.17)
	else:
		glow(504-cam,113,99,104,BLUE,0.14)
	if done("bypass"): glow(609-cam,107,101,83,AQUA,0.42)
	if danger():
		for bug in swarm:
			var q=bug.p
			var u=q.x-cam
			var v=q.y
			var warning=bug.state=="warn"
			if warning:
				var tip=q+bug.v*0.3
				l(u,v,tip.x-cam,tip.y,ALERT,0.88)
				ring(tip.x-cam,tip.y,8,ALERT)
				glow(u,v-8,43,33,ALERT,0.63)
			if bug.state=="rise":
				ring(u,v,11-bug.wait*9,BLUE)
				glow(u,v,33,18,BLUE,0.5)
				continue
			if bug.state=="fall":
				b(u-6,v,12,2,0x903d26)
				continue
			var jump=sin(PI*bug.wait/0.3)*13 if bug.state=="leap" else 0.0
			insect(u,v-jump,1 if pos.x>q.x else -1,t*13+bug.seed,true,warning)
		for s in sparks: b(s[0].x-cam,s[0].y,2,2,GOLD)

func draw_crowbar(hand:Vector2,angle:float,flip:int):
	var axis=Vector2.from_angle(angle)
	var normal=-axis.orthogonal()*flip
	# Forged claw, painted hexagonal shaft and flattened pry end.
	var points=PackedVector2Array()
	for p in [Vector2(-11,2),Vector2(-7,0),Vector2(18,0),Vector2(23,0),Vector2(26,2),Vector2(26,5),Vector2(24,7),Vector2(20,8)]:
		points.append((hand+axis*p.x+normal*p.y).round()+Vector2(0.5,0.5))
	draw_polyline(points,c(0x0b121e),5)
	draw_polyline(points,c(0x8794a2),3)
	draw_polyline(points,c(0xdde1d6),1)
	draw_line(points[1],points[2],c(0x9d241f),3)
	draw_line(points[1]-normal,points[2]-normal,c(0xff7549),1)
	draw_line(points[1],points[2],c(0xe54324),1)
	draw_line(points[6],points[7],c(0xe3e9db),2)
	b(hand.x-3,hand.y-2,7,6,INK)
	b(hand.x-2,hand.y-1,5,3,0x59606a)
	b(hand.x-2,hand.y-1,4,1,0xa7ab98)

func after_player():
	if area=="pumps":
		var depth=drain_level()
		if depth>0.6:
			b(569-cam,101,19,4,0x236070,0.76)
			b(568-cam,101,19,1,BLUE)
		if depth>0 and pos.x<depth*1200:
			var h=roundi(6*depth)
			b(pos.x-cam-13,pos.y-h,27,h+2,0x27616c,0.76)
			b(pos.x-cam-12,pos.y-h,24,1,BLUE,0.81)
		if danger():
			var u=round(pos.x)-cam
			var v=round(pos.y)-15
			var hand=Vector2(u+face*8,v+2)
			var angle=-PI*0.5+face*0.32
			if strike>0.0:
				var p=smoothstep(0.0,0.28,0.43-strike)
				var arc=hit_dir.angle()+face*lerpf(-1.28,1.05,p)
				var reach=Vector2.from_angle(arc)
				var blend=smoothstep(0,0.14,strike)
				angle=lerp_angle(angle,arc,blend)
				hand=hand.lerp(Vector2(u,v)+reach*12,blend)
				if p>0.08 and p<0.98:
					draw_arc(Vector2(u,v),39,arc-face*0.75,arc,9,c(PAPER,0.38),1)
			draw_crowbar(hand.round(),angle,face)
			if immunity>0:
				glow(u,v,67,61,ALERT,0.4+sin(t*20)*0.25)
				if immunity>1 and immunity<1.36: b(0,0,384,216,ALERT,0.1)
	if area=="sluice" and done("valve") and clock_at("drain")<2.8 and absf(pos.x-172)<44 and pos.y<321:
		l(pos.x-cam,pos.y-14,172-cam,259,0xe39c61)

func combat_hud():
	if area!="pumps" or done("escaped"): return
	if blackout() and !danger() and clock_at("failure")>=CUT+0.8:
		badge(9,8,"Nest flooding",ALERT)
	if !danger(): return
	b(7,7,81,18,INK,0.94)
	txt(12,12,"HP",PAPER)
	for i in MAX_HP:
		b(29+i*11,12,9,7,(AQUA if health>2 else ALERT) if i<health else 0x384554)
	if done("bypass"):
		badge(137,8,"Bypass open  >",AQUA)
	elif clock_at("failure")<SURGE+5.0:
		badge(102,8,"Hold SPACE  /  Crowbar",PAPER)
	else:
		badge(137,8,"Terry  /  Bypass",PAPER)
		b(137,24,100,2,DARK)
		b(137,24,100*clampf((clock_at("failure")-SURGE)/(SAFE-SURGE),0,1),2,AQUA)

func sluice_view():
	tiled_wall(0,102,true)
	b(0,102,384,320,0x0b1622)
	var level=drain_level()
	var waterline=194+154*(1-level)
	tank_water(0,waterline,384,440-waterline)
	for wx in [60,274,428,600,737]:
		var u=wx-cam
		b(u-14,89,29,312,0x08121d)
		b(u-11,89,18,312,0x243b49)
		b(u-9,90,3,300,0x456367)
		for i in 8: b(u-14,93+35*i,29,7,0x172b37)
	duct(-posmod(cam,52),51,449,25,true)
	bulkhead(723-cam,100,"Bypass",0)
	catwalk(461,800,102,70)
	rail(567,800,173)
	utility_lamp(596-cam,54,GOLD)
	panel(610-cam,23,"<  Gravity drain",BLUE)
	for j in 3:
		var u=638-cam+j*13
		l(u+5,57,u,62,PAPER)
		l(u,62,u+5,67,PAPER)
	stair_flight(461,108,167,13)
	var x=174-cam
	var ratio=smoothstep(0,2.7,clock_at("drain"))
	b(x-99,102,197,174,INK)
	for s in [-1,1]:
		b(x+s*91-4,109,10,160,0x7d4835)
		for i in 13: b(x+s*91-5,115+i*12,12,3,0xc37844)
	panel(x,113,"West spillway",PAPER)
	disc(x,201,72,0x506775)
	disc(x,201,69,0x243544)
	disc(x,201,63,0x08131e)
	for j in 14:
		var a=j*TAU/14
		disc(x+66*cos(a),201+66*sin(a),2,0xc1b48d)
	for i in 13:
		var u=i*9-54
		var h=sqrt(61*61-u*u)
		b(x+u-3,201-h,7,2*h*(1-ratio),0x526576)
		b(x+u-3,201-h,2,2*h*(1-ratio),0x819295)
	b(x-53,212-ratio*48,106,5,0xab653c)
	if level>0:
		tank_water(x-64,216+level*-17,128,64,0.9*level)
		for j in 28:
			var p=fposmod(t*(0.6+ratio)+j*0.27,1)
			var u=x+noise_i(13*j,102)-51
			b(u,266-p*58,2,3+ratio*10,BLUE,level*ratio*0.75)
	utility_lamp(x-83,134,BLUE)
	utility_lamp(x+82,134,BLUE)
	duct(8-cam,222,453,12,true)
	duct(8-cam,238,453,9)
	bulkhead(374-cam,266,"Pump hall",1-level,BLUE)
	catwalk(0,569,270,77)
	rail(0,564,351)
	rail(212,330,268)
	for wx in [88,172]:
		b(wx-9-cam,241,18,35,DARK)
		fan(wx-cam,255,12,ratio*10,ALERT)
		glow(wx-cam,256,47,45,GOLD,0.28)
	var p=smoothstep(0.05,4.95,age)
	var u=lerpf(510,105,p)-cam
	actor(u,276,6,-1,sin(p*PI*17))
	if ratio>0 and ratio<1:
		l(u-6,263,88-cam+cos(ratio*10)*11,255+sin(ratio*10)*11,GOLD)
	if level>0:
		shimmer(626-cam,waterline+2,29,62,BLUE)
		shimmer(714-cam,waterline+4,16,83,GOLD)
	drops(189,317)

