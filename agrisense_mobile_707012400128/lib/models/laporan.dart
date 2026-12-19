class Laporan {
  final int id;
  final int userId;
  final int sensorId;
  final String deskripsi;
  final String? fileUrl;
  final String? namaPetani;
  final String? namaSensor;
  final String? lokasiLahan;
  final String? namaFile;
  final String? createdAt;

  Laporan({
    required this.id,
    required this.userId,
    required this.sensorId,
    required this.deskripsi,
    this.fileUrl,
    this.namaPetani,
    this.namaSensor,
    this.lokasiLahan,
    this.namaFile,
    this.createdAt,
  });

  factory Laporan.fromJson(Map<String, dynamic> json) {
    final sensor = json['sensor'];
    final user = json['user'];
    return Laporan(
      id: int.tryParse('${json['id']}') ?? 0,
      userId: int.tryParse('${json['user_id']}') ?? 0,
      sensorId: int.tryParse('${json['sensor_id']}') ?? 0,
      deskripsi: '${json['deskripsi_laporan'] ?? json['deskripsi'] ?? ''}',
      fileUrl: json['file_url']?.toString() ?? json['file_bukti']?.toString(),
      namaPetani: user is Map
          ? user['name']?.toString()
          : json['nama_petani']?.toString(),
      namaSensor: sensor is Map
          ? sensor['nama_sensor']?.toString()
          : json['nama_sensor']?.toString(),
      lokasiLahan: sensor is Map
          ? sensor['lokasi_lahan']?.toString()
          : json['lokasi_lahan']?.toString(),
      namaFile: json['nama_file']?.toString(),
      createdAt: json['created_at']?.toString(),
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'user_id': userId,
    'sensor_id': sensorId,
    'deskripsi_laporan': deskripsi,
    'file_url': fileUrl,
    'nama_petani': namaPetani,
    'nama_sensor': namaSensor,
    'lokasi_lahan': lokasiLahan,
    'nama_file': namaFile,
    'created_at': createdAt,
  };
}
