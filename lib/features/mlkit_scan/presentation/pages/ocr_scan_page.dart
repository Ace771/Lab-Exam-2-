import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_mlkit_text_recognition/google_mlkit_text_recognition.dart';
import 'package:image_picker/image_picker.dart';

import '../../../ai_assistant/presentation/pages/ai_assistant_page.dart';
import '../../../auth/domain/entities/app_user.dart';

class OCRScanPage extends StatefulWidget {
  final AppUser currentUser;

  const OCRScanPage({
    super.key,
    required this.currentUser,
  });

  @override
  State<OCRScanPage> createState() => _OCRScanPageState();
}

class _OCRScanPageState extends State<OCRScanPage> {
  final ImagePicker _imagePicker = ImagePicker();
  final TextRecognizer _textRecognizer = TextRecognizer(
    script: TextRecognitionScript.latin,
  );

  XFile? _selectedImage;
  bool _isProcessing = false;
  String _recognizedText = '';
  int _blockCount = 0;
  int _lineCount = 0;
  bool _compactMode = false;

  @override
  void dispose() {
    _textRecognizer.close();
    super.dispose();
  }

  Future<void> _pickFromGallery() async {
    try {
      final image = await _imagePicker.pickImage(
        source: ImageSource.gallery,
        imageQuality: 95,
      );

      if (image == null) return;

      setState(() {
        _selectedImage = image;
        _recognizedText = '';
        _blockCount = 0;
        _lineCount = 0;
      });

      await _processImage();
    } catch (e) {
      _showError('ไม่สามารถเลือกรูปจากแกลเลอรีได้: $e');
    }
  }

  Future<void> _pickFromCamera() async {
    try {
      final image = await _imagePicker.pickImage(
        source: ImageSource.camera,
        imageQuality: 95,
      );

      if (image == null) return;

      setState(() {
        _selectedImage = image;
        _recognizedText = '';
        _blockCount = 0;
        _lineCount = 0;
      });

      await _processImage();
    } catch (e) {
      _showError('ไม่สามารถเปิดกล้องได้: $e');
    }
  }

