from pathlib import Path

from docx import Document
from docx.enum.section import WD_SECTION
from docx.enum.table import WD_CELL_VERTICAL_ALIGNMENT, WD_TABLE_ALIGNMENT
from docx.enum.text import WD_ALIGN_PARAGRAPH
from docx.oxml import OxmlElement
from docx.oxml.ns import qn
from docx.shared import Inches, Pt, RGBColor
from PIL import Image


ROOT = Path(__file__).resolve().parents[1]
OUT = ROOT / "Laporan_Asesmen_Praktikum_2.3_Fadli_Sugiardi_API_10.21.36.39.docx"
ASSETS = ROOT / "assets" / "report"
SCREEN = ASSETS / "screenshots" / "login.png"
CROP = ASSETS / "screenshots" / "login_crop.png"
LOGO = ASSETS / "telkom_logo.png"

with Image.open(SCREEN) as image:
    image.crop((470, 270, 970, 720)).save(CROP)

doc = Document()
section = doc.sections[0]
section.page_width = Inches(8.27)
section.page_height = Inches(11.69)
section.top_margin = Inches(0.72)
section.bottom_margin = Inches(0.72)
section.left_margin = Inches(0.85)
section.right_margin = Inches(0.85)
section.header_distance = Inches(0.35)
section.footer_distance = Inches(0.35)

GREEN = "176D50"
GREEN2 = "35A875"
INK = "23312B"
MUTED = "66756D"
PALE = "EAF4EE"
RED = "D22630"
WHITE = "FFFFFF"
GOLD = "C98A20"

styles = doc.styles
styles["Normal"].font.name = "Aptos"
styles["Normal"]._element.rPr.rFonts.set(qn("w:eastAsia"), "Aptos")
styles["Normal"].font.size = Pt(10.2)
styles["Normal"].font.color.rgb = RGBColor.from_string(INK)
styles["Normal"].paragraph_format.space_after = Pt(5)
styles["Normal"].paragraph_format.line_spacing = 1.12

for name, size, color in [("Title", 29, GREEN), ("Heading 1", 17, GREEN), ("Heading 2", 12.5, GREEN)]:
    style = styles[name]
    style.font.name = "Aptos Display"
    style._element.rPr.rFonts.set(qn("w:eastAsia"), "Aptos Display")
    style.font.size = Pt(size)
    style.font.bold = True
    style.font.color.rgb = RGBColor.from_string(color)
    style.paragraph_format.space_before = Pt(12 if name != "Title" else 0)
    style.paragraph_format.space_after = Pt(5)


def shade(cell, fill):
    tc_pr = cell._tc.get_or_add_tcPr()
    shd = OxmlElement("w:shd")
    shd.set(qn("w:fill"), fill)
    tc_pr.append(shd)


def set_cell_text(cell, text, bold=False, color=INK, size=9.2):
    cell.text = ""
    p = cell.paragraphs[0]
    p.paragraph_format.space_after = Pt(1)
    r = p.add_run(text)
    r.bold = bold
    r.font.name = "Aptos"
    r.font.size = Pt(size)
    r.font.color.rgb = RGBColor.from_string(color)
    cell.vertical_alignment = WD_CELL_VERTICAL_ALIGNMENT.CENTER


def table(headers, rows, widths=None, font_size=9.0):
    t = doc.add_table(rows=1, cols=len(headers))
    t.alignment = WD_TABLE_ALIGNMENT.CENTER
    t.style = "Table Grid"
    for i, h in enumerate(headers):
        set_cell_text(t.rows[0].cells[i], h, True, WHITE, font_size)
        shade(t.rows[0].cells[i], GREEN)
    for row_i, row in enumerate(rows):
        cells = t.add_row().cells
        for i, value in enumerate(row):
            set_cell_text(cells[i], str(value), False, INK, font_size)
            if row_i % 2 == 1:
                shade(cells[i], "F4F8F5")
    if widths:
        for row in t.rows:
            for i, width in enumerate(widths):
                row.cells[i].width = Inches(width)
    doc.add_paragraph().paragraph_format.space_after = Pt(1)
    return t


