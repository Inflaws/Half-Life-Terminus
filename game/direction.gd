extends "res://story.gd"

const INTRO_LENGTH=34.0
const MONOLOGUE=[
	[1.9,5.1,"Dr. Freeman.\nDo you hear that?"],
	[5.6,9.3,"The last sound you heard was a city\ncoming apart."],
	[9.9,13.4,"And now...\nthe first tram of the morning."],
	[14.1,18.3,"They've been quite industrious\nin your absence."],
	[18.9,23.1,"A roof for every family.\nA seat for every passenger."],
	[23.6,27.7,"Provided, of course,\nthat one can find the name."],
	[28.4,32.8,""]
]

func echo_phrase(seconds):
	return "Your presence..." if seconds<1.6 else "Your presence has been noted."

func intro_tick(delta):
	var last=age
	age+=delta
	for cue in [[9.8,"bell",-16,0.73],[19.1,"switch",-6,0.71],[25.4,"stamp",-10,0.76],[31.7,"slide",-18,0.64]]:
		if last<cue[0] and age>=cue[0]: play(cue[1],cue[2],cue[3])
	if age>=INTRO_LENGTH: enter_tram()

func intro():
	var mist=smoothstep(0,4,age)
	var street_view=smoothstep(8.5,12.0,age)
	var approach=smoothstep(2.0,28.0,age)
	var departure=smoothstep(30,33.5,age)
	b(0,0,384,216,0x040a12)
	if street_view>0:
		skyline(30+age*2,137)
		b(0,0,384,145,INK,1-street_view*0.68)
		var tram_x=round(lerpf(540,93,smoothstep(9.7,17.6,age)))
		tram_track()
		side_car(tram_x,false)
		b(0,0,384,151,DARK,0.54)
		rain(0.42)
	glow(192,91,359,206,0x537683,0.66*mist)
	for i in 8:
		var x=i*58-11
		b(x,0,5,157,DARK)
		b(x+5,0,1,157,0x405769)
		b(x,116,58,3,INK)
	grad(148,68,0x20323d,0x040912)
	for i in 13: l(192,112,i*62-180,215,0x58808d,0.19)
	for i in 7: b(0,148+i*i*2,384,1,0x789794,0.13)
	# Pieces of glass suspended in the instant before the street comes into view.
	for i in 46:
		var x=noise_i(i,382)
		var y=noise_i(i+87,143)+8+sin(age*0.46+i)*2
		var d=1+noise_i(13*i,6)
		poly([x,y,x+d,y-2*d,x+2,y+d],0xe8edcf,(1-street_view)*0.46)
	var w=54+round(approach*59)+round(departure*263)
	b(192-w/2,11,w,146,0x141d2a,0.92)
	for s in [-1,1]:
		var edge=192+s*w/2
		b(edge,10,2,149,0x82a1a0)
		b(edge+s*4,11,3,148,INK)
		glow(edge,90,35,206,BLUE,0.42)
	b(192-w/2,156,w,2,0xdfebce)
	glow(192,156,2*w,27,BLUE,0.5)
	if age>=16.3 and age<29.4:
		var a=smoothstep(16.3,18.3,age)*(1-smoothstep(27.5,29.4,age))
		ledger(21,51,a)
	hand_in_glass(approach,departure,age)
	for cue in MONOLOGUE:
		if age>=cue[0] and age<cue[1]:
			var words=cue[2] if cue[2]!="" else echo_phrase(age-28.4)
			var rows=words.split("\n")
			center(192,165,"G-MAN",GOLD,1,2)
			for i in rows.size(): center(192,179+11*i,rows[i],PAPER,1,2)
	if age>1.3 and age<7: txt(308,203,"ESC  SKIP",0x91a9ac)
	b(0,0,384,216,0xffe6bc,1-smoothstep(0.25,1.8,age))
	b(0,0,384,216,0xa9dace,smoothstep(32.4,33.6,age))
	b(0,0,384,216,DARK,smoothstep(33.55,34,age))

func ledger(x,y,a):
	b(x-3,y-3,108,83,INK,a)
	b(x,y,102,77,0xd1bc92,a)
	if a>0.6: txt(x+6,y+5,"PASSENGERS",0x34313a)
	for i in 6:
		var row=y+18+9*i
		b(x+5,row,91,1,0x615848,a*0.7)
		var erased=smoothstep(23.7,25.4,age) if i==3 else 0
		b(x+8,row+3,4,3,0x463832,a)
		b(x+17,row+3,round((36+noise_i(i,31))*(1-erased)),3,0x463832,a)
		if i==3 and erased>0: b(x+15,row+4,74*erased,1,0xb83b28,a)

