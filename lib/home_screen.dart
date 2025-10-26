import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_ml_kit/google_ml_kit.dart';
import 'package:image_picker/image_picker.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  File? _imageFile;
  final picker = ImagePicker();
  String scannedText = '';
  bool isScanning = false;
  bool isExporting = false;
  int wordCount = 0;
  int characterCount = 0;

  Future<void> _pickImage(ImageSource source) async {
    final pickedFile = await picker.pickImage(source: source);
    if (pickedFile != null) {
      setState(() {
        _imageFile = File(pickedFile.path);
        scannedText = '';
        wordCount = 0;
        characterCount = 0;
      });
    }
  }

  void _removeImage() {
    setState(() {
      _imageFile = null;
      scannedText = '';
      wordCount = 0;
      characterCount = 0;
    });
    _showSnackBar('Image removed!', Colors.orange);
  }

  void _updateTextStats(String text) {
    setState(() {
      wordCount = text.trim().isEmpty ? 0 : text.trim().split(RegExp(r'\s+')).length;
      characterCount = text.length;
    });
  }

  Future<void> _scanText() async {
    if (_imageFile == null) return;

    setState(() {
      isScanning = true;
    });

    try {
      final inputImage = InputImage.fromFile(_imageFile!);
      final textRecognizer = TextRecognizer(script: TextRecognitionScript.latin);
      final RecognizedText recognizedText = await textRecognizer.processImage(inputImage);

      String text = recognizedText.text;
      setState(() {
        scannedText = text;
        isScanning = false;
      });

      _updateTextStats(text);
      textRecognizer.close();


    } catch (e) {
      setState(() {
        isScanning = false;
      });
      _showSnackBar('Error scanning text: $e', Colors.red);
    }
  }

  Future<void> _exportToPDF() async {
    if (scannedText.isEmpty) return;

    final pdf = pw.Document();
    pdf.addPage(
      pw.Page(
        build: (pw.Context context) => pw.Text(scannedText),
      ),
    );

    await Printing.layoutPdf(
      onLayout: (PdfPageFormat format) async => pdf.save(),
    );
  }

  void _copyText() {
    if (scannedText.isEmpty) return;
    Clipboard.setData(ClipboardData(text: scannedText));
    _showSnackBar('Text copied to clipboard!', Colors.blue);
  }

  void _clearAll() {
    setState(() {
      _imageFile = null;
      scannedText = '';
      wordCount = 0;
      characterCount = 0;
    });
    _showSnackBar('All data cleared!', Colors.grey);
  }

  void _showSnackBar(String message, Color color) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: color,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      ),
    );
  }

  Widget _buildActionButton({
    required String label,
    required IconData icon,
    required VoidCallback? onPressed,
    required Color color,
    bool isLoading = false,
  }) {
    return Container(
      width: double.infinity,
      height: 50,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12),
        gradient: LinearGradient(
          colors: onPressed != null ? [color, color.withOpacity(0.8)] : [Colors.grey.shade400, Colors.grey.shade500],
        ),
      ),
      child: ElevatedButton(
        onPressed: onPressed,
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.transparent,
          shadowColor: Colors.transparent,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        ),
        child: isLoading
            ? const SizedBox(
          width: 20,
          height: 20,
          child: CircularProgressIndicator(strokeWidth: 2, valueColor: AlwaysStoppedAnimation<Color>(Colors.white)),
        )
            : Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, color: Colors.white, size: 20),
            const SizedBox(width: 8),
            Text(label, style: const TextStyle(color: Colors.white, fontSize: 14, fontWeight: FontWeight.w600)),
          ],
        ),
      ),
    );
  }

  Widget _buildImagePickerButton({
    required String label,
    required IconData icon,
    required VoidCallback onPressed,
    required Color color,
  }) {
    return Expanded(
      child: Container(
        height: 100,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: color.withOpacity(0.3), width: 1.5),
          color: color.withOpacity(0.1),
        ),
        child: InkWell(
          borderRadius: BorderRadius.circular(12),
          onTap: onPressed,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, color: color, size: 28),
              const SizedBox(height: 8),
              Text(label, style: TextStyle(color: color, fontSize: 14, fontWeight: FontWeight.w600)),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF0F4F8),
      appBar: PreferredSize(
        preferredSize: const Size.fromHeight(100),
        child: Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [Color(0xFF667EEA), Color(0xFF764BA2)],
            ),
          ),
          child: SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: Colors.white.withOpacity(0.2),
                        ),
                        child: const Icon(Icons.document_scanner, color: Colors.white, size: 24),
                      ),
                      const SizedBox(width: 12),
                      const Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('Doc Scanner Pro', style: TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold)),
                            Text('Professional Document Scanner', style: TextStyle(color: Colors.white70, fontSize: 12)),
                          ],
                        ),
                      ),

                    ],
                  ),

                ],
              ),
            ),
          ),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            // Image preview with proper aspect ratio
            Container(
              width: double.infinity,
              constraints: const BoxConstraints(
                minHeight: 300,
                maxHeight: 500,
              ),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(16),
                color: Colors.white,
                boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.1), blurRadius: 8, offset: const Offset(0, 4))],
              ),
              child: Stack(
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(16),
                    child: _imageFile != null
                        ? AspectRatio(
                      aspectRatio: 1,
                      child: Image.file(
                        _imageFile!,
                        fit: BoxFit.contain,
                        width: double.infinity,
                      ),
                    )
                        : Container(
                      height: 400,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(16),
                        gradient: LinearGradient(
                          colors: [Colors.blue.withOpacity(0.1), Colors.purple.withOpacity(0.1)],
                        ),
                      ),
                      child: const Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.image_outlined, size: 48, color: Colors.grey),
                            SizedBox(height: 12),
                            Text('No image selected', style: TextStyle(fontSize: 16, color: Colors.grey, fontWeight: FontWeight.w500)),
                            Text('Choose an image to scan text', style: TextStyle(fontSize: 12, color: Colors.grey)),
                          ],
                        ),
                      ),
                    ),
                  ),
                  // Remove button - positioned in top right corner
                  if (_imageFile != null)
                    Positioned(
                      top: 8,
                      right: 8,
                      child: Container(
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: Colors.red.withOpacity(0.9),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withOpacity(0.2),
                              blurRadius: 4,
                              offset: const Offset(0, 2),
                            ),
                          ],
                        ),
                        child: IconButton(
                          icon: const Icon(Icons.close, color: Colors.white, size: 20),
                          onPressed: _removeImage,
                          padding: const EdgeInsets.all(8),
                          constraints: const BoxConstraints(minWidth: 36, minHeight: 36),
                        ),
                      ),
                    ),
                  // Scanning overlay
                  if (isScanning)
                    Container(
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(16),
                        color: Colors.black.withOpacity(0.7),
                      ),
                      child: const Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            CircularProgressIndicator(valueColor: AlwaysStoppedAnimation<Color>(Colors.white)),
                            SizedBox(height: 16),
                            Text('Scanning text...', style: TextStyle(color: Colors.white, fontSize: 16)),
                          ],
                        ),
                      ),
                    ),
                ],
              ),
            ),

            const SizedBox(height: 20),

            // Image picker buttons
            Row(
              children: [
                _buildImagePickerButton(
                  label: 'Gallery',
                  icon: Icons.photo_library,
                  onPressed: () => _pickImage(ImageSource.gallery),
                  color: const Color(0xFF8B5CF6),
                ),
                const SizedBox(width: 12),
                _buildImagePickerButton(
                  label: 'Camera',
                  icon: Icons.camera_alt,
                  onPressed: () => _pickImage(ImageSource.camera),
                  color: const Color(0xFF06B6D4),
                ),
              ],
            ),

            const SizedBox(height: 20),

            // Action buttons
            _buildActionButton(
              label: 'Scan Text',
              icon: Icons.text_fields,
              onPressed: _imageFile != null && !isScanning ? _scanText : null,
              color: const Color(0xFF10B981),
              isLoading: isScanning,
            ),

            const SizedBox(height: 12),

            Row(
              children: [
                Expanded(
                  child: _buildActionButton(
                    label: 'Export PDF',
                    icon: Icons.picture_as_pdf,
                    onPressed: scannedText.isNotEmpty && !isExporting ? _exportToPDF : null,
                    color: const Color(0xFFEF4444),
                    isLoading: isExporting,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _buildActionButton(
                    label: 'Copy Text',
                    icon: Icons.copy,
                    onPressed: scannedText.isNotEmpty ? _copyText : null,
                    color: const Color(0xFF3B82F6),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 20),

            // Scanned text section
            Container(
              width: double.infinity,
              constraints: const BoxConstraints(minHeight: 150),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(16),
                color: Colors.white,
                boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.1), blurRadius: 8, offset: const Offset(0, 4))],
              ),
              child: Column(
                children: [
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: const BoxDecoration(
                      borderRadius: BorderRadius.only(topLeft: Radius.circular(16), topRight: Radius.circular(16)),
                      gradient: LinearGradient(colors: [Color(0xFF667EEA), Color(0xFF764BA2)]),
                    ),
                    child: Row(
                      children: [
                        const Icon(Icons.text_snippet, color: Colors.white, size: 20),
                        const SizedBox(width: 8),
                        const Expanded(
                          child: Text('Scanned Text', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.white)),
                        ),
                        if (scannedText.isNotEmpty)
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(8),
                              color: Colors.white.withOpacity(0.2),
                            ),
                            child: Text('${scannedText.length} chars', style: const TextStyle(color: Colors.white, fontSize: 10)),
                          ),
                      ],
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.all(16),
                    child: scannedText.isEmpty
                        ? const Column(
                      children: [
                        Icon(Icons.text_fields, size: 40, color: Colors.grey),
                        SizedBox(height: 12),
                        Text('Scanned text will appear here', style: TextStyle(fontSize: 14, color: Colors.grey)),
                        Text('Select an image and tap "Scan Text" to begin', style: TextStyle(fontSize: 12, color: Colors.grey)),
                      ],
                    )
                        : SelectableText(
                      scannedText,
                      style: const TextStyle(fontSize: 14, color: Colors.black87, height: 1.5),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}