extends RefCounted
class_name SaveManager

# ============================================================================
# CERITA PUTRI MARYAM — Multi-Book Save Manager (siap untuk puluhan buku!)
# Menyimpan progres per book_id secara terpisah di user://cerita_putri_maryam_save.json
# ============================================================================

const SAVE_PATH := "user://cerita_putri_maryam_save.json"
const LEGACY_SAVE_PATH := "user://save_book1.json"

var data: Dictionary = {
	"version": 2,
	"active_book_id": "book_01",
	"muted": false,
	"bgm_muted": false,
	"books": {},
}

func _normalize_int_array(raw) -> Array:
	var out: Array = []
	if typeof(raw) != TYPE_ARRAY:
		return out
	for v in raw:
		var iv: int = int(v)
		if not out.has(iv):
			out.append(iv)
	return out

func _ensure_book_entry(book_id: String) -> Dictionary:
	var books: Dictionary = data.get("books", {})
	if not books.has(book_id) or typeof(books[book_id]) != TYPE_DICTIONARY:
		books[book_id] = {
			"unlocked_chapter": 1,
			"completed_chapters": [],
			"secret_stars": [],
		}
		data["books"] = books
	return books[book_id]

func load_save() -> void:
	var path_to_read := SAVE_PATH
	var is_legacy := false
	if not FileAccess.file_exists(SAVE_PATH):
		if FileAccess.file_exists(LEGACY_SAVE_PATH):
			path_to_read = LEGACY_SAVE_PATH
			is_legacy = true
		else:
			_ensure_book_entry(BookData.DEFAULT_BOOK_ID)
			return
	var f := FileAccess.open(path_to_read, FileAccess.READ)
	if f == null:
		return
	var txt := f.get_as_text()
	f.close()
	var parsed = JSON.parse_string(txt)
	if typeof(parsed) != TYPE_DICTIONARY:
		return

	if is_legacy or not parsed.has("books"):
		# Migrasi otomatis dari format lama (save_book1.json) ke format multibuku v2
		data["muted"] = bool(parsed.get("muted", false))
		data["bgm_muted"] = bool(parsed.get("bgm_muted", false))
		var b1 := _ensure_book_entry("book_01")
		b1["unlocked_chapter"] = int(parsed.get("unlocked_chapter", 1))
		b1["completed_chapters"] = _normalize_int_array(parsed.get("completed_chapters", []))
		b1["secret_stars"] = _normalize_int_array(parsed.get("secret_stars", []))
		save_now()
	else:
		for k in ["active_book_id", "muted", "bgm_muted", "books"]:
			if parsed.has(k):
				data[k] = parsed[k]
		var books_dict: Dictionary = data.get("books", {})
		for bk_id in books_dict.keys():
			if typeof(books_dict[bk_id]) == TYPE_DICTIONARY:
				var ent: Dictionary = books_dict[bk_id]
				ent["unlocked_chapter"] = int(ent.get("unlocked_chapter", 1))
				ent["completed_chapters"] = _normalize_int_array(ent.get("completed_chapters", []))
				ent["secret_stars"] = _normalize_int_array(ent.get("secret_stars", []))
		_ensure_book_entry(BookData.DEFAULT_BOOK_ID)

func save_now() -> void:
	var f := FileAccess.open(SAVE_PATH, FileAccess.WRITE)
	if f == null:
		return
	f.store_string(JSON.stringify(data, "\t"))
	f.close()

func mark_chapter_completed(ch_num: int, found_secret: bool = false, book_id: String = BookData.DEFAULT_BOOK_ID) -> void:
	var entry := _ensure_book_entry(book_id)
	var comp: Array = entry.get("completed_chapters", [])
	if not comp.has(ch_num):
		comp.append(ch_num)
	entry["completed_chapters"] = comp
	var total_ch: int = maxi(1, BookData.get_chapters(book_id).size())
	if ch_num + 1 > int(entry.get("unlocked_chapter", 1)):
		entry["unlocked_chapter"] = mini(total_ch, ch_num + 1)
	if found_secret:
		var secs: Array = entry.get("secret_stars", [])
		if not secs.has(ch_num):
			secs.append(ch_num)
		entry["secret_stars"] = secs
	save_now()

func is_chapter_completed(ch_num: int, book_id: String = BookData.DEFAULT_BOOK_ID) -> bool:
	var entry := _ensure_book_entry(book_id)
	return (entry.get("completed_chapters", []) as Array).has(ch_num)

func has_secret_star(ch_num: int, book_id: String = BookData.DEFAULT_BOOK_ID) -> bool:
	var entry := _ensure_book_entry(book_id)
	return (entry.get("secret_stars", []) as Array).has(ch_num)

func get_completed_count(book_id: String = BookData.DEFAULT_BOOK_ID) -> int:
	var entry := _ensure_book_entry(book_id)
	return (entry.get("completed_chapters", []) as Array).size()