def para(text="", bold_prefix=None, italic=False, align=None):
    p = doc.add_paragraph()
    if align is not None:
        p.alignment = align
    if bold_prefix and text.startswith(bold_prefix):
        p.add_run(bold_prefix).bold = True
        p.add_run(text[len(bold_prefix):])
    else:
        run = p.add_run(text)
        run.italic = italic
    return p


def bullet(text):
    p = doc.add_paragraph(style="List Bullet")
    p.paragraph_format.space_after = Pt(3)
    p.add_run(text)
    return p


def numbered(text):
    p = doc.add_paragraph(style="List Number")
    p.paragraph_format.space_after = Pt(3)
    p.add_run(text)
    return p


def heading(text, level=1):
    return doc.add_heading(text, level=level)


def code(text, caption=None):
    if caption:
        p = doc.add_paragraph()
        p.paragraph_format.space_before = Pt(2)
        p.paragraph_format.space_after = Pt(2)
        r = p.add_run(caption)
        r.bold = True
        r.font.size = Pt(8.8)
        r.font.color.rgb = RGBColor.from_string(MUTED)
    t = doc.add_table(rows=1, cols=1)
    t.alignment = WD_TABLE_ALIGNMENT.CENTER
    cell = t.cell(0, 0)
    shade(cell, "F1F5F2")
    cell.text = ""
    p = cell.paragraphs[0]
    p.paragraph_format.space_after = Pt(2)
    p.paragraph_format.space_before = Pt(2)
    p.paragraph_format.line_spacing = 1.0
    for i, line in enumerate(text.strip("\n").splitlines()):
        if i:
            p.add_run().add_break()
        r = p.add_run(line)
        r.font.name = "Consolas"
        r._element.rPr.rFonts.set(qn("w:eastAsia"), "Consolas")
        r.font.size = Pt(8)
        r.font.color.rgb = RGBColor.from_string("26352D")
    doc.add_paragraph().paragraph_format.space_after = Pt(1)


def callout(title, text, fill=PALE):
    t = doc.add_table(rows=1, cols=1)
    cell = t.cell(0, 0)
    shade(cell, fill)
    cell.text = ""
    p = cell.paragraphs[0]
    p.paragraph_format.space_after = Pt(2)
    r = p.add_run(title + "\n")
    r.bold = True
    r.font.color.rgb = RGBColor.from_string(GREEN)
    r2 = p.add_run(text)
    r2.font.size = Pt(9.2)
    doc.add_paragraph().paragraph_format.space_after = Pt(1)


def page_field(paragraph, instruction):
    run = paragraph.add_run()
    begin = OxmlElement("w:fldChar")
    begin.set(qn("w:fldCharType"), "begin")
    instr = OxmlElement("w:instrText")
    instr.set(qn("xml:space"), "preserve")
    instr.text = instruction
    separate = OxmlElement("w:fldChar")
    separate.set(qn("w:fldCharType"), "separate")
    text = OxmlElement("w:t")
    text.text = "1"
    end = OxmlElement("w:fldChar")
    end.set(qn("w:fldCharType"), "end")
    run._r.extend([begin, instr, separate, text, end])


# Running header/footer.
header = section.header.paragraphs[0]
header.alignment = WD_ALIGN_PARAGRAPH.RIGHT
r = header.add_run("PPBL  |  ASESMEN PRAKTIKUM 2.3  |  AGRISENSE MOBILE")
r.font.size = Pt(8)
r.font.bold = True
r.font.color.rgb = RGBColor.from_string(GREEN)
footer = section.footer.paragraphs[0]
footer.alignment = WD_ALIGN_PARAGRAPH.CENTER
r = footer.add_run("Fadli Sugiardi  •  707012400128     |     Halaman ")
r.font.size = Pt(8)
r.font.color.rgb = RGBColor.from_string(MUTED)
page_field(footer, "PAGE")
footer.add_run(" dari ")
page_field(footer, "NUMPAGES")

