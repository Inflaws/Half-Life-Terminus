extends "res://city.gd"

# Jacket, highlight, trousers, hair, scarf, skin
const WARDROBE = [
	[], # Player has a separate articulated sprite.
	[0x94613c,0xcf9960,0x363342,0x938776,0x972d2d,0xc17c55],
	[0xa13d39,0xec6b42,0x263346,0x542a24,0xffc566,0xefaf7d],
	[], # Patrol has a separate articulated sprite.
	[0x655571,0x9e879b,0x383344,0x202231,0x488b8e,0xbd815c],
	[0x324662,0x527396,0x1c2638,0x392937,0xb6b8a1,0xefa675],
	[0x286461,0x62a693,0x212e36,0x4c3025,0xe29d3b,0xc38153],
	[0x4a5565,0x7d8a93,0x2a3643,0x4f342b,0xae603c,0x995332],
]
func actor(x,y,kind,face=1,walk=0,back=false):
	var p=WARDROBE[kind]
	x=round(x)
	y=round(y)
	glow(x,y-1,39,13,0x030916,0.87)
	if kind==0:
		player_sprite(x,y,face,walk,back)
		return
	if kind==3:
		sentinel(x,y,face,walk)
		return
	b(x-9,y-2,19,3,DARK,0.54)
	b(x-6,y-3,13,5,DARK,0.36)
	var step=round(walk*3)
	var h=y-14-round(abs(walk))
	for s in [-1,1]:
		var dx=x+s*3-2
		var dy=y-mini(0,s*step)
		b(dx-1,h+3,6,dy-h-3,0x0b121e)
		b(dx,h+4,4,dy-h-5,p[2])
		b(dx-1+face,dy-3,6,3,DARK)
		b(dx,dy-3,3,1,0x684d40)
	b(x-6,h-5,13,13,DARK)
	b(x-5,h-5,11,11,p[0])
	b(x-5,h-5,11,2,p[1])
	b(x-5,h+4,10,2,p[2])
	b(x-1,h-3,1,8,INK)
	for s in [-1,1]:
		var dy=h-4+round(s*walk*1.6)
		b(x+s*6-2,dy,5,10,INK)
		b(x+s*6-1,dy,3,7,p[0])
		b(x+s*6-1,dy,3,2,p[1])
		b(x+s*6-1,dy+7,3,2,p[5])
	b(x-4,h-6,9,3,p[4])
	b(x+face*3,h-4,2,4,p[4])
	b(x-5,h-15,11,9,DARK)
	b(x-4,h-16,9,12,DARK)
	b(x-4,h-14,9,9,p[3])
	b(x-3,h-15,7,2,p[3])
	if !back:
		b(x-3+face,h-12,7,7,p[5])
		b(x-3+face,h-12,7,1,0xffc597)
		for j in [-2,2]: b(x+j+face,h-10,1,2,DARK)
		b(x-1+face,h-6,3,1,0x91503c)
		b(x-3-face*2,h-13,7,2,p[3])
	if kind==2:
		b(x-6,h-14,12,3,0xc43b2c)
		b(x-4,h-16,8,3,0xe15d35)
		b(x-5*face-1,h-12,3,9,0x653228)
	elif kind==6:
		b(x-6,h-14,13,3,0xbb6a25)
		b(x-4,h-16,9,3,0xf2a537)
		b(x-3,h-16,6,1,0xffd989)
		b(x+face*3-1,h-14,3,3,0xfff2ae)
		glow(x+face*3,h-13,17,14,GOLD,0.65)
		b(x-2+face,h-6,5,2,0x673927)
		for s in [-4,3]: b(x+s,h-4,2,7,0xe8a545)
	elif kind==5:
		b(x-6,h-14,12,4,p[0])
		b(x-4,h-16,8,2,p[1])
		b(x-5,h-11,11,1,DARK)

