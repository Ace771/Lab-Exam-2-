import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../auth/domain/entities/app_user.dart';
import '../providers/ai_assistant_providers.dart';

enum AITaskType {
  summarize,
  translateToEnglish,
  translateToThai,
  improveMessage,
}

@RoutePage()
class AIAssistantPage extends ConsumerStatefulWidget {
  final AppUser currentUser;
  final String? initialText;

  const AIAssistantPage({
    super.key,
    required this.currentUser,
    this.initialText,
  });

  @override
  ConsumerState<AIAssistantPage> createState() => _AIAssistantPageState();
}

class _AIAssistantPageState extends ConsumerState<AIAssistantPage> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  late final TextEditingController _inputController;

  AITaskType _selectedTask = AITaskType.summarize;

  @override
  void initState() {
    super.initState();
    _inputController = TextEditingController(
      text: widget.initialText ?? '',
    );
  }

  @override
  void dispose() {
    _inputController.dispose();
    super.dispose();
  }

  String _taskLabel(AITaskType type) {
    switch (type) {
      case AITaskType.summarize:
        return 'สรุปข้อความ';
      case AITaskType.translateToEnglish:
        return 'แปลไทย → อังกฤษ';
      case AITaskType.translateToThai:
        return 'แปลอังกฤษ → ไทย';
      case AITaskType.improveMessage:
        return 'ปรับข้อความให้เป็นทางการ';
    }
  }

  IconData _taskIcon(AITaskType type) {
    switch (type) {
      case AITaskType.summarize:
        return Icons.summarize_outlined;
      case AITaskType.translateToEnglish:
        return Icons.translate_outlined;
      case AITaskType.translateToThai:
        return Icons.g_translate_outlined;
      case AITaskType.improveMessage:
        return Icons.auto_fix_high_outlined;
    }
  }

  String _buildPrompt({
    required AITaskType task,
    required String input,
    required String employeeName,
  }) {
    switch (task) {
      case AITaskType.summarize:
        return '''
คุณคือ AI Assistant ของระบบ HRIS
หน้าที่คือสรุปข้อความให้สั้น กระชับ และเข้าใจง่าย
ตอบเป็นภาษาไทยเท่านั้น
ไม่ต้องมีคำนำเกินจำเป็น

ข้อความจากพนักงาน: $employeeName

ข้อความต้นฉบับ:
$input
''';

      case AITaskType.translateToEnglish:
        return '''
You are an HRIS AI assistant.
Translate the following Thai text into professional and natural English.
Keep the meaning accurate.
Return only the translated result.

Thai text:
$input
''';

      case AITaskType.translateToThai:
        return '''
คุณคือ AI Assistant ของระบบ HRIS
กรุณาแปลข้อความภาษาอังกฤษต่อไปนี้เป็นภาษาไทยแบบเป็นธรรมชาติและชัดเจน
ตอบเฉพาะข้อความแปลเท่านั้น

ข้อความภาษาอังกฤษ:
$input
''';

      case AITaskType.improveMessage:
        return '''
คุณคือ AI Assistant ของระบบ HRIS
ช่วยปรับข้อความต่อไปนี้ให้สุภาพ เป็นทางการ และเหมาะสำหรับใช้ในงาน HR หรือในองค์กร
ตอบเป็นภาษาไทย
ตอบเฉพาะข้อความที่ปรับปรุงแล้ว

ข้อความต้นฉบับ:
$input
''';
    }
  }

  void _fillExample() {
    switch (_selectedTask) {
      case AITaskType.summarize:
        _inputController.text =
            'ผมขอลาเนื่องจากต้องพาแม่ไปตรวจสุขภาพที่โรงพยาบาล และอาจต้องใช้เวลาในการดูแลระหว่างวัน จึงไม่สามารถเข้าทำงานได้ตามปกติ';
        break;
      case AITaskType.translateToEnglish:
        _inputController.text =
            'วันนี้ผมได้แก้ไขข้อผิดพลาดของระบบลงเวลา และปรับปรุงหน้าจอแดชบอร์ดให้ใช้งานง่ายขึ้น';
        break;
      case AITaskType.translateToThai:
        _inputController.text =
            'I would like to request leave because I need to take my mother to the hospital for a medical check-up.';
        break;
      case AITaskType.improveMessage:
        _inputController.text =
            'ขอลา 1 วันครับ เพราะมีธุระส่วนตัวสำคัญ และอาจไม่สะดวกตอบข้อความตลอดวัน';
        break;
    }

    ref.read(aiAssistantControllerProvider.notifier).clear();
    setState(() {});
  }

  Future<void> _submit() async {
    FocusScope.of(context).unfocus();

    if (!_formKey.currentState!.validate()) return;

    final prompt = _buildPrompt(
      task: _selectedTask,
      input: _inputController.text.trim(),
      employeeName: widget.currentUser.fullName,
    );

    await ref.read(aiAssistantControllerProvider.notifier).generateText(
          prompt: prompt,
        );

    final state = ref.read(aiAssistantControllerProvider);

    if (!mounted) return;

    if (state.errorMessage != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(state.errorMessage!)),
      );
    }
  }

  void _clearAll() {
    _inputController.clear();
    ref.read(aiAssistantControllerProvider.notifier).clear();
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final aiState = ref.watch(aiAssistantControllerProvider);
    final hasResult = aiState.result.trim().isNotEmpty;

    return Scaffold(
      appBar: AppBar(
        title: const Text('AI Assistant'),
        actions: [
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
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [
                  Color(0xFF7C3AED),
                  Color(0xFFA855F7),
                ],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(26),
              boxShadow: const [
                BoxShadow(
                  color: Color(0x22A855F7),
                  blurRadius: 18,
                  offset: Offset(0, 8),
                ),
              ],
            ),
            child: const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(
                  Icons.smart_toy_outlined,
                  color: Colors.white,
                  size: 42,
                ),
                SizedBox(height: 14),
                Text(
                  'HRIS AI Assistant',
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
                SizedBox(height: 8),
                Text(
                  'ช่วยสรุปข้อความ แปลภาษา และปรับข้อความให้เหมาะกับการใช้งานในองค์กร',
                  style: TextStyle(
                    color: Colors.white70,
                    height: 1.5,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(18),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'เลือกงานที่ต้องการ',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 16),
                    DropdownButtonFormField<AITaskType>(
                      value: _selectedTask,
                      decoration: const InputDecoration(
                        labelText: 'ประเภทงาน AI',
                        prefixIcon: Icon(Icons.tune_outlined),
                      ),
                      items: AITaskType.values.map((task) {
                        return DropdownMenuItem(
                          value: task,
                          child: Row(
                            children: [
                              Icon(
                                _taskIcon(task),
                                size: 18,
                                color: Colors.deepPurple,
                              ),
                              const SizedBox(width: 8),
                              Text(_taskLabel(task)),
                            ],
                          ),
                        );
                      }).toList(),
                      onChanged: (value) {
                        if (value != null) {
                          setState(() {
                            _selectedTask = value;
                          });
                          ref.read(aiAssistantControllerProvider.notifier).clear();
                        }
                      },
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: _inputController,
                      maxLines: 7,
                      decoration: const InputDecoration(
                        labelText: 'ข้อความต้นฉบับ',
                        hintText: 'กรอกข้อความที่ต้องการให้ AI ประมวลผล',
                        alignLabelWithHint: true,
                        prefixIcon: Icon(Icons.article_outlined),
                      ),
                      validator: (value) {
                        if (value == null || value.trim().isEmpty) {
                          return 'กรุณากรอกข้อความ';
                        }
                        if (value.trim().length < 10) {
                          return 'ข้อความต้องมีอย่างน้อย 10 ตัวอักษร';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 14),
                    Row(
                      children: [
                        Expanded(
                          child: OutlinedButton.icon(
                            onPressed: _fillExample,
                            icon: const Icon(Icons.auto_awesome_outlined),
                            label: const Text('ใส่ข้อความตัวอย่าง'),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: ElevatedButton.icon(
                            onPressed: aiState.isLoading ? null : _submit,
                            icon: aiState.isLoading
                                ? const SizedBox(
                                    width: 18,
                                    height: 18,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2.2,
                                      color: Colors.white,
                                    ),
                                  )
                                : const Icon(Icons.send_rounded),
                            label: Text(
                              aiState.isLoading ? 'กำลังประมวลผล...' : 'ส่งให้ AI',
                            ),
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
          ),
          const SizedBox(height: 20),
          AnimatedContainer(
            duration: const Duration(milliseconds: 300),
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: hasResult ? Colors.white : const Color(0xFFF8FAFC),
              borderRadius: BorderRadius.circular(22),
              border: Border.all(
                color: const Color(0xFFE5E7EB),
              ),
              boxShadow: hasResult
                  ? const [
                      BoxShadow(
                        color: Color(0x12000000),
                        blurRadius: 10,
                        offset: Offset(0, 4),
                      ),
                    ]
                  : null,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Row(
                  children: [
                    Icon(
                      Icons.tips_and_updates_outlined,
                      color: Color(0xFF7C3AED),
                    ),
                    SizedBox(width: 8),
                    Text(
                      'ผลลัพธ์จาก AI',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                if (aiState.isLoading)
                  const Center(
                    child: Padding(
                      padding: EdgeInsets.symmetric(vertical: 18),
                      child: CircularProgressIndicator(),
                    ),
                  )
                else if (hasResult)
                  SelectableText(
                    aiState.result,
                    style: const TextStyle(
                      fontSize: 15,
                      height: 1.7,
                    ),
                  )
                else
                  const Text(
                    'ยังไม่มีผลลัพธ์ กรุณากรอกข้อความแล้วกด "ส่งให้ AI"',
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
    );
  }
}