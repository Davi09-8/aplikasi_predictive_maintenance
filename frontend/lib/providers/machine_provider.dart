import 'package:flutter/material.dart';
import '../models/machine_model.dart';
import '../services/machine_service.dart';

class MachineProvider extends ChangeNotifier {
  final MachineService _machineService = MachineService();
  
  List<MachineModel> _machines = [];
  bool _isLoading = false;
  String? _errorMessage;

  List<MachineModel> get machines => _machines;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  void _setLoading(bool val) {
    _isLoading = val;
    notifyListeners();
  }

  void _clearError() {
    _errorMessage = null;
  }

  Future<void> fetchMachines(String token) async {
    _setLoading(true);
    _clearError();
    try {
      _machines = await _machineService.getMachines(token);
      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _errorMessage = e.toString().replaceFirst('Exception: ', '');
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> addMachine({
    required String token,
    required String productId,
    required String type,
    required String namaMesin,
    required String lokasiLini,
  }) async {
    _setLoading(true);
    _clearError();
    try {
      final newMachine = await _machineService.createMachine(
        token,
        productId,
        type,
        namaMesin,
        lokasiLini,
      );
      _machines.insert(0, newMachine);
      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _errorMessage = e.toString().replaceFirst('Exception: ', '');
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  Future<bool> editMachine({
    required int id,
    required String token,
    required String productId,
    required String type,
    required String namaMesin,
    required String lokasiLini,
  }) async {
    _setLoading(true);
    _clearError();
    try {
      final updatedMachine = await _machineService.updateMachine(
        id,
        token,
        productId,
        type,
        namaMesin,
        lokasiLini,
      );
      final index = _machines.indexWhere((m) => m.id == id);
      if (index != -1) {
        _machines[index] = updatedMachine;
      }
      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _errorMessage = e.toString().replaceFirst('Exception: ', '');
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  Future<bool> removeMachine(int id, String token) async {
    _setLoading(true);
    _clearError();
    try {
      await _machineService.deleteMachine(id, token);
      _machines.removeWhere((m) => m.id == id);
      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _errorMessage = e.toString().replaceFirst('Exception: ', '');
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }
}
