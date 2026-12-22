extends "res://tunnels.gd"

func service_view():
	var call=clock_at("call")
	var power=smoothstep(0.8,8.0,call)
	street(-1,true,true,power)
	var pole=733-cam
	if cam<950:
		if !done("air"):
			b(0,0,384,216,0x0b1630,0.22)
			actor(654-cam,110,6,-1)
			panel(643-cam,47,"<  TRAM 207",BLUE)
		var status=AQUA if done("air") else ALERT
		b(pole-3,82,6,3,status)
		l(pole,89,pole+4,84 if done("air") else 93,PAPER)
		glow(pole,85,32,37,status,0.58)
		if call>=0 and call<10.0:
			for i in 3:
				var p=fposmod(t*1.3+i/3.0,1.0)
				draw_arc(Vector2(pole-15,42),6+22*p,2.52,3.8,13,c(AQUA,1-p),1.0)
		if power>0:
			for u in [332,486,587,687,868]:
				window(u-cam,18,power>0.15+float(u-332)/780)
	quay_scene(true)
	if cam>568 and cam<1440:
		panel(1190-cam,70,"Mill Street  >",BLUE)
		var pass_time=clock_at("let_pass")
		var p=smoothstep(0,3.8,pass_time)
		actor(1210-cam,261,3,1 if p>0.42 else -1,0.7*sin(p*TAU))
		if done("air"):
			actor(1122+225*p-cam,261+sin(PI*p)*14,4,1,sin(p*PI*17))
			b(1216-cam,244,11,3,0x718082)
		else:
			panel(1161-cam,205,"NO ENTRY",ALERT)
	# Follow the first passengers rather than waiting at the switch.
	if done("air"):
		for i in 8:
			var start=[640,710,842,565,373,725,463,622][i]
			var p=smoothstep(i*0.52+0.55,5.5+i*0.59,call)
			if p>=1.0 or p<=0.0: continue
			var x=lerpf(start,126,p)-cam
			var y=114+sin(PI*p)*(14+i%3*9)
			actor(x,y,[6,1,5,4,7,1,4,5][i],-1,sin(p*PI*21))
		for i in 3:
			var x=1580+i*273-cam
			actor(x,117,1+i%2*3,1)
			var progress=smoothstep(i*2.7,i*2.7+6.3,clock_at("families"))
			if progress>0 and progress<1:
				actor(x-42+progress*329,121+sin(PI*progress)*14,[7,5,4][i],1,sin(progress*PI*18))
	var car_x=tram_position()
	if absf(car_x-cam-192)<324:
		side_car(car_x-cam,call<10.0)
		if done("air"):
			draw_set_transform(Vector2(0,CAR_DROP-lift))
			for i in 7:
				if call<5.5+i*0.59: continue
				var px=car_x-cam-104+[0,1,2,3,6,7,8,9][i]*23
				actor(px,83,[6,1,5,4,7,1,4,5][i],1)
				b(px-10,79,20,4,0xdeac73)
			actor(car_x+103-cam,83,2,1)
			b(car_x+93-cam,79,20,4,0xdeac73)
			glow(car_x+117-cam,89,87,46,GOLD,0.78)
			draw_set_transform(Vector2(0,-lift))
	if !done("air"):
		actor(157-cam,153,2,-1)
	if cam>2030: panel(2429-cam,36,"SOUTH CROSSING",GOLD)
	if cam<702 and done("air") and call<10:
		glow(pole,61,83,115,AQUA,0.24)

func south_view():
	var time=clock_at("crossing")
	var open=smoothstep(0,2.3,time)
	yard(open,true,true)
	var x=escape_car_x()-cam
	side_car(x,time>=5 or time<0)
	draw_set_transform(Vector2(0,CAR_DROP))
	for i in [0,1,2,3,6,7,8,9]:
		var px=x-104+i*23
		if i==8 and !done("manual"): continue
		var kind=[7,4,5,1,1,4,7,5,6,2][i]
		actor(px,83,kind,1)
		b(px-10,79,20,5,0xdeac73)
		b(px-10,84,20,1,0x983925)
		b(px-10,55,20,24,0xffac56,0.13)
		b(px-10,60,20,2,0x39242a,0.65)
	draw_set_transform(Vector2.ZERO)
	for s in [-1,1]:
		var p=smoothstep(0.7,3.8,age)
		var sx=614+s*round(17+37*p)-cam
		actor(sx,108,3,s,sin(PI*p*5))
		if p<0.7: l(sx,89,sx-s*12,100,0xb6b8ad)
	if !done("manual"):
		actor(390-cam,116,6,1)
		if age<5.4: panel(621-cam,48,"NO POWER",ALERT)
	else:
		glow(x+113,94+CAR_DROP,83,44,GOLD,0.66)
		if open>0.98: panel(614-cam,45,"CLEAR",AQUA)
		elif absf(pos.x-519)<42 and pos.y<161:
			var a=open*11
			l(519-cam+8*cos(a),85+8*sin(a),pos.x-cam,pos.y-13,0xe3935c)