# Cover page.
p = doc.add_paragraph()
p.alignment = WD_ALIGN_PARAGRAPH.CENTER
p.paragraph_format.space_before = Pt(42)
p.add_run().add_picture(str(LOGO), width=Inches(1.45))
p = doc.add_paragraph()
p.alignment = WD_ALIGN_PARAGRAPH.CENTER
p.paragraph_format.space_before = Pt(12)
r = p.add_run("LAPORAN ASESMEN PRAKTIKUM 2.3")
r.bold = True
r.font.size = Pt(17)
r.font.color.rgb = RGBColor.from_string(RED)
p = doc.add_paragraph()
p.alignment = WD_ALIGN_PARAGRAPH.CENTER
p.paragraph_format.space_before = Pt(8)
r = p.add_run("PEMROGRAMAN PERANGKAT\nBERGERAK LANJUT")
r.bold = True
r.font.size = Pt(25)
r.font.color.rgb = RGBColor.from_string(GREEN)
p = doc.add_paragraph()
p.alignment = WD_ALIGN_PARAGRAPH.CENTER
r = p.add_run("APLIKASI AGRISENSE MOBILE")
r.bold = True
r.font.size = Pt(14)
r.font.color.rgb = RGBColor.from_string(INK)
para("Monitoring Sensor Pertanian Kabupaten Bandung", italic=True, align=WD_ALIGN_PARAGRAPH.CENTER)

p = doc.add_paragraph()
p.alignment = WD_ALIGN_PARAGRAPH.CENTER
p.paragraph_format.space_before = Pt(27)
r = p.add_run("Disusun oleh")
r.bold = True
r.font.color.rgb = RGBColor.from_string(MUTED)
cover_rows = [
    ("Nama", "Fadli Sugiardi"),
    ("NIM", "707012400128"),
    ("Kelas", "D4 SIKC 48-03"),
    ("Mata Kuliah", "Praktikum Pemrograman Perangkat Bergerak Lanjut"),
    ("Dosen Pengampu", "Mohammad As'ad Rosyadi"),
]
t = doc.add_table(rows=0, cols=2)
t.alignment = WD_TABLE_ALIGNMENT.CENTER
t.autofit = False
for label, value in cover_rows:
    c = t.add_row().cells
    c[0].width, c[1].width = Inches(1.7), Inches(4.25)
    set_cell_text(c[0], label, True, GREEN, 9.5)
    set_cell_text(c[1], value, False, INK, 9.5)
    shade(c[0], PALE)
p = doc.add_paragraph()
p.alignment = WD_ALIGN_PARAGRAPH.CENTER
p.paragraph_format.space_before = Pt(27)
for line in ["PROGRAM STUDI D4 SISTEM INFORMASI KOTA CERDAS", "FAKULTAS ILMU TERAPAN", "UNIVERSITAS TELKOM", "2026"]:
    r = p.add_run(line + "\n")
    r.bold = line.startswith("PROGRAM") or line == "UNIVERSITAS TELKOM"
    r.font.size = Pt(10.5 if line != "2026" else 12)
    r.font.color.rgb = RGBColor.from_string(GREEN if line == "UNIVERSITAS TELKOM" else INK)

doc.add_page_break()

# 1. Objectives
heading("1. Tujuan Praktikum")
para("Praktikum ini berfokus pada pembuatan aplikasi lapangan yang membantu pengguna memantau sensor pertanian dan melaporkan masalah meskipun koneksi jaringan tidak selalu tersedia. Tujuan yang ingin dicapai adalah:")
for item in [
    "Menyusun aplikasi Flutter modular yang mengonsumsi REST API AgriSense dan mengubah respons JSON menjadi model data yang dapat dipakai antarmuka.",
    "Menerapkan Cubit agar alur autentikasi, data sensor, laporan, status koneksi, dan tema dikelola terpusat dan terpisah dari widget.",
    "Mempertahankan sesi login, pengaturan, serta salinan data sensor dan laporan di perangkat agar aplikasi dapat dibuka kembali dan menampilkan data tersimpan saat jaringan terputus.",
    "Menyediakan fungsi sensor dan laporan dengan hak akses admin/petani, termasuk pemilihan file bukti untuk laporan kondisi sensor.",
    "Membuat antarmuka Material 3 yang konsisten, mudah dipahami, dan mendukung mode terang maupun gelap.",
    "Mengintegrasikan penanganan kesalahan API, batas waktu request, sinkronisasi setelah koneksi pulih, dan menghasilkan APK release.",
]:
    bullet(item)

