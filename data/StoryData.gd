class_name StoryData
extends RefCounted

static func get_story() -> Dictionary:
	return {
		"start": {
			"location": "[b]Gerbang Kota Eldoria[/b]",
			"characters": ["penjaga"],
			"text": "Malam terasa dingin. Kabut tebal menyelimuti gerbang besi tinggi yang membatasi kota [b]Eldoria[/b] dari hutan belantara. Seorang pria berjubah dengan mata lelah menatapmu dari balik jendela posnya.\n\n\"Gerbang ditutup sampai fajar,\" gumamnya, suaranya parau. \"Kecuali kau punya urusan resmi atau emas untuk dihabiskan.\"",
			"choices": [
				{
					"text": "[Diplomasi] \"Saya adalah utusan penting dari kerajaan tetangga. Izinkan saya masuk.\"",
					"conditions": [{"type": "stat_min", "stat": "CHA", "value": 12}],
					"next": "diplomasi_berhasil"
				},
				{
					"text": "[Suap] Berikan koin emas kepadanya.",
					"conditions": [{"type": "has_item", "item": "Kantung Emas"}],
					"effects": [{"type": "remove_item", "item": "Kantung Emas"}, {"type": "set_flag", "flag": "menyuap_penjaga", "value": true}],
					"next": "masuk_kota"
				},
				{
					"text": "Menunggu sampai fajar.",
					"next": "tunggu_fajar"
				}
			]
		},
		"diplomasi_berhasil": {
			"location": "[b]Gerbang Kota Eldoria[/b]",
			"characters": ["penjaga"],
			"text": "Pria itu memicingkan matanya, menimbang-nimbang postur dan nada bicaramu. Akhirnya, ia menghela napas dan menarik tuas di dinding. Terdengar derak roda gigi saat gerbang terbuka sedikit.\n\n\"Masuklah, utusan. Namaku [b]Garret[/b], jangan buat masalah di shifku.\"",
			"on_enter": [{"type": "set_flag", "flag": "masuk_gratis", "value": true}, {"type": "discover_character", "character": "penjaga"}],
			"choices": [
				{
					"text": "Melangkah masuk ke kota.",
					"next": "dalam_kota"
				}
			]
		},
		"masuk_kota": {
			"location": "[b]Gerbang Kota Eldoria[/b]",
			"characters": ["penjaga"],
			"text": "Koin emas itu berpindah tangan dengan cepat. Penjaga itu tersenyum tipis dan membuka pintu kecil di samping gerbang utama.\n\n\"Semoga malammu menyenangkan,\" ucapnya pelan.",
			"choices": [
				{
					"text": "Melangkah masuk ke kota.",
					"next": "dalam_kota"
				}
			]
		},
		"tunggu_fajar": {
			"location": "[b]Perkemahan Darurat[/b]",
			"characters": [],
			"text": "Kau memutuskan untuk mendirikan tenda kecil di dekat [b]Hutan Hitam[/b]. Malam berlalu dengan lambat, diiringi lolongan serigala dari kejauhan. Paginya, kau terbangun dengan badan pegal.",
			"on_enter": [{"type": "modify_stat", "stat": "STR", "value": -1}],
			"choices": [
				{
					"text": "Kembali ke gerbang.",
					"next": "gerbang_pagi"
				}
			]
		},
		"gerbang_pagi": {
			"location": "[b]Gerbang Kota Eldoria[/b]",
			"characters": [],
			"text": "Gerbang kini terbuka lebar. Pedagang dan petani berlalu lalang. Kau bisa masuk tanpa hambatan.",
			"choices": [
				{
					"text": "Melangkah masuk ke kota.",
					"next": "dalam_kota"
				}
			]
		},
		"dalam_kota": {
			"location": "[b]Alun-Alun Eldoria[/b]",
			"characters": [],
			"text": "[b]Eldoria[/b] menyambutmu. Jalanan berbatu dipenuhi hiruk-pikuk aktivitas. Ini adalah awal dari petualanganmu.",
			"choices": [
				{
					"text": "Cari kedai minuman.",
					"next": "end"
				}
			]
		},
		"end": {
			"location": "[b]Kedai 'Kuda Liar'[/b]",
			"characters": [],
			"text": "Kau duduk di sudut kedai, merencanakan langkah selanjutnya. (DEMO SELESAI)",
			"choices": []
		}
	}
