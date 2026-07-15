import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../providers/auth_provider.dart';
import '../services/dashboard_service.dart';
import '../widgets/status_card.dart';
import '../widgets/chart_widget.dart';
import 'login_screen.dart';
import 'machine_list_screen.dart';
import 'user_management_screen.dart';
import 'prediction_form_screen.dart';
import 'upload_csv_screen.dart';
import 'prediction_history_screen.dart';
import 'profile_screen.dart';

class AdminDashboardScreen extends StatefulWidget {
  const AdminDashboardScreen({Key? key}) : super(key: key);

  @override
  _AdminDashboardScreenState createState() => _AdminDashboardScreenState();
}

class _AdminDashboardScreenState extends State<AdminDashboardScreen> {
  final DashboardService _dashboardService = DashboardService();
  
  bool _isLoading = true;
  String? _error;
  
  Map<String, dynamic>? _summary;
  Map<String, dynamic>? _charts;

  @override
  void initState() {
    super.initState();
    _loadDashboardData();
  }

  Future<void> _loadDashboardData() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });

    final auth = Provider.of<AuthProvider>(context, listen: false);
    try {
      final summaryData = await _dashboardService.getSummary(auth.token!);
      final chartData = await _dashboardService.getChartData(auth.token!);
      
      setState(() {
        _summary = summaryData;
        _charts = chartData;
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _error = e.toString().replaceFirst('Exception: ', '');
        _isLoading = false;
      });
    }
  }

  void _handleLogout() {
    Provider.of<AuthProvider>(context, listen: false).logout();
    Navigator.of(context).pushReplacement(
      MaterialPageRoute(builder: (_) => const LoginScreen()),
    );
  }

  @override
  Widget build(BuildContext context) {
    final auth = Provider.of<AuthProvider>(context);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          'Dashboard Admin',
          style: GoogleFonts.outfit(fontWeight: FontWeight.bold),
        ),
        backgroundColor: Colors.transparent,
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh_rounded),
            onPressed: _loadDashboardData,
          ),
        ],
      ),
      drawer: Drawer(
        child: Container(
          color: isDark ? const Color(0xFF0F0C20) : Colors.white,
          child: Column(
            children: [
              UserAccountsDrawerHeader(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [const Color(0xFF6A11CB), const Color(0xFF2575FC)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                ),
                accountName: Text(
                  auth.namaLengkap ?? 'Admin',
                  style: GoogleFonts.outfit(fontWeight: FontWeight.bold, fontSize: 16.0),
                ),
                accountEmail: Text(
                  '@${auth.username ?? "username"} (${auth.role ?? "admin"})',
                  style: GoogleFonts.outfit(color: Colors.white70),
                ),
                currentAccountPicture: CircleAvatar(
                  backgroundColor: Colors.white,
                  child: Text(
                    (auth.namaLengkap ?? 'A').substring(0, 1).toUpperCase(),
                    style: GoogleFonts.outfit(fontSize: 24.0, fontWeight: FontWeight.bold, color: const Color(0xFF6A11CB)),
                  ),
                ),
              ),
              ListTile(
                leading: const Icon(Icons.dashboard_rounded, color: Color(0xFF6A11CB)),
                title: Text('Dashboard', style: GoogleFonts.outfit(fontWeight: FontWeight.w500)),
                onTap: () => Navigator.of(context).pop(),
              ),
              ListTile(
                leading: const Icon(Icons.precision_manufacturing_rounded, color: Color(0xFF2575FC)),
                title: Text('Data Mesin', style: GoogleFonts.outfit(fontWeight: FontWeight.w500)),
                onTap: () {
                  Navigator.of(context).pop();
                  Navigator.of(context).push(MaterialPageRoute(builder: (_) => const MachineListScreen()));
                },
              ),
              ListTile(
                leading: const Icon(Icons.people_alt_rounded, color: Colors.indigo),
                title: Text('Kelola User', style: GoogleFonts.outfit(fontWeight: FontWeight.w500)),
                onTap: () {
                  Navigator.of(context).pop();
                  Navigator.of(context).push(MaterialPageRoute(builder: (_) => const UserManagementScreen()));
                },
              ),
              const Divider(height: 1),
              ListTile(
                leading: const Icon(Icons.offline_bolt_rounded, color: Colors.amber),
                title: Text('Prediksi Manual', style: GoogleFonts.outfit(fontWeight: FontWeight.w500)),
                onTap: () {
                  Navigator.of(context).pop();
                  Navigator.of(context).push(MaterialPageRoute(builder: (_) => const PredictionFormScreen()));
                },
              ),
              ListTile(
                leading: const Icon(Icons.cloud_upload_rounded, color: Colors.teal),
                title: Text('Upload CSV', style: GoogleFonts.outfit(fontWeight: FontWeight.w500)),
                onTap: () {
                  Navigator.of(context).pop();
                  Navigator.of(context).push(MaterialPageRoute(builder: (_) => const UploadCsvScreen()));
                },
              ),
              ListTile(
                leading: const Icon(Icons.history_rounded, color: Colors.deepOrange),
                title: Text('Riwayat Prediksi', style: GoogleFonts.outfit(fontWeight: FontWeight.w500)),
                onTap: () {
                  Navigator.of(context).pop();
                  Navigator.of(context).push(MaterialPageRoute(builder: (_) => const PredictionHistoryScreen()));
                },
              ),
              ListTile(
                leading: const Icon(Icons.person_outline_rounded, color: Color(0xFF6A11CB)),
                title: Text('Profil Saya', style: GoogleFonts.outfit(fontWeight: FontWeight.w500)),
                onTap: () {
                  Navigator.of(context).pop();
                  Navigator.of(context).push(MaterialPageRoute(builder: (_) => const ProfileScreen()));
                },
              ),
              const Spacer(),
              const Divider(height: 1),
              ListTile(
                leading: const Icon(Icons.logout_rounded, color: Colors.redAccent),
                title: Text('Keluar', style: GoogleFonts.outfit(fontWeight: FontWeight.w500, color: Colors.redAccent)),
                onTap: _handleLogout,
              ),
              const SizedBox(height: 16.0),
            ],
          ),
        ),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator(color: Color(0xFF6A11CB)))
          : _error != null
              ? Center(
                  child: Padding(
                    padding: const EdgeInsets.all(28.0),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(Icons.error_outline_rounded, size: 60.0, color: Colors.redAccent),
                        const SizedBox(height: 16.0),
                        Text(
                          'Gagal mengambil data',
                          style: GoogleFonts.outfit(fontSize: 18.0, fontWeight: FontWeight.bold),
                        ),
                        const SizedBox(height: 8.0),
                        Text(_error!, textAlign: TextAlign.center, style: GoogleFonts.outfit(color: Colors.white54)),
                        const SizedBox(height: 24.0),
                        ElevatedButton(
                          onPressed: _loadDashboardData,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFF6A11CB),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                          ),
                          child: Text('Coba Lagi', style: GoogleFonts.outfit(color: Colors.white)),
                        ),
                      ],
                    ),
                  ),
                )
              : SingleChildScrollView(
                  padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 8.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      // Header User Greeting
                      Text(
                        'Hai, ${auth.namaLengkap} 👋',
                        style: GoogleFonts.outfit(
                          fontSize: 24.0,
                          fontWeight: FontWeight.bold,
                          color: isDark ? Colors.white : Colors.black87,
                        ),
                      ),
                      const SizedBox(height: 4.0),
                      Text(
                        'Berikut ringkasan kesehatan mesin hari ini',
                        style: GoogleFonts.outfit(
                          fontSize: 14.0,
                          color: isDark ? Colors.white60 : Colors.black54,
                        ),
                      ),
                      const SizedBox(height: 24.0),
                      
                      // Stats Cards Grid
                      GridView.count(
                        crossAxisCount: 2,
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        crossAxisSpacing: 16.0,
                        mainAxisSpacing: 16.0,
                        childAspectRatio: 1.05,
                        children: [
                          StatusCard(
                            title: 'Total Alat/Mesin',
                            value: _summary?['total_machines']?.toString() ?? '0',
                            icon: Icons.precision_manufacturing_rounded,
                            gradientColors: const [Color(0xFF2575FC), Color(0xFF1A56DB)],
                          ),
                          StatusCard(
                            title: 'Pengujian Selesai',
                            value: _summary?['total_predictions']?.toString() ?? '0',
                            icon: Icons.analytics_rounded,
                            gradientColors: const [Color(0xFF6A11CB), Color(0xFF4C0CA8)],
                          ),
                          StatusCard(
                            title: 'Kondisi Normal',
                            value: _summary?['total_normal']?.toString() ?? '0',
                            icon: Icons.check_circle_outline_rounded,
                            gradientColors: const [Color(0xFF10B981), Color(0xFF047857)],
                          ),
                          StatusCard(
                            title: 'Terdeteksi Rusak',
                            value: _summary?['total_failures']?.toString() ?? '0',
                            icon: Icons.warning_amber_rounded,
                            gradientColors: const [Color(0xFFEF4444), Color(0xFFB91C1C)],
                          ),
                        ],
                      ),
                      const SizedBox(height: 28.0),
                      
                      // Failure type distribution card
                      Card(
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20.0)),
                        elevation: 4.0,
                        color: isDark ? const Color(0xFF1A1A2E) : Colors.white,
                        child: Padding(
                          padding: const EdgeInsets.all(20.0),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Distribusi Jenis Kegagalan',
                                style: GoogleFonts.outfit(
                                  fontSize: 18.0,
                                  fontWeight: FontWeight.bold,
                                  color: isDark ? Colors.white : Colors.black87,
                                ),
                              ),
                              const SizedBox(height: 20.0),
                              FailurePieChart(
                                distributionData: _charts?['failure_type_distribution'] ?? [],
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 20.0),
                      
                      // Daily Trend Line Chart
                      Card(
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20.0)),
                        elevation: 4.0,
                        color: isDark ? const Color(0xFF1A1A2E) : Colors.white,
                        child: Padding(
                          padding: const EdgeInsets.all(20.0),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Tren Pengujian (7 Hari Terakhir)',
                                style: GoogleFonts.outfit(
                                  fontSize: 18.0,
                                  fontWeight: FontWeight.bold,
                                  color: isDark ? Colors.white : Colors.black87,
                                ),
                              ),
                              const SizedBox(height: 4.0),
                              Row(
                                children: [
                                  Container(
                                    width: 10,
                                    height: 10,
                                    color: const Color(0xFF2575FC),
                                  ),
                                  const SizedBox(width: 4),
                                  Text('Total Uji', style: GoogleFonts.outfit(fontSize: 11.0, color: Colors.grey)),
                                  const SizedBox(width: 16),
                                  Container(
                                    width: 10,
                                    height: 10,
                                    color: const Color(0xFFF87171),
                                  ),
                                  const SizedBox(width: 4),
                                  Text('Kerusakan', style: GoogleFonts.outfit(fontSize: 11.0, color: Colors.grey)),
                                ],
                              ),
                              const SizedBox(height: 24.0),
                              PredictionLineChart(
                                dailyData: _charts?['daily_predictions'] ?? [],
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 28.0),
                    ],
                  ),
                ),
    );
  }
}