# 2. Tools
heading("2. Alat dan Bahan")
heading("2.1 Perangkat Keras", 2)
table(["Perangkat", "Keterangan"], [
    ("Komputer/laptop", "Windows 11 x64; rincian prosesor, RAM, dan kapasitas penyimpanan mengikuti perangkat yang dipakai saat demonstrasi."),
    ("Perangkat Android", "HP atau emulator Android untuk pengujian API dan demonstrasi asesmen; perangkat belum terhubung saat penyusunan dokumen ini."),
    ("Jaringan", "Wi-Fi lokal yang sama dengan laptop server dosen saat pengujian endpoint."),
], [1.65, 4.95])
heading("2.2 Perangkat Lunak dan Paket", 2)
table(["Perangkat/Paket", "Versi atau fungsi"], [
    ("Flutter SDK", "3.47.4 stable"),
    ("Dart SDK", "3.13.3 stable"),
    ("Visual Studio Code / editor", "Versi menyesuaikan perangkat pengembangan; lengkapi jika diminta."),
    ("Android Studio dan Android SDK", "Digunakan untuk toolchain Android; versi IDE tidak tercatat pada lingkungan penyusunan."),
    ("flutter_bloc", "9.1.2 — Cubit dan state management."),
    ("http", "1.6.0 — request REST dan multipart."),
    ("shared_preferences", "2.5.6 — sesi, tema, waktu sinkronisasi, dan cache JSON."),
    ("connectivity_plus", "6.1.5 — pemantauan perubahan konektivitas."),
    ("file_picker", "8.3.7 — pemilihan bukti JPG/PNG/PDF."),
    ("url_launcher", "6.3.3 — membuka URL bukti laporan."),
    ("REST API AgriSense", "Laravel + Sanctum; http://10.21.36.39:8000/api."),
    ("Git", "Version control; tautan GitHub proyek ini belum tersedia dan harus ditambahkan setelah push."),
], [2.1, 4.5], font_size=8.6)
callout("Catatan versi", "Versi Flutter, Dart, dan package di atas diambil dari lingkungan serta pubspec.lock ketika APK dibuat. Lengkapi versi Android Studio/editor dan detail perangkat keras dari perangkat yang benar-benar digunakan.")

# 3. Steps
heading("3. Langkah-Langkah Praktikum")
heading("3.1 Inisialisasi proyek dan konfigurasi API", 2)
para("Proyek agrisense_mobile_707012400128 menggunakan susunan config/, models/, services/, cubits/, pages/, dan widgets/. Alamat server dipusatkan di api_config.dart agar IP server ujian dapat diganti tanpa mengubah request pada halaman. Alamat API yang dipakai adalah http://10.21.36.39:8000/api dan dapat ditimpa melalui dart-define.")
code("class ApiConfig {\n  static const String baseUrl = String.fromEnvironment(\n    'AGRI_API_URL',\n    defaultValue: 'http://10.21.36.39:8000/api',\n  );\n}", "Cuplikan 1. lib/config/api_config.dart")
para("Manifest Android menambahkan INTERNET dan ACCESS_NETWORK_STATE, serta usesCleartextTraffic untuk HTTP lokal. Perintah yang digunakan ketika alamat server ujian tersedia:")
code("flutter run --dart-define=AGRI_API_URL=http://10.21.36.39:8000/api", "Cuplikan 2. Menjalankan aplikasi dengan IP server asesmen")

