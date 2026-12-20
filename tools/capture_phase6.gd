extends SceneTree

# Use the actual fighter renderer and deterministic poses at native resolution.
class Sheet:
	extends "res://code/rendering/art.gd"
	var sim = preload("res://code/gameplay/match.gd").new()
	var frame = 0
	var models = [3,1,0,6,4,5,2,7]

	func _draw():
		box(0,0,320,180,INK)
		clock_time = frame / 20.0
		for i in 8:
			var x = i%4*80
			var y = i/4*60
			var c = PALETTE[i]
			box(x+1,y+1,78,58,NAVY)
			box(x+1,y+57,78,2,c)
			var look = Closet.preset(i+1)
			model_cat(look,models[i],c,x+31,y+48+roundi(sin(clock_time*5+i)),2)
			model_cat(Closet.EMPTY,models[i],c,x+64,y+46,1)
			label(sim.party.CATS[models[i]],x+63,y+10,c,1,true)
		ledge(0,165,320,MINT)
		for i in 4:
			var p = sim.players[i]
			var phase = TAU*frame/80.0 + i*PI/2
			var x = roundi(160+133*sin(phase))
			p.face = 1 if cos(phase)>0 else -1
			p.v.x = 320*p.face
			p.stride = frame*0.5
			p.ground = true
			p.gun = 0
			p.aim = Vector2(p.face,0)
			p.kick = 0.1 if (frame+i*7)%20 < 2 else 0
			p.slide = 0.2 if (frame+i*13)%40 < 5 else 0
			fighter(p,Vector2(x,165),false,sim.movement,false,false,Closet.preset(6))
			label("P%d" % (i+1),x,128+i%2*6,COLORS[i],1,true)

func _initialize():
	run.call_deferred()

func run():
	var synth = preload("res://code/audio/synth.gd")
	if synth.cue("ui_unlock").save_to_wav(ProjectSettings.globalize_path("res://dist/phase6/unlock.wav")) != OK:
		quit(1)
		return
	var art = Sheet.new()
	art.sim.start(4,73)
	root.size = Vector2i(640,360)
	root.add_child(art)
	await process_frame
	var atlas = Image.create(2560,1800,false,Image.FORMAT_RGBA8)
	for i in 80:
		art.frame = i
		art.queue_redraw()
		await RenderingServer.frame_post_draw
		var frame = root.get_texture().get_image()
		frame.resize(320,180,Image.INTERPOLATE_NEAREST)
		frame.convert(Image.FORMAT_RGBA8)
		atlas.blit_rect(frame,Rect2i(0,0,320,180),Vector2i(i%8*320,i/8*180))
		if i == 3:
			frame.resize(960,540,Image.INTERPOLATE_NEAREST)
			frame.save_png("res://dist/phase6/collection.png")
	quit(atlas.save_png("res://dist/phase6/atlas.png"))
