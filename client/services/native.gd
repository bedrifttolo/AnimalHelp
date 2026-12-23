extends Node
# Talks to the phone's own sign-in and shop: mobile/ios/Shelter.m and mobile/android/Shelter.java.
# A question goes out as one line of JSON with a number, the answer comes back with the same number.
# Number 0 is news nobody asked for, such as a purchase that was interrupted yesterday.
signal answered(answer: Dictionary)
signal news(answer: Dictionary)
const Ask = "user://ask.json"
var last: int = 0
var waiting: Dictionary = {}
var tick: float = 0.0
# Tests put a stand-in phone here: func(question) -> Dictionary.
var pretend: Callable


func here() -> bool:
	return pretend.is_valid() or OS.get_name() == "iOS" or OS.get_name() == "Android"


func java() -> Variant:
	return JavaClassWrapper.wrap("no.potehavn.harbor.Shelter")


func say(question: Dictionary) -> void:
	if pretend.is_valid():
		var got: Dictionary = pretend.call(question)
		if got.size():
			take.call_deferred(JSON.stringify(got.merged({"id": question.id})))
	elif OS.get_name() == "Android":
		var j: Variant = java()
		if j:
			j.ask(Engine.get_singleton("AndroidRuntime").getActivity(), JSON.stringify(question))
	elif OS.get_name() == "iOS":
		# The phone watches this folder. A finished file moved into place is what wakes it.
		var file := FileAccess.open(Ask + ".new", FileAccess.WRITE)
		if file:
			file.store_string(JSON.stringify(question))
			file.close()
			DirAccess.rename_absolute(Ask + ".new", Ask)


func ask(what: String, more := {}, seconds := 0.0) -> Dictionary:
	last += 1
	var mine := last
	waiting[mine] = true
	say(more.merged({"id": mine, "do": what}))
	if seconds > 0:
		get_tree().create_timer(seconds).timeout.connect(func(): if mine in waiting: take(JSON.stringify({"id": mine})))
	while true:
		var got: Dictionary = await answered
		if int(got.id) == mine:
			return got
	return {}


func take(text: String) -> void:
	var got: Variant = JSON.parse_string(text)
	if !(got is Dictionary):
		return
	if waiting.erase(int(got.get("id", 0))):
		answered.emit(got)
	else:
		news.emit(got)


func _process(delta: float) -> void:
	tick -= delta
	if tick > 0 or pretend.is_valid() or !here():
		return
	tick = 0.25 if waiting.size() else 2.0
	if OS.get_name() == "Android":
		var j: Variant = java()
		while j:
			var text := str(j.next())
			if text == "":
				break
			take(text)
	else:
		var found: Array = Array(DirAccess.get_files_at("user://")).filter(func(f): return f.begins_with("answer-"))
		found.sort()
		for f: String in found:
			var text := FileAccess.get_file_as_string("user://" + f)
			DirAccess.remove_absolute("user://" + f)
			take(text)
