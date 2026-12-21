extends "res://ink.gd"

func spire(x,y,h,col):
	b(x-7,y-h,15,h,col)
	b(x-9,y-h,19,3,col)
	poly([x-9,y-h,x,y-h-25,x+10,y-h],col)
	b(x,y-h-32,1,18,col)
	b(x-2,y-h-28,5,1,col)
	for dx in [-7,6]:
		b(x+dx,y-h-9,2,12,col)
		b(x+dx,y-h+5,1,5,0xd18d62,0.6)
	ring(x,y-h+9,4,0xd8ad7b,0.68)
	l(x,y-h+9,x+2,y-h+7,0xeccd8e)
	b(x-10,y-h+16,21,2,col)

func skyline(scroll=0.0,base=134):
	grad(0,base,0x101c32,0x638497)
	glow(250,61,320,168,0xa3cece,0.31)
	draw_circle(Vector2(245,44),14,c(0xffedc4,0.91))
	glow(245,44,124,111,0xffddb4,0.4)
	for i in 41:
		var y=noise_i(i,90)
		var x=posmod(noise_i(i*59,510)+int(t*(1+i%4)),510)-66
		glow(x,y,70+i%8*14,4+i%7*2,0x82a8b8,0.24)
	for j in 3:
		var col=[0x476475,0x304a60,0x1b3247][j]
		var step=21+5*j
		var off=int(scroll*(0.1+j*0.17))
		for k in range(floori(float(off)/step)-1,floori(float(off)/step)+21):
			var x=k*step-off
			var h=noise_i(k+j*31,27)+40-j*11
			var y=base-h
			b(x,y,step,h,col)
			b(x+4,y-8,3,11,col)
			poly([x,y,x+step/3,y-9,x+step-7,y-9,x+step,y],col)
			if posmod(k+j*5,9)==4:
				spire(x+11,base,h+14,col)
			for i in 10:
				if noise_i(k*131+i*3+j,5)==1:
					b(x+3+i%5*4,y+3+i/5*8,2,4,0xffca7c,0.32+j*0.19)
	glow(175,base-3,460,79,0xffb67d,0.24)

func lamp(x,y,h=73):
	var top=y-h
	b(x-5,y-3,11,4,DARK)
	b(x-3,y-14,7,13,0x162331)
	b(x-1,top,3,h-6,DARK)
	b(x-1,top+5,1,h-9,0x4f5b5e)
	for dy in [5,13,h-17,h-8]:
		b(x-3,top+dy,7,2,0x101924)
	poly([x-6,top-11,x+7,top-11,x+4,top+2,x-3,top+2],DARK)
	b(x-3,top-10,7,10,0xffba57)
	b(x-2,top-10,4,8,0xffffc5)
	poly([x-8,top-11,x,top-18,x+9,top-11],DARK)
	b(x,top-21,1,6,DARK)
	b(x-7,top-12,15,1,0x89523a)
	glow(x,top-5,118,123,0xff962f,0.4)
	glow(x,top-5,49,46,0xffb555,0.76)
	poly([x-3,top,x+4,top,x+34,y,x-33,y],0xffb34e,0.045)
	glow(x,y,114,31,0xffb84f,0.28)
	shimmer(x,y+3,11,53,0xffb342,x)