func car(age,arrived,outbound=false):
	var speed_time=minf(age,24)
	var scroll=int((speed_time-minf(1,pow(maxf(0,speed_time-20)/4,2))*2)*53+cam)
	if outbound: scroll=int(1850+age*61)+cam
	skyline(scroll,102)
	for i in range(floori(scroll/120.0),floori(scroll/120.0)+5):
		var x=i*120-scroll
		if i in [3,4,5]:
			b(x,68,120,38,0x142232)
			for k in 6:
				b(x+k*20,53,3,53,0x0f1b28)
				l(x+k*20,53,x+k*20+5,45,0x132331)
			b(x,55,120,2,INK)
			if i==4:
				var tip=x+50+sin(age*1.7)*69
				poly([x+3,47,x+8,47,tip+31,98,tip-29,98],0xffe6b2,0.18)
				glow(tip,86,92,76,PAPER,0.55)
				panel(x+53,71,"GARRISON CLOSED",PAPER)
				glow(x+12,57,96,76,PAPER,0.6)
		else:
			if i%4!=2 and !outbound:
				b(x,34,120,72,0x263548)
				for k in 4:
					window(x+4+k*30,57,(k+i)%3==0)
				b(x,45,120,4,INK)
			if i>=13 and i%2==1 and !outbound:
				panel(x+60,70,"RIVER STOP",GOLD)
				for k in 2:
					b(x+25+12*k,88,5,12,INK)
					b(x+26+12*k,84,3,4,0xcb8663)
					b(x+24+12*k,90,7,6,0x952e25 if k==1 else 0x25445a)
			if i%2==1: lamp(x+12,103,48)
		b(x,99,120,2,INK)
		b(x+98,0,3,106,INK)
	rain(0.65)
	b(0,0,384,39,0x1a202b)
	for y in [23,27,32,36]:
		b(0,y,384,2,0x4f3933)
	b(0,99,384,35,0x653329)
	b(0,99,384,3,0xd6874a)
	b(0,102,384,3,INK)
	for i in 12:
		var x=i*61-cam
		b(x,38,9,65,0x271f24)
		b(x+2,38,4,65,0x93654a)
		b(x+9,40,52,59,0x557987,0.13)
		b(x+9,40,52,2,0x100f19)
		b(x+9,53,52,2,0x171d24)
		for j in 3:
			var u=x+18+12*j
			poly([u,43,u+5,43,u-4,53,u-9,53],PAPER,0.09)
		if i%2==0:
			b(x+12,28,40,5,0x805241)
			b(x+14,29,36,3,0xffe89b)
			glow(x+32,32,126,97,GOLD,0.52)
	grad(130,86,0x735343,0x382a2e)
	for j in 12:
		b(0,130+j*7,384,1,0x35262a)
		b(0,131+j*7,384,1,0xa37c54,0.54)
		for i in 5: b(i*94-posmod(cam+j*37,94),131+j*7,1,6,0x342530)
	for i in [0,1,2,3,4,7,10]:
		var x=i*61-cam
		b(x+2,107,58,25,INK)
		b(x+4,109,54,13,0x974337)
		b(x+5,110,52,2,0xcf6843)
		b(x+4,121,54,4,0xc75d3e)
		b(x+3,125,56,4,0x702d2a)
		for j in 4: b(x+5+j*14,111,1,10,0x643433)
		b(x+1,104,2,28,0xffbf60)
		glow(x+22,139,92,55,GOLD,0.14)
	for x in [9-cam,312-cam,413-cam,617-cam]:
		b(x,41,3,97,0x503b28)
		b(x+1,41,1,96,0xffcf77)
		b(x-2,135,7,4,0x463431)
		b(x+12,40,1,16,0xc49360)
		ring(x+12,59,4,0xc49360)
	if age<23:
		var light_x=posmod(int(age*107),540)-60
		glow(light_x,136,135,96,0xffcc79,0.18)
	var dx=553-cam
	b(dx-40,34,80,100,0x2a2022)
	b(dx-35,40,70,91,0x405465)
	for i in 6: b(dx-35,92+i*7,70,2,0x283949)
	for s in [-1,1]:
		var x=dx-34+int(s==1)*34+s*round(clampf((age-24)*2,0,1)*(0 if outbound else 28))
		b(x,40,34,92,0x6c3025)
		b(x+3,44,28,53,INK)
		b(x+5,46,24,49,0x314254)
		b(x+3,100,28,24,0x9a4632)
		b(x+2,40,1,86,GOLD)
	b(dx-38,131,76,3,GOLD)
	panel(dx,26,("CANCELLED" if outbound else ("RIVER STOP" if arrived else "07  RIVER")),GOLD)
	if arrived:
		glow(dx,106,100,139,0x9ed3d7,0.41)
		panel(dx,74,"EXIT",BLUE)
	panel(350-cam,109,"LINE 07",PAPER,0x572a22)

	b(0,190,384,26,0x1d1922)
	b(0,190,384,2,0xb86236)
	for x in [0,665]:
		b(x-cam,0,8,216,INK)

