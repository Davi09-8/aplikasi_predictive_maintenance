import 'package:flutter/material.dart';
import '../models/prediction_model.dart';
import '../services/prediction_service.dart';

class PredictionProvider extends ChangeNotifier {
  final PredictionService _predictionService = PredictionService();
  
  List<PredictionModel> _history = [];
  bool _isLoading = false;
  String? _errorMessage;
  PredictionModel? _currentPrediction;

  List<PredictionModel> get history => _history;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  PredictionModel? get currentPrediction => _currentPrediction;

  void _setLoading(bool val) {
    _isLoading = val;
    notifyListeners();
  }

  void _clearError() {
    _errorMessage = null;
  }

  Future<void> fetchHistory(String token) async {
    _setLoading(true);
    _clearError();
    try {
      _history = await _predictionService.getPredictionHistory(token);
      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _errorMessage = e.toString().replaceFirst('Exception: ', '');
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<PredictionModel?> runManualPrediction({
    required String token,
    required int machineId,
    required String type,
    required double airTemperature,
    required double processTemperature,
    required int rotationalSpeed,
    required double torque,
    required int toolWear,
  }) async {
    _setLoading(true);
    _clearError();
    try {
      final res = await _predictionService.predictManual(
        token: token,
        machineId: machineId,
        type: type,
        airTemperature: airTemperature,
        processTemperature: processTemperature,
        rotationalSpeed: rotationalSpeed,
        torque: torque,
        toolWear: toolWear,
      );
      _currentPrediction = res;
      _history.insert(0, res);
      _isLoading = false;
      notifyListeners();
      return res;
    } catch (e) {
      _errorMessage = e.toString().replaceFirst('Exception: ', '');
      _isLoading = false;
      notifyListeners();
      return null;
    }
  }

  Future<List<PredictionModel>?> runCsvPrediction({
    required String token,
    required List<int> fileBytes,
    required String fileName,
  }) async {
    _setLoading(true);
    _clearError();
    try {
      final resList = await _predictionService.uploadCsv(
        token: token,
        fileBytes: fileBytes,
        fileName: fileName,
      );
      if (resList.isNotEmpty) {
        _history.insertAll(0, resList);
      }
      _isLoading = false;
      notifyListeners();
      return resList;
    } catch (e) {
      _errorMessage = e.toString().replaceFirst('Exception: ', '');
      _isLoading = false;
      notifyListeners();
      return null;
    }
  }

  Future<PredictionModel?> fetchDetail(int id, String token) async {
    _setLoading(true);
    _clearError();
    try {
      final res = await _predictionService.getPredictionDetail(id, token);
      _isLoading = false;
      notifyListeners();
      return res;
    } catch (e) {
      _errorMessage = e.toString().replaceFirst('Exception: ', '');
      _isLoading = false;
      notifyListeners();
      return null;
    }
  }
}