func opening_view():
	skyline(t*0.3)
	spire(302,135,81,0x182b40)
	spire(322,135,70,0x182b40)
	b(299,88,24,49,0x182b40)
	for i in 4:
		b(305+4*i,97,2,9,GOLD,0.67)
	for i in 7:
		var x=5+i*33
		b(x,126,32,14,0x0d1b2b)
		b(x,120,1,8,0x0d1b2b)
		b(x,121,33,1,0x0d1b2b)
		for j in 7:
			b(x+j*5,123,1,5,0x0d1b2b)
	grad(137,79,0x233d51,0x0a1422)
	for i in 540:
		var x=noise_i(i,384)
		var y=noise_i(i*43,78)+138
		b(x,y,2+i%13,1,0x6bb2c8,0.06+i%3*0.041)
	for x in [18,124,158,179,210,355]:
		shimmer(x,138,6,56,GOLD,x)
	for x in [112,120,277,286]:
		l(372,140,x,215,0x79a3ae)
		l(372,141,x,217,DARK)
	for x in [182,367]:
		b(x-2,24,5,115,0x0d1b2b)
		b(x-8,31,22,3,0x0d1b2b)
		b(x-5,21,12,4,0x0d1b2b)
	wire(-15,-12,183,31,12,DARK)
	wire(183,31,385,7,19,DARK)
	wire(178,24,368,25,24,DARK)
	wire(45,-2,388,77,13,DARK)
	wire(186,37,390,1,4,DARK)
	lamp(158,145,54)
	lamp(61,141,37)
	# Electric car, viewed from the near platform.
	var f=216
	for j in 2:
		var x=f+16+j*18
		l(x,76,x+32,56,DARK)
		l(x+1,76,x+33,56,DARK)
		l(x+32,56,x+19,42,DARK)
	b(247,42,29,2,DARK)
	poly([214,80,224,70,286,70,362,97,362,141,286,166,214,162],0x090f17)
	poly([287,82,360,100,360,137,287,156],0x742f2a)
	poly([287,82,360,100,360,120,287,122],0xba895e)
	for i in 8:
		var x=292+i*8
		var y=87+i*2
		var h=30-i*2
		b(x,y,7,h,0x151f2c)
		b(x+1,y+2,5,h-5,[0xffb654,0x573834,0xd6833f,0xffd484][i%4])
		b(x+1,y+5,5,1,0x442f2c)
		b(x+1,y+h-8,4,7,0x342c2c)
		if i in [0,1,6,7]:
			b(x,y+h,6,32-i*2,0x401e25)
			b(x+1,y+h+2,4,26-i*2,0x933f2a)
		shimmer(x,158-i*2,5,50,0xe77a36,i)
	l(288,126,358,122,GOLD)
	l(288,152,358,136,0x9b6244)
	poly([211,85,216,76,281,76,290,83,290,150,284,156,217,156,211,149],0xb9482b)
	b(211,83,79,40,0xffcc88)
	b(214,79,73,4,0xe4ad73)
	b(209,81,83,2,DARK)
	b(217,85,67,10,INK)
	center(250,87,"07  RIVER",GOLD)
	for x in [215,251]:
		b(x,97,34,23,0x663b2a)
		b(x+1,98,32,21,0x192331)
		b(x+3,99,29,18,0xd17a38)
		b(x+4,100,27,3,0xffcf73)
		b(x+9,101,2,14,0x34252a)
		b(x+22,101,1,14,0x34252a)
		b(x+2,113,30,5,0x553532)
		l(x+5,117,x+16,103,0x27232a)
		glow(x+15,106,65,41,GOLD,0.32)
	b(268,104,6,7,INK)
	b(266,110,11,7,INK)
	b(211,125,79,2,0xffcc88)
	b(212,150,77,2,0x682b2a)
	b(217,155,68,4,0x202838)
	b(241,157,18,6,DARK)
	b(244,158,11,2,0x607079)
	for x in [221,279]:
		draw_circle(Vector2(x,139),6,c(INK))
		draw_circle(Vector2(x,139),4,c(0xffedbc))
		glow(x,139,92,81,0xffa340,0.49)
		glow(x,139,32,29,0xffd878,0.95)
		shimmer(x-7,164,18,58,0xff9f40,x)
		shimmer(x-9,165,7,48,0xffe399,x)
	center(250,135,"207",PAPER)
	lamp(374,169,94)
	for i in 165:
		b(i,0,1,216,0x050e1d,0.94-0.64*pow(i/165.0,3))
	glow(180,108,134,372,0x050e1d,0.56)
	rain()


func panel(x,y,s,col=PAPER,bg=0x172b37):
	var w=tw(s)+12
	b(x-floor(w/2.0)-1,y-1,w+2,15,DARK)
	b(x-floor(w/2.0),y,w,13,col,0.64)
	b(x-floor(w/2.0)+1,y+1,w-2,11,bg)
	center(x,y+3,s,col)