func flat():
	grad(0,110,0x282938,0x715450)
	for i in 90:
		var x=i*8-cam
		b(x,20,1,89,0xeec090,0.1)
		for j in 5: b(x+4,29+j*14,2,3,0xffc384,0.08)
	b(0,102,384,9,0x291e26)
	b(0,102,384,2,0x9a6946)
	grad(111,105,0x76513f,0x30222b)
	for i in 14:
		var y=111+i*8
		b(0,y,384,1,0x3e2d31)
		b(0,y+1,384,1,0xc99661,0.43)
		for j in 7: b(j*73-posmod(cam+i*31,73),y,1,8,0x241d24)
	b(0,18,384,9,0x2d2330)
	b(0,25,384,2,0xab7656)
	door(61-cam,"14")
	for wx in [137,174,372,409,600,637]:
		window(wx-cam,42,false)
		glow(wx-cam+9,57,65,54,BLUE,0.25)
		poly([wx-cam,66,wx-cam+19,66,wx-cam+66,157,wx-cam+35,157],0xa7deed,0.061)
	for i in 15:
		var x=126+i*5-cam
		b(x,84,5,26,0x422f2c)
		b(x,85,3,23,0xba8c69)
		b(x,88,2,15,0x91644c)
	var u=218-cam
	b(u-19,50,45,3,0x36282b)
	b(u,46,2,7,GOLD)
	poly([u-4,54,u+4,54,u+14,62,u+17,80,u+11,80,u+8,70,u+9,95,u-10,95,u-8,70,u-13,83,u-18,79,u-12,60],0x293848)
	b(u-1,56,2,37,0x596062)
	b(u,64,6,4,0xd89247)
	box(265-cam,112)
	b(300-cam,131,205,47,0x44202a)
	b(303-cam,133,199,43,0x9a6447)
	b(305-cam,135,195,39,0x602e2f)
	for i in 12:
		var x=314+i*16-cam
		for j in 2:
			var y=145+j*18
			poly([x-6,y,x,y-6,x+6,y,x,y+6],0x955445)
			b(x-2,y-2,4,4,0x613337)
	u=352-cam
	b(u-41,80,73,28,0x49312b)
	for i in 5:
		b(u-39+i*13,82,12,23,0x916044)
		b(u-34+i*13,84,3,2,GOLD)
	b(u-44,77,79,4,0xe69d61)
	for i in 4:
		b(u-28+i*10,74-i,4,3+i,0xa1aaaa)
		b(u-28+i*10,65-i,2,11,0x362835)
	b(u-31,44,36,4,0x42292c)
	for i in 4:
		var x=u-27+i*8
		b(x,49,3,12,0x263442)
		b(x,48,4,3,0xc6bc98)
		b(x,58,3,5,0xc55d2c)
	u=507-cam
	b(u-38,38,76,48,0x3d292a)
	b(u-36,40,72,43,0xe6bc79)
	for j in 4:
		b(u-32,44+j*9,55,2,0x895847)
		b(u-31+j*12,43,1,34,0x55474a)
	b(u+7,55,21,21,0x302728)
	mark(u+17,65)
	b(u-46,87,92,7,0x382326)
	b(u-46,87,92,2,0xc28957)
	for dx in [-41,36]: b(u+dx,94,5,20,0x392326)
	b(u-33,84,20,3,PAPER)
	l(u+31,86,u+36,59,INK)
	l(u+36,59,u+13,52,INK)
	b(u+9,52,11,6,0x234043)
	b(u+10,58,9,2,0xffebad)
	glow(u+13,62,149,136,GOLD,0.54)
	glow(u+4,89,146,65,GOLD,0.41)
	u=630-cam
	b(u-39,91,81,35,0x30222a)
	b(u-37,88,78,32,0xc8b190)
	b(u-32,86,18,19,0xf6d8a5)
	b(u-12,87,52,35,0x336064)
	for j in 7: b(u-10+j*7,87,2,34,0x4d7772)
	b(0,191,384,25,0x151521)
	b(0,191,384,3,0x5c4040)
	for x in [0,692]: b(x-cam,0,8,216,INK)
	for i in 25:
		b(470-cam+noise_i(i,93)+sin(t+i)*4,105-posmod(i*13+int(t*4),72),1,1,PAPER,0.39)

