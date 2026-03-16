import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:uuid/uuid.dart';

import '../../domain/entities/leave_request.dart';

class LeaveFormPage extends StatefulWidget {
  final String employeeName;

  const LeaveFormPage({
    super.key,
    required this.employeeName,
  });

  @override
  State<LeaveFormPage> createState() => _LeaveFormPageState();
}

class _LeaveFormPageState extends State<LeaveFormPage> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();

  LeaveType _selectedLeaveType = LeaveType.sick;
  DateTime? _startDate;
  DateTime? _endDate;
  final TextEditingController _reasonController = TextEditingController();

  @override
  void dispose() {
    _reasonController.dispose();
    super.dispose();
  }

  String _leaveTypeLabel(LeaveType type) {
    switch (type) {
      case LeaveType.sick:
        return 'ลาป่วย';
      case LeaveType.personal:
        return 'ลากิจ';
      case LeaveType.vacation:
        return 'ลาพักร้อน';
      case LeaveType.workFromSite:
        return 'Work From Site';
    }
  }

  Future<void> _pickStartDate() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: _startDate ?? now,
      firstDate: DateTime(now.year - 1),
      lastDate: DateTime(now.year + 2),
    );

    if (picked != null) {
      setState(() {
        _startDate = picked;
        if (_endDate != null && _endDate!.isBefore(_startDate!)) {
          _endDate = _startDate;
        }
      });
    }
  }

  Future<void> _pickEndDate() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: _endDate ?? _startDate ?? now,
      firstDate: _startDate ?? DateTime(now.year - 1),
      lastDate: DateTime(now.year + 2),
    );

    if (picked != null) {
      setState(() {
        _endDate = picked;
      });
    }
  }

  String _formatDate(DateTime? date) {
    if (date == null) return 'เลือกวันที่';
    return DateFormat('dd/MM/yyyy').format(date);
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;

    if (_startDate == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('กรุณาเลือกวันเริ่มลา')),
      );
      return;
    }

    if (_endDate == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('กรุณาเลือกวันสิ้นสุดลา')),
      );
      return;
    }

    if (_endDate!.isBefore(_startDate!)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('วันสิ้นสุดลาต้องไม่ก่อนวันเริ่มลา')),
      );
      return;
    }

    final leave = LeaveRequest(
      id: const Uuid().v4(),
      employeeName: widget.employeeName,
      leaveType: _selectedLeaveType,
      startDate: _startDate!,
      endDate: _endDate!,
      reason: _reasonController.text.trim(),
      status: LeaveStatus.pending,
      createdAt: DateTime.now(),
    );

    Navigator.of(context).pop(leave);
  }

  @override
  Widget build(BuildContext context) {
    final dateTextStyle = const TextStyle(
      fontSize: 15,
      fontWeight: FontWeight.w500,
    );

    return Scaffold(
      appBar: AppBar(
        title: const Text('สร้างคำขอลา'),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Card(
              child: Padding(
                padding: const EdgeInsets.all(18),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'ข้อมูลการลา',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'ผู้ยื่นคำขอ: ${widget.employeeName}',
                      style: const TextStyle(
                        color: Colors.black54,
                        height: 1.5,
                      ),
                    ),
                    const SizedBox(height: 20),
                    DropdownButtonFormField<LeaveType>(
                      value: _selectedLeaveType,
                      decoration: const InputDecoration(
                        labelText: 'ประเภทการลา',
                        prefixIcon: Icon(Icons.category_outlined),
                      ),
                      items: LeaveType.values.map((type) {
                        return DropdownMenuItem(
                          value: type,
                          child: Text(_leaveTypeLabel(type)),
                        );
                      }).toList(),
                      onChanged: (value) {
                        if (value != null) {
                          setState(() {
                            _selectedLeaveType = value;
                          });
                        }
                      },
                    ),
                    const SizedBox(height: 16),
                    InkWell(
                      borderRadius: BorderRadius.circular(16),
                      onTap: _pickStartDate,
                      child: InputDecorator(
                        decoration: const InputDecoration(
                          labelText: 'วันเริ่มลา',
                          prefixIcon: Icon(Icons.calendar_today_outlined),
                        ),
                        child: Text(
                          _formatDate(_startDate),
                          style: dateTextStyle,
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    InkWell(
                      borderRadius: BorderRadius.circular(16),
                      onTap: _pickEndDate,
                      child: InputDecorator(
                        decoration: const InputDecoration(
                          labelText: 'วันสิ้นสุดลา',
                          prefixIcon: Icon(Icons.event_outlined),
                        ),
                        child: Text(
                          _formatDate(_endDate),
                          style: dateTextStyle,
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: _reasonController,
                      maxLines: 5,
                      decoration: const InputDecoration(
                        labelText: 'เหตุผลการลา',
                        hintText: 'กรอกรายละเอียดเหตุผลการลา',
                        alignLabelWithHint: true,
                        prefixIcon: Icon(Icons.edit_note_outlined),
                      ),
                      validator: (value) {
                        if (value == null || value.trim().isEmpty) {
                          return 'กรุณากรอกเหตุผลการลา';
                        }

                        if (value.trim().length < 10) {
                          return 'เหตุผลการลาต้องมีอย่างน้อย 10 ตัวอักษร';
                        }

                        return null;
                      },
                    ),
                    const SizedBox(height: 24),
                    ElevatedButton.icon(
                      onPressed: _submit,
                      icon: const Icon(Icons.save_outlined),
                      label: const Text('บันทึกคำขอลา'),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}