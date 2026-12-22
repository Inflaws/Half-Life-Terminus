extends "res://arena_sprites.gd"

# Breakwater 09. Everything above the apron is a silhouette against the harbour.
func crane(x,y,s):
	b(x-4,y-22,9,38,INK)
	b(x-9,y-18,18,8,DARK)
	b(x-6,y-16,6,3,0xda8546)
	b(x-9,y-21,18,3,0x293443)
	var tip=x+s*43
	for j in 3: l(x,y-20-j,tip,y-36-j,INK)
	l(x-s*16,y-14,x,y-34,INK)
	l(x,y-34,tip,y-37,INK)
	l(x,y-34,x,y-18,INK)
	l(tip,y-36,tip,y-14,INK)
	b(x-s*17-4,y-17,9,7,INK)
	b(tip-1,y-16,3,5,DARK)
	b(x-1,y-36,3,2,RED)
	glow(x,y-37,22,17,RED,0.65+0.29*sin(t*4))

func port_view():
	var danger_wave=wave>0 and wave%5==0
	var night=wave>5 and floori((wave-1)/5.0)%2==1
	var sky=0x5b8598 if night else 0xf5a064
	grad(0,51,0x14283a if night else 0x232339,0xd04332 if danger_wave else sky)
	draw_circle(Vector2(230,33),17,c(0xd0ece1 if night else 0xffdd97))
	glow(230,33,157,122,0x73c2ef if night else 0xff863c,0.58)
	for i in 32:
		var x=posmod(i*113-floori(t*(2+i%4)),486)-80
		var y=noise_i(i*19,35)
		b(x,y,15+i%5*11,1+i%3,0x442438,0.12+i%5*0.04)
		b(x+6,y-1,15+i%5*6,1,0x652940,0.18)
	for layer in 2:
		var col=[0x304c64,0x1a3248][layer] if night else [0x8e4b45,0x4c3541][layer]
		for i in 31:
			var x=i*13+layer*7
			var h=noise_i(i*49+layer,13)+7-layer*4
			b(x,46-h,14,h+3,col)
			b(x+2,43-h,2,5,col)
			if i%6==1:
				b(x+8,33-h,3,15,col)
				b(x+8,35-h,3,2,0xf89c6d)
			for j in 3: b(x+1+4*j,48-h,2,1,GOLD,0.2+0.22*j)
	b(0,46,384,13,0x243b4c)
	for i in 68:
		var x=posmod(i*37+int(3*sin(t*1.1+i)),384)
		b(x,47+i%9,4+i%13,1,0xf9a265 if abs(x-230)<37 else 0xa2c8be,0.34)
	crane(58,49,1)
	crane(337,50,-1)
	wire(-8,8,66,34,10,DARK)
	wire(334,20,391,1,13,DARK)
	for x in [9,20,356,370]:
		b(x,18,6,38,0x151f2c)
		for y in [20,32,41]: b(x-1,y,8,2,0x485261)
	for i in 25:
		b(i*16,45,2,13,DARK)
	b(0,45,384,2,DARK)
	b(0,49,384,1,DARK)
	b(0,55,384,20,0x162634)
	for i in 16:
		b(i*24+1,56,22,16,0x374451)
		b(i*24+2,58,20,12,0x24313e)
		for k in 4: b(i*24+3+k*5,59,2,10,0x1b242e)
	b(0,53,384,2,0x8b6550)
	for x in [31,82,149,235,302,353]:
		b(x-4,38,8,37,DARK)
		b(x-2,39,4,36,0x4f5656)
		b(x-6,37,12,7,DARK)
		b(x-4,38,8,3,0xffdc90)
		b(x-4,41,8,1,0xce592f)
		glow(x,40,54,49,0xff8731,0.67)
		poly([x-4,42,x+4,42,x+18,75,x-18,75],GOLD,0.059)
	for x in [117,267]:
		b(x-23,42,46,34,INK)
		b(x-21,43,42,2,0x999378)
		b(x-20,46,40,28,0x46525b)
		b(x-17,47,34,28,DARK)
		var opened=0.0
		for m in mobs:
			if m.start.x==x and m.phase==ARRIVE: opened=sin(PI*m.wait/0.65)
		for j in 6:
			if j*4>23-22*opened: break
			b(x-16,48+4*j,32,3,0x394857)
			b(x-16,48+4*j,32,1,0x607079)
		for j in 7: b(x-17+5*j,70-22*opened,4,3,GOLD if j%2==0 else INK)
		var lit=RED if opened>0 else MINT
		b(x-4,43,8,2,lit)
		glow(x,45,44,37,lit,0.51)
	b(154,32,76,41,0x111823)
	b(156,34,72,37,0x566268)
	b(157,35,70,34,0x091521)
	b(155,32,74,1,0xf49b52)
	for j in 7: b(159,37+j*4,66,1,0x1e2d38)
	center(192,38,"WAVE" if wave>0 else "DOCK",BLUE,1,3)
	center(192,50,"%02d"%wave if wave>0 else "09",RED if danger_wave else GOLD,2,3)
	glow(192,57,79,43,RED if danger_wave else GOLD,0.15)