func below():
	grad(0,216,0x09131f,0x21404a)
	for x in [55,76,288,306]:
		b(x,0,16,216,DARK)
		b(x+1,0,12,216,0x42464a)
		b(x+4,0,3,216,0x73705d)
		for j in 4:
			b(x-2,18+j*61,20,6,INK)
			b(x-2,19+j*61,20,2,0x747060)
	for i in 18:
		b(100,50+i*9,181,9,0x27323a)
		b(100,50+i*9,181,3,0x55666a)
		b(100,50+i*9,181,9,INK,i/18.0)
	b(98,0,184,49,DARK)
	b(175,35,34,3,0xffdd97)
	glow(192,35,192,112,GOLD,0.58)
	mark(127,30)
	for x in [94,282]:
		b(x,51,5,165,0x973b27)
		for j in 5: b(x-2,52+j*37,9,3,0xcb7852)
	glow(193,212,182,89,BLUE,0.23+sin(t*5)*0.07)


# The adventurer's boots, hands and torso have independent walk phases.
func player_sprite(x,y,f,stride,back,phase=1.0,armed=false):
	var h=y-17-round(absf(stride))
	var top=y-36*phase
	glow(x,y-1,39,10,DARK,0.85)
	b(x-9,y-2,19,3,DARK,0.52)
	for side in [-1,1]:
		var u=x+side*4
		var foot=y+minf(0,round(side*stride*4))
		if top<foot:
			b(u-3,maxf(top,h+5),7,foot-maxf(top,h+5),DARK)
			b(u-2,maxf(top,foot-8),5,foot-maxf(top,foot-8),0x445663)
			b(u-3+f,foot-3,7,3,0x101925)
			b(u-2,foot-3,4,1,0xb35b2d)
	if phase>0.22:
		b(x-6,h+2,13,7,INK)
		b(x-5,h+4,11,2,0x556875)
		b(x-2,h+4,4,2,0xbab5a1)
	if phase>0.38:
		b(x-8,h-7,17,11,DARK)
		b(x-6,h-6,13,9,0xc04b20)
		b(x-6,h-6,13,2,0xffb051)
		for s in [-1,1]:
			var u=x+s*8
			var v=h+round(s*stride*2.5)
			b(u-2,v-5,6,6 if armed else 12,DARK)
			b(u-2,v-5,5,5,0xbf4b1f)
			b(u-2,v-5,5,2,0xff9834)
			if armed: continue
			b(u-2,v+1,5,3,0x697880)
			b(u-1,v+2,4,1,0xdac6a0)
			b(u-1,v+5,4,3,0x111724)
			b(x+s*4-1,h-3,3,4,0xff8126)
		b(x-2,h-4,5,7,0x20323c)
		b(x-1,h-3,3,2,BLUE)
		if back:
			b(x-4,h-6,9,9,0x313d44)
			for j in 3: b(x-3,h-5+j*3,7,1,0x92a6a6)
			b(x-1,h-3,3,3,GOLD)
	if phase>0.65:
		b(x-6,h-15,13,8,0x171621)
		b(x-5,h-17,11,11,0x291e21)
		b(x-4,h-18,8,3,0x382727)
		b(x-3,h-17,6,1,0x73402b)
		if !back:
			var u=x+f
			b(u-4,h-14,9,8,0xd18959)
			b(u-3,h-14,7,2,0xf5b878)
			b(u-5,h-12,11,3,0x101826)
			for s in [-1,1]:
				b(u+s*3-1,h-11,3,1,0xa7d7d2)
			b(u,h-10,1,2,0xffcd8d)
			b(u-4,h-8,9,2,0x4a2b23)
			b(u-3,h-7,7,3,0x321f20)
			b(u-1,h-7,3,1,0xcd8659)
		else:
			b(x-4,h-11,9,4,0x422c27)
			b(x-3,h-7,7,1,0xac603e)

func materialize(x,y,f,stride,back,seconds):
	var p=smoothstep(0.23,1.72,seconds)
	var edge=y-round(p*36)
	var power=sin(PI*seconds/2.1)
	glow(x,y-12,146,168,0x82e0ec,power*0.68)
	glow(x,y,113,16,BLUE,power)
	for i in 29:
		var dx=(noise_i(i,85)-42)*(1-p)
		var dy=(noise_i(i*37,84)-45)*(1-p)
		var sy=edge+dy
		b(x+dx,sy,1+noise_i(i,4),1,0xc9ffff,power)
	if p>0: player_sprite(round(x),round(y),f,stride,back,p)
	glow(x,edge,67,26,0xd6ffee,power)
	b(x-15,edge,31,1,0xd6ffff,power)
	for j in [-1,1]:
		b(x+j*(11+18*(1-p)),y-45,1,44,BLUE,0.52*power)

