import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../models/prediction_model.dart';
import '../widgets/custom_button.dart';

class PredictionResultScreen extends StatelessWidget {
  final PredictionModel prediction;

  const PredictionResultScreen({
    Key? key,
    required this.prediction,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final isFailure = prediction.predictionResult == 'Failure';

    final Color primaryColor = isFailure ? const Color(0xFFEF4444) : const Color(0xFF10B981);
    final gradientColors = isFailure
        ? [const Color(0xFFFF416C), const Color(0xFFFF4B2B)]
        : [const Color(0xFF11998E), const Color(0xFF38EF7D)];

    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: isDark
                ? [const Color(0xFF0F0C20), const Color(0xFF15102A)]
                : [const Color(0xFFEFF6FF), const Color(0xFFDBEAFE)],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const SizedBox(height: 20.0),
                Text(
                  'Hasil Analisis Mesin',
                  textAlign: TextAlign.center,
                  style: GoogleFonts.outfit(
                    fontSize: 24.0,
                    fontWeight: FontWeight.bold,
                    color: isDark ? Colors.white : Colors.black87,
                  ),
                ),
                const SizedBox(height: 30.0),

                // Card detailing output
                Expanded(
                  child: SingleChildScrollView(
                    child: Column(
                      children: [
                        // Main Glowing Circle Result Card
                        Container(
                          padding: const EdgeInsets.all(24.0),
                          width: double.infinity,
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(30.0),
                            gradient: LinearGradient(
                              colors: gradientColors,
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                            ),
                            boxShadow: [
                              BoxShadow(
                                color: primaryColor.withOpacity(0.4),
                                blurRadius: 20.0,
                                offset: const Offset(0, 10),
                              ),
                            ],
                          ),
                          child: Column(
                            children: [
                              Container(
                                padding: const EdgeInsets.all(16.0),
                                decoration: BoxDecoration(
                                  color: Colors.white.withOpacity(0.2),
                                  shape: BoxShape.circle,
                                ),
                                child: Icon(
                                  isFailure ? Icons.warning_amber_rounded : Icons.check_circle_outline_rounded,
                                  size: 60.0,
                                  color: Colors.white,
                                ),
                              ),
                              const SizedBox(height: 18.0),
                              Text(
                                prediction.predictionResult.toUpperCase(),
                                style: GoogleFonts.outfit(
                                  fontSize: 32.0,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.white,
                                  letterSpacing: 2.0,
                                ),
                              ),
                              const SizedBox(height: 6.0),
                              Text(
                                'Tipe Kerusakan: ${prediction.failureType}',
                                style: GoogleFonts.outfit(
                                  fontSize: 16.0,
                                  color: Colors.white.withOpacity(0.9),
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                              const SizedBox(height: 12.0),
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 14.0, vertical: 6.0),
                                decoration: BoxDecoration(
                                  color: Colors.black.withOpacity(0.15),
                                  borderRadius: BorderRadius.circular(20),
                                ),
                                child: Text(
                                  'Akurasi Model: ${(prediction.probability * 100).toStringAsFixed(1)}%',
                                  style: GoogleFonts.outfit(
                                    fontSize: 13.0,
                                    fontWeight: FontWeight.bold,
                                    color: Colors.white,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 28.0),

                        // Recommendation Section
                        Container(
                          padding: const EdgeInsets.all(24.0),
                          decoration: BoxDecoration(
                            color: isDark ? const Color(0xFF1E1E2E) : Colors.white,
                            borderRadius: BorderRadius.circular(24.0),
                            border: Border.all(color: isDark ? Colors.white12 : Colors.black12),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withOpacity(0.02),
                                blurRadius: 10,
                                offset: const Offset(0, 4),
                              ),
                            ],
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  const Icon(Icons.info_outline_rounded, color: Color(0xFF6A11CB)),
                                  const SizedBox(width: 8.0),
                                  Text(
                                    'Rekomendasi Tindakan',
                                    style: GoogleFonts.outfit(
                                      fontSize: 16.0,
                                      fontWeight: FontWeight.bold,
                                      color: isDark ? Colors.white : Colors.black87,
                                    ),
                                  ),
                                ],
                              ),
                              const Divider(height: 24.0),
                              Text(
                                prediction.recommendation,
                                style: GoogleFonts.outfit(
                                  fontSize: 14.5,
                                  height: 1.5,
                                  color: isDark ? Colors.white70 : Colors.black87,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 20.0),
                        
                        // Input parameters summary card
                        Container(
                          padding: const EdgeInsets.all(24.0),
                          decoration: BoxDecoration(
                            color: isDark ? const Color(0xFF1E1E2E) : Colors.white,
                            borderRadius: BorderRadius.circular(24.0),
                            border: Border.all(color: isDark ? Colors.white12 : Colors.black12),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Data Telemetri Input',
                                style: GoogleFonts.outfit(
                                  fontSize: 16.0,
                                  fontWeight: FontWeight.bold,
                                  color: isDark ? Colors.white : Colors.black87,
                                ),
                              ),
                              const Divider(height: 24.0),
                              _buildTelemetryRow('Tipe Mesin', prediction.type, isDark),
                              _buildTelemetryRow('Air Temp', '${prediction.airTemperature} K', isDark),
                              _buildTelemetryRow('Process Temp', '${prediction.processTemperature} K', isDark),
                              _buildTelemetryRow('Rotational Speed', '${prediction.rotationalSpeed} rpm', isDark),
                              _buildTelemetryRow('Torque', '${prediction.torque} Nm', isDark),
                              _buildTelemetryRow('Tool Wear', '${prediction.toolWear} min', isDark),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 24.0),

                // Close button
                CustomButton(
                  text: 'TUTUP & KEMBALI',
                  onPressed: () {
                    // Pop back to the form screen
                    Navigator.of(context).pop();
                  },
                  gradientColors: const [Color(0xFF6A11CB), Color(0xFF2575FC)],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildTelemetryRow(String label, String value, bool isDark) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: GoogleFonts.outfit(color: isDark ? Colors.white54 : Colors.black54, fontSize: 13.5)),
          Text(value, style: GoogleFonts.outfit(fontWeight: FontWeight.w600, fontSize: 13.5)),
        ],
      ),
    );
  }
}