func hand_in_glass(approach,departure,scene_time):
	# A shadow approaches the door while the city moves behind the glass.
	var zoom=0.68+0.54*approach
	draw_set_transform(Vector2(192,158),0,Vector2(zoom,zoom))
	var body=0x070e18
	var rise=round(sin(scene_time*1.6))
	for s in [-1,1]:
		b(s*6-5,-53,10,51,body)
		b(s*6-6,-4,13,4,body)
		l(s*6,-46,s*7,-7,0x15222e)
	poly([-12,-48,-15,-85,-5,-91,6,-91,16,-85,12,-48],body)
	b(-6,-94,12,8,body)
	b(-8,-108+rise,16,17,body)
	b(-6,-111+rise,12,5,body)
	b(-7,-94+rise,13,5,body)
	b(-8,-108+rise,1,13,0x8aacb0)
	b(-7,-109+rise,6,1,0x8aacb0)
	b(-5,-100+rise,4,1,0xa0bcbc,approach*0.8)
	poly([-6,-89,1,-70,6,-89],0x556978)
	b(-1,-87,3,15,0x6a362d)
	poly([-14,-85,-19,-83,-21,-51,-15,-49,-10,-78],body)
	b(-21,-52,5,8,0x50626a)
	b(-24,-46,11,6,body)
	b(-34,-43,32,21,body)
	b(-34,-42,32,1,0x586977)
	b(-20,-40,4,2,0x927966)
	var reach=smoothstep(19.2,21.5,scene_time)*(1-smoothstep(27.2,29.5,scene_time))
	var hx=20+round(17*reach)
	var hy=-48-round(28*reach)
	var elbow=Vector2(17+round(reach*4),-65)
	draw_line(Vector2(14,-82),elbow,c(body),7)
	draw_circle(elbow,4,c(body))
	draw_line(elbow,Vector2(hx,hy+1),c(body),6)
	b(hx-3,hy,6,6,0x61757c)
	if reach>0.8: b(hx+2,hy,6,2,0xa6b6ad)
	draw_set_transform(Vector2.ZERO)
	glow(192,85,118,182,0x93bfbc,0.13+departure)
	for i in 19:
		var y=24+i*7
		b(137,y,110,1,0x87a5ac,0.035+0.1*departure)

func give_key():
	var f=smoothstep(0,0.68,handoff)
	var x=lerpf(790+sign(pos.x-790)*7,pos.x-6,f)-cam
	var y=lerpf(103,pos.y-13,f)-sin(f*PI)*11
	glow(x,y,21,21,GOLD,0.57)
	ring(x,y,3,GOLD)
	b(x+2,y,9,1,GOLD)
	b(x+8,y,2,3,GOLD)


func quay_scene(reopened=false):
	if cam<570 or cam>1440: return
	# Both flights flank a raised span. Foot traffic continues beneath it.
	b(0,216,384,190,0x0b1c2a)
	for i in 200:
		var x=posmod(noise_i(i,384)-cam+roundi(sin(i+t)*3),384)
		b(x,216+noise_i(19*i,154),3+i%15,1,0x78b6bf,0.07+(i%6)*0.035)
	for wx in [974,1124,1270,1426]: shimmer(wx-cam,218,10,140,0xf49241,wx)
	var x=1109-cam
	if reopened:
		# street() already drew the continuous rails behind the street furniture.
		var deck=RAIL_TOP+5
		b(x,deck,182,216-deck,0x26374a)
		for j in 15:
			b(x+1+j*12,deck,11,214-deck,0x3b4e5e)
		for y in [174,207]:
			b(x,y,182,3,0x172636)
			for j in 15: b(x+5+j*12,y,2,2,0x829499)
	else:
		b(x,99,182,117,0x142232)
		b(x,111,182,97,0x203446)
		for row in 9:
			for col in 8:
				b(x+1+col*22+row%2*4,111+row*11,20,10,0x4c6267,0.19+0.05*((row+col)%3))
		b(x+23,148,136,68,0x101d29)
		for i in 10:
			b(x+24+i*14,154,6,56,0x344351)
			b(x+24+i*14,157,2,53,0x566268)
		for y in [169,191]: b(x+22,y,138,4,0x090f1a)
		for side in [0,161]:
			b(x+side,101,21,130,0x101f2a)
			for j in 9:
				b(x+side+2,107+j*13,17,11,0x444c4e)
				b(x+side+3,108+j*13,16,2,0x7d7770)
			b(x+side+7,105,6,5,0xff6035)
			glow(x+side+10,107,49,47,0xff401e,0.69)
		for i in 18:
			b(x+1+i*10,137,10,7,0x141923 if i%2 else 0xffae43)
		panel(x+91,114,"BRIDGE CLOSED",GOLD)
	b(x+12,210,159,9,0x374f58)
	b(x+12,212,159,2,0x997660)
	for wx in [983,1291]:
		var stair=wx-cam
		b(stair,181,125,94,DARK)
		for j in 10:
			var y=181+j*9
			b(stair+3,y,119,8,0x253947)
			b(stair+3,y,119,3,0x657580)
			b(stair+3,y,119,1,0xa0adad)
			for k in 6: b(stair+6+k*19,y+1,1,4,0x374757)
		for u in [stair,stair+121]:
			b(u,167,4,105,0x722e1e)
			b(u,167,1,103,GOLD)
			for j in 5: b(u-2,168+22*j,8,4,0xbb5a2a)
	b(1108-cam,250,184,20,INK)
	b(1110-cam,251,180,14,0x354851)
	b(1110-cam,252,180,1,0x7d8b8d)
	for j in 17: b(1110+j*11-cam,253,1,10,0x152636)
	b(981-cam,266,438,61,INK)
	for i in 36:
		var u=984-cam+i*12
		b(u,267,11,58,0x45535b)
		b(u,269,10,54,0x263e4d)
		b(u,269+noise_i(i,16),8,2,0x607784)
		b(u+2,319,2,2,0x91aba8)
	for y in [272,313,325]: b(982-cam,y,435,2,0x627279)
	b(983-cam,327,435,4,DARK)
	for wx in [998,1122,1280,1401]:
		b(wx-cam,302,4,29,0x142332)
		b(wx-cam,302,4,3,GOLD)
		glow(wx-cam,302,37,43,GOLD,0.58)
		shimmer(wx-cam,331,10,49,GOLD,wx)
	panel(1354-cam,83 if reopened else 99,"MILL ST >",BLUE)
	panel(1045-cam,83 if reopened else 99,"QUAY",BLUE)
	panel(1268-cam,233,"EAST >",BLUE)
	if reopened:
		for dx in [4,173]:
			b(x+dx,98,6,6,BLUE)
			glow(x+dx,101,41,43,BLUE,0.58)
		return
	# A missing entry. The scanner goes red and a traveller turns back.
	if scan_time>=0:
		var phase=clampf(scan_time,0,5.8)
		var walk_in=smoothstep(0,1.8,phase)
		var walk_out=smoothstep(3.2,5.8,phase)
		var px=round(1114+70*walk_in-70*walk_out)-cam
		var stride=sin((walk_in+walk_out)*6*PI)
		actor(px,261,4,-1 if phase>3.1 else 1,stride)
		if phase>1.3 and phase<3.6:
			var color=0xff4c36 if phase>2.3 else BLUE
			var sy=232+round(8*sin(phase*6))
			poly([1204-cam,228,px-9,sy-5,px-9,sy+6],color,0.24)
			b(px-9,sy,19,1,color)
			glow(px,sy,49,37,color,0.53)
			if phase>2.3: panel(1156-cam,179,"NO ENTRY",color)
	if scan_time>3.6:
		b(1124-cam,257,8,5,PAPER)
		b(1125-cam,258,5,1,0xa23d2c)