func pavement():
	grad(103,113,0x354757,0x101f32)
	for j in 17:
		for i in 26:
			var x=i*16-16-posmod(cam+j%2*8,16)
			var y=105+j*7
			var r=noise_i(i+floori((cam+j%2*8)/16.0)+j*101,29)
			b(x,y,15,6,0x728a92,r/220.0)
			b(x,y,15,1,0x849095,r/170.0)
			b(x+1+r%6,y+2,2+r%8,1,0x080e1a,0.23)
			if r<6:
				b(x-3,y+3,18+r,2,0x70a7c7,0.18)
				b(x,y+4,11+r,1,0xa0e7f7,0.22)

	for i in 130:
		var x=posmod(noise_i(i,384)-cam,384)
		var y=noise_i(i*19,93)+111
		b(x,y,2+i%13,1,0x8db7c1,0.18)

func window(x,y,lit,shade=0x131e30):
	b(x-2,y-2,23,29,0x0f1926,0.73)
	b(x-1,y-1,21,26,0x64636a)
	b(x,y,19,25,shade)
	if lit:
		b(x+1,y+1,17,22,0xe68843)
		b(x+1,y+2,16,16,0xffcb76)
		b(x+1,y+1,3,22,0xa95637)
		b(x+14,y+1,4,22,0x934135)
		b(x+5,y+18,5,4,0x704734)
		glow(x+9,y+11,77,64,0xff8837,0.31)
	else:
		b(x+1,y+1,17,14,0x28384c)
		b(x+3,y+3,1,11,0x38485a)
	b(x+9,y,2,24,0x272535)
	b(x,y+7,19,2,0x272535)
	b(x-3,y+25,25,3,0x131e2c)
	b(x-3,y+25,25,1,0x616268)

func block(x,k,industrial=false,lights=1.0):
	var wall=[0x394451,0x55464a,0x354954,0x4c494d,0x2d3e51][posmod(k,5)]
	if industrial: wall=0x393e47
	b(x,0,240,106,wall)
	for i in 186:
		var px=x+noise_i(k*47+i,235)
		var y=noise_i(i*31,104)
		b(px,y,2+i%11,1+i%3,DARK,0.15)
		if i%6==0:
			b(px,y,1,14,0x0f1b28,0.19)
	for y in [8,52,99]:
		b(x,y,240,7,0x121d2b)
		b(x,y,240,2,0x62616a)
		b(x,y+2,240,2,0x343748)
	for i in 6:
		var px=x+11+i*39
		var lit=noise_i(k*49+i,5)<2 and lights>noise_i(i*31+k*11,99)/100.0
		window(px,18,lit and !industrial)
		window(px,66,lit and !industrial,0x162537)
		if lit and !industrial:
			shimmer(px+10,107,14,40,0xff9d41,i)
		if i%3==1:
			b(px-8,43,41,4,0x182434)
			for j in 10: b(px-7+j*4,34,1,10,DARK)
			b(px-9,33,42,2,DARK)
	for dx in [0,233]:
		b(x+dx,0,6,106,INK)
		b(x+dx+2,0,2,104,0x5c6366)
		for y in [19,60,90]: b(x+dx-1,y,8,2,0x131d29)
	if industrial:
		for y in [26,35]:
			b(x,y,240,8,DARK)
			b(x,y+1,240,4,0x6a5751)
			b(x,y+2,240,1,0x97816a)
			for i in 8: b(x+i*30,y,2,7,0x282537)

func door(x,num="",opened=false):
	b(x-21,55,42,52,0x202534)
	b(x-19,54,38,53,0x696165)
	b(x-16,56,32,49,DARK)
	if !opened:
		b(x-14,57,28,47,0x543b36)
		for y in [59,82]:
			b(x-11,y,22,19,0x292433)
			b(x-10,y+1,20,16,0x684638)
		b(x+9,78,2,6,GOLD)
	if num: panel(x,60,num,GOLD)
	b(x-20,105,40,3,0x76706a)
	b(x-23,108,46,3,0x404550)
	b(x-17,51,34,3,INK)
	b(x-7,52,14,2,0xffdfa0)
	glow(x,56,99,68,GOLD,0.54)
	glow(x,104,83,31,GOLD,0.22)

var lift=0
const RAIL_TOP=149
const CAR_DROP=RAIL_TOP-113
const WHEEL_RADIUS=6

