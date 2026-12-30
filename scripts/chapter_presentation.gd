@tool
extends Control
## Illustrated chapter cover. Scenes retain their own gameplay and Layout nodes.
signal start_requested

const CHAPTER_COVERS := preload("res://art/animation/batyr-chapters.png")
const ROMAN := ["I", "II", "III", "IV", "V"]
const PALETTES := [Color("5b9277"),Color("b47b55"),Color("6b8397"),Color("b28a63"),Color("7b809b")]
const TAGLINES := ["БЕРЕГ ЗАЙСАНА","БАТА ПЕРЕД ПОХОДОМ","ВЫЗОВ НА КОНЯХ","ПЕШИЙ СТРОЙ","ПРИКРЫТЬ ОТХОД"]
var chapter := 1
var stage: Dictionary = {}
var is_completed := false
var best_time_text := ""
var title_label: Label
var place_label: Label
var chapter_label: Label
var hook_label: Label
var status_label: Label
var picture_caption: Label
var difficulty_label: Label
var start_button: Button
var _built := false
const Style=preload("res://scripts/ui/steppe_style.gd")
var portrait:Control

func _ready() -> void:
 set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
 mouse_filter = Control.MOUSE_FILTER_STOP
 texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
 if not _built:
  _build_ui()
 _refresh()

func configure(number: int, chapter_stage: Dictionary, completed: bool, best_time: String) -> void:
 chapter = clampi(number,1,5)
 stage = chapter_stage.duplicate()
 is_completed = completed
 best_time_text = best_time
 if _built:
  _refresh()
 queue_redraw()

func _text(text_value: String, font_size: int, color_value: Color, at: Vector2, extent: Vector2, node_name: String) -> Label:
 var label := Label.new()
 label.name = node_name
 label.text = tr(text_value)
 label.position = at
 label.size = extent
 label.add_theme_font_size_override("font_size",font_size)
 label.add_theme_color_override("font_color",color_value)
 label.mouse_filter = Control.MOUSE_FILTER_IGNORE
 add_child(label)
 return label

func _style(fill: Color, border: Color, width: int = 2) -> StyleBoxFlat:
 var result := StyleBoxFlat.new()
 result.bg_color = fill
 result.border_color = border
 result.set_border_width_all(width)
 result.anti_aliasing=false
 result.border_width_bottom=5
 result.content_margin_left = 18
 result.content_margin_right = 18
 result.content_margin_top = 10
 result.content_margin_bottom = 10
 return result

func _build_ui() -> void:
 _built = true
 var series:=_text("КАБАНБАЙ",30,Style.LIT,Vector2(85,128),Vector2(536,42),"SeriesTitle")
 Style.type(series,3)
 chapter_label=_text("",20,Style.GOLD,Vector2(86,188),Vector2(540,34),"ChapterLabel")
 Style.type(chapter_label)
 place_label=_text("",19,Color("93e1ce"),Vector2(86,225),Vector2(592,38),"PlaceLabel")
 title_label=_text("",40,Color("fff0cf"),Vector2(84,273),Vector2(590,95),"ChapterTitle")
 title_label.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
 Style.type(title_label,4)
 hook_label=_text("",23,Color("ffefd4"),Vector2(86,355),Vector2(575,120),"ChapterHook")
 hook_label.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
 picture_caption=_text("",20,Style.LIT,Vector2(742,580),Vector2(457,34),"PictureCaption")
 picture_caption.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
 Style.type(picture_caption)
 difficulty_label=_text("",18,Color("e7cb93"),Vector2(86,481),Vector2(570,32),"DifficultyLabel")
 status_label=_text("",16,Color("9bd9bd"),Vector2(86,518),Vector2(576,30),"CompletionStatus")
 portrait=preload("res://scripts/ui/story_portrait.gd").new()
 portrait.position=Vector2(786,109)
 portrait.size=Vector2(369,452)
 add_child(portrait)
 start_button = Button.new()
 start_button.name = "StartButton"
 start_button.position = Vector2(86,562)
 start_button.size = Vector2(562,64)
 start_button.text = tr("Продолжить")
 Style.type(start_button,3)
 start_button.add_theme_color_override("font_color",Color("152d30"))
 start_button.add_theme_color_override("font_hover_color",Color("102529"))
 start_button.add_theme_color_override("font_pressed_color",Color("102529"))
 start_button.add_theme_stylebox_override("normal",_style(Color("d4b26e"),Color("f4d99e")))
 start_button.add_theme_stylebox_override("hover",_style(Color("f0d493"),Color("fff0be")))
 start_button.add_theme_stylebox_override("pressed",_style(Color("bba064"),Color("e7cd93")))
 start_button.add_theme_stylebox_override("focus",_style(Color(0,0,0,0),Color("fff4d0")))
 start_button.pressed.connect(func(): start_requested.emit())
 add_child(start_button)
func _refresh() -> void:
 var index := chapter-1
 portrait.set_speaker("Ерасыл" if chapter==1 else "Кабанбай",chapter)
 chapter_label.text = tr("ИСПЫТАНИЕ %s") % ROMAN[index]
 place_label.text = tr(str(stage.get("place","Зайсан")))+tr("  ·  начало XVIII века")
 title_label.text = tr(str(stage.get("title","Первое испытание"))).to_upper()
 Style.type(title_label,3 if title_label.text.length()>22 else 4)
 hook_label.text = tr(str(stage.get("hook","Защити табун.")))
 picture_caption.text = tr(TAGLINES[index])
 difficulty_label.text = tr("Сложность: %s   ·   %d / 5") % [tr(["начальная","умеренная","высокая","высокая","очень высокая"][index]),chapter]
 status_label.text = tr("ПРОЙДЕНО  ·  ЛУЧШЕЕ ВРЕМЯ %s") % best_time_text if is_completed else ""
 queue_redraw()

func _draw() -> void:
 draw_texture_rect_region(CHAPTER_COVERS,Rect2(0,0,1280,720),cover_region(chapter-1,Vector2(1280,720)))
 draw_rect(Rect2(0,0,1280,720),Color("14172266"))
 Style.rim(self,Rect2(42,79,654,592),Color("093b3def"))
 draw_rect(Rect2(85,173,562,2),Style.GOLD)
 Style.horns(self,Vector2(602,142),4,Style.GOLD)
 Style.rim(self,Rect2(741,551,459,76),Color("093535"))
 for n in range(5):
  var p:=Vector2(523+n*25,489)
  draw_rect(Rect2(p,Vector2(17,10)),Style.GOLD if n<chapter else Color("5e7261"))

static func cover_region(index: int, target_size: Vector2) -> Rect2:
 var cell := CHAPTER_COVERS.get_size() / Vector2(2, 3)
 var crop := cell
 var aspect := target_size.x / target_size.y
 if cell.x / cell.y < aspect:
  crop.y = cell.x / aspect
 else:
  crop.x = cell.y * aspect
 return Rect2(Vector2(index % 2, floori(index / 2.0)) * cell + (cell - crop) * 0.5, crop)

func draw_story(node:Node2D,index:int,_time:float,first:bool)->void:
 node.draw_set_transform(Vector2.ZERO)
 node.texture_filter=CanvasItem.TEXTURE_FILTER_NEAREST
 var tile:=5 if index==5 and not first else chapter-1
 node.draw_texture_rect_region(CHAPTER_COVERS,Rect2(0,0,1280,720),cover_region(tile,Vector2(1280,720)))
 node.draw_rect(Rect2(0,0,1280,720),Color("121b22a0"))
 for x in range(30,1280,58):
  for y in [24,692]:Style.horns(node,Vector2(x,y),3,Color("f7c876d3"))
