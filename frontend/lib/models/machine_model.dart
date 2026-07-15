class MachineModel {
  final int id;
  final String productId;
  final String type;
  final String namaMesin;
  final String lokasiLini;
  final DateTime createdAt;
  final DateTime updatedAt;

  MachineModel({
    required this.id,
    required this.productId,
    required this.type,
    required this.namaMesin,
    required this.lokasiLini,
    required this.createdAt,
    required this.updatedAt,
  });

  factory MachineModel.fromJson(Map<String, dynamic> json) {
    return MachineModel(
      id: json['id'],
      productId: json['product_id'],
      type: json['type'],
      namaMesin: json['nama_mesin'],
      lokasiLini: json['lokasi_lini'],
      createdAt: DateTime.parse(json['created_at']),
      updatedAt: DateTime.parse(json['updated_at']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'product_id': productId,
      'type': type,
      'nama_mesin': namaMesin,
      'lokasi_lini': lokasiLini,
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt.toIso8601String(),
    };
  }
}