func tram_track():
	# A raised flagstone sidewalk, a stone kerb and a recessed gutter.
	grad(103,21,0x192331,0x4b5963)
	for j in 3:
		for i in 18:
			var x=i*24-posmod(cam+j%2*12,24)
			var y=103+j*7
			var n=noise_i(floori((cam+x)/24.0)+j*41,18)
			b(x,y,23,6,0x859299,0.12+n*0.009)
			b(x+2,y,18,1,0xb0bec0,0.09)
			b(x+3,y+4,n,1,0x19262c,0.3)
	b(0,103,384,4,INK,0.46)
	b(0,124,384,7,0x142331)
	for x in range(-posmod(cam,32),384,32):
		b(x,124,31,2,0x818b8e)
		b(x,126,31,3,0x43505b)
		b(x+1,124,12,1,0xb9bcb0)
	for x in range(-posmod(cam+41,192),384,192):
		b(x,129,24,5,0x0b1620)
		for j in 8: b(x+j*3,129,1,4,0x505c63)
	# Flush steel grooves in wet road setts, with staggered joints.
	for y in [RAIL_TOP-13,RAIL_TOP]:
		b(0,y-2,384,5,0x101a24)
		b(0,y,384,1,0x91a6b0)
		b(0,y+1,384,1,0x384554)
		for x in range(-posmod(cam+y*7,96),384,96):
			b(x,y,2,2,0x101720)
			b(x+2,y,12,1,0xc0caca)
			b(x+14,y,22,1,0xb7d2de,0.48)
	for x in range(-posmod(cam,48),384,48):
		b(x,143,17,1,0x879baa,0.22)
		b(x+7,145,24,1,0x879baa,0.14)

func side_car(x,opened=true):
	draw_set_transform(Vector2(0,CAR_DROP-lift))
	b(x-121,106,242,10,INK,0.65)
	b(x-120,51,240,59,DARK)
	b(x-118,48,236,55,0xad432e)
	b(x-118,52,236,31,0xe7b275)
	b(x-118,85,236,2,0xffce84)
	b(x-117,100,234,3,0x622930)
	b(x-120,46,240,5,0x101924)
	b(x-103,43,200,3,0x505054)
	for dx in [-87,60]:
		l(x+dx,43,x+dx-21,29,DARK)
		l(x+dx-21,29,x+dx,16-CAR_DROP,DARK)
		b(x+dx-12,16-CAR_DROP,28,2,DARK)
		for j in 2:
			var hub=Vector2(x+dx+j*18,RAIL_TOP-CAR_DROP-WHEEL_RADIUS)
			draw_circle(hub,WHEEL_RADIUS,c(0x586776))
			draw_circle(hub,WHEEL_RADIUS-1,c(INK))
			draw_circle(hub,2,c(0x637381))
			var spoke=Vector2.from_angle((x+cam)/float(WHEEL_RADIUS))*4
			l(hub.x+spoke.x,hub.y+spoke.y,hub.x-spoke.x,hub.y-spoke.y,0x88939a)
	for i in 10:
		var px=x-113+i*23
		b(px,55,20,24,INK)
		b(px+1,56,18,22,0xa05637)
		b(px+2,57,16,16,0xffbd62)
		b(px+1,62,18,2,0x463637)
		b(px+4,68,6,9,0x493038)
		glow(px+11,68,38,51,GOLD,0.4)
		shimmer(px+8,112,11,39,0xef7c39,i)
	b(x-16,52,32,55,INK)
	if opened:
		b(x-13,55,26,45,0x5f3832)
		b(x-12,55,24,23,0xeea656)
		b(x-10,74,20,9,0x793636)
		b(x-13,98,26,3,GOLD)
		b(x-16,104,32,3,0xf6be78)
		b(x-17,109,34,2,0xf6be78)
	else:
		for dx in [-14,1]: b(x+dx,54,13,51,0xc05830)
	panel(x+74,88,"207",PAPER,0x833521)
	panel(x-65,88,"07  RIVER",PAPER,0x833521)
	draw_set_transform(Vector2(0,-lift))

func bench(x,y):
	for dx in [-20,16]:
		b(x+dx,y-18,3,19,INK)
	for j in 3:
		b(x-23,y-16+j*5,46,4,0x603e31)
		b(x-23,y-16+j*5,46,1,0x966145)
	b(x-23,y-4,46,2,0x1d1924)

func box(x,y):
	b(x-12,y-19,25,19,0x211c24)
	b(x-11,y-18,23,16,0x664535)
	for j in 4: b(x-10+j*6,y-17,1,14,0x402c29)
	l(x-10,y-4,x+10,y-17,0xab7247)
	b(x-12,y-20,25,2,0x926649)
	b(x-11,y-3,23,1,0x86563d)

