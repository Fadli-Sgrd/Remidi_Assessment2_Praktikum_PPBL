class Sensor {
  final int id;
  final String namaSensor;
  final String jenisSensor;
  final String lokasiLahan;
  final String? deskripsi;
  final int? ambangBatas;
  final String? createdAt;

  const Sensor({
    required this.id,
    required this.namaSensor,
    required this.jenisSensor,
    required this.lokasiLahan,
    this.deskripsi,
    this.ambangBatas,
    this.createdAt,
  });

  factory Sensor.fromJson(Map<String, dynamic> json) => Sensor(
    id: int.tryParse('${json['id']}') ?? 0,
    namaSensor: '${json['nama_sensor'] ?? ''}',
    jenisSensor: '${json['jenis_sensor'] ?? ''}',
    lokasiLahan: '${json['lokasi_lahan'] ?? ''}',
    deskripsi: json['deskripsi']?.toString(),
    ambangBatas: int.tryParse('${json['ambang_batas']}'),
    createdAt: json['created_at']?.toString(),
  );

  Map<String, dynamic> toJson() => {
    'id': id,
    'nama_sensor': namaSensor,
    'jenis_sensor': jenisSensor,
    'lokasi_lahan': lokasiLahan,
    'deskripsi': deskripsi,
    'ambang_batas': ambangBatas,
    'created_at': createdAt,
  };
}