func ride_view():
	car(age,false,true)
	for person in [[66,1],[125,4],[214,7],[263,5],[451,1],[625,4]]:
		var kind=person[1]
		var x=person[0]-cam
		actor(x,135+round(sin(t*3+kind)*0.6),kind,-1 if kind==2 else 1)
	glow(345-cam,90,141,132,0xeab571,0.17)

func window_view(q):
	var far=smoothstep(0,19,q)
	var scale_city=1.0-0.31*far
	b(0,0,384,216,0x0c1726)
	draw_set_transform(Vector2(0,93*far),0,Vector2(1,scale_city))
	skyline(2470+q*45,136)
	for j in 2:
		var x=round(246+j*23-q*5)
		spire(x,141,66-j*14,0x22374c)
	draw_set_transform(Vector2.ZERO)
	var horizon=round(135+48*far)
	grad(horizon,216-horizon,0x223747,0x0a1322)
	for i in 11:
		var x=posmod(i*37-roundi(q*13),390)
		shimmer(x,horizon,7,38,GOLD,i)
	for j in 3:
		var x=posmod(187*j-roundi(q*109),561)-25
		b(x,0,6,215,INK)
		wire(x,27,x+187,27,18,INK)
	glow(210,119,234,225,0xfac281,0.12)
	for i in 48:
		var x=noise_i(87*i,384)
		var y=posmod(noise_i(i,212)+roundi(q*(i%4+1)),216)
		b(x,y,1,2+i%4,0xa9d2dc,0.27)
	for x in [57,258,283]:
		poly([x,17,x+11,17,x-42,194,x-56,194],0x98cbd9,0.085)
	for x in [0,72,303,376]:
		b(x,0,9,216,0x100f19)
		b(x+1,0,3,216,0x5c4235)
	b(0,0,384,21,DARK)
	b(0,20,384,4,0x855640)
	b(0,190,384,27,DARK)
	b(0,190,384,3,0xae6842)
	panel(191,26,"07   SERVICE CANCELLED",0xf5a567)
	b(0,0,384,216,INK,1-smoothstep(0,1.0,q))


const RETURN_LINES=[
	[5.1,10.5,"Cleverly done, Mr. Freeman,\nbut you're not supposed to be here."],
	[11.1,13.9,"As a matter of fact, you're not."],
	[14.6,19.5,"Get back where you belong, and forget\nabout all this, until we meet..."],
	[21.0,23.3,"again."]
]

func last_window():
	var q=final_time
	# Brake to a standstill, then hold the same raindrops in the glass.
	if q<5:
		var brake=clampf(q-2.6,0,1.4)
		window_view(minf(q,2.6)+brake-brake*brake/2.8)
		b(0,0,384,216,0x030713,smoothstep(3.35,5,q))
	else:
		b(0,0,384,216,0x030713)
	if q>=3.3 and q<20.9:
		var enter=smoothstep(3.3,5.3,q)
		var shut=smoothstep(18.5,20.8,q)
		var approach=smoothstep(5,18,q)
		var half=round((120-65*enter)*(1-shut))
		glow(192,96,378,268,0x507686,0.5*enter)
		for i in 45:
			var x=noise_i(i,382)
			var y=noise_i(i+87,143)+8+round(2*sin(q*0.36+i))
			var d=1+noise_i(13*i,6)
			poly([x,y,x+d,y-2*d,x+2,y+d],0xc6e8ed,0.45*enter)
		for i in 13: l(192,112,i*62-180,215,0x58808d,0.17*enter)
		for i in 7: b(0,148+i*i*2,384,1,0x789794,0.12*enter)
		b(192-half,10,2*half,148,0x141d2a,enter)
		glow(192,95,115,205,0x9fcddd,0.45*enter)
		if q>=4.4:
			hand_in_glass(approach,0,q+2.2)
			b(0,0,384,216,0x040912,1-smoothstep(4.4,5.3,q))
		for s in [-1,1]:
			var edge=192+s*half
			if shut>0: b(0 if s<0 else edge,0,192-half,216,0x030713)
			b(edge,10,2,149,0x9dd6d8,enter)
			glow(edge,90,25,206,BLUE,0.6*enter)
		b(192-half,156,2*half,2,0xdfebce,enter)
		glow(192,156,4*half+1,19,BLUE,0.6*enter)
	b(0,0,384,216,0x000000,smoothstep(20.3,20.9,q))
	for cue in RETURN_LINES:
		if q<cue[0] or q>=cue[1]: continue
		if cue[0]==21.0:
			center(192,105,cue[2],PAPER,1,3)
		else:
			b(0,162,384,54,0x030713,0.92)
			center(192,166,"G-MAN",GOLD,1,2)
			var rows=cue[2].split("\n")
			for i in rows.size(): center(192,180+i*11,rows[i],PAPER,1,2)
	if q>=STASIS_END:
		center(192,179,"HEADCRAB FRENZY UNLOCKED",GOLD,1,2)
		center(192,201,"ENTER   MAIN MENU",0xabb9ba)