heading("3.2 Model data dan penyimpanan lokal", 2)
para("Model User, Sensor, dan Laporan memiliki factory fromJson() dan toJson(). Sensor menyimpan id, nama, jenis, lokasi, deskripsi, ambang batas, dan waktu pembuatan. Laporan menyimpan user_id, sensor_id, deskripsi, nama/URL file, relasi ringkas sensor dan user, serta waktu dibuat. Cache memakai SharedPreferences sebagai JSON karena dataset lokal yang dibutuhkan berupa snapshot; saat init(), cache dipulihkan lebih dahulu sebelum request jaringan dijalankan.")
code("void _readCache() {\n  final savedSensors = _storage?.getJsonList('sensors');\n  final savedReports = _storage?.getJsonList('reports');\n  if (savedSensors != null) {\n    sensors..clear()..addAll(savedSensors.map(\n      (e) => Sensor.fromJson(Map<String, dynamic>.from(e as Map)),\n    ));\n  }\n  if (savedReports != null) {\n    reports..clear()..addAll(savedReports.map(\n      (e) => Laporan.fromJson(Map<String, dynamic>.from(e as Map)),\n    ));\n  }\n}", "Cuplikan 3. Pemulihan snapshot lokal — lib/cubits/app_cubit.dart")
para("Pilihan shared_preferences cukup untuk menyimpan token, profil, tema, cap waktu, dan serialisasi daftar. SQLite/Hive akan lebih sesuai bila volume dan relasi data lokal meningkat. Token saat ini disimpan pada preferensi lokal aplikasi; untuk aplikasi produksi, penyimpanan rahasia terenkripsi lebih disarankan.")

heading("3.3 ApiService dan penanganan kesalahan", 2)
para("ApiService menjadi satu-satunya lapisan yang menjalankan HTTP. Request memakai Accept: application/json, dan request bertoken menambahkan Authorization: Bearer. Respons non-2xx diubah menjadi ApiException dengan status dan pesan dari server. Request GET, POST, PATCH, DELETE, dan multipart dibatasi timeout 10 detik.")
code("static const Duration timeout = Duration(seconds: 10);\n\nMap<String, String> _headers(String token) => {\n  'Accept': 'application/json',\n  if (token.isNotEmpty) 'Authorization': 'Bearer $token',\n};\n\nFuture<dynamic> get(String path, {String token = ''}) async => _decode(\n  await http.get(_uri(path), headers: _headers(token)).timeout(timeout),\n);", "Cuplikan 4. Header dan timeout — lib/services/api_service.dart")
para("ApiException mempertahankan kode status, termasuk 401, 403, 404, 409, dan 422. Pesan dari API diteruskan ke SnackBar; jika koneksi/server gagal, data cache dipertahankan dan antarmuka menyediakan aksi Coba Lagi.")

heading("3.4 State management, login, registrasi, dan pemulihan sesi", 2)
para("Cubit dipilih mengikuti opsi tugas dan untuk menjaga perubahan state global tetap eksplisit. AppCubit menjadi pemilik sesi, data/cache sensor dan laporan, status koneksi, tema, serta pemanggilan ApiService. Saat aplikasi dimulai, token, profil, tema dan cache dibaca dari SharedPreferences; token yang masih ada divalidasi ke /api/me saat jaringan dapat dijangkau. Bila server mengembalikan 401, sesi lokal dibersihkan.")
code("runApp(\n  BlocProvider(\n    create: (_) => AppCubit()..init(),\n    child: const AgriSenseApp(),\n  ),\n);", "Cuplikan 5. Penyediaan Cubit pada akar aplikasi — lib/main.dart")
para("Form login dan registrasi mengirim data ke POST /api/login serta POST /api/register. Login menyimpan token dan data User; registrasi meminta nama, email, password, dan konfirmasi. Logout memanggil endpoint jika jaringan tersedia, kemudian menghapus token, profil, serta cache laporan lokal.")

heading("3.5 Sensor: daftar, detail, dan CRUD", 2)
para("Daftar sensor berbentuk kartu dan menampilkan nama, jenis, lokasi, serta ambang batas. Pencarian lokal menyaring daftar yang sudah dimuat; pull-to-refresh mengambil kembali GET /api/sensor?search=. Ketika daftar dibuka, cache tampil lebih dahulu lalu respons server menggantikannya. Detail sensor dapat dimuat dari GET /api/sensor/{id}, dengan fallback ke snapshot lokal saat request gagal.")
para("Form admin memvalidasi nama, jenis, lokasi, dan ambang batas numerik opsional. Admin memperoleh aksi tambah, ubah, dan hapus dengan konfirmasi; aksi tersebut disembunyikan dari petani. Endpoint masing-masing adalah POST /api/sensor, PATCH /api/sensor/{id}, dan DELETE /api/sensor/{id}. Hak akses tetap harus diverifikasi server-side.")

