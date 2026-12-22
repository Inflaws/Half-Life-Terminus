extends SceneTree
# Contact sheet of actual arena poses in weapon slot order.
class Sheet extends "res://arena.gd":
	const GUNS=["Crowbar","Pistol","Shotgun","SMG"]
	var angles=false
	var preview=false
	func _draw():
		b(0,0,384,216,0x243b49)
		if preview:
			for i in 4:
				gun=i
				var x=48+96*i
				b(x-46,3,92,102,0x101e2c)
				b(x-46,3,92,1,GOLD)
				center(x,11,GUNS[gun],GOLD,1,2)
				player=Vector2(x-12,80)
				look=Vector2.RIGHT
				facing=1
				draw_fighter()
				player=Vector2(x+12,177)
				look=Vector2.from_angle(-2.87)
				facing=-1
				draw_fighter()
			return
		for row in 4:
			gun=row
			for i in 5:
				player=Vector2(24+i*75,45+row*54)
				facing=-1 if i==1 else 1
				look=Vector2.from_angle([-0.5,-2.8,-1.35,0.65,1.56][i]) if angles else Vector2(facing,0)
				kick=0.65 if i==2 else 0
				flash=0.024 if i==2 else 0
				cooldown=0.365 if i==3 else 0.0
				reload_left=LOAD[gun]*0.5 if i==4 else 0.0
				swing=0 if i<2 else [0,0,0.34,0.25,0.17][i]
				draw_fighter()

func _initialize():
	call_deferred("run")

func run():
	var sheet=Sheet.new()
	root.add_child(sheet)
	for tag in ["holds","grips","angles"]:
		sheet.preview=tag=="holds"
		sheet.angles=tag=="angles"
		sheet.queue_redraw()
		await RenderingServer.frame_post_draw
		var img=root.get_texture().get_image()
		img.resize(1152,648,Image.INTERPOLATE_NEAREST)
		img.save_png(ProjectSettings.globalize_path("res://../checks/"+tag+".png"))
	quit()
