import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../providers/auth_provider.dart';
import '../providers/prediction_provider.dart';
import 'prediction_detail_screen.dart';

class PredictionHistoryScreen extends StatefulWidget {
  const PredictionHistoryScreen({Key? key}) : super(key: key);

  @override
  _PredictionHistoryScreenState createState() => _PredictionHistoryScreenState();
}

class _MaterialHeaderDelegate extends SliverPersistentHeaderDelegate {
  final Widget child;
  _MaterialHeaderDelegate({required this.child});

  @override
  Widget build(BuildContext context, double shrinkOffset, bool overlapsContent) {
    return child;
  }

  @override
  double get maxExtent => 76.0;

  @override
  double get minExtent => 76.0;

  @override
  bool shouldRebuild(covariant _MaterialHeaderDelegate oldDelegate) {
    return true;
  }
}

class _PredictionHistoryScreenState extends State<PredictionHistoryScreen> {
  final _searchController = TextEditingController();
  String _searchQuery = '';
  String _filterResult = 'All';

  @override
  void initState() {
    super.initState();
    _fetchHistory();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _fetchHistory() {
    final token = Provider.of<AuthProvider>(context, listen: false).token;
    if (token != null) {
      Provider.of<PredictionProvider>(context, listen: false).fetchHistory(token);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final auth = Provider.of<AuthProvider>(context);
    final predProv = Provider.of<PredictionProvider>(context);

    // Apply filters locally
    final filteredHistory = predProv.history.where((p) {
      final query = _searchQuery.toLowerCase();
      final matchesQuery = (p.machineName ?? '').toLowerCase().contains(query) ||
          p.type.toLowerCase().contains(query) ||
          p.failureType.toLowerCase().contains(query) ||
          (p.userName ?? '').toLowerCase().contains(query);
          
      final matchesFilter = _filterResult == 'All' || p.predictionResult == _filterResult;
      return matchesQuery && matchesFilter;
    }).toList();

    return Scaffold(
      appBar: AppBar(
        title: Text(
          'Riwayat Prediksi',
          style: GoogleFonts.outfit(fontWeight: FontWeight.bold),
        ),
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: Icon(Icons.arrow_back_ios_rounded, color: isDark ? Colors.white : Colors.black87),
          onPressed: () => Navigator.of(context).pop(),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh_rounded),
            onPressed: _fetchHistory,
          ),
        ],
      ),
      body: Column(
        children: [
          // Filter Chips and Search
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 8.0),
            child: TextField(
              controller: _searchController,
              decoration: InputDecoration(
                hintText: 'Cari mesin, jenis rusak, teknisi...',
                hintStyle: GoogleFonts.outfit(color: Colors.grey),
                prefixIcon: const Icon(Icons.search_rounded, color: Color(0xFF6A11CB)),
                filled: true,
                fillColor: isDark ? const Color(0xFF1E1E2E) : const Color(0xFFF1F5F9),
                contentPadding: const EdgeInsets.symmetric(vertical: 14.0),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(16.0),
                  borderSide: BorderSide(color: isDark ? Colors.white10 : Colors.black12),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(16.0),
                  borderSide: const BorderSide(color: Color(0xFF6A11CB), width: 1.5),
                ),
              ),
              onChanged: (val) {
                setState(() {
                  _searchQuery = val;
                });
              },
            ),
          ),
          
          // Filter Chips Row
          Padding(
            padding: const EdgeInsets.only(left: 20.0, right: 20.0, bottom: 12.0),
            child: Row(
              children: [
                _buildFilterChip('All', Colors.blueAccent),
                const SizedBox(width: 8.0),
                _buildFilterChip('Normal', Colors.green),
                const SizedBox(width: 8.0),
                _buildFilterChip('Failure', Colors.redAccent),
              ],
            ),
          ),
          
          const Divider(height: 1),

          // Log list
          Expanded(
            child: predProv.isLoading && predProv.history.isEmpty
                ? const Center(child: CircularProgressIndicator(color: Color(0xFF6A11CB)))
                : filteredHistory.isEmpty
                    ? Center(
                        child: Text(
                          'Tidak ada riwayat ditemukan',
                          style: GoogleFonts.outfit(color: Colors.grey),
                        ),
                      )
                    : RefreshIndicator(
                        onRefresh: () async => _fetchHistory(),
                        color: const Color(0xFF6A11CB),
                        child: ListView.builder(
                          padding: const EdgeInsets.all(20.0),
                          itemCount: filteredHistory.length,
                          itemBuilder: (context, index) {
                            final p = filteredHistory[index];
                            final isFailure = p.predictionResult == 'Failure';
                            final dateString = DateFormat('dd MMM yyyy, HH:mm').format(p.createdAt);

                            return Card(
                              margin: const EdgeInsets.only(bottom: 14.0),
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18.0)),
                              color: isDark ? const Color(0xFF1E1E2E) : Colors.white,
                              elevation: 2.0,
                              child: InkWell(
                                borderRadius: BorderRadius.circular(18.0),
                                onTap: () {
                                  Navigator.of(context).push(
                                    MaterialPageRoute(
                                      builder: (_) => PredictionDetailScreen(predictionId: p.id),
                                    ),
                                  );
                                },
                                child: Padding(
                                  padding: const EdgeInsets.all(16.0),
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Row(
                                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                        children: [
                                          Expanded(
                                            child: Text(
                                              p.machineName ?? 'Mesin #${p.machineId}',
                                              style: GoogleFonts.outfit(fontWeight: FontWeight.bold, fontSize: 16.0),
                                              overflow: TextOverflow.ellipsis,
                                            ),
                                          ),
                                          Container(
                                            padding: const EdgeInsets.symmetric(horizontal: 10.0, vertical: 4.0),
                                            decoration: BoxDecoration(
                                              color: (isFailure ? Colors.redAccent : Colors.green).withOpacity(0.12),
                                              borderRadius: BorderRadius.circular(12),
                                            ),
                                            child: Text(
                                              p.predictionResult,
                                              style: GoogleFonts.outfit(
                                                color: isFailure ? Colors.redAccent : Colors.green,
                                                fontWeight: FontWeight.bold,
                                                fontSize: 12.0,
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                      const SizedBox(height: 8.0),
                                      Text(
                                        'Jenis Kerusakan: ${p.failureType}',
                                        style: GoogleFonts.outfit(fontSize: 13.5, color: isDark ? Colors.white70 : Colors.black87),
                                      ),
                                      const Divider(height: 20.0),
                                      Row(
                                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                        children: [
                                          Text(
                                            'Teknisi: ${p.userName ?? "Unknown"}',
                                            style: GoogleFonts.outfit(fontSize: 12.0, color: Colors.grey),
                                          ),
                                          Text(
                                            dateString,
                                            style: GoogleFonts.outfit(fontSize: 12.0, color: Colors.grey),
                                          ),
                                        ],
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            );
                          },
                        ),
                      ),
          ),
        ],
      ),
    );
  }

  Widget _buildFilterChip(String label, Color col) {
    final isSelected = _filterResult == label;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return ChoiceChip(
      label: Text(label),
      selected: isSelected,
      selectedColor: col.withOpacity(0.25),
      labelStyle: GoogleFonts.outfit(
        color: isSelected
            ? col
            : (isDark ? Colors.white70 : Colors.black87),
        fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
      ),
      onSelected: (selected) {
        if (selected) {
          setState(() {
            _filterResult = label;
          });
        }
      },
    );
  }
}
