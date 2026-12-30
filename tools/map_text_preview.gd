extends SceneTree

func _initialize() -> void:
 call_deferred("run")

func run() -> void:
 var viewport := SubViewport.new()
 viewport.size = Vector2i(1280, 720)
 viewport.render_target_update_mode = SubViewport.UPDATE_ALWAYS
 root.add_child(viewport)
 var map = load("res://scenes/campaign_map.tscn").instantiate()
 viewport.add_child(map)
 map.set_process(false)
 var original_locale := TranslationServer.get_locale()
 var okay := true
 for locale in ["ru", "en", "kk"]:
  TranslationServer.set_locale(locale)
  map._refresh_progress()
  for caption in map._node_names:
   okay = okay and map.UI_FONT.get_string_size(caption.text, HORIZONTAL_ALIGNMENT_LEFT, -1, 20).x <= caption.size.x - 20.0
  for chapter in range(5):
   map._select(chapter)
   await process_frame
   var lines: int = map.detail_body.get_line_count()
   var body_height: float = float(lines) * map.UI_FONT.get_height(20)
   okay = okay and lines <= 3 and body_height <= map.detail_body.size.y
   var title_lines: int = map.detail_title.get_line_count()
   okay = okay and title_lines <= 2 and float(title_lines) * map.UI_FONT.get_height(27) <= map.detail_title.size.y
   okay = okay and map.detail_place.get_line_count() == 1
   okay = okay and map.detail_status.get_line_count() == 1
   okay = okay and map.difficulty.get_line_count() == 1
   okay = okay and map.UI_FONT.get_string_size(map.launch_button.text, HORIZONTAL_ALIGNMENT_LEFT, -1, 21).x < map.launch_button.size.x - 30.0
   if locale == "ru" and chapter in [1, 3]:
    await process_frame
    var path := "res://docs/map-chapter-%d-preview.png" % (chapter + 1)
    okay = okay and viewport.get_texture().get_image().save_png(path) == OK
 TranslationServer.set_locale(original_locale)
 print("Map text fits all chapters and languages: ", okay)
 quit(0 if okay else 1)
