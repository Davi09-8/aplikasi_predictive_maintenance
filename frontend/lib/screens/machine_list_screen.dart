import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../models/machine_model.dart';
import '../providers/auth_provider.dart';
import '../providers/machine_provider.dart';

class MachineListScreen extends StatefulWidget {
  const MachineListScreen({Key? key}) : super(key: key);

  @override
  _MachineListScreenState createState() => _MachineListScreenState();
}

class _MachineListScreenState extends State<MachineListScreen> {
  final _searchController = TextEditingController();
  String _searchQuery = '';

  @override
  void initState() {
    super.initState();
    _fetchMachines();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _fetchMachines() {
    final token = Provider.of<AuthProvider>(context, listen: false).token;
    if (token != null) {
      Provider.of<MachineProvider>(context, listen: false).fetchMachines(token);
    }
  }

  void _showMachineDialog([MachineModel? machine]) {
    final isEdit = machine != null;
    final productIdController = TextEditingController(text: machine?.productId ?? '');
    final namaMesinController = TextEditingController(text: machine?.namaMesin ?? '');
    final lokasiLiniController = TextEditingController(text: machine?.lokasiLini ?? '');
    String selectedType = machine?.type ?? 'M';

    showDialog(
      context: context,
      builder: (context) {
        final isDark = Theme.of(context).brightness == Brightness.dark;
        return AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          title: Text(
            isEdit ? 'Ubah Data Mesin' : 'Tambah Mesin Baru',
            style: GoogleFonts.outfit(fontWeight: FontWeight.bold),
          ),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: productIdController,
                  decoration: InputDecoration(
                    labelText: 'Product ID',
                    labelStyle: GoogleFonts.outfit(),
                    hintText: 'Misal: M14860',
                    hintStyle: GoogleFonts.outfit(fontSize: 13.0, color: Colors.grey),
                  ),
                ),
                const SizedBox(height: 16.0),
                DropdownButtonFormField<String>(
                  isExpanded: true,
                  value: selectedType,
                  decoration: InputDecoration(
                    labelText: 'Tipe Mesin',
                    labelStyle: GoogleFonts.outfit(),
                  ),
                  items: const [
                    DropdownMenuItem(value: 'L', child: Text('Low (L)')),
                    DropdownMenuItem(value: 'M', child: Text('Medium (M)')),
                    DropdownMenuItem(value: 'H', child: Text('High (H)')),
                  ],
                  onChanged: (val) {
                    if (val != null) selectedType = val;
                  },
                ),
                const SizedBox(height: 16.0),
                TextField(
                  controller: namaMesinController,
                  decoration: InputDecoration(
                    labelText: 'Nama Mesin',
                    labelStyle: GoogleFonts.outfit(),
                    hintText: 'Misal: CNC Milling',
                  ),
                ),
                const SizedBox(height: 16.0),
                TextField(
                  controller: lokasiLiniController,
                  decoration: InputDecoration(
                    labelText: 'Lokasi Lini',
                    labelStyle: GoogleFonts.outfit(),
                    hintText: 'Misal: Lini Assembly A',
                  ),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: Text('Batal', style: GoogleFonts.outfit(color: Colors.grey)),
            ),
            ElevatedButton(
              onPressed: () async {
                if (productIdController.text.trim().isEmpty ||
                    namaMesinController.text.trim().isEmpty ||
                    lokasiLiniController.text.trim().isEmpty) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Semua field wajib diisi')),
                  );
                  return;
                }

                final auth = Provider.of<AuthProvider>(context, listen: false);
                final machineProv = Provider.of<MachineProvider>(context, listen: false);

                bool success;
                if (isEdit) {
                  success = await machineProv.editMachine(
                    id: machine!.id,
                    token: auth.token!,
                    productId: productIdController.text.trim(),
                    type: selectedType,
                    namaMesin: namaMesinController.text.trim(),
                    lokasiLini: lokasiLiniController.text.trim(),
                  );
                } else {
                  success = await machineProv.addMachine(
                    token: auth.token!,
                    productId: productIdController.text.trim(),
                    type: selectedType,
                    namaMesin: namaMesinController.text.trim(),
                    lokasiLini: lokasiLiniController.text.trim(),
                  );
                }

                if (success && mounted) {
                  Navigator.of(context).pop();
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(isEdit ? 'Mesin diperbarui' : 'Mesin ditambahkan'),
                      backgroundColor: Colors.green,
                    ),
                  );
                } else if (mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(machineProv.errorMessage ?? 'Gagal menyimpan data'),
                      backgroundColor: Colors.redAccent,
                    ),
                  );
                }
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF6A11CB),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
              ),
              child: Text('Simpan', style: GoogleFonts.outfit(color: Colors.white)),
            ),
          ],
        );
      },
    );
  }

  void _confirmDelete(int id) {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Text('Konfirmasi Hapus', style: GoogleFonts.outfit(fontWeight: FontWeight.bold)),
          content: Text('Apakah Anda yakin ingin menghapus mesin ini?', style: GoogleFonts.outfit()),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: Text('Batal', style: GoogleFonts.outfit(color: Colors.grey)),
            ),
            ElevatedButton(
              onPressed: () async {
                final auth = Provider.of<AuthProvider>(context, listen: false);
                final machineProv = Provider.of<MachineProvider>(context, listen: false);
                final success = await machineProv.removeMachine(id, auth.token!);

                if (success && mounted) {
                  Navigator.of(context).pop();
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Mesin berhasil dihapus'), backgroundColor: Colors.green),
                  );
                } else if (mounted) {
                  Navigator.of(context).pop();
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(machineProv.errorMessage ?? 'Gagal menghapus mesin'),
                      backgroundColor: Colors.redAccent,
                    ),
                  );
                }
              },
              style: ElevatedButton.styleFrom(backgroundColor: Colors.redAccent),
              child: Text('Hapus', style: GoogleFonts.outfit(color: Colors.white)),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final auth = Provider.of<AuthProvider>(context);
    final machineProv = Provider.of<MachineProvider>(context);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final filteredMachines = machineProv.machines.where((m) {
      final query = _searchQuery.toLowerCase();
      return m.namaMesin.toLowerCase().contains(query) ||
          m.productId.toLowerCase().contains(query) ||
          m.lokasiLini.toLowerCase().contains(query);
    }).toList();

    return Scaffold(
      appBar: AppBar(
        title: Text(
          'Daftar Mesin',
          style: GoogleFonts.outfit(fontWeight: FontWeight.bold),
        ),
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: Icon(Icons.arrow_back_ios_rounded, color: isDark ? Colors.white : Colors.black87),
          onPressed: () => Navigator.of(context).pop(),
        ),
      ),
      body: Column(
        children: [
          // Search Bar
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 8.0),
            child: TextField(
              controller: _searchController,
              decoration: InputDecoration(
                hintText: 'Cari berdasarkan nama, ID, lini...',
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
          
          // Machine List
          Expanded(
            child: machineProv.isLoading && machineProv.machines.isEmpty
                ? const Center(child: CircularProgressIndicator(color: Color(0xFF6A11CB)))
                : filteredMachines.isEmpty
                    ? Center(
                        child: Text(
                          'Tidak ada mesin yang ditemukan',
                          style: GoogleFonts.outfit(color: Colors.grey, fontSize: 15.0),
                        ),
                      )
                    : RefreshIndicator(
                        onRefresh: () async => _fetchMachines(),
                        color: const Color(0xFF6A11CB),
                        child: ListView.builder(
                          padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 8.0),
                          itemCount: filteredMachines.length,
                          itemBuilder: (context, index) {
                            final m = filteredMachines[index];
                            return Card(
                              margin: const EdgeInsets.only(bottom: 14.0),
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18.0)),
                              elevation: 2.0,
                              color: isDark ? const Color(0xFF1E1E2E) : Colors.white,
                              child: ListTile(
                                contentPadding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 10.0),
                                leading: Container(
                                  padding: const EdgeInsets.all(12.0),
                                  decoration: BoxDecoration(
                                    color: const Color(0xFF6A11CB).withOpacity(0.1),
                                    shape: BoxShape.circle,
                                  ),
                                  child: Text(
                                    m.type,
                                    style: GoogleFonts.outfit(
                                      fontSize: 16.0,
                                      fontWeight: FontWeight.bold,
                                      color: const Color(0xFF6A11CB),
                                    ),
                                  ),
                                ),
                                title: Text(
                                  m.namaMesin,
                                  style: GoogleFonts.outfit(
                                    fontWeight: FontWeight.bold,
                                    fontSize: 16.0,
                                  ),
                                ),
                                subtitle: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    const SizedBox(height: 4.0),
                                    Text('Product ID: ${m.productId}', style: GoogleFonts.outfit(fontSize: 13.0, color: Colors.grey)),
                                    Text('Lokasi: ${m.lokasiLini}', style: GoogleFonts.outfit(fontSize: 13.0, color: Colors.grey)),
                                  ],
                                ),
                                trailing: auth.isAdmin
                                    ? Row(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          IconButton(
                                            icon: const Icon(Icons.edit_outlined, color: Colors.blueAccent),
                                            onPressed: () => _showMachineDialog(m),
                                          ),
                                          IconButton(
                                            icon: const Icon(Icons.delete_outline_rounded, color: Colors.redAccent),
                                            onPressed: () => _confirmDelete(m.id),
                                          ),
                                        ],
                                      )
                                    : null,
                              ),
                            );
                          },
                        ),
                      ),
          ),
        ],
      ),
      floatingActionButton: auth.isAdmin
          ? FloatingActionButton(
              onPressed: () => _showMachineDialog(),
              backgroundColor: const Color(0xFF6A11CB),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16.0)),
              child: const Icon(Icons.add_rounded, color: Colors.white),
            )
          : null,
    );
  }
}