  Future<void> _processImage() async {
    if (_selectedImage == null) return;

    setState(() {
      _isProcessing = true;
      _recognizedText = '';
      _blockCount = 0;
      _lineCount = 0;
    });

    try {
      final inputImage = InputImage.fromFilePath(_selectedImage!.path);
      final recognizedText = await _textRecognizer.processImage(inputImage);

      int totalLines = 0;
      for (final block in recognizedText.blocks) {
        totalLines += block.lines.length;
      }

      if (!mounted) return;

      setState(() {
        _recognizedText = recognizedText.text.trim();
        _blockCount = recognizedText.blocks.length;
        _lineCount = totalLines;
      });

      if (_recognizedText.isEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('ไม่พบข้อความในภาพนี้'),
          ),
        );
      }
    } catch (e) {
      _showError('เกิดข้อผิดพลาดระหว่างอ่านข้อความ: $e');
    } finally {
      if (!mounted) return;

      setState(() {
        _isProcessing = false;
      });
    }
  }

  Future<void> _copyText() async {
    if (_recognizedText.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('ยังไม่มีข้อความให้คัดลอก'),
        ),
      );
      return;
    }

    await Clipboard.setData(
      ClipboardData(text: _recognizedText),
    );

    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('คัดลอกข้อความแล้ว'),
      ),
    );
  }

  void _sendToAI() {
    if (_recognizedText.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('ยังไม่มีข้อความให้ส่งไป AI'),
        ),
      );
      return;
    }

    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => AIAssistantPage(
          currentUser: widget.currentUser,
          initialText: _recognizedText,
        ),
      ),
    );
  }

  void _clearAll() {
    setState(() {
      _selectedImage = null;
      _recognizedText = '';
      _blockCount = 0;
      _lineCount = 0;
    });
  }

  void _showError(String message) {
    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final hasImage = _selectedImage != null;
    final hasText = _recognizedText.trim().isNotEmpty;

    return Scaffold(
      appBar: AppBar(
        title: const Text('OCR Scan'),
        actions: [
          IconButton(
            tooltip: 'สลับโหมดการ์ด',
            onPressed: () {
              setState(() {
                _compactMode = !_compactMode;
              });
            },
            icon: Icon(
              _compactMode
                  ? Icons.view_agenda_outlined
                  : Icons.view_compact_alt_outlined,
            ),
          ),
          IconButton(
            tooltip: 'ล้างข้อมูล',
            onPressed: _clearAll,
            icon: const Icon(Icons.refresh_rounded),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          AnimatedContainer(
            duration: const Duration(milliseconds: 350),
            curve: Curves.easeInOut,
            padding: EdgeInsets.all(_compactMode ? 16 : 20),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [
                  Color(0xFFEA580C),
                  Color(0xFFF97316),
                ],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(_compactMode ? 18 : 26),
              boxShadow: const [
                BoxShadow(
                  color: Color(0x22F97316),
                  blurRadius: 18,
                  offset: Offset(0, 8),
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(
                  Icons.document_scanner_outlined,
                  color: Colors.white,
                  size: _compactMode ? 34 : 42,
                ),
                SizedBox(height: _compactMode ? 10 : 14),
                Text(
                  'ML Kit OCR Scanner',
                  style: TextStyle(
                    fontSize: _compactMode ? 20 : 24,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 8),
                const Text(
                  'เลือกรูปจากกล้องหรือแกลเลอรี แล้วอ่านข้อความจากภาพด้วย Google ML Kit',
                  style: TextStyle(
                    color: Colors.white70,
                    height: 1.5,
                  ),
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    _StatBadge(
                      label: 'Blocks',
                      value: '$_blockCount',
                    ),
                    const SizedBox(width: 10),
                    _StatBadge(
                      label: 'Lines',
                      value: '$_lineCount',
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'เลือกรูปภาพ',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Expanded(
                        child: ElevatedButton.icon(
                          onPressed: _isProcessing ? null : _pickFromCamera,
                          icon: const Icon(Icons.camera_alt_outlined),
                          label: const Text('Camera'),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFFEA580C),
                            foregroundColor: Colors.white,
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: _isProcessing ? null : _pickFromGallery,
                          icon: const Icon(Icons.photo_library_outlined),
                          label: const Text('Gallery'),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 18),
                  AnimatedContainer(
                    duration: const Duration(milliseconds: 300),
                    height: _compactMode ? 200 : 260,
                    width: double.infinity,
                    decoration: BoxDecoration(
                      color: const Color(0xFFF8FAFC),
                      borderRadius: BorderRadius.circular(18),
                      border: Border.all(
                        color: const Color(0xFFE5E7EB),
                      ),
                    ),
                    child: hasImage
                        ? ClipRRect(
                            borderRadius: BorderRadius.circular(18),
                            child: Image.file(
                              File(_selectedImage!.path),
                              fit: BoxFit.cover,
                            ),
                          )
                        : const Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(
                                Icons.image_search_outlined,
                                size: 64,
                                color: Color(0xFFEA580C),
                              ),
                              SizedBox(height: 12),
                              Text(
                                'ยังไม่ได้เลือกรูปภาพ',
                                style: TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              SizedBox(height: 8),
                              Text(
                                'เลือกจาก Camera หรือ Gallery เพื่อเริ่ม OCR',
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  color: Colors.black54,
                                  height: 1.5,
                                ),
                              ),
                            ],
                          ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 20),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Row(
                    children: [
                      Icon(
                        Icons.text_snippet_outlined,
                        color: Color(0xFFEA580C),
                      ),
                      SizedBox(width: 8),
                      Text(
                        'ข้อความที่อ่านได้',
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  if (_isProcessing)
                    const Center(
                      child: Padding(
                        padding: EdgeInsets.symmetric(vertical: 24),
                        child: CircularProgressIndicator(),
                      ),
                    )
                  else
                    Container(
                      width: double.infinity,
                      constraints: const BoxConstraints(minHeight: 180),
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: hasText
                            ? Colors.white
                            : const Color(0xFFF8FAFC),
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(
                          color: const Color(0xFFE5E7EB),
                        ),
                      ),
                      child: hasText
                          ? SelectableText(
                              _recognizedText,
                              style: const TextStyle(
                                fontSize: 15,
                                height: 1.7,
                              ),
                            )
                          : const Text(
                              'ผลลัพธ์ OCR จะแสดงที่นี่หลังจากเลือกรูปและประมวลผลเสร็จ',
                              style: TextStyle(
                                color: Colors.black54,
                                height: 1.5,
                              ),
                            ),
                    ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: hasText ? _copyText : null,
                          icon: const Icon(Icons.copy_outlined),
                          label: const Text('คัดลอกข้อความ'),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: ElevatedButton.icon(
                          onPressed: hasText ? _sendToAI : null,
                          icon: const Icon(Icons.smart_toy_outlined),
                          label: const Text('ส่งไป AI'),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFF7C3AED),
                            foregroundColor: Colors.white,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _StatBadge extends StatelessWidget {
  final String label;
  final String value;

  const _StatBadge({
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: Colors.white24,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            label,
            style: const TextStyle(
              color: Colors.white70,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(width: 8),
          Text(
            value,
            style: const TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }
}