func repair_scene():
	if cam<414 or cam>1100: return
	var x=860-cam
	# Steel plates along the north wall are the safe route past the open pit.
	b(x-21,116,181,20,0x435762)
	for i in 18:
		b(x-20+i*10,117,8,18,0x22343e)
	b(x-8,144,157,62,0x060e19)
	for k in 7:
		b(x+k*22,148,5,51,0x344456)
		b(x+k*22+2,149,2,48,0x5b5c5b)
	for y in [155,181]:
		b(x-7,y,154,11,0x2a2330)
		b(x-7,y,154,6,0x724334)
		b(x-7,y+1,154,1,0xc97948)
	for i in 22: b(x-8+i*7,143,7,5,GOLD if i%2 else INK)
	for dx in [-6,144]:
		b(x+dx,142,4,60,0xb85e3b)
		for j in 4: b(x+dx,147+14*j,4,5,0xfed27d)
	panel(x+69,193,"TRACK REPAIR",GOLD)
	var p=fposmod(weld_time,3.2)
	actor(x+74,179,5,-1,0.45*sin(t*4))
	l(x+65,165,x+48,174,0xc0ad8e)
	if weld_time<0 or p>1.48: return
	var strength=clampf(1.6-p,0,1)*(0.72+0.25*sin(51*p))
	glow(x+48,174,120,98,0x5ce8ff,strength)
	glow(x+48,174,38,38,0xffffff,strength)
	for i in 20:
		var life=fmod(p*2.7+i*0.13,1)
		var u=x+48-(noise_i(i,42)-8)*life
		var v=174-(12+noise_i(i,60))*life+66*life*life
		l(u,v,u+2,v-1,GOLD,1-life)


func apartment_signal():
	# A tram sweeps a moving rectangle of light across the dark room.
	var elapsed=6.5-diagram_time
	if elapsed>5: return
	var shade=smoothstep(0.25,0.8,elapsed)*(1-smoothstep(3.9,5,elapsed))
	b(0,0,384,216,0x041120,0.57*shade)
	for wx in [137,174,372,409,600,637]:
		var crossing_time=(wx-137)/175.0
		var strength=clampf(1-absf(elapsed-crossing_time-0.8)/0.88,0,1)
		if strength<=0: continue
		var dx=(0.8+crossing_time-elapsed)*137
		var x=wx-cam
		b(x,42,19,25,PAPER,0.69*strength)
		b(x+9,42,1,25,INK)
		b(x,49,19,1,INK)
		poly([x,67,x+19,67,x+dx+44,190,x+dx-15,190],0xffda86,strength*0.25)
		glow(x+9,53,112,112,PAPER,strength*0.67)
	glow(524-cam,65,57,51,GOLD,shade*0.5)

