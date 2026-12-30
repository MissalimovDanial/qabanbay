extends SceneTree
## Exercise UI bounds at the design resolution for every script translation.
const Catalog=preload("res://scripts/i18n.gd")
var errors:=0
var checks:=0

func _initialize()->void:
	call_deferred("run")

func check(ok:bool,msg:String)->void:
	checks+=1
	if not ok:
		errors+=1
		push_error(msg)

func run()->void:
	for lang in ["ru","en","kk"]:
		var translations:Dictionary=Catalog.messages(["ru","en","kk"].find(lang))
		TranslationServer.set_locale(lang)
		var hub=load("res://scenes/campaign_map.tscn").instantiate()
		root.add_child(hub)
		hub.developer_mode=false
		hub.unlocked_count=1
		for i in range(5):
			hub._select(i)
			await process_frame
			var tag:Rect2=hub._node_names[i].get_rect().grow(10)
			for n in range(5):
				if n==i:continue
				check(not tag.intersects(hub._node_names[n].get_rect().grow(10)),lang+" caption overlap")
				check(not tag.intersects(hub.node_buttons[n].get_rect()),lang+" badge overlap")
			check(hub.launch_button.disabled==(i!=0),"Campaign locks")
			check(hub.detail_title.get_line_count()<=2,lang+" title overflow")
			check(hub.detail_body.get_line_count()<=3,lang+" summary overflow")
			check(hub.detail_title.get_rect().end.y<=hub.detail_status.position.y,lang+" title touches status "+str(i))
		hub.queue_free()
		await process_frame
		for scene in ["main","level_two","level_three","level_four","level_five"]:
			var g=load("res://scenes/"+scene+".tscn").instantiate()
			root.add_child(g)
			g.set_physics_process(false)
			g.audio.enabled=false
			await process_frame
			var cover=g.chapter_screen
			check(cover.title_label.get_line_count()==1,lang+" long cover title "+scene)
			check(cover.hook_label.get_line_count()<=3,lang+" hook exceeds card "+scene)
			check(not g.objective_strip.visible,"Empty objective label over cover")
			g.chapter_screen.start_requested.emit()
			var intro:Array=g.INTRO if scene=="main" else g.stage.intro
			var encounter:Array=[]
			if scene=="main":
				encounter=[["Кабан","«Хр-р-р!» Кабан роет землю копытом и преграждает путь к табуну."]]
			else:
				g.phase=g.Phase.EXPLORE
				g.hero.x=g.ARENA_START
				g.sector_index=g.sectors.size()
				check(g._try_prebattle(),"No encounter "+scene)
				encounter=g.prebattle_lines.duplicate(true)
			g._finish_level()
			var outro:Array=g.OUTRO if scene=="main" else g.stage.outro
			for pair in intro+encounter+outro:
				check(translations.has(pair[0]) and translations.has(pair[1]),"No translation for "+pair[0])
				g._show_panel(pair[0],pair[1],"Далее")
				g.panel_tween.custom_step(.4)
				await process_frame
				await process_frame
				check(g.heading.text==translations.get(pair[0],"") and g.body.text==translations.get(pair[1],""),lang+" translation mismatch "+pair[0])
				check(g.panel.get_rect().end.y<=720 and g.panel.get_rect().end.x<=1280,lang+" panel overflow "+pair[0])
				check(g.body.get_content_height()<=g.body.size.y+1,lang+" clipped text "+pair[0])
				check((g.story_portrait.position.x<g.speech_box.position.x)==g.story_portrait.is_opponent(),"Incorrect speaker position")
			if g.chapter_number<=2:
				var path=g.aul_layer.get_node("AulGround")
				check(path is TileMapLayer and path.position.y==g.FLOOR_Y and g.aul_layer.z_index==-1 and g.z_index==1,"Settlement depth")
				for x in range(int(path.position.x),int(path.position.x)+path.get_used_rect().size.x*32,16):
					check(g._floor_at(x)==g.FLOOR_Y,"Uneven settlement ground")
			if g.chapter_number>=4:
				check(g.living_world._aul_markers.is_empty() and not is_instance_valid(g.aul_layer),"Unexpected village")
			g.queue_free()
			await process_frame
	print("Layout checks ",checks," errors ",errors)
	quit(1 if errors else 0)
