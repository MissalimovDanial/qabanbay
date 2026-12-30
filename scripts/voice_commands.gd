extends Node

signal status_changed(message: String)
signal phrase_heard(phrase: String)
signal action_requested(action: String)

const SAVE_PATH := "user://steppe_sand_campaign.cfg"
const MICROPHONE := "android.permission.RECORD_AUDIO"
const LEVEL_SCENES := ["main", "level_two", "level_three", "level_four", "level_five"]
const VALID_ACTIONS := ["map", "menu", "start_chapter", "training", "pause", "jump", "attack", "power"]
const VALID_SCREENS := ["any", "menu", "map", "level"]

var enabled := false
var permission_granted := false
var bindings: Array[Dictionary] = []
var status := "Выключено"
var _android_runtime
var _recognizer
var _listener
var _listening := false
var _suspended := false
var _rearm_at := 0.0
var _clock := 0.0

func _ready() -> void:
 var save := ConfigFile.new()
 save.load(SAVE_PATH)
 enabled = bool(save.get_value("voice", "enabled", false))
 var stored: Variant = save.get_value("voice", "bindings", [])
 if stored is Array:
  for item in stored:
   if item is Dictionary and _valid_binding(item): bindings.append(item.duplicate())
 if OS.has_feature("android"):
  get_tree().on_request_permissions_result.connect(_permission_result)
  _android_runtime = Engine.get_singleton("AndroidRuntime")
  # The first launch requests Android's microphone permission once. The
  # player's separate Voice toggle still controls actual listening.
  if not bool(save.get_value("voice", "permission_asked", false)):
   save.set_value("voice", "permission_asked", true)
   save.save(SAVE_PATH)
   permission_granted = OS.request_permission(MICROPHONE)
  else:
   permission_granted = OS.get_granted_permissions().has(MICROPHONE)
  if enabled and permission_granted: _rearm_at = 0.5
  elif enabled: _set_status("Разрешите доступ к микрофону")
 else:
  _set_status("Голос доступен в Android-версии")

func _process(delta: float) -> void:
 _clock += delta
 if enabled and permission_granted and OS.has_feature("android") and not _suspended and not _listening and _clock >= _rearm_at:
  _start_listening()

func _notification(what: int) -> void:
 if what == NOTIFICATION_APPLICATION_PAUSED or what == NOTIFICATION_APPLICATION_FOCUS_OUT:
  _suspended = true
  _stop_listening()
 elif what == NOTIFICATION_APPLICATION_RESUMED or what == NOTIFICATION_APPLICATION_FOCUS_IN:
  _suspended = false
  if enabled: _rearm_at = _clock + 0.5

func _exit_tree() -> void:
 _stop_listening()

func set_enabled(value: bool) -> void:
 enabled = value
 _save()
 if not value:
  _stop_listening()
  _set_status("Выключено")
 elif OS.has_feature("android"):
  if not permission_granted:
   permission_granted = OS.request_permission(MICROPHONE)
  if permission_granted:
   _set_status("Слушаю команды")
   _rearm_at = _clock + 0.2
  else:
   _set_status("Разрешите доступ к микрофону")
 else:
  _set_status("Команды сохранены. Распознавание доступно на Android")

func add_binding(phrase: String, action: String, screen: String = "any", chapter: int = 1) -> bool:
 var entry := {"phrase": normalize(phrase), "action": action, "screen": screen, "chapter": chapter}
 if not _valid_binding(entry): return false
 for old in bindings:
  if old.phrase == entry.phrase and old.screen == entry.screen:
   return false
 bindings.append(entry)
 _save()
 return true

func remove_binding(index: int) -> void:
 if index < 0 or index >= bindings.size(): return
 bindings.remove_at(index)
 _save()

func normalize(value: String) -> String:
 var cleaned := value.strip_edges().to_lower().replace("ё", "е")
 for mark in ["!", ".", ",", "?", ":", ";", "«", "»"]:
  cleaned = cleaned.replace(mark, "")
 while cleaned.contains("  "): cleaned = cleaned.replace("  ", " ")
 return cleaned

func process_phrase(heard: String) -> bool:
 if not enabled: return false
 var phrase := normalize(heard)
 if phrase.is_empty(): return false
 phrase_heard.emit(phrase)
 var context := _current_screen()
 for binding in bindings:
  if binding.phrase != phrase or binding.screen != "any" and binding.screen != context:
   continue
  var action: String = binding.action
  if action == "start_chapter":
   var chapter := int(binding.chapter)
   if context not in ["menu", "map"] or not _chapter_unlocked(chapter): return false
   get_tree().change_scene_to_file("res://scenes/%s.tscn" % LEVEL_SCENES[chapter - 1])
  elif action == "training":
   if context not in ["menu", "map"] or not _chapter_unlocked(3): return false
   get_tree().change_scene_to_file("res://scenes/training_ground.tscn")
  elif action == "menu":
   get_tree().change_scene_to_file("res://scenes/main_menu.tscn")
  elif action == "map":
   get_tree().change_scene_to_file("res://scenes/campaign_map.tscn")
  elif context == "level":
   action_requested.emit(action)
  else:
   return false
  return true
 return false

