extends RefCounted
class_name Book01

# ============================================================================
# BUKU 1: Pencuri dari Hutan Terlarang
# Modul buku mandiri — untuk menambah Buku 2, Buku 3, ... Buku 50+, cukup
# salin struktur file ini ke scripts/books/Book02.gd dan daftarkan di BookData.gd.
# ============================================================================

static func get_book_data() -> Dictionary:
	return {
		"id": "book_01",
		"number": 1,
		"tag": "BUKU 1",
		"title": "Pencuri dari Hutan Terlarang",
		"status": "active",
		"cover": "res://assets/ui/book_ch1.png",
		"blurb": "Lampu Ajaib istana dicuri Koko si Rubah! Ayo bantu Putri Maryam dan Bubu mengejarnya.",
		"chapters": [
			{
				"num": 1,
				"title": "Jembatan Batu Ajaib",
				"playable": true,
				"art": "res://assets/ui/book_ch1.png",
				"short_desc": "Ikuti pola di Papan Batu untuk menyeberangi 3 sungai mengejar Koko.",
				"book_pages": [
					{
						"heading": "Lampu Ajaib Istana Hilang!",
						"narration": "res://assets/audio/nar_b1_ch1_p1.ogg",
						"body": "Pagi yang cerah di taman istana! Tiba-tiba, Koko si Rubah Bertopeng lari membawa Lampu Ajaib Istana.\n\n\"Eh, tunggu Koko! Kembalikan Lampu Ajaibnya!\" seru Putri Maryam.",
						"art": "res://assets/ui/book_ch1.png",
					},
					{
						"heading": "Ayo Kejar Lewat Jembatan Batu!",
						"narration": "res://assets/audio/nar_b1_ch1_p2.ogg",
						"body": "Koko melompat menuju Hutan Terlarang. Di depan sana ada 3 sungai dengan Jembatan Batu Ajaib.\n\nLihat gambar di Papan Batu, lalu injak batu sungai yang sama bersama Bubu!",
						"art": "res://assets/ui/book_ch1.png",
					},
				],
				"intro_dialogue": [
					{
						"speaker": "Koko si Rubah",
						"portrait": "res://assets/ui/port_koko_smug.png",
						"text": "Hehe! Lampu Ajaib ini aku pinjam dulu ya, Putri! Kejar aku kalau bisa!",
					},
					{
						"speaker": "Putri Maryam",
						"portrait": "res://assets/ui/port_maryam_brave.png",
						"text": "Jangan lari, Koko! Ayo Bubu, kita seberangi sungai ini!",
					},
					{
						"speaker": "Bubu",
						"portrait": "res://assets/ui/port_bubu_happy.png",
						"text": "Lihat Papan Batu di sebelah sungai! Injak batu yang gambarnya sama persis ya!",
					},
				],
				"bridge_2_dialogue": [
					{
						"speaker": "Bubu",
						"portrait": "res://assets/ui/port_bubu_happy.png",
						"text": "Hore! Jembatan pertama selesai! Lihat, Koko masih lari ke depan!",
					},
					{
						"speaker": "Putri Maryam",
						"portrait": "res://assets/ui/port_maryam_happy.png",
						"text": "Sekarang ada 3 batu di Papan Batu kedua. Ayo kita perhatikan pelan-pelan!",
					},
				],
				"bridge_3_dialogue": [
					{
						"speaker": "Bubu",
						"portrait": "res://assets/ui/port_bubu_scared.png",
						"text": "Eh, lihat Papan Batu ketiga! Gambar terakhirnya hilang jadi tanda tanya!",
					},
					{
						"speaker": "Putri Maryam",
						"portrait": "res://assets/ui/port_maryam_brave.png",
						"text": "Tenang, Bubu! Polanya Bintang, Kotak, Bintang... pasti kita bisa tebak yang terakhir!",
					},
				],
				"outro_dialogue": [
					{
						"speaker": "Koko si Rubah",
						"portrait": "res://assets/ui/port_koko_oops.png",
						"text": "Wah, kamu hebat banget, Putri! Maaf ya, aku butuh Lampu Ajaib ini untuk Pohon Besar yang kedinginan!",
					},
					{
						"speaker": "Putri Maryam",
						"portrait": "res://assets/ui/port_maryam_surprised.png",
						"text": "Hah? Pohon Besar kedinginan? Tunggu Koko, cerita dulu!",
					},
					{
						"speaker": "Bubu",
						"portrait": "res://assets/ui/port_bubu_happy.png",
						"text": "Koko lari ke arah Kolam Katak Bernyanyi! Hebat, kamu teliti sekali menyelesaikan Bab 1!",
					},
				],
			},
			{
				"num": 2,
				"title": "Kolam Katak Bernyanyi",
				"playable": true,
				"art": "res://assets/ui/book_ch2.png",
				"short_desc": "Dengarkan nyanyian katak warna-warni, lalu lompat ke daun teratai yang sama!",
				"book_pages": [
					{
						"heading": "Sampai di Kolam Katak!",
						"narration": "res://assets/audio/nar_b1_ch2_p1.ogg",
						"body": "Putri Maryam dan Bubu tiba di tepi kolam yang jernih. Di seberang sana, Koko duduk di dermaga kayu sambil memeluk Lampu Ajaib.\n\nDi tengah kolam ada katak-katak lucu yang suka bernyanyi!",
						"art": "res://assets/ui/book_ch2.png",
					},
					{
						"heading": "Lompat Ikuti Nyanyian Katak!",
						"narration": "res://assets/audio/nar_b1_ch2_p2.ogg",
						"body": "Pak Katak Dirigen bilang jembatan kayu ke tempat Koko hanya muncul kalau kita menirukan lagu para katak.\n\nDengar bunyinya, lihat warna kataknya, lalu lompat ke daun teratai yang sama!",
						"art": "res://assets/ui/book_ch2.png",
					},
				],
				"intro_dialogue": [
					{
						"speaker": "Koko si Rubah",
						"portrait": "res://assets/ui/port_koko_smug.png",
						"text": "Hehe! Jembatan ke dermagaku lagi tidur, Putri! Bisa tidak kamu bernyanyi bareng para katak?",
					},
					{
						"speaker": "Putri Maryam",
						"portrait": "res://assets/ui/port_maryam_happy.png",
						"text": "Wah, seru! Ayo Bubu, kita dengarkan lagu katak-katak itu baik-baik!",
					},
					{
						"speaker": "Bubu",
						"portrait": "res://assets/ui/port_bubu_happy.png",
						"text": "Kalau lupa lagunya, tekan tombol Bubu atau Sentuh Pak Katak supaya mereka menyanyi lagi ya!",
					},
				],
				"round_2_dialogue": [
					{
						"speaker": "Bubu",
						"portrait": "res://assets/ui/port_bubu_happy.png",
						"text": "Hore! Lagu pertama berhasil! Lihat, jembatan kayunya mulai naik!",
					},
					{
						"speaker": "Putri Maryam",
						"portrait": "res://assets/ui/port_maryam_brave.png",
						"text": "Sekarang lagunya ada 3 nada. Yuk kita dengar baik-baik!",
					},
				],
				"round_3_dialogue": [
					{
						"speaker": "Koko si Rubah",
						"portrait": "res://assets/ui/port_koko_oops.png",
						"text": "Waduh, jago banget! Nih, Katak Emas juga ikut bangun bernyanyi!",
					},
					{
						"speaker": "Putri Maryam",
						"portrait": "res://assets/ui/port_maryam_happy.png",
						"text": "Wah, ada 4 katak sekarang! Satu lagu lagi supaya jembatan ke tempat Koko terbuka!",
					},
				],
				"outro_dialogue": [
					{
						"speaker": "Koko si Rubah",
						"portrait": "res://assets/ui/port_koko_oops.png",
						"text": "Lagu kalian merdu sekali! Tapi Pohon Besar masih butuh cahaya... aku ke Taman Cermin Matahari dulu ya!",
					},
					{
						"speaker": "Putri Maryam",
						"portrait": "res://assets/ui/port_maryam_brave.png",
						"text": "Taman Cermin Matahari? Ayo Bubu, kita susul Koko dan cari tahu cara menolong Pohon Besar!",
					},
					{
						"speaker": "Bubu",
						"portrait": "res://assets/ui/port_bubu_happy.png",
						"text": "Hebat! Telinga dan ingatanmu keren banget! Bab 2 selesai!",
					},
				],
			},
			{
				"num": 3,
				"title": "Taman Cermin Matahari",
				"playable": true,
				"art": "res://assets/ui/book_ch3.png",
				"short_desc": "Putar cermin batu agar sinar matahari menyinari ketiga Bunga Penjaga!",
				"book_pages": [
					{
						"heading": "Masuk ke Taman Cermin Matahari!",
						"narration": "res://assets/audio/nar_b1_ch3_p1.ogg",
						"body": "Putri Maryam dan Bubu sampai di Taman Cermin Matahari yang berkilau. Di ujung taman, Koko sedang mencoba membuka Gerbang Matahari.\n\nTiga Bunga Penjaga masih mengantuk karena tidak terkena sinar matahari!",
						"art": "res://assets/ui/book_ch3.png",
					},
					{
						"heading": "Ayo Putar Cermin Batunya!",
						"narration": "res://assets/audio/nar_b1_ch3_p2.ogg",
						"body": "Setiap taman punya Tiang Matahari dan Cermin Batu yang bisa diputar.\n\nDekati Cermin Batu lalu tekan tombol Sentuh supaya sinarnya memantul ke Bunga Penjaga!",
						"art": "res://assets/ui/book_ch3.png",
					},
				],
				"intro_dialogue": [
					{
						"speaker": "Koko si Rubah",
						"portrait": "res://assets/ui/port_koko_oops.png",
						"text": "Eh, Putri Maryam! Cermin-cermin ini kusut arahnya, jadi bunga penjaga belum mau mekar!",
					},
					{
						"speaker": "Putri Maryam",
						"portrait": "res://assets/ui/port_maryam_happy.png",
						"text": "Tenang, Koko! Ayo Bubu, kita putar Cermin Batu pakai tombol Sentuh supaya sinarnya kena bunga!",
					},
				],
				"taman_2_dialogue": [
					{
						"speaker": "Bubu",
						"portrait": "res://assets/ui/port_bubu_happy.png",
						"text": "Wah, Bunga Penjaga pertama mekar cerah sekali! Di taman kedua ada dua cermin yang saling memantul!",
					},
				],
				"taman_3_dialogue": [
					{
						"speaker": "Bubu",
						"portrait": "res://assets/ui/port_bubu_scared.png",
						"text": "Eh lihat di taman ketiga! Ada semak lumut menghalangi jalan sinar di antara dua cermin!",
					},
					{
						"speaker": "Putri Maryam",
						"portrait": "res://assets/ui/port_maryam_brave.png",
						"text": "Ayo kita dekati semaknya dan tekan Sentuh untuk menyapunya dengan sinar tongkatku!",
					},
				],
				"outro_dialogue": [
					{
						"speaker": "Koko si Rubah",
						"portrait": "res://assets/ui/port_koko_oops.png",
						"text": "Hebat banget, Putri! Semua bunga mekar! Maaf aku buru-buru... barang-barang desa masih kusimpan di Gudang Rahasiaku!",
					},
					{
						"speaker": "Putri Maryam",
						"portrait": "res://assets/ui/port_maryam_brave.png",
						"text": "Gudang Rahasia? Ayo kita ikut Koko, sekalian bantu merapikan barang warga desa!",
					},
					{
						"speaker": "Bubu",
						"portrait": "res://assets/ui/port_bubu_happy.png",
						"text": "Keren! Kamu pintar sekali memantulkan cahaya! Bab 3 selesai!",
					},
				],
			},
			{
				"num": 4,
				"title": "Gudang Rahasia Koko",
				"playable": true,
				"art": "res://assets/ui/book_ch4.png",
				"short_desc": "Ambil barang warga desa lalu masukkan ke keranjang yang gambarnya sama!",
				"book_pages": [
					{
						"heading": "Masuk ke Gudang Rahasia Koko!",
						"narration": "res://assets/audio/nar_b1_ch4_p1.ogg",
						"body": "Putri Maryam dan Bubu tiba di ruang kayu hangat di dalam batang pohon besar. Di sana banyak apel, kotak kue, dan mainan bintang milik warga desa!\n\nKoko menggaruk kepalanya sambil tersenyum malu. Semua barang itu masih berantakan!",
						"art": "res://assets/ui/book_ch4.png",
					},
					{
						"heading": "Ayo Rapikan ke Keranjang yang Sama!",
						"narration": "res://assets/audio/nar_b1_ch4_p2.ogg",
						"body": "Di depan ada tiga keranjang besar: Keranjang Buah, Keranjang Kue, dan Keranjang Mainan.\n\nDekati barang lalu tekan Sentuh untuk mengambilnya, lalu bawa ke keranjang yang gambarnya sama!",
						"art": "res://assets/ui/book_ch4.png",
					},
				],
				"intro_dialogue": [
					{
						"speaker": "Koko si Rubah",
						"portrait": "res://assets/ui/port_koko_oops.png",
						"text": "Maaf ya, Putri! Aku cuma ingin menyiapkan pesta hangat di Pohon Besar, tapi barang warga malah jadi berantakan!",
					},
					{
						"speaker": "Putri Maryam",
						"portrait": "res://assets/ui/port_maryam_happy.png",
						"text": "Tidak apa-apa, Koko! Ayo kita rapikan sama-sama supaya bisa dikembalikan ke warga desa!",
					},
					{
						"speaker": "Bubu",
						"portrait": "res://assets/ui/port_bubu_happy.png",
						"text": "Dekati barang lalu tekan Sentuh untuk mengambilnya, lalu taruh di keranjang yang gambarnya sama ya!",
					},
				],
				"round_2_dialogue": [
					{
						"speaker": "Koko si Rubah",
						"portrait": "res://assets/ui/port_koko_oops.png",
						"text": "Hore, cepat sekali! Eh... ternyata di balik peti masih ada empat barang lagi, hehe!",
					},
					{
						"speaker": "Putri Maryam",
						"portrait": "res://assets/ui/port_maryam_happy.png",
						"text": "Sini, Koko! Ayo Bubu, kita rapikan semuanya sampai bersih!",
					},
				],
				"round_3_dialogue": [
					{
						"speaker": "Bubu",
						"portrait": "res://assets/ui/port_bubu_scared.png",
						"text": "Eh, lihat! Ada dua bungkusan daun besar di lantai! Isinya apa ya?",
					},
					{
						"speaker": "Putri Maryam",
						"portrait": "res://assets/ui/port_maryam_brave.png",
						"text": "Ayo kita buka bungkusan daunnya dengan tombol Sentuh supaya kelihatan barang di dalamnya!",
					},
				],
				"outro_dialogue": [
					{
						"speaker": "Koko si Rubah",
						"portrait": "res://assets/ui/port_koko_oops.png",
						"text": "Terima kasih banyak, Putri Maryam! Semua barang warga sudah rapi di keranjangnya masing-masing!",
					},
					{
						"speaker": "Putri Maryam",
						"portrait": "res://assets/ui/port_maryam_happy.png",
						"text": "Sekarang ayo kita pergi ke Pohon Besar di Tengah Hutan dan menghangatkannya bersama-sama!",
					},
					{
						"speaker": "Bubu",
						"portrait": "res://assets/ui/port_bubu_happy.png",
						"text": "Hebat! Gudang Koko jadi rapi sekali! Bab 4 selesai!",
					},
				],
			},
			{
				"num": 5,
				"title": "Pohon Besar di Tengah Hutan",
				"playable": true,
				"art": "res://assets/ui/book_ch5.png",
				"short_desc": "Nyalakan 3 Akar Cahaya bersama Koko agar Pohon Besar hangat dan mekar kembali!",
				"book_pages": [
					{
						"heading": "Sampai di Pohon Besar!",
						"narration": "res://assets/audio/nar_b1_ch5_p1.ogg",
						"body": "Putri Maryam, Bubu, dan Koko akhirnya tiba di tengah hutan! Di depan mereka berdiri Pohon Besar yang sangat tinggi.\n\nDaun-daunnya tampak pucat kebiruan karena kabut dingin membuat tiga Akar Cahayanya padam!",
						"art": "res://assets/ui/book_ch5.png",
					},
					{
						"heading": "Ayo Hangatkan Pohon Besar Bersama!",
						"narration": "res://assets/audio/nar_b1_ch5_p2.ogg",
						"body": "Koko membawa Lampu Ajaib ke depan Pohon Besar. Sekarang kita butuh bantuanmu menyalakan ketiga Akar Cahaya secara berantai!\n\nNyalakan Kristal Nada, putar Cermin Akar, lalu sapu kabut dingin supaya Pohon Besar mekar hangat kembali!",
						"art": "res://assets/ui/book_ch5.png",
					},
				],
				"intro_dialogue": [
					{
						"speaker": "Koko si Rubah",
						"portrait": "res://assets/ui/port_koko_oops.png",
						"text": "Ini dia Pohon Besar, Putri! Karena kabut dingin, semua lampunya padam. Aku tidak bisa menyalakannya sendirian!",
					},
					{
						"speaker": "Putri Maryam",
						"portrait": "res://assets/ui/port_maryam_happy.png",
						"text": "Sekarang kita bersama, Koko! Ayo Bubu, pertama kita nyalakan Kristal Nada di sebelah kiri dengan tombol Sentuh!",
					},
				],
				"stage_2_dialogue": [
					{
						"speaker": "Bubu",
						"portrait": "res://assets/ui/port_bubu_happy.png",
						"text": "Wah! Lihat daun sebelah kiri Pohon Besar langsung menghijau hangat! Sekarang ayo putar Cermin Akar di sebelah kanan!",
					},
				],
				"stage_3_dialogue": [
					{
						"speaker": "Koko si Rubah",
						"portrait": "res://assets/ui/port_koko_oops.png",
						"text": "Keren banget! Tinggal satu lagi di tengah! Sapu kabut dinginnya lalu kita pasang Lampu Ajaib sama-sama!",
					},
				],
				"outro_dialogue": [
					{
						"speaker": "Koko si Rubah",
						"portrait": "res://assets/ui/port_koko_oops.png",
						"text": "Hore! Pohon Besar hangat dan berbunga emas lagi! Maafkan aku ya, Putri Maryam, tadi sempat mengambil Lampu Ajaib tanpa izin...",
					},
					{
						"speaker": "Putri Maryam",
						"portrait": "res://assets/ui/port_maryam_happy.png",
						"text": "Aku maafkan, Koko! Lain kali bilang saja ya kalau butuh bantuan. Sekarang kita berteman dan jaga hutan bersama!",
					},
					{
						"speaker": "Bubu",
						"portrait": "res://assets/ui/port_bubu_happy.png",
						"text": "Hore! Persahabatan Putri Maryam dan Koko menghangatkan seluruh hutan! Buku 1 tamat dengan ceria!",
					},
				],
			},
		],
	}