heading("3.6 Laporan kondisi sensor dan bukti", 2)
para("Petani memilih sensor, mengisi deskripsi, dan memilih file JPG, PNG, atau PDF. Ukuran maksimal 2 MB dicek sebelum unggah. ApiService membentuk MultipartRequest dengan file_bukti; pengubahan laporan memakai POST /api/laporan/{id} dengan _method=PATCH. Daftar laporan mengikuti pengguna yang login; admin melihat nama petani dan sensor. Aksi lihat bukti membuka file_url menggunakan url_launcher.")
code("final request = http.MultipartRequest('POST', _uri(path))\n  ..headers.addAll(_headers(token))\n  ..fields.addAll(fields);\nrequest.files.add(\n  http.MultipartFile.fromBytes(\n    'file_bukti', file.bytes!, filename: file.name,\n  ),\n);", "Cuplikan 6. Pengiriman lampiran multipart — lib/services/api_service.dart")
para("Tambah, ubah, dan hapus laporan ditolak ketika konektivitas menunjukkan offline dengan pesan Perubahan hanya dapat dilakukan saat online. Jika layanan menolak hak akses, kode dan pesan respons ditampilkan sehingga penolakan 403 dari API dapat dibuktikan saat pengujian.")

heading("3.7 Navigasi, status koneksi, sinkronisasi, dan tema", 2)
para("Kerangka utama memakai NavigationBar untuk Dashboard, Sensor, Laporan, dan Profil. Dashboard menampilkan ringkasan yang berbeda berdasarkan role. Banner koneksi memberi status dan waktu sinkronisasi terakhir. AppCubit mendengarkan onConnectivityChanged; transisi kembali online memanggil refresh. Respons daftar dari server menggantikan snapshot lokal, sehingga data yang sudah dihapus server tidak tertinggal pada cache setelah sinkronisasi sukses. Tema terang/gelap disimpan sebagai preferensi dan dipakai kembali pada pembukaan berikutnya.")

heading("3.8 Build APK", 2)
para("Dependency berhasil diunduh pada tahap persiapan online. Build release dilakukan dengan perintah berikut dan menghasilkan APK berukuran sekitar 50,4 MB pada lingkungan penyusunan laporan ini.")
code("flutter build apk --release\n\nOutput: build/app/outputs/flutter-apk/app-release.apk", "Cuplikan 7. Build APK release")

# 4. Results and screenshots
heading("4. Hasil dan Dokumentasi Program")
para("Build APK release berhasil. Web build lokal juga berhasil dan dipakai untuk mengambil tangkapan antarmuka login berikut. Gambar ini hanya menunjukkan tampilan UI aktual dari build lokal; gambar ini bukan bukti autentikasi terhadap server asesmen. Pengujian endpoint serta tangkapan layar status API harus dilakukan pada jaringan dosen.")
p = doc.add_paragraph()
p.alignment = WD_ALIGN_PARAGRAPH.CENTER
p.add_run().add_picture(str(CROP), width=Inches(4.7))
p = doc.add_paragraph()
p.alignment = WD_ALIGN_PARAGRAPH.CENTER
r = p.add_run("Gambar 1. Halaman login AgriSense — tangkapan UI dari build web lokal.")
r.italic = True
r.font.size = Pt(8.5)
r.font.color.rgb = RGBColor.from_string(MUTED)

