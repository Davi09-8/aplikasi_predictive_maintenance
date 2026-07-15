class PredictionModel {
  final int id;
  final int userId;
  final String? userName;
  final int machineId;
  final String? machineName;
  final String type;
  final double airTemperature;
  final double processTemperature;
  final int rotationalSpeed;
  final double torque;
  final int toolWear;
  final String predictionResult;
  final String failureType;
  final double probability;
  final String recommendation;
  final DateTime createdAt;

  PredictionModel({
    required this.id,
    required this.userId,
    this.userName,
    required this.machineId,
    this.machineName,
    required this.type,
    required this.airTemperature,
    required this.processTemperature,
    required this.rotationalSpeed,
    required this.torque,
    required this.toolWear,
    required this.predictionResult,
    required this.failureType,
    required this.probability,
    required this.recommendation,
    required this.createdAt,
  });

  factory PredictionModel.fromJson(Map<String, dynamic> json) {
    return PredictionModel(
      id: json['id'],
      userId: json['user_id'],
      userName: json['user_name'],
      machineId: json['machine_id'],
      machineName: json['machine_name'],
      type: json['type'],
      airTemperature: (json['air_temperature'] as num).toDouble(),
      processTemperature: (json['process_temperature'] as num).toDouble(),
      rotationalSpeed: json['rotational_speed'] as int,
      torque: (json['torque'] as num).toDouble(),
      toolWear: json['tool_wear'] as int,
      predictionResult: json['prediction_result'],
      failureType: json['failure_type'],
      probability: (json['probability'] as num).toDouble(),
      recommendation: json['recommendation'],
      createdAt: DateTime.parse(json['created_at']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'user_id': userId,
      'user_name': userName,
      'machine_id': machineId,
      'machine_name': machineName,
      'type': type,
      'air_temperature': airTemperature,
      'process_temperature': processTemperature,
      'rotational_speed': rotationalSpeed,
      'torque': torque,
      'tool_wear': toolWear,
      'prediction_result': predictionResult,
      'failure_type': failureType,
      'probability': probability,
      'recommendation': recommendation,
      'created_at': createdAt.toIso8601String(),
    };
  }
}
