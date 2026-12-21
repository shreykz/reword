extends Node2D

const GROQ_URL : String = "https://api.groq.com/openai/v1/chat/completions" #--
const GROQ_MODEL : String = ""
const GROQ_KEY : String = ""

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
	
	
	print(content, metadata)
	print(typeof(content), typeof(metadata))
	return {
		"content" : "",
		"time_elapsed" : "",
		"language" : ""
	}

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass
