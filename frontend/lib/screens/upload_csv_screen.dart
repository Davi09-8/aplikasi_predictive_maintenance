import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:file_picker/file_picker.dart';
import '../models/prediction_model.dart';
import '../providers/auth_provider.dart';
import '../providers/prediction_provider.dart';
import '../widgets/custom_button.dart';

class UploadCsvScreen extends StatefulWidget {
  const UploadCsvScreen({Key? key}) : super(key: key);

  @override
  _UploadCsvScreenState createState() => _UploadCsvScreenState();
}

class _UploadCsvScreenState extends State<UploadCsvScreen> {
  PlatformFile? _selectedFile;
  List<int>? _fileBytes;
  List<PredictionModel>? _results;

  bool _isUploading = false;
  String? _uploadError;

  Future<void> _pickFile() async {
    setState(() {
      _selectedFile = null;
      _fileBytes = null;
      _results = null;
      _uploadError = null;
    });

    try {
      final result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['csv'],
        withData: true,
      );

      if (result != null && result.files.isNotEmpty) {
        final file = result.files.first;
        List<int> bytes;
        if (kIsWeb) {
          bytes = file.bytes!;
        } else {
          bytes = file.bytes ?? await File(file.path!).readAsBytes();
        }

        setState(() {
          _selectedFile = file;
          _fileBytes = bytes;
        });
      }
    } catch (e) {
      setState(() {
        _uploadError = 'Gagal memilih file: $e';
      });
    }
  }

  Future<void> _upload() async {
    if (_fileBytes == null || _selectedFile == null) return;

    setState(() {
      _isUploading = true;
      _uploadError = null;
      _results = null;
    });

    final auth = Provider.of<AuthProvider>(context, listen: false);
    final predProv = Provider.of<PredictionProvider>(context, listen: false);

    final responseList = await predProv.runCsvPrediction(
      token: auth.token!,
      fileBytes: _fileBytes!,
      fileName: _selectedFile!.name,
    );

    setState(() {
      _isUploading = false;
    });

    if (responseList != null) {
      setState(() {
        _results = responseList;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Batch selesai! Berhasil memproses ${responseList.length} data.'),
          backgroundColor: Colors.green,
        ),
      );
    } else {
      setState(() {
        _uploadError = predProv.errorMessage ?? 'Gagal memproses batch CSV';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    
    int normalCount = 0;
    int failureCount = 0;
    if (_results != null) {
      normalCount = _results!.where((r) => r.predictionResult == 'Normal').length;
      failureCount = _results!.where((r) => r.predictionResult == 'Failure').length;
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(
          'Prediksi Batch (CSV)',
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
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 8.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                'Unggah File Sensor CSV',
                style: GoogleFonts.outfit(
                  fontSize: 20.0,
                  fontWeight: FontWeight.bold,
                  color: isDark ? Colors.white : Colors.black87,
                ),
              ),
              const SizedBox(height: 6.0),
              Text(
                'Unggah dataset dengan header yang sesuai untuk menganalisis hingga 100 baris secara instan.',
                style: GoogleFonts.outfit(
                  fontSize: 13.0,
                  color: isDark ? Colors.white54 : Colors.black54,
                ),
              ),
              const SizedBox(height: 24.0),

              // Upload Dropzone Area
              GestureDetector(
                onTap: _isUploading ? null : _pickFile,
                child: Container(
                  height: 180,
                  decoration: BoxDecoration(
                    color: isDark ? const Color(0xFF1E1E2E) : const Color(0xFFF8FAFC),
                    borderRadius: BorderRadius.circular(24.0),
                    border: Border.all(
                      color: const Color(0xFF6A11CB).withOpacity(0.35),
                      width: 2.0,
                      style: BorderStyle.solid,
                    ),
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Container(
                        padding: const EdgeInsets.all(16.0),
                        decoration: BoxDecoration(
                          color: const Color(0xFF6A11CB).withOpacity(0.08),
                          shape: BoxShape.circle,
                        ),
                        child: Icon(
                          _selectedFile != null ? Icons.insert_drive_file_rounded : Icons.cloud_upload_outlined,
                          size: 44.0,
                          color: const Color(0xFF6A11CB),
                        ),
                      ),
                      const SizedBox(height: 12.0),
                      Text(
                        _selectedFile != null
                            ? _selectedFile!.name
                            : 'Ketuk untuk Pilih File CSV',
                        textAlign: TextAlign.center,
                        style: GoogleFonts.outfit(
                          fontSize: 15.0,
                          fontWeight: FontWeight.bold,
                          color: isDark ? Colors.white : Colors.black87,
                        ),
                      ),
                      const SizedBox(height: 4.0),
                      Text(
                        _selectedFile != null
                            ? '${(_selectedFile!.size / 1024).toStringAsFixed(2)} KB'
                            : 'Maksimum file 100 baris telemetri',
                        style: GoogleFonts.outfit(fontSize: 12.0, color: Colors.grey),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 28.0),

              if (_uploadError != null) ...[
                Text(
                  _uploadError!,
                  textAlign: TextAlign.center,
                  style: GoogleFonts.outfit(color: Colors.redAccent, fontSize: 13.0, fontWeight: FontWeight.w500),
                ),
                const SizedBox(height: 16.0),
              ],

              // Upload Button
              if (_selectedFile != null && _results == null) ...[
                CustomButton(
                  text: 'UNGGAH & ANALISIS',
                  isLoading: _isUploading,
                  onPressed: _upload,
                  gradientColors: const [Color(0xFF10B981), Color(0xFF059669)],
                ),
                const SizedBox(height: 20.0),
              ],

              // Processing/Result area
              if (_isUploading) ...[
                const Center(
                  child: Column(
                    children: [
                      CircularProgressIndicator(color: Color(0xFF6A11CB)),
                      SizedBox(height: 12.0),
                      Text('Menganalisis baris data dengan model machine learning...', style: TextStyle(color: Colors.grey)),
                    ],
                  ),
                ),
              ],

              if (_results != null) ...[
                // Stats summary of CSV upload
                Container(
                  padding: const EdgeInsets.all(20.0),
                  decoration: BoxDecoration(
                    color: isDark ? const Color(0xFF1E1E2E) : const Color(0xFFF1F5F9),
                    borderRadius: BorderRadius.circular(20.0),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text(
                        'Ringkasan Analisis Batch',
                        style: GoogleFonts.outfit(fontSize: 16.0, fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 16.0),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceAround,
                        children: [
                          _buildSummaryItem('Total Baris', _results!.length.toString(), Colors.blueAccent),
                          _buildSummaryItem('Normal', normalCount.toString(), Colors.green),
                          _buildSummaryItem('Kerusakan', failureCount.toString(), Colors.redAccent),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16.0),
                
                // Table of anomalies detected
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Hasil Deteksi Kerusakan (Failure)',
                        style: GoogleFonts.outfit(fontSize: 15.0, fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 8.0),
                      Expanded(
                        child: ListView.builder(
                          itemCount: _results!.length,
                          itemBuilder: (context, index) {
                            final r = _results![index];
                            final isFailure = r.predictionResult == 'Failure';
                            return Card(
                              margin: const EdgeInsets.only(bottom: 10.0),
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14.0)),
                              color: isDark ? const Color(0xFF111122) : Colors.white,
                              elevation: 1.0,
                              child: ListTile(
                                dense: true,
                                leading: Icon(
                                  isFailure ? Icons.warning_amber_rounded : Icons.check_circle_outline_rounded,
                                  color: isFailure ? Colors.redAccent : Colors.green,
                                  size: 20.0,
                                ),
                                title: Text(
                                  'Mesin ${r.machineName ?? r.machineId} (${r.type})',
                                  style: GoogleFonts.outfit(fontWeight: FontWeight.bold),
                                ),
                                subtitle: Text(
                                  'Status: ${r.predictionResult} - ${r.failureType}',
                                  style: GoogleFonts.outfit(fontSize: 12.0),
                                ),
                                trailing: Text(
                                  '${(r.probability * 100).toStringAsFixed(1)}%',
                                  style: GoogleFonts.outfit(fontWeight: FontWeight.bold),
                                ),
                              ),
                            );
                          },
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSummaryItem(String title, String val, Color col) {
    return Column(
      children: [
        Text(
          val,
          style: GoogleFonts.outfit(fontSize: 22.0, fontWeight: FontWeight.bold, color: col),
        ),
        const SizedBox(height: 4.0),
        Text(
          title,
          style: GoogleFonts.outfit(fontSize: 12.0, color: Colors.grey),
        ),
      ],
    );
  }
}
