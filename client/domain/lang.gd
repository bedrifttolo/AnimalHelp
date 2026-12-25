extends RefCounted
# Which language the game speaks. Every text is written in Norwegian and English where it is used; the Polish one is
# looked up by the English text. Add or change Polish in content/polish.json and run tools/polish.py.
const Polish = preload("res://domain/polish.gd")
const ALL = [["en", "English", "f_gb"], ["nb", "Norsk", "f_no"], ["pl", "Polski", "f_pl"]]
static var code := "en"
static var many: RegEx


static func use(which: String) -> void:
	code = which if ALL.any(func(l): return l[0] == which) else "en"


static func next() -> String:
	return ALL[(ALL.find_custom(func(l): return l[0] == code) + 1) % ALL.size()][0]


# The language's own name for itself.
static func title(which := code) -> String:
	return ALL[ALL.find_custom(func(l): return l[0] == which)][1]


static func say(nb: String, en: String) -> String:
	if code == "nb":
		return nb
	if code == "pl" and en != "":
		# A garment and its print are two names: "Hoodie • Fox".
		if " • " in en and !Polish.ALL.has(en):
			var a := en.split(" • ")
			var b := nb.split(" • ")
			return say(b[0], a[0]) + " • " + say(b[1], a[1])
		return Polish.ALL.get(en, Polish.ALL.get(en + "|" + nb, en))
	return en


# The text of something from the lists: its name, or with "line_" in front the longer one.
static func of(it: Dictionary, part := "") -> String:
	return say(it[part + "nb"], it[part + "en"])


# Rows without names have the Norwegian text at one place and the English one just after it.
static func at(row: Array, i := 0) -> String:
	return say(row[i], row[i + 1])


# A name as something to sort by, in the order of the alphabet that is in use.
static func order(name: String) -> String:
	var text := name.to_lower()
	if code == "nb":
		return text.replace("å", "zz").replace("ø", "zy").replace("é", "e").replace("ô", "o")
	if code == "pl":
		for pair in ["ąa", "ćc", "ęe", "łl", "ńn", "óo", "śs", "źz", "żz"]:
			text = text.replace(pair[0], pair[1] + ("~~" if pair[0] == "ż" else "~"))
		return text
	return text.replace("å", "a")


# Polish has three forms after a number: 1 dom, 2 domy, 5 domów. They are written {dom|domy|domów} after the number.
static func fit(text: String) -> String:
	if !text.contains("|"):
		return text
	if many == null:
		many = RegEx.create_from_string("(\\d+)([^\\d{}]*)\\{([^|}]*)\\|([^|}]*)\\|([^|}]*)\\}")
	for m in many.search_all(text):
		var n := int(m.get_string(1))
		var form := 3 if n == 1 else 4 if n % 10 in [2, 3, 4] and not n % 100 in [12, 13, 14] else 5
		text = text.replace(m.get_string(), m.get_string(1) + m.get_string(2) + m.get_string(form))
	return text