func dock():
	grad(73,132,0x283e49,0x101c2a)
	# Seam lines, puddles and inset drains keep the movement plane readable.
	for i in 10:
		var y=76+i*12
		b(0,y,384,1,0x0e1e2a,0.62)
		for j in 9:
			var x=j*48-i%2*24
			var seed=noise_i(173*i+19*j,78)
			b(x+1,y+1,47,11,0x78969b,seed/970.0)
			b(x+2,y+1,44,1,0x84b0b0,0.115)
			b(x+1,y+1,1,11,INK,0.33)
			b(x+3,y+3,1,1,0xaeaaa1,0.34)
			b(x+seed%9,y+6,seed%25,1,0x060c16,0.32)
			if seed<25:
				b(x+7,y+6,24,3,0x152737)
				b(x+10,y+8,12,1,0x578893,0.65)
	for y in [75,189]:
		b(0,y,384,3,0x0c1722)
		for j in 32:
			b(j*12+1,y,10,2,0x51616a)
			b(j*12+2,y,1,2,DARK)
	for x in [0,369]:
		b(x,75,15,117,0x0a1622)
		for j in 18:
			b(x+1,77+j*6,13,4,0x304352)
			b(x+1,77+j*6,13,1,0x718189)
		for y in [101,169]:
			b(x,y-10,15,21,0x101c28)
			for j in 6: b(x+2,y-9+j*3,11,1,0x855045)
			for dx in [1,12]: b(x+dx,y-9,2,18,0xdc693f)
			glow(x+7,y,38,35,RED,0.33)
	for x in [31,82,149,235,302,353]:
		shimmer(x,76,14,73,0xeb924d,x)
	for x in [117,267]: shimmer(x,75,13,63,MINT,x)
	for x in [25,327]:
		for i in 6:
			b(x+i*6,84,4,2,0xe6bc77,0.58)
			b(x+i*6,181,4,2,0xe6bc77,0.58)
	for i in 19: b(30+i*18,133,9,1,0xb7c9bd,0.19)
	# Faded landing circle and dock stencil.
	for r in [31,34]:
		draw_arc(Vector2(192,133),r,0,TAU,52,c(0xb7c9bd,0.22),1)
	center(192,126,"09",0x3e555c,2,2)
	for x in [183,201]: b(x,186,3,3,GOLD)
	if wave>0 and wave%5==0:
		for x in [0,384]: glow(x,110,180,254,RED,0.27+0.12*sin(t*5))
	rain(0.39)