func _valid_binding(item: Dictionary) -> bool:
 return normalize(str(item.get("phrase", ""))).length() >= 2 and normalize(str(item.get("phrase", ""))).length() <= 36 and str(item.get("action", "")) in VALID_ACTIONS and str(item.get("screen", "")) in VALID_SCREENS and int(item.get("chapter", 0)) in [1, 2, 3, 4, 5]

func _chapter_unlocked(chapter: int) -> bool:
 if chapter < 1 or chapter > 5: return false
 if chapter == 1: return true
 var save := ConfigFile.new()
 save.load(SAVE_PATH)
 for number in range(1, chapter):
  if not bool(save.get_value("level%d" % number, "completed", false)): return false
 return true

func _current_screen() -> String:
 var scene := get_tree().current_scene
 if scene == null: return ""
 var path := scene.scene_file_path
 if path.ends_with("main_menu.tscn") or path.ends_with("modes.tscn") or path.ends_with("armory.tscn"): return "menu"
 if path.ends_with("arena.tscn"): return "level"
 if path.ends_with("campaign_map.tscn"): return "map"
 if path.ends_with("training_ground.tscn") or LEVEL_SCENES.any(func(name): return path.ends_with("/%s.tscn" % name)):
  return "level"
 return ""

func _save() -> void:
 var save := ConfigFile.new()
 save.load(SAVE_PATH)
 save.set_value("voice", "enabled", enabled)
 save.set_value("voice", "bindings", bindings)
 save.save(SAVE_PATH)

func _set_status(message: String) -> void:
 status = message
 status_changed.emit(message)

func _permission_result(permission: String, granted: bool) -> void:
 if permission != MICROPHONE: return
 permission_granted = granted
 if not granted: _stop_listening()
 if enabled and granted:
  _set_status("Слушаю команды")
  _rearm_at = _clock + 0.3
 elif enabled:
  _set_status("Нет доступа к микрофону")

func _start_listening() -> void:
 if _android_runtime == null: return
 _listening = true
 var activity = _android_runtime.getActivity()
 var start_call := func():
  if _recognizer == null:
   var Speech = JavaClassWrapper.wrap("android.speech.SpeechRecognizer")
   if not Speech.isRecognitionAvailable(activity):
    call_deferred("_recognition_unavailable")
    return
   _recognizer = Speech.createSpeechRecognizer(activity)
   _listener = JavaClassWrapper.create_proxy(self, PackedStringArray(["android.speech.RecognitionListener"]))
   _recognizer.setRecognitionListener(_listener)
  var Intent = JavaClassWrapper.wrap("android.content.Intent")
  var RecognizerIntent = JavaClassWrapper.wrap("android.speech.RecognizerIntent")
  var request = Intent.Intent(RecognizerIntent.ACTION_RECOGNIZE_SPEECH)
  request.putExtra(RecognizerIntent.EXTRA_LANGUAGE_MODEL, RecognizerIntent.LANGUAGE_MODEL_FREE_FORM)
  request.putExtra(RecognizerIntent.EXTRA_LANGUAGE, {"ru":"ru-RU", "kk":"kk-KZ", "en":"en-US"}.get(get_node("/root/GameSettings").language, "ru-RU"))
  request.putExtra(RecognizerIntent.EXTRA_PREFER_OFFLINE, true)
  _recognizer.startListening(request)
  call_deferred("_set_status", "Слушаю команды")
 activity.runOnUiThread(_android_runtime.createRunnableFromGodotCallable(start_call))

func _recognition_unavailable() -> void:
 _listening = false
 _rearm_at = _clock + 30.0
 _set_status("На устройстве нет службы распознавания речи")

func _stop_listening() -> void:
 _listening = false
 _rearm_at = INF
 if _recognizer == null or _android_runtime == null: return
 var recognizer = _recognizer
 _recognizer = null
 _listener = null
 var activity = _android_runtime.getActivity()
 activity.runOnUiThread(_android_runtime.createRunnableFromGodotCallable(func(): recognizer.destroy()))

# Android RecognitionListener callbacks. They are called on Android's UI thread;
# gameplay and scene changes are deferred to Godot's main thread.
func onReadyForSpeech(_params) -> void: pass
func onBeginningOfSpeech() -> void: pass
func onRmsChanged(_value: float) -> void: pass
func onBufferReceived(_buffer) -> void: pass
func onEndOfSpeech() -> void: pass
func onPartialResults(_results) -> void: pass
func onEvent(_type: int, _params) -> void: pass
func onError(error: int) -> void:
 if error == 9:
  call_deferred("_permission_result", MICROPHONE, false)
 else:
  call_deferred("_session_ended", "")
func onResults(results) -> void:
 var Speech = JavaClassWrapper.wrap("android.speech.SpeechRecognizer")
 var phrases = results.getStringArrayList(Speech.RESULTS_RECOGNITION)
 var recognized := "" if phrases == null or phrases.size() == 0 else str(phrases.get(0))
 call_deferred("_session_ended", recognized)

func _session_ended(heard: String) -> void:
 _listening = false
 if not heard.is_empty(): process_phrase(heard)
 if enabled and permission_granted and not _suspended:
  _rearm_at = _clock + 0.7
