import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../models/prediction_model.dart';
import '../providers/auth_provider.dart';
import '../providers/prediction_provider.dart';
import '../widgets/custom_button.dart';

class PredictionDetailScreen extends StatefulWidget {
  final int predictionId;

  const PredictionDetailScreen({
    Key? key,
    required this.predictionId,
  }) : super(key: key);

  @override
  State<PredictionDetailScreen> createState() => _PredictionDetailScreenState();
}

class _PredictionDetailScreenState extends State<PredictionDetailScreen> {
  PredictionModel? _detail;
  bool _localLoading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadDetail();
  }

  Future<void> _loadDetail() async {
    setState(() {
      _localLoading = true;
      _error = null;
    });

    final authProv = Provider.of<AuthProvider>(context, listen: false);
    final predProv = Provider.of<PredictionProvider>(context, listen: false);

    if (authProv.token == null) {
      setState(() {
        _error = 'Sesi telah berakhir. Silakan login kembali.';
        _localLoading = false;
      });
      return;
    }

    final res = await predProv.fetchDetail(widget.predictionId, authProv.token!);
    if (res != null) {
      setState(() {
        _detail = res;
        _localLoading = false;
      });
    } else {
      setState(() {
        _error = predProv.errorMessage ?? 'Gagal memuat detail prediksi';
        _localLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    
    return Scaffold(
      appBar: AppBar(
        title: Text(
          'Detail Analisis',
          style: GoogleFonts.outfit(fontWeight: FontWeight.bold),
        ),
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: Icon(Icons.arrow_back_ios_rounded, color: isDark ? Colors.white : Colors.black87),
          onPressed: () => Navigator.of(context).pop(),
        ),
      ),
      extendBodyBehindAppBar: true,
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
          child: _buildBody(isDark),
        ),
      ),
    );
  }

  Widget _buildBody(bool isDark) {
    if (_localLoading) {
      return const Center(
        child: CircularProgressIndicator(color: Color(0xFF6A11CB)),
      );
    }

    if (_error != null) {
      return Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Icon(Icons.error_outline_rounded, color: Colors.redAccent, size: 64.0),
            const SizedBox(height: 16.0),
            Text(
              _error!,
              textAlign: TextAlign.center,
              style: GoogleFonts.outfit(
                fontSize: 16.0,
                color: isDark ? Colors.white70 : Colors.black87,
              ),
            ),
            const SizedBox(height: 24.0),
            CustomButton(
              text: 'COBA LAGI',
              onPressed: _loadDetail,
              gradientColors: const [Color(0xFF6A11CB), Color(0xFF2575FC)],
            ),
          ],
        ),
      );
    }

    if (_detail == null) {
      return Center(
        child: Text(
          'Detail tidak ditemukan',
          style: GoogleFonts.outfit(color: Colors.grey),
        ),
      );
    }

    final p = _detail!;
    final isFailure = p.predictionResult == 'Failure';
    final Color statusColor = isFailure ? const Color(0xFFEF4444) : const Color(0xFF10B981);
    final gradientColors = isFailure
        ? [const Color(0xFFFF416C), const Color(0xFFFF4B2B)]
        : [const Color(0xFF11998E), const Color(0xFF38EF7D)];
    final dateString = DateFormat('dd MMMM yyyy, HH:mm').format(p.createdAt);

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 10.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(
            child: SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // Main Status Banner Card
                  Container(
                    padding: const EdgeInsets.all(20.0),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(24.0),
                      gradient: LinearGradient(
                        colors: gradientColors,
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: statusColor.withOpacity(0.3),
                          blurRadius: 15.0,
                          offset: const Offset(0, 8),
                        ),
                      ],
                    ),
                    child: Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(12.0),
                          decoration: BoxDecoration(
                            color: Colors.white.withOpacity(0.2),
                            shape: BoxShape.circle,
                          ),
                          child: Icon(
                            isFailure ? Icons.warning_amber_rounded : Icons.check_circle_outline_rounded,
                            size: 40.0,
                            color: Colors.white,
                          ),
                        ),
                        const SizedBox(width: 16.0),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                p.predictionResult.toUpperCase(),
                                style: GoogleFonts.outfit(
                                  fontSize: 24.0,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.white,
                                  letterSpacing: 1.0,
                                ),
                              ),
                              const SizedBox(height: 4.0),
                              Text(
                                'Tipe Kerusakan: ${p.failureType}',
                                style: GoogleFonts.outfit(
                                  fontSize: 14.0,
                                  color: Colors.white.withOpacity(0.9),
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ],
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 12.0, vertical: 6.0),
                          decoration: BoxDecoration(
                            color: Colors.black.withOpacity(0.15),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Text(
                            '${(p.probability * 100).toStringAsFixed(1)}%',
                            style: GoogleFonts.outfit(
                              fontSize: 14.0,
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20.0),

                  // Metadata Card (Machine, Inspector, Time)
                  Container(
                    padding: const EdgeInsets.all(20.0),
                    decoration: BoxDecoration(
                      color: isDark ? const Color(0xFF1E1E2E) : Colors.white,
                      borderRadius: BorderRadius.circular(20.0),
                      border: Border.all(color: isDark ? Colors.white10 : Colors.black12),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _buildMetaRow(Icons.precision_manufacturing_rounded, 'Mesin', p.machineName ?? 'Mesin #${p.machineId}', isDark),
                        const Divider(height: 24),
                        _buildMetaRow(Icons.person_rounded, 'Teknisi Pemeriksa', p.userName ?? 'Tidak Diketahui', isDark),
                        const Divider(height: 24),
                        _buildMetaRow(Icons.calendar_month_rounded, 'Waktu Analisis', dateString, isDark),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20.0),

                  // Action Recommendation Card
                  Container(
                    padding: const EdgeInsets.all(20.0),
                    decoration: BoxDecoration(
                      color: isDark ? const Color(0xFF1E1E2E) : Colors.white,
                      borderRadius: BorderRadius.circular(20.0),
                      border: Border.all(
                        color: isFailure 
                            ? Colors.redAccent.withOpacity(0.3)
                            : (isDark ? Colors.white10 : Colors.black12),
                        width: isFailure ? 1.5 : 1.0,
                      ),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Icon(
                              Icons.info_outline_rounded,
                              color: isFailure ? Colors.redAccent : const Color(0xFF6A11CB),
                            ),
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
                          p.recommendation,
                          style: GoogleFonts.outfit(
                            fontSize: 14.0,
                            height: 1.5,
                            color: isDark ? Colors.white70 : Colors.black87,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20.0),

                  // Telemetry Metrics Grid Title
                  Padding(
                    padding: const EdgeInsets.only(left: 4.0, bottom: 12.0),
                    child: Text(
                      'Detail Metrik Telemetri',
                      style: GoogleFonts.outfit(
                        fontSize: 16.0,
                        fontWeight: FontWeight.bold,
                        color: isDark ? Colors.white70 : Colors.black87,
                      ),
                    ),
                  ),

                  // Telemetry metrics grid (2 columns)
                  GridView.count(
                    crossAxisCount: 2,
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    mainAxisSpacing: 12.0,
                    crossAxisSpacing: 12.0,
                    childAspectRatio: 1.35,
                    children: [
                      _buildMetricCard('Tipe Mesin', p.type, Icons.layers_rounded, const Color(0xFF6A11CB), isDark),
                      _buildMetricCard('Suhu Udara', '${p.airTemperature} K', Icons.thermostat_rounded, Colors.orange, isDark),
                      _buildMetricCard('Suhu Proses', '${p.processTemperature} K', Icons.science_rounded, Colors.amber, isDark),
                      _buildMetricCard('Kecepatan Rotasi', '${p.rotationalSpeed} rpm', Icons.cached_rounded, Colors.blue, isDark),
                      _buildMetricCard('Torsi', '${p.torque} Nm', Icons.bolt_rounded, Colors.teal, isDark),
                      _buildMetricCard('Aus Alat (Tool Wear)', '${p.toolWear} min', Icons.handyman_rounded, Colors.purple, isDark),
                    ],
                  ),
                  const SizedBox(height: 20.0),
                ],
              ),
            ),
          ),
          
          // Back button
          Padding(
            padding: const EdgeInsets.only(top: 8.0),
            child: CustomButton(
              text: 'KEMBALI KE RIWAYAT',
              onPressed: () {
                Navigator.of(context).pop();
              },
              gradientColors: const [Color(0xFF6A11CB), Color(0xFF2575FC)],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMetaRow(IconData icon, String label, String value, bool isDark) {
    return Row(
      children: [
        Icon(icon, color: Colors.grey, size: 22.0),
        const SizedBox(width: 14.0),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              label,
              style: GoogleFonts.outfit(
                fontSize: 12.0,
                color: Colors.grey,
              ),
            ),
            const SizedBox(height: 2.0),
            Text(
              value,
              style: GoogleFonts.outfit(
                fontSize: 14.5,
                fontWeight: FontWeight.w600,
                color: isDark ? Colors.white : Colors.black87,
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildMetricCard(String label, String value, IconData icon, Color color, bool isDark) {
    return Container(
      padding: const EdgeInsets.all(14.0),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF1E1E2E) : Colors.white,
        borderRadius: BorderRadius.circular(16.0),
        border: Border.all(color: isDark ? Colors.white10 : Colors.black12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Icon(icon, color: color, size: 24.0),
              Container(
                width: 8,
                height: 8,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: color.withOpacity(0.4),
                ),
              )
            ],
          ),
          const SizedBox(height: 8.0),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: GoogleFonts.outfit(
                  fontSize: 11.0,
                  color: Colors.grey,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: 2.0),
              Text(
                value,
                style: GoogleFonts.outfit(
                  fontSize: 16.0,
                  fontWeight: FontWeight.bold,
                  color: isDark ? Colors.white : Colors.black87,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ],
      ),
    );
  }
}