func floor_objects():
	for pool in pools:
		var p=pool.p
		var a=smoothstep(0,0.48,pool.life)
		draw_circle(p,pool.radius,c(0x446e32,0.75*a))
		ring(p.x,p.y,pool.radius,ACID,a*0.86)
		for i in 8:
			var v=Vector2.from_angle(i*2.35)*(4+i)
			b(p.x+v.x,p.y+v.y,2,2,ACID,a*(0.6+0.4*sin(t*5+i)))
	for item in drops:
		if item.life<2 and sin(t*19)<0: continue
		var x=item.p.x
		var y=item.p.y-4+sin(t*4)*2
		var col=MINT if item.med else GOLD
		glow(x,y,57,46,col,0.69)
		b(x-9,y-8,19,14,INK)
		b(x-8,y-7,17,11,0x35595a if item.med else 0x634429)
		b(x-8,y-7,17,2,col)
		if item.med:
			b(x-1,y-5,3,8,PAPER)
			b(x-4,y-2,9,3,PAPER)
		else:
			for u in [-4,0,4]: b(x+u,y-4,2,6,GOLD)
	for m in mobs: shadow_and_warning(m)

func battlefield():
	if shake>0:
		jitter=Vector2(round(sin(t*113)*shake),round(sin(t*97)*shake))
	else: jitter=Vector2.ZERO
	draw_set_transform(jitter)
	port_view()
	dock()
	floor_objects()
	var ordered=mobs.duplicate()
	ordered.sort_custom(func(a,d):return a.p.y+a.z<d.p.y+d.z)
	var drawn=false
	for m in ordered:
		if !drawn and m.p.y+m.z>player.y:
			draw_fighter()
			drawn=true
		crab_sprite(m)
	if !drawn: draw_fighter()
	for tr in traces:
		draw_line(tr.a,tr.b,c(0xffdb8b,tr.life*9),1)
	for e in effects:
		b(e.p.x,e.p.y,e.size,1 if e.color==0xffcb6d else e.size,e.color)
	draw_set_transform(Vector2.ZERO)
	if immune>0.63: b(0,0,384,216,RED,(immune-0.63)*0.63)
	if hit_ping>0:
		for i in [-1,1]:
			for j in [-1,1]:
				l(last_hit.x+i*4,last_hit.y+j*4,last_hit.x+i*7,last_hit.y+j*7,PAPER,hit_ping*9)
	if mouse_aim and !paused and state in ["fight","break"]:
		for s in [-1,1]:
			b(cursor.x+6*s-2,cursor.y,5,1,PAPER)
			b(cursor.x,cursor.y+6*s-2,1,5,PAPER)
		b(cursor.x,cursor.y,1,1,RED)

func gun_sample(id,x,y,zoom):
	draw_set_transform(Vector2(x,y),0,Vector2(zoom,zoom))
	if id==BAR: draw_crowbar(Vector2(-6,2),-0.48,1)
	else: draw_gun(id)
	draw_set_transform(Vector2.ZERO)

func run_hud():
	b(0,0,384,18,DARK,0.91)
	b(0,18,384,1,0x4f6269)
	txt(8,6,"KILLS  %03d"%kills,PAPER)
	var status="LEFT  %02d"%(mobs.size()+todo.size())
	if state=="break": status="CLEAR"
	if state=="dead": status="OVERRUN"
	center(192,6,status,MINT if state=="break" else GOLD,1,2)
	var points="%06d"%score
	txt(376-tw(points),6,points,GOLD)
	if multiplier()>1:
		txt(280,6,"X"+str(multiplier()),MINT)
		b(280,15,34*combo_time/2.1,1,MINT)
	b(0,193,384,23,0x060e19)
	b(0,193,384,1,0x54666a)
	var col=MINT if life>30 else RED
	b(8,202,9,3,col)
	b(11,199,3,9,col)
	txt(22,200,"%03d"%life,col)
	for i in 10:
		b(47+6*i,200,5,7,0x2d3e48)
		b(47+6*i,207-roundi(clampf(life-10*i,0,10)*0.7),5,roundi(clampf(life-10*i,0,10)*0.7),col)
	for i in 4:
		var x=118+i*40
		b(x,197,38,16,0x54402d if i==gun else 0x152431)
		if i==gun: b(x,197,38,1,GOLD)
		txt(x+3,202,str(i+1),GOLD if i==gun else 0x77989f)
		gun_sample(i,x+[21,17,18,18][i],204,[0.54,0.84,0.56,0.62][i])
	if gun==BAR:
		txt(300,201,"CROWBAR",GOLD,1,2)
	elif reload_left>0:
		txt(293,199,"RELOADING",GOLD,1,2)
		b(292,209,77,2,0x554331)
		b(292,209,77*(1-reload_left/LOAD[gun]),2,GOLD)
	else:
		txt(292,198,"%02d"%mag[gun],PAPER if mag[gun]>0 else RED,2)
		txt(323,202,"/  "+("INF" if gun==PISTOL else "%03d"%spare[gun]),BLUE)
	if state=="dead": return
	if state=="break":
		b(93,20,198,26,INK,0.95)
		center(192,23,"+15 HP   /   AMMO RESUPPLIED",MINT)
		center(192,34,"NEXT IN %d    ENTER  SKIP"%ceili(timer),GOLD)
	elif hint_time>0:
		badge(192-tw(message)*0.5-6,20,message,BLUE)
	elif wave==1 and kills==0:
		badge(118,20,"SPACE AUTO  /  LMB AIM",PAPER)