heading("4.1 Matriks pengujian dan dokumentasi", 2)
table(["Skenario sesuai asesmen", "Status bukti saat laporan dibuat"], [
    ("Build APK release", "Berhasil dibuat; APK tersedia pada folder build."),
    ("Tampilan halaman login", "Tersedia sebagai Gambar 1; belum menguji kredensial server."),
    ("Registrasi/login sukses dan error 401, 409, 422", "Belum diuji terhadap server asesmen; lampirkan screenshot aktual."),
    ("CRUD sensor admin dan pembatasan role petani", "Implementasi tersedia; perlu akun admin/petani dan server dosen untuk bukti."),
    ("Upload bukti sukses, ukuran >2 MB, format salah", "Validasi ukuran dan ekstensi tersedia; unggah sukses perlu diuji ke API."),
    ("403 saat mengubah laporan milik pihak lain", "Perlu uji otorisasi API dan screenshot respons server."),
    ("Server mati, cache offline, sinkronisasi, sesi setelah restart", "Implementasi offline tersedia; perlu pengujian perangkat dan jaringan lokal."),
    ("Mode terang dan gelap", "Kontrol tema serta penyimpanan tersedia; tambahkan screenshot dari perangkat."),
], [3.15, 3.45], font_size=8.1)
callout("Penting untuk finalisasi", "Jangan mengisi matriks dengan status berhasil tanpa menjalankan skenario pada server asesmen. Tempelkan tangkapan layar bernomor untuk setiap skenario di atas dan isi tanggal/perangkat yang digunakan.", "FFF4DF")

heading("4.2 Slot dokumentasi pengujian langsung", 2)
for caption in [
    "Gambar 2. Login gagal (401) dan validasi login.",
    "Gambar 3. Registrasi gagal 409 (email sudah terdaftar) dan 422 (validasi).",
    "Gambar 4. Dashboard admin/petani serta CRUD sensor.",
    "Gambar 5. Upload bukti berhasil; file terlalu besar; format tidak didukung.",
    "Gambar 6. Respons 403 saat akses laporan yang bukan milik pengguna.",
    "Gambar 7. Server tidak tersedia dan aksi Coba Lagi.",
    "Gambar 8. Mode offline dengan cache dan sinkronisasi setelah online kembali.",
    "Gambar 9. Sesi tetap aktif setelah aplikasi/perangkat dimulai ulang.",
    "Gambar 10. Perbandingan mode terang dan mode gelap.",
]:
    p = doc.add_paragraph()
    p.paragraph_format.space_before = Pt(4)
    p.paragraph_format.space_after = Pt(2)
    r = p.add_run(caption)
    r.bold = True
    r.font.size = Pt(9)
    t = doc.add_table(rows=1, cols=1)
    t.rows[0].height = Inches(0.9)
    shade(t.cell(0, 0), "F4F6F5")
    set_cell_text(t.cell(0, 0), "[Tempel tangkapan layar aktual dan tambahkan keterangan singkat hasil uji.]", False, MUTED, 8.3)

