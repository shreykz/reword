extends Node2D

const Secret = preload("res://secrets.gd")
var auto_sync : bool = true
var translator : Dictionary = {
	"from" : "",
	"to" : ""
}
const GROQ_URL : String = "https://api.groq.com/openai/v1/chat/completions" #--
const GROQ_MODEL : String = "openai/gpt-oss-120b"
var GROQ_KEY : String = Secret.GROQ_KEY

@onready var langpicker_one = find_child("LangPickerOne", true, false)
@onready var langpicker_two = find_child("LangPickerTwo", true, false)
@onready var textbox_one = find_child("TextBoxOne", true, false)
@onready var textbox_two = find_child("TextBoxTwo", true, false)

@onready var swap_button = find_child("SwapButton", true, false)
@onready var load_button = find_child("LoadTranslationButton", true, false)


func _call_groq_translation(content: String, metadata: Dictionary) -> Dictionary:
	"""
	Format,
	content: String (the text to translate)
	metadata: {
		to: convert to which language (ex. Sanskrit, Bulgarian)
	}
	"""
	var started := Time.get_ticks_msec()
	var to: String = metadata.get("to", "English")
	var out := {"content": "", "time_elapsed": "0.00s", "language": to}
	
	if content.strip_edges().is_empty():
		out["error"] = "empty input"
		return out
	
	var payload := {
		"model": GROQ_MODEL,
		"temperature": 0.2,
		"messages": [
			{"role": "system", "content": "You're a translation engine. Reply with JSON, nothing else."},
			{"role": "user", "content": "Translate the text below into %s.\n\nText:\n%s" % [to, content]}
		],
		"response_format": {
			"type": "json_schema",
			"json_schema": {
				"name": "translation",
				"strict": true,
				"schema": {
					"type": "object",
					"properties": {
						"translation": {"type": "string"},
						"language": {"type": "string"}
					},
					"required": ["translation", "language"],
					"additionalProperties": false
				}
			}
		}
	}
	var http := HTTPRequest.new()
	http.timeout = 30.0
	add_child(http)
	
	var headers := ["Content-Type: application/json", "Authorization: Bearer " + GROQ_KEY]
	var err := http.request(GROQ_URL, headers, HTTPClient.METHOD_POST, JSON.stringify(payload))
	if err != OK:
		http.queue_free() # Free up the thread
		out["error"] = "request not sent: %s" % error_string(err)
		return out
	
	var res: Array = await http.request_completed
	http.queue_free()
	out["time_elapsed"] = "%.2fs" % ((Time.get_ticks_msec() - started) / 1000.0)
	
	var code: int = res[1]
	var body_text := (res[3] as PackedByteArray).get_string_from_utf8()

	if code != 200:
		out["error"] = "Groq %d: %s" % [code, body_text.left(200)]
		push_error(out["error"])
		return out
	
	var envelope = JSON.parse_string(body_text)
	if not (envelope is Dictionary) or not envelope.has("choices"):
		out["error"] = "unexpected response shape"
		return out

	var raw := str(envelope["choices"][0]["message"].get("content", ""))
	var parsed = JSON.parse_string(raw)
	if not (parsed is Dictionary):
		out["error"] = "model returned non-JSON: %s" % raw.left(200)
		return out

	out["content"] = str(parsed.get("translation", "")).strip_edges()
	out["language"] = str(parsed.get("language", to))
	return out

func _load_languages() -> Array:
	var text := FileAccess.get_file_as_string("res://languages.json")
	if text.is_empty():
		return []
	var data = JSON.parse_string(text)
	return data if data is Array else []

func sync_content_with_translate(_index: int = -1) -> void: # Syncs and prints translation
	print("Syncing...")
	var langone_value : int = langpicker_one.selected
	var langtwo_value : int = langpicker_two.selected
	if langone_value < 0 or langtwo_value < 0:
		return
	translator["from"] = langpicker_one.get_item_text(langone_value)
	translator["to"] = langpicker_two.get_item_text(langtwo_value)
	return

func _on_swap_pressed() -> void:
	var i: int = langpicker_one.selected
	langpicker_one.select(langpicker_two.selected) # Selected Language One
	langpicker_two.select(i)
	var t : String = textbox_one.text
	textbox_one.text = textbox_two.text
	textbox_two.text = t
	sync_content_with_translate()
	
func _on_translate_pressed() -> void:
	textbox_two.text = "..."
	var r: Dictionary = await _call_groq_translation(textbox_one.text, {"to": translator["to"]})
	textbox_two.text = r.get("error", r["content"])

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	for lang in _load_languages():
		langpicker_one.add_item(lang["name"])
		langpicker_two.add_item(lang["name"])
	langpicker_one.select(0)
	langpicker_two.select(1)
	
	# Connect Listeners
	langpicker_one.item_selected.connect(sync_content_with_translate)
	langpicker_two.item_selected.connect(sync_content_with_translate)
	load_button.load_pressed.connect(_on_translate_pressed) # Bind
	swap_button.pressed.connect(_on_swap_pressed)
	sync_content_with_translate()

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass
