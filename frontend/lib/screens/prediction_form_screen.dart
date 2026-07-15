import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../providers/auth_provider.dart';
import '../providers/machine_provider.dart';
import '../providers/prediction_provider.dart';
import '../widgets/custom_button.dart';
import '../widgets/custom_textfield.dart';
import 'prediction_result_screen.dart';

class PredictionFormScreen extends StatefulWidget {
  const PredictionFormScreen({Key? key}) : super(key: key);

  @override
  _PredictionFormScreenState createState() => _PredictionFormScreenState();
}

class _PredictionFormScreenState extends State<PredictionFormScreen> {
  final _formKey = GlobalKey<FormState>();
  
  final _airTempController = TextEditingController();
  final _processTempController = TextEditingController();
  final _rotationalSpeedController = TextEditingController();
  final _torqueController = TextEditingController();
  final _toolWearController = TextEditingController();

  int? _selectedMachineId;
  String _selectedType = 'M';

  @override
  void initState() {
    super.initState();
    _fetchMachines();
  }

  @override
  void dispose() {
    _airTempController.dispose();
    _processTempController.dispose();
    _rotationalSpeedController.dispose();
    _torqueController.dispose();
    _toolWearController.dispose();
    super.dispose();
  }

  void _fetchMachines() {
    final token = Provider.of<AuthProvider>(context, listen: false).token;
    if (token != null) {
      Provider.of<MachineProvider>(context, listen: false).fetchMachines(token);
    }
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    if (_selectedMachineId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Silakan pilih mesin terlebih dahulu')),
      );
      return;
    }

    final auth = Provider.of<AuthProvider>(context, listen: false);
    final predProv = Provider.of<PredictionProvider>(context, listen: false);

    final res = await predProv.runManualPrediction(
      token: auth.token!,
      machineId: _selectedMachineId!,
      type: _selectedType,
      airTemperature: double.parse(_airTempController.text),
      processTemperature: double.parse(_processTempController.text),
      rotationalSpeed: int.parse(_rotationalSpeedController.text),
      torque: double.parse(_torqueController.text),
      toolWear: int.parse(_toolWearController.text),
    );

    if (res != null && mounted) {
      Navigator.of(context).push(
        MaterialPageRoute(
          builder: (_) => PredictionResultScreen(prediction: res),
        ),
      );
    } else if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(predProv.errorMessage ?? 'Gagal memproses prediksi'),
          backgroundColor: Colors.redAccent,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final machineProv = Provider.of<MachineProvider>(context);
    final predProv = Provider.of<PredictionProvider>(context);

    return Scaffold(
      appBar: AppBar(
        title: Text(
          'Input Telemetri Manual',
          style: GoogleFonts.outfit(fontWeight: FontWeight.bold),
        ),
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: Icon(Icons.arrow_back_ios_rounded, color: isDark ? Colors.white : Colors.black87),
          onPressed: () => Navigator.of(context).pop(),
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24.0),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  'Masukkan Data Sensor Mesin',
                  style: GoogleFonts.outfit(
                    fontSize: 20.0,
                    fontWeight: FontWeight.bold,
                    color: isDark ? Colors.white : Colors.black87,
                  ),
                ),
                const SizedBox(height: 6.0),
                Text(
                  'Gunakan parameter sensor langsung untuk menganalisis kondisi keausan mesin',
                  style: GoogleFonts.outfit(
                    fontSize: 13.0,
                    color: isDark ? Colors.white54 : Colors.black54,
                  ),
                ),
                const SizedBox(height: 24.0),

                // Machine Selection Dropdown
                DropdownButtonFormField<int>(
                  isExpanded: true,
                  value: _selectedMachineId,
                  decoration: InputDecoration(
                    labelText: 'Pilih Mesin',
                    labelStyle: GoogleFonts.outfit(fontSize: 14),
                    prefixIcon: Icon(
                      Icons.precision_manufacturing_rounded,
                      color: isDark ? const Color(0xFF6A11CB) : const Color(0xFF2575FC),
                    ),
                    filled: true,
                    fillColor: isDark ? const Color(0xFF1E1E2E) : const Color(0xFFF1F5F9),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(16.0),
                      borderSide: BorderSide(color: isDark ? Colors.white10 : Colors.black12),
                    ),
                  ),
                  dropdownColor: isDark ? const Color(0xFF1E1E2E) : Colors.white,
                  items: machineProv.machines.map((m) {
                    return DropdownMenuItem<int>(
                      value: m.id,
                      child: Text(
                        '${m.namaMesin} (${m.productId})',
                        overflow: TextOverflow.ellipsis,
                      ),
                    );
                  }).toList(),
                  onChanged: (val) {
                    if (val != null) {
                      setState(() {
                        _selectedMachineId = val;
                        // pre-fill type from selected machine
                        final selectedMachine = machineProv.machines.firstWhere((m) => m.id == val);
                        _selectedType = selectedMachine.type;
                      });
                    }
                  },
                ),
                const SizedBox(height: 20.0),

                // Type Dropdown (Auto-filled but modifiable)
                DropdownButtonFormField<String>(
                  isExpanded: true,
                  value: _selectedType,
                  decoration: InputDecoration(
                    labelText: 'Tipe Kualitas Mesin (Type)',
                    labelStyle: GoogleFonts.outfit(fontSize: 14),
                    prefixIcon: Icon(
                      Icons.star_outline_rounded,
                      color: isDark ? const Color(0xFF6A11CB) : const Color(0xFF2575FC),
                    ),
                    filled: true,
                    fillColor: isDark ? const Color(0xFF1E1E2E) : const Color(0xFFF1F5F9),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(16.0),
                      borderSide: BorderSide(color: isDark ? Colors.white10 : Colors.black12),
                    ),
                  ),
                  dropdownColor: isDark ? const Color(0xFF1E1E2E) : Colors.white,
                  items: const [
                    DropdownMenuItem(value: 'L', child: Text('Low (L)')),
                    DropdownMenuItem(value: 'M', child: Text('Medium (M)')),
                    DropdownMenuItem(value: 'H', child: Text('High (H)')),
                  ],
                  onChanged: (val) {
                    if (val != null) {
                      setState(() {
                        _selectedType = val;
                      });
                    }
                  },
                ),
                const SizedBox(height: 20.0),

                // Air Temperature
                CustomTextField(
                  controller: _airTempController,
                  label: 'Air Temperature [K]',
                  hint: 'Masukkan temperatur udara (Kelvin). Misal: 298.1',
                  prefixIcon: Icons.thermostat_rounded,
                  keyboardType: const TextInputType.numberWithOptions(decimal: true),
                  validator: (value) {
                    if (value == null || value.isEmpty) return 'Field wajib diisi';
                    if (double.tryParse(value) == null) return 'Nilai harus angka desimal';
                    return null;
                  },
                ),
                const SizedBox(height: 20.0),

                // Process Temperature
                CustomTextField(
                  controller: _processTempController,
                  label: 'Process Temperature [K]',
                  hint: 'Masukkan temperatur proses (Kelvin). Misal: 308.2',
                  prefixIcon: Icons.local_fire_department_rounded,
                  keyboardType: const TextInputType.numberWithOptions(decimal: true),
                  validator: (value) {
                    if (value == null || value.isEmpty) return 'Field wajib diisi';
                    if (double.tryParse(value) == null) return 'Nilai harus angka desimal';
                    return null;
                  },
                ),
                const SizedBox(height: 20.0),

                // Rotational Speed
                CustomTextField(
                  controller: _rotationalSpeedController,
                  label: 'Rotational Speed [rpm]',
                  hint: 'Masukkan kecepatan rotasi (rpm). Misal: 1500',
                  prefixIcon: Icons.loop_rounded,
                  keyboardType: TextInputType.number,
                  validator: (value) {
                    if (value == null || value.isEmpty) return 'Field wajib diisi';
                    if (int.tryParse(value) == null) return 'Nilai harus integer';
                    return null;
                  },
                ),
                const SizedBox(height: 20.0),

                // Torque
                CustomTextField(
                  controller: _torqueController,
                  label: 'Torque [Nm]',
                  hint: 'Masukkan nilai torsi (Nm). Misal: 40.0',
                  prefixIcon: Icons.toll_rounded,
                  keyboardType: const TextInputType.numberWithOptions(decimal: true),
                  validator: (value) {
                    if (value == null || value.isEmpty) return 'Field wajib diisi';
                    if (double.tryParse(value) == null) return 'Nilai harus angka desimal';
                    return null;
                  },
                ),
                const SizedBox(height: 20.0),

                // Tool Wear
                CustomTextField(
                  controller: _toolWearController,
                  label: 'Tool Wear [min]',
                  hint: 'Masukkan tingkat keausan pahat (menit). Misal: 30',
                  prefixIcon: Icons.timelapse_rounded,
                  keyboardType: TextInputType.number,
                  validator: (value) {
                    if (value == null || value.isEmpty) return 'Field wajib diisi';
                    if (int.tryParse(value) == null) return 'Nilai harus integer';
                    return null;
                  },
                ),
                const SizedBox(height: 36.0),

                // Submit Button
                CustomButton(
                  text: 'ANALISIS KONDISI MESIN',
                  isLoading: predProv.isLoading,
                  onPressed: _submit,
                  gradientColors: const [Color(0xFF6A11CB), Color(0xFF2575FC)],
                ),
                const SizedBox(height: 20.0),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