func sentinel(x,y,f,gesture):
	# A fused rib cage, a translucent air sac and a second elbow distinguish the patrol.
	var breath=sin(t*2.3+float(y)*0.34)
	var h=y-25+round(breath*0.8)
	glow(x,y-7,50,53,0x010714,0.78)
	for s in [-1,1]:
		var u=x+s*6
		b(u-4,h+8,8,14,0x080f1c)
		b(u-3,y-12,6,8,0x404656)
		b(u-2,y-13,4,3,0x88816e)
		b(u-3+f,y-5,8,5,DARK)
		b(u-3+f,y-4,6,1,0x667376)
		b(u-3,h+8,6,5,0x262b36)
		for j in 3: b(u-3,h+7+3*j,6,1,0x566268)
	b(x-10,h-9,21,20,0x0b121e)
	b(x-7,h-8,15,16,0x384551)
	b(x-5,h-5,11,13,0x391f2c)
	for s in [-1,1]:
		for j in 4:
			l(x+s*7,h-5+j*3,x+s*2,h-2+j*3,0xad9779)
		var u=x+s*11
		var dy=round(gesture*2)*s
		b(u-4,h-9+dy,8,9,DARK)
		b(u-3,h-8+dy,6,5,0x56616a)
		b(u-3,h-8+dy,6,1,0xad9b7d)
		b(u-2,h-3+dy,5,12,INK)
		b(u-1,h+dy,3,7,0x703839)
		for j in 3: b(u-2,h+j*3+dy,5,1,0x9e886e)
		b(u-2+s,h+7+dy,6,6,0x141925)
		for j in 2: l(u-1+j*3+s,h+12+dy,u-1+j*3,h+16+dy,0xc2aa82)
		poly([u-3,h-9+dy,u+s*4,h-16+dy,u+3,h-9+dy],0x79796d)
	var tank=x-10*f
	b(tank-3,h-15,7,12,DARK)
	b(tank-2,h-14,5,9,0x3e474d)
	b(tank-1,h-13,3,6,0xb75c50,0.64+breath*0.32)
	b(x-7,h-18,15,12,0x101622)
	b(x-5,h-20,11,4,0x686b66)
	b(x-5,h-18,11,3,0x383f47)
	b(x-4+f,h-14,9,2,0xc52b22)
	b(x+f*4,h-14,2,2,0xffd49d)
	b(x-2+2*f,h-11,5,6,0x77776a)
	for i in 2: b(x-1+2*f+i*2,h-10,1,5,INK)
	l(tank,h-9,x+2*f,h-7,0x99795c)
	glow(x+f*3,h-13,24,14,0xff3623,0.55)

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

func limb(a,bp,width,col):
	draw_line(a.round(),bp.round(),c(col),width)
	draw_circle(bp.round(),width*0.48,c(col))

func weapon_arm(base,stride,side,hand,bend=4.0):
	var shoulder=base+Vector2(side*7,-20-round(absf(stride)))
	var elbow=shoulder.lerp(hand,0.48)+Vector2(side*1.5,bend)
	limb(shoulder,elbow,7,INK)
	limb(shoulder,elbow,5,0xcd521c)
	limb(shoulder-Vector2(1,1),elbow-Vector2(1,1),2,0xffa43f)
	limb(elbow,hand,6,0x101925)
	limb(elbow,hand,4,0x556675)

func glove(p):
	b(p.x-3,p.y-2,6,5,0x09101a)
	b(p.x-2,p.y-1,4,2,0x586368)
	b(p.x-2,p.y-1,4,1,0xbfb8a1)

func bar_pose(base,stride,facing,h,rot,offset=Vector2.ZERO):
	var free=base+Vector2(-9*facing,-11+stride*2)
	weapon_arm(base,stride,-facing,free)
	glove(free)
	weapon_arm(base,stride,facing,h)
	draw_crowbar(h.round(),rot,facing)
	draw_set_transform(h.round(),rot,Vector2(1,facing))
	b(-4,-2,8,5,DARK)
	for j in [-3,-1,1]:
		b(j,-2,2,4,0x404c59)
		b(j,-2,1,3,0x99aaa6)
	b(-3,2,5,1,0xed8337)
	draw_set_transform(offset)