func notice(x,y,s):
	b(x-16,y-34,32,34,INK)
	b(x-14,y-32,28,27,0x5c5044)
	for i in 3:
		var px=x-12+i*8
		b(px,y-30+i*3,8,14,0xdbbc8e)
		for j in 3: b(px+1,y-27+i*3+j*2,5,1,0x866459)
	panel(x,y-47,s,BLUE)

func bridge(x):
	b(x,80,480,26,0x345368)
	for j in 38:
		b(x+noise_i(j,480),81+noise_i(j*16,22),9,1,0xa5ccce,0.24)
	for i in 16:
		b(x+i*30,73,3,34,INK)
		for j in 5: b(x+i*30+j*6,81,1,24,INK)
	b(x,78,480,3,DARK)
	b(x,78,480,1,0x92745f)
	b(x,98,480,2,INK)
	for dx in [51,267,435]:
		lamp(x+dx,109,63)

func booth(x,stamp_time):
	b(x-56,40,112,72,0x16232f)
	b(x-51,45,102,51,0x365058)
	b(x-44,61,88,31,DARK)
	b(x-41,62,82,27,0xc0814c)
	for j in 8:
		b(x-39+j*10,66,7,9,0x4b3b38)
		b(x-38+j*10,67,5,2,PAPER)
	b(x-53,90,106,22,0x29414a)
	b(x-55,90,110,4,0xa66b4b)
	b(x-54,94,108,1,INK)
	b(x-60,39,120,5,INK)
	panel(x,45,"CIVIC REGISTRY",GOLD)
	glow(x,63,138,88,0xffaf55,0.29)
	b(x-4,71,9,13,0x322d37)
	b(x-3,74,7,7,0xd89061)
	b(x-4,76,8,2,INK)
	b(x-7,81,14,9,0x273b42)
	b(x-2,81,3,8,PAPER)
	b(x+6,89,13,3,PAPER)
	var dy=round(8*clampf(1-absf(stamp_time-0.42)*4,0,1))
	b(x+8,78+dy,9,3,INK)
	b(x+11,73+dy,3,6,0x903d2c)
	if stamp_time>0.42: b(x+9,89,5,2,0xb63c2b)
	shimmer(x,114,42,53,0xe88e45)

func crossing(x,open):
	b(x-69,0,138,112,0x152334)
	for i in 9:
		b(x-60+i*15,18,3,91,0x284256)
	b(x-63,49,126,56,0x0b1622)
	for dx in [-53,49]:
		b(x+dx,44,6,70,0x625353)
		b(x+dx-2,41,10,5,0xff6034)
		glow(x+dx,44,37,43,0xff4b17,0.65)
	for s in [-1,1]:
		var edge=x+s*round(open*49)
		for j in range(0,50-int(open*49),6):
			b(edge+s*j,57,2,47,0x6c7071)
		for j in range(0,50-int(open*49)):
			b(edge+s*j,88,1,9,GOLD if j%12<6 else INK)
	panel(x,23,"SOUTH CROSSING",GOLD)
	b(x-103,79,16,30,INK)
	ring(x-95,85,8,0xe06134)
	var angle=open*11
	l(x-95,85,x-95+cos(angle)*8,85+sin(angle)*8,GOLD)

func cable_layer():
	for i in range(floori(cam/320.0),floori(cam/320.0)+3):
		var x=i*320-cam
		wire(x,16,x+320,16,22,INK)
		wire(x,20,x+320,20,15,INK)
		b(x,0,3,34,DARK)
		b(x-6,17,16,3,INK)
		for j in 5:
			b(x+j*64,16+int(j*(5-j)*3.4),1,6,DARK)

func awning(x,y,w):
	for k in range(w/9):
		var dx=x+k*9
		var col=0x9b4435 if k%2==0 else 0xc39561
		b(dx,y,9,10,col)
		b(dx+1,y+10,7,2,col)
		b(dx,y,9,2,INK,0.46)
		b(dx,y+8,9,3,DARK,0.24)
	b(x,y-2,w,2,INK)
	b(x,y+12,w,2,DARK,0.46)

