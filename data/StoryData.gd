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
			"text": "[b]Eldoria[/b] menyambutmu. Jalanan berbatu dipenuhi hiruk-pikuk aktivitas. Bau roti panggang bercampur dengan aroma amis pasar ikan. Di tengah alun-alun, sebuah papan pengumuman besar dipenuhi dengan kertas-kertas yang mulai menguning.\n\nKe mana kau akan melangkah?",
			"choices": [
				{
					"text": "Membaca papan pengumuman untuk mencari informasi.",
					"effects": [{"type": "modify_stat", "stat": "INT", "value": 1}],
					"next": "papan_pengumuman"
				},
				{
					"text": "Membantu seorang pedagang mengangkat peti berat.",
					"effects": [{"type": "modify_stat", "stat": "STR", "value": 1}],
					"next": "bantu_pedagang"
				},
				{
					"text": "Bergegas menuju kedai 'Kuda Liar'.",
					"next": "kedai_kuda_liar"
				}
			]
		},
		"papan_pengumuman": {
			"location": "[b]Alun-Alun Eldoria[/b]",
			"characters": [],
			"text": "Kau mempelajari peta kota dan beberapa pengumuman buronan. Kau menyadari bahwa kota ini sedang dalam keadaan siaga karena laporan tentang 'Bayangan' yang terlihat di pinggiran hutan. Pengetahuan ini membuatmu merasa lebih waspada.\n\n[i](Kecerdasanmu bertambah!)[/i]",
			"choices": [
				{
					"text": "Lanjutkan perjalanan ke kedai.",
					"next": "kedai_kuda_liar"
				}
			]
		},
		"bantu_pedagang": {
			"location": "[b]Pasar Eldoria[/b]",
			"characters": ["pedagang"],
			"text": "Kau membantu seorang pedagang tua mengangkat peti-peti kayu berisi rempah-rempah. Tubuhmu terasa panas, tapi otot-ototmu terasa lebih kuat. Sebagai imbalan, sang pedagang memberikan sebuah [b]Roti Kering[/b].\n\n[i](Kekuatanmu bertambah!)[/i]",
			"on_enter": [{"type": "add_item", "item": "Roti Kering"}],
			"choices": [
				{
					"text": "Ucapkan terima kasih dan cari kedai.",
					"next": "kedai_kuda_liar"
				}
			]
		},
		"kedai_kuda_liar": {
			"location": "[b]Kedai 'Kuda Liar'[/b]",
			"characters": ["pelayan"],
			"text": "Suasana di dalam kedai sangat bising. Asap tembakau memenuhi ruangan. Seorang pelayan wanita menghampirimu dengan nampan berisi gelas-gelas besar.\n\n\"Mau pesan apa, pengelana? Atau kau mencari seseorang?\"",
			"choices": [
				{
					"text": "[Tantangan] Tanyakan tentang 'Bayangan' dengan nada mengancam.",
					"conditions": [{"type": "stat_min", "stat": "STR", "value": 11}],
					"next": "tanya_bayangan_keras"
				},
				{
					"text": "[Diplomasi] Pesan minum dan tanya dengan ramah.",
					"conditions": [{"type": "stat_min", "stat": "CHA", "value": 12}],
					"next": "tanya_bayangan_ramah"
				},
				{
					"text": "Hanya memesan minuman.",
					"next": "pesan_minum"
				}
			]
		},
		"tanya_bayangan_keras": {
			"location": "[b]Kedai 'Kuda Liar'[/b]",
			"characters": ["pelayan"],
			"text": "Pelayan itu tampak terintimidasi oleh postur tubuhmu. Ia merendahkan suaranya.\n\n\"Jangan keras-keras! Jika kau memang sekuat itu, temui [b]Bram[/b] di pelabuhan. Dia butuh orang nekat.\"",
			"on_enter": [{"type": "set_flag", "flag": "tahu_bram", "value": true}],
			"choices": [
				{
					"text": "Angguk dan duduk di sudut.",
					"next": "end"
				}
			]
		},
		"tanya_bayangan_ramah": {
			"location": "[b]Kedai 'Kuda Liar'[/b]",
			"characters": ["pelayan"],
			"text": "Pelayan itu tersenyum mendengar keramahanmu. Ia membisikkan sesuatu sambil meletakkan minumanmu.\n\n\"Hati-hati, pengelana. Banyak telinga di sini. Jika kau ingin jawaban, pergilah ke [b]Perpustakaan Tua[/b] besok pagi.\"",
			"on_enter": [{"type": "set_flag", "flag": "tahu_perpustakaan", "value": true}],
			"choices": [
				{
					"text": "Terima kasih dan nikmati minumanmu.",
					"next": "end"
				}
			]
		},
		"pesan_minum": {
			"location": "[b]Kedai 'Kuda Liar'[/b]",
			"characters": ["pelayan"],
			"text": "Kau menikmati minuman dinginmu dalam diam, mengamati orang-orang di sekitarmu. Tidak ada informasi berharga malam ini.",
			"choices": [
				{
					"text": "Istirahat sejenak.",
					"next": "end"
				}
			]
		},
		"end": {
			"location": "[b]Kedai 'Kuda Liar'[/b]",
			"characters": [],
			"text": "Malam semakin larut. Kau merasa petualangan yang sesungguhnya baru saja akan dimulai.\n\nApa langkah pertamamu di kota ini?",
			"choices": [
				{
					"text": "Mencari Bram di pelabuhan.",
					"conditions": [{"type": "flag_equals", "flag": "tahu_bram", "value": true}],
					"next": "ch1_ending_bram"
				},
				{
					"text": "Menunggu pagi untuk ke Perpustakaan.",
					"conditions": [{"type": "flag_equals", "flag": "tahu_perpustakaan", "value": true}],
					"next": "ch1_ending_perpustakaan"
				},
				{
					"text": "Tidur di kedai saja.",
					"next": "ch1_ending_tidur"
				}
			]
		},
		"ch1_ending_bram": {
			"location": "[b]Pelabuhan Eldoria[/b]",
			"text": "Angin laut yang dingin menyambutmu. Di kejauhan, kau melihat sosok besar sedang memindahkan peti. Itu pasti Bram. Kau telah memilih jalan kekerasan dan keberanian.\n\n[b](CHAPTER 1 SELESAI: TUGAS PERTAMA)[/b]",
			"on_enter": [{"type": "complete_chapter", "name": "Chapter 1: Tugas Pertama"}],
			"choices": []
		},
		"ch1_ending_perpustakaan": {
			"location": "[b]Kedai 'Kuda Liar'[/b]",
			"text": "Kau memutuskan untuk beristirahat dan mencari ilmu di perpustakaan besok pagi. Pengetahuan adalah senjata terkuatmu.\n\n[b](CHAPTER 1 SELESAI: AWAL MULA)[/b]",
			"on_enter": [{"type": "complete_chapter", "name": "Chapter 1: Awal Mula"}],
			"choices": []
		},
		"ch1_ending_tidur": {
			"location": "[b]Kamar Kedai[/b]",
			"text": "Kau terlalu lelah untuk berpikir. Kau menyewa kamar dan langsung tertidur lelap, tanpa tahu bahwa dunia di luar sana sedang berubah.\n\n[b](CHAPTER 1 SELESAI: KESALAHAN FATAL)[/b]",
			"on_enter": [{"type": "complete_chapter", "name": "Chapter 1: Kesalahan Fatal"}],
			"choices": []
		}
	}
