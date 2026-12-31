extends RefCounted
class_name BookData

# ============================================================================
# CERITA PUTRI MARYAM — Central Scalable Book Registry
# Untuk menambah Buku 2, Buku 3, ... hingga puluhan buku di masa depan:
#   1. Buat file baru scripts/books/BookXX.gd (salin struktur Book01.gd)
#   2. Tambahkan BookXX ke dalam array REGISTERED_BOOKS di bawah ini!
# Rak Buku, SaveManager, dan Galeri otomatis mendeteksi buku baru.
# ============================================================================

const GAME_TITLE := "Cerita Putri Maryam"
const COVER_TAGLINE := "Petualangan Dongeng 3D"
const DEFAULT_BOOK_ID := "book_01"

const SYMBOL_INFO := {
	"circle": {
		"name": "Bulat Merah",
		"color": Color(0.90, 0.22, 0.28),
		"icon": "res://assets/ui/sym_circle.png",
	},
	"star": {
		"name": "Bintang Emas",
		"color": Color(0.96, 0.76, 0.10),
		"icon": "res://assets/ui/sym_star.png",
	},
	"square": {
		"name": "Kotak Biru",
		"color": Color(0.18, 0.56, 0.92),
		"icon": "res://assets/ui/sym_square.png",
	},
	"triangle": {
		"name": "Segitiga Hijau",
		"color": Color(0.18, 0.72, 0.36),
		"icon": "res://assets/ui/sym_triangle.png",
	},
	"question": {
		"name": "Tebak Sendiri",
		"color": Color(0.54, 0.28, 0.84),
		"icon": "res://assets/ui/sym_question.png",
	},
}

static var _books_cache: Array[Dictionary] = []

static func get_all_books() -> Array[Dictionary]:
	if _books_cache.is_empty():
		# Daftarkan setiap modul buku di sini (siap menampung puluhan buku!)
		var modules: Array = [
			Book01,
		]
		for mod in modules:
			_books_cache.append(mod.get_book_data())
	return _books_cache

static func get_book(book_id: String = DEFAULT_BOOK_ID) -> Dictionary:
	for bk in get_all_books():
		if str(bk.get("id", "")) == book_id:
			return bk
	return get_all_books()[0]

static func get_chapters(book_id: String = DEFAULT_BOOK_ID) -> Array:
	var bk := get_book(book_id)
	return bk.get("chapters", [])

static func get_chapter(ch_num: int, book_id: String = DEFAULT_BOOK_ID) -> Dictionary:
	for ch in get_chapters(book_id):
		if int(ch.get("num", 0)) == ch_num:
			return ch
	var chs := get_chapters(book_id)
	return chs[0] if not chs.is_empty() else {}

static func clear_caches() -> void:
	_books_cache.clear()