# 5. Analysis
doc.add_page_break()
heading("5. Analisis dan Pembahasan")
heading("5.1 Pertimbangan penyimpanan lokal", 2)
para("shared_preferences digunakan karena kebutuhan lokal utama adalah satu sesi pengguna, satu preferensi tema, cap waktu sinkronisasi, dan snapshot JSON daftar sensor/laporan. Implementasinya sederhana dan dapat digunakan di Android maupun Web, sesuai batasan platform pada asesmen. Kekurangannya, shared_preferences tidak menyediakan relasi/query seperti SQLite dan bukan penyimpanan rahasia terenkripsi. Untuk volume data besar atau kebutuhan pencarian lokal kompleks, SQLite/Hive dan penyimpanan token yang aman perlu dipertimbangkan.")
heading("5.2 Pemilihan Cubit", 2)
para("AppCubit menjadi jalur state bersama dari widget menuju ApiService. Widget tidak memanggil http secara langsung. Pemisahan ini membuat pemulihan cache, login, CRUD, refresh, koneksi, dan tema berada di satu unit logika. Perubahan state dipublikasikan melalui emit sehingga root UI merender ulang ketika state aplikasi berubah. Status sementara yang hanya berlaku pada satu dialog/tab, seperti indeks navigasi dan isi kolom, tetap menggunakan state lokal widget.")
heading("5.3 Sesi persisten dan hak akses", 2)
para("Token dan profil disimpan setelah login sukses. Saat cold start, aplikasi memulihkan profil dan snapshot tanpa bergantung pada koneksi; ketika jaringan tersedia, /api/me memvalidasi token. Respons 401 menghapus sesi, sedangkan logout membersihkan data laporan lokal. Peran admin/petani menentukan aksi yang ditampilkan di UI, tetapi server tetap menjadi otoritas akhir. Karena itu, uji akun silang diperlukan untuk membuktikan status 403 dan 401 secara nyata.")
heading("5.4 Offline-first dan sinkronisasi", 2)
para("Cache dibaca di awal agar sensor dan laporan yang pernah dimuat masih terlihat saat offline. Jika koneksi kembali, Cubit meminta daftar server dan mengganti snapshot dengan hasil terbaru. Pull-to-refresh menjalankan alur yang sama. Mutasi laporan ditolak ketika perangkat menyatakan offline, sehingga tidak ada antrean perubahan lokal yang berisiko konflik. Konektivitas Wi-Fi hanya menandakan jaringan tersedia; apabila Wi-Fi tersambung tetapi server tidak terjangkau, request tetap dapat timeout dan pesan Coba Lagi digunakan.")
heading("5.5 Status HTTP, timeout, dan kendala pengujian", 2)
para("ApiService memberi timeout 10 detik dan mengubah respons non-2xx menjadi ApiException yang memuat status dan pesan JSON. Form meneruskan pesan yang ramah pengguna ke SnackBar, sementara kegagalan request pada refresh mempertahankan cache serta menampilkan pemberitahuan server dan tombol coba lagi. Alamat API 10.21.36.39:8000 sudah dikonfigurasi, tetapi saat penyusunan ini GET /api/sensor dari lingkungan kerja juga mengalami timeout. Ini menunjukkan server/jaringan tidak terjangkau dari lingkungan tersebut; pengujian langsung API, upload, otorisasi, restart, serta screenshot hasil belum dapat dinyatakan lulus. Pastikan laptop server dan perangkat ujian berada di jaringan yang sama, server mendengarkan pada 0.0.0.0 port 8000, dan firewall mengizinkan koneksi.")
heading("5.6 Evaluasi build", 2)
para("APK release berhasil dibangun melalui Flutter/Gradle. Build web lokal juga berhasil untuk dokumentasi tampilan login. Flutter analyze berjalan dan melaporkan saran kategori info terkait gaya kode; tidak terdapat laporan error kompilasi pada analisis tersebut. APK dapat ditemukan di build/app/outputs/flutter-apk/app-release.apk.")

# 6. Conclusion
heading("6. Kesimpulan")
para("Aplikasi AgriSense Mobile telah disusun dengan Flutter dan Cubit untuk memisahkan antarmuka dari alur data. Implementasi memuat autentikasi dan sesi lokal, model sensor/laporan, pemanggilan REST API terpusat, pembatasan aksi berdasarkan peran, unggah file bukti, cache offline-first, sinkronisasi, serta tema tersimpan. Build APK release berhasil dibuat dan tampilan login telah didokumentasikan dari build web lokal. Tujuan penerapan arsitektur dan fitur inti telah dituangkan dalam kode; validasi akhir terhadap akun dan API asesmen tetap perlu dilakukan pada jaringan yang disediakan dosen agar seluruh bukti fungsional dapat dilengkapi.")

# 7. Repository link
heading("7. Lampiran: Link Repositori GitHub")
para("Repositori GitHub untuk proyek AgriSense ini belum disediakan pada saat laporan disusun. Setelah kode diunggah, ganti placeholder di bawah dengan tautan repository yang dapat diakses dosen:")
callout("Tautan repository", "[MASUKKAN LINK GITHUB PROYEK AGRISENSE MOBILE SETELAH PUSH]", "FFF4DF")
para("Folder APK release: agrisense_mobile_707012400128/build/app/outputs/flutter-apk/app-release.apk")

doc.core_properties.title = "Laporan Asesmen Praktikum 2.3 — AgriSense Mobile"
doc.core_properties.subject = "Praktikum Pemrograman Perangkat Bergerak Lanjut"
doc.core_properties.author = "Fadli Sugiardi — 707012400128"
doc.core_properties.keywords = "Flutter, Cubit, AgriSense, PPBL"
doc.save(OUT)
print(OUT)
