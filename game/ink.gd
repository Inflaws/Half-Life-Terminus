extends Node2D
# All coordinates are in native pixels. Glyphs are columns, top bit first at bit 0.
const FONT = {
	"A":[126,9,9,9,126],"B":[127,73,73,73,54],"C":[62,65,65,65,34],
	"D":[127,65,65,65,62],"E":[127,73,73,73,65],"F":[127,9,9,9,1],
	"G":[62,65,73,73,122],"H":[127,8,8,8,127],"I":[65,127,65],
	"J":[32,64,65,63,1],"K":[127,8,20,34,65],"L":[127,64,64,64,64],
	"M":[127,2,12,2,127],"N":[127,4,8,16,127],"O":[62,65,65,65,62],
	"P":[127,9,9,9,6],"Q":[62,65,81,33,94],"R":[127,9,25,41,70],
	"S":[38,73,73,73,50],"T":[1,1,127,1,1],"U":[63,64,64,64,63],
	"V":[31,32,64,32,31],"W":[63,64,56,64,63],"X":[99,20,8,20,99],
	"Y":[3,4,120,4,3],"Z":[97,81,73,69,67],
	"0":[62,81,73,69,62],"1":[66,127,64],"2":[98,81,73,73,70],
	"3":[34,65,73,73,54],"4":[24,20,18,127,16],"5":[39,69,69,69,57],
	"6":[62,73,73,73,48],"7":[1,113,9,5,3],"8":[54,73,73,73,54],
	"9":[6,73,73,73,62]," ":[0,0,0],".":[64],",":[64,32],"'":[3],
	"-":[8,8,8],"+":[8,8,62,8,8],"/":[96,24,6,1],":":[36],"!":[95],
	"?":[2,1,81,9,6],">":[34,20,8],"<":[8,20,34],"[":[127,65],"]":[65,127],
	"|":[127],"#":[20,127,20,127,20],"*":[20,8,20]
}
const GOLD = 0xffb257
const PAPER = 0xffedd0
const BLUE = 0x8dd3d0
const INK = 0x09131f
const DARK = 0x080f19
var halo: ImageTexture
var letters = {}
var t = 0.0
var cam = 0

func make_ink():
	var img = Image.create(128,128,false,Image.FORMAT_RGBA8)
	for y in 128:
		for x in 128:
			var a = maxf(0,1.0-Vector2(x-63.5,y-63.5).length()/64)
			img.set_pixel(x,y,Color(1,1,1,a*a))
	halo = ImageTexture.create_from_image(img)
	for ch in FONT:
		var glyph = Image.create(FONT[ch].size(),7,false,Image.FORMAT_RGBA8)
		for x in FONT[ch].size():
			for y in 7:
				if FONT[ch][x] & (1<<y):
					glyph.set_pixel(x,y,Color.WHITE)
		letters[ch] = ImageTexture.create_from_image(glyph)

func c(hex:int, alpha=1.0) -> Color:
	return Color.hex((hex << 8) | int(255*clampf(alpha,0,1)))

func b(x,y,w,h,col,a=1.0):
	draw_rect(Rect2(round(x),round(y),round(w),round(h)),c(col,a))

func l(x,y,u,v,col,a=1.0):
	draw_line(Vector2(round(x)+0.5,round(y)+0.5),Vector2(round(u)+0.5,round(v)+0.5),c(col,a),1)

func poly(coords:Array,col,a=1.0):
	var p = PackedVector2Array()
	for i in range(0,coords.size(),2):
		p.append(Vector2(round(coords[i]),round(coords[i+1])))
	draw_colored_polygon(p,c(col,a))

func glow(x,y,w,h,col=GOLD,a=0.5):
	draw_texture_rect(halo,Rect2(round(x-w/2.0),round(y-h/2.0),w,h),false,c(col,a))

func tw(s:String,z=1,gap=1):
	var total=0
	for ch in s.to_upper():
		total += (FONT.get(ch,FONT[" "]).size()*z + gap)
	return total-gap

func txt(x,y,s:String,col=PAPER,z=1,gap=1):
	for ch in s.to_upper():
		var tex=letters.get(ch,letters[" "])
		var w=tex.get_width()*z
		if ch!=" ":
			draw_texture_rect(tex,Rect2(round(x),round(y),w,7*z),false,c(col))
		x+=w+gap

func center(x,y,s,col=PAPER,z=1,gap=1):
	txt(x-floor(tw(s,z,gap)*0.5),y,s,col,z,gap)

func noise_i(i:int,m:int):
	var k=(i*1103515245+12345)&0x7fffffff
	return ((k^(k>>13))*16807>>6)%m

func grad(y,h,top,bot):
	for i in h:
		draw_rect(Rect2(0,y+i,384,1),c(top).lerp(c(bot),float(i)/h))

func ring(x,y,r,col,a=1.0):
	draw_arc(Vector2(x,y),r,0,TAU,24,c(col,a),1)

func mark(x,y,z=1):
	# Lower-case lambda, painted in two strokes.
	for i in range(-1,2):
		l(x+(-3+i)*z,y-6*z,x+(4+i)*z,y+6*z,GOLD)
		l(x+i*z,y-1*z,x+(-5+i)*z,y+6*z,GOLD)
	b(x-5*z,y-7*z,4*z,2*z,GOLD)
	b(x+3*z,y+5*z,4*z,2*z,GOLD)

func rain(rate=1.0):
	for i in int(135*rate):
		var x = posmod(noise_i(i,390)-int(t*34)-cam,390)
		var y = posmod(noise_i(i*151,226)+int(t*(115+i%5*24)),226)-7
		l(x,y,x-1,y+3+i%4,0xace2f7,0.09+i%5*0.032)
	for i in int(44*rate):
		var p = fmod(t*1.6+i*0.341,1.0)
		var x = posmod(noise_i(i+int(t*1.6+i*0.341),384)-cam,384)
		var y = 128+noise_i(13*i,88)
		b(x-p*3,y,1+6*p,1,0x9edce4,0.28*(1-p))

func shimmer(x,y,w,h,col,seed_i=0):
	for i in range(0,h,2):
		var r=noise_i(i+seed_i,19)
		var k = w*(0.2+r/19.0)
		var dx = sin(i*17+t*2+seed_i)*w*0.26
		b(x-k*0.5+dx,y+i,k,1+i%3%2,col,(1.0-float(i)/h)*(0.16+r*0.022))
	glow(x,y+h/3,w*3,h*1.3,col,0.21)

func wire(x,y,u,v,sag,col):
	var prev=Vector2(x,y)
	for i in range(1,25):
		var f=i/24.0
		var point=Vector2(lerpf(x,u,f),lerpf(y,v,f)+sag*4*f*(1-f))
		l(prev.x,prev.y,point.x,point.y,col)
		prev=point


func badge(x,y,s,col=GOLD):
	b(x,y,tw(s)+12,15,INK,0.94)
	txt(x+6,y+4,s,col)