func paper_strip(x,y):
	b(x,y,12,17,0xcdb383)
	b(x+1,y+1,10,5,0xa05135)
	for j in 3: b(x+1,y+8+2*j,8-j,1,0x6d5847)
	b(x+9,y+13,3,4,0xe8cfa1)

func street(stamp_time,unlocked,returning=false,lights=1.0):
	skyline(cam,91)
	pavement()
	for i in range(0,11):
		var x=i*240-cam
		if x>384 or x< -240 or i in [4,5]: continue
		block(x,i,false,lights)
	if cam>565 and cam<1440: bridge(960-cam)
	cable_layer()
	tram_track()
	if cam<300 and !returning: side_car(121-cam)
	if cam<475: booth(392-cam,stamp_time)
	if cam<740:
		notice(547-cam,111,"HEAT")
		awning(579-cam,58,99)
		bench(638-cam,114)
		paper_strip(671-cam,78)
		door(711-cam,"" if returning else "POST",returning)
	if cam<970:
		b(754-cam,49,4,60,INK)
		b(853-cam,49,4,60,INK)
		b(743-cam,43,123,6,0x162732)
		b(741-cam,42,127,2,0x588184)
		b(747-cam,49,115,2,0xffd48d)
		glow(802-cam,52,153,51,GOLD,0.31)
		panel(807-cam,52,"SERVICE CANCELLED" if returning else "RIVER STOP",0xff8159 if returning else GOLD)
		b(733-cam,48,3,56,INK)
		poly([734-cam,40,716-cam,32,716-cam,53,734-cam,45],0x526875)
		b(714-cam,32,3,22,INK)
		b(730-cam,39,9,8,0x293443)
		b(727-cam,79,12,15,0x192331)
		b(729-cam,81,8,9,0x824839)
		bench(833-cam,113)
		notice(912-cam,111,"EAST >")
	if cam>1040:
		door(1502-cam,"10")
		awning(1531-cam,58,72)
		bench(1570-cam,114)
		door(1635-cam,"12")
		notice(1764-cam,110,"TENANTS")
		door(1850-cam,"14",unlocked)
		panel(1850-cam,34,"MILL STREET",BLUE)
		paper_strip(1935-cam,64)
		bench(1968-cam,113)
		awning(1960-cam,55,90)
		panel(2001-cam,41,"BAKERY",PAPER,0x783c35)
		door(2086-cam,"16")
		notice(2187-cam,110,"TRAM MAP")
		paper_strip(2227-cam,73)
		paper_strip(2240-cam,67)
		box(2260-cam,110)
		box(2288-cam,110)
		door(2430-cam,"",true)
		panel(2430-cam,37,"TRAM YARD",GOLD)
		box(2511-cam,110)
		box(2530-cam,111)
	for wx in [294,491,744,951,1449,1702,1912,2142,2370,2520]:
		if abs(wx-cam-192)<248: lamp(wx-cam,115,67)
	
func yard(fraction,service,last_run=false):
	skyline(cam,98)
	pavement()
	for i in 7:
		var x=i*240-cam
		if x>384 or x< -240: continue
		block(x,i,true)
	cable_layer()
	tram_track()
	if cam<485:
		door(73-cam,"",true)
		panel(73-cam,36,"MILL STREET",BLUE)
		if !last_run: side_car(282-cam,false)
		if !last_run: box(431-cam,111)
	if cam>75 and cam<750:
		crossing(614-cam,fraction)
		notice(767-cam,110,"ORDERS")
	if cam>420 and cam<1240:
		for x in [920,946,989,1125,1151,1175]:
			box(x-cam,111)
		box(1142-cam,91)
		panel(1013-cam,48,"REPAIRS  02",BLUE)
		door(1046-cam,"02")
	if cam>800:
		door(1394-cam,"",service)
		panel(1394-cam,36,"PUMP ACCESS",BLUE)
		mark(1362-cam,82)
		b(1387-cam,63,14,12,INK)
		center(1394-cam,66,"03",PAPER)
		if service:
			for i in 7:
				b(1381-cam,80+i*4,26,2,0x5e8284,0.24+i*0.1)
			glow(1394-cam,97,51,41,BLUE,0.48)
		box(1500-cam,112)
		box(1525-cam,112)
	for wx in [143,463,702,880,1226,1440]:
		if abs(wx-cam-192)<248: lamp(wx-cam,115,62)