func briefing():
	b(0,0,384,216,INK,0.37)
	b(19,12,346,192,DARK,0.96)
	b(19,12,346,2,0x995435)
	b(19,12,91,2,GOLD)
	txt(32,23,"BREAKWATER 09",GOLD,2,2)
	txt(273,27,"ARENA MODE",BLUE,1,2)
	txt(32,45,"Endless waves  /  Heavy every fifth wave",PAPER)
	for i in 4:
		var x=32+i*81
		var chosen=i==gun
		b(x,61,77,52,0x493729 if chosen else 0x172835)
		b(x,61,77,2,GOLD if chosen else 0x405964)
		txt(x+5,67,str(i+1),GOLD if chosen else BLUE)
		gun_sample(i,x+[35,23,25,26][i],82,[1.39,1.67,1.48,1.54][i])
		center(x+38,100,GUNS[i],GOLD if chosen else PAPER)
	txt(32,123,"WASD   Move     SHIFT   Sprint     R   Reload",BLUE)
	txt(32,136,"SPACE   Auto aim     LEFT CLICK   Aim and fire",PAPER)
	txt(32,149,"1-4   Equip     Q / WHEEL   Cycle     ESC   Pause",BLUE)
	b(32,163,320,1,0x344653)
	center(192,168,"BEST  /  WAVE %02d     SCORE %06d     KILLS %03d"%records,PAPER)
	center(192,187,"ENTER   START     /     ESC   BACK",GOLD,1,2)

func overlay():
	b(0,0,384,216,INK,0.68)
	b(43,42,298,130,DARK,0.95)
	b(43,42,298,2,GOLD)
	if paused:
		center(192,57,"PAUSED",GOLD,2,2)
		center(192,86,"1-4  WEAPONS    R  RELOAD    SHIFT  SPRINT",BLUE)
		center(192,101,"SPACE  AUTO AIM   /   LEFT CLICK  FIRE",PAPER)
		center(192,124,"ESC   RESUME",GOLD,1,2)
		center(192,147,"Q  END RUN AND RETURN TO MENU",BLUE)
	else:
		center(192,56,"OVERRUN",RED,2,2)
		center(192,84,"WAVE %02d   /   %d KILLS"%[wave,kills],PAPER,1,2)
		center(192,102,"%06d POINTS"%score,GOLD,1,2)
		center(192,122,"NEW HIGH SCORE" if score>opening_best else "BEST  %06d"%records[1],MINT)
		if timer<=0: center(192,150,"ENTER  RETRY    /    ESC  MENU",PAPER,1,2)

func _draw():
	if state=="ready":
		port_view()
		dock()
		briefing()
		return
	battlefield()
	run_hud()
	if state=="dead" or paused: overlay()
