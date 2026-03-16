import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../../auth/domain/entities/app_user.dart';
import '../../domain/entities/attendance_record.dart';
import '../providers/attendance_providers.dart';

@RoutePage()
class AttendancePage extends ConsumerStatefulWidget {
  final AppUser currentUser;

  const AttendancePage({
    super.key,
    required this.currentUser,
  });

  @override
  ConsumerState<AttendancePage> createState() => _AttendancePageState();
}

class _AttendancePageState extends ConsumerState<AttendancePage> {
  bool _compactMode = false;
  AttendanceLocationType _selectedLocation = AttendanceLocationType.office;
  final TextEditingController _noteController = TextEditingController();

  @override
  void dispose() {
    _noteController.dispose();
    super.dispose();
  }

  String _formatDate(DateTime value) {
    return DateFormat('dd/MM/yyyy').format(value);
  }

  String _formatDateTime(DateTime? value) {
    if (value == null) return '-';
    return DateFormat('dd/MM/yyyy HH:mm').format(value);
  }

  String _formatTime(DateTime? value) {
    if (value == null) return '--:--';
    return DateFormat('HH:mm').format(value);
  }

  String _locationLabel(AttendanceLocationType type) {
    switch (type) {
      case AttendanceLocationType.office:
        return 'Office';
      case AttendanceLocationType.remote:
        return 'Remote';
      case AttendanceLocationType.clientSite:
        return 'Client Site';
    }
  }

  IconData _locationIcon(AttendanceLocationType type) {
    switch (type) {
      case AttendanceLocationType.office:
        return Icons.business_outlined;
      case AttendanceLocationType.remote:
        return Icons.home_work_outlined;
      case AttendanceLocationType.clientSite:
        return Icons.location_on_outlined;
    }
  }

  AttendanceRecord? _todayRecord(List<AttendanceRecord> records) {
    final now = DateTime.now();

    try {
      return records.firstWhere(
        (record) =>
            record.date.year == now.year &&
            record.date.month == now.month &&
            record.date.day == now.day,
      );
    } catch (_) {
      return null;
    }
  }

  bool _hasCheckedInToday(List<AttendanceRecord> records) {
    return _todayRecord(records)?.checkInTime != null;
  }

  bool _hasCheckedOutToday(List<AttendanceRecord> records) {
    return _todayRecord(records)?.checkOutTime != null;
  }

  Future<void> _handleCheckIn() async {
    final controller = ref.read(
      attendanceControllerProvider(widget.currentUser.fullName).notifier,
    );

    await controller.checkIn(
      locationType: _selectedLocation,
      note: _noteController.text.trim(),
    );

    final state = ref.read(
      attendanceControllerProvider(widget.currentUser.fullName),
    );

    if (!mounted) return;

    if (state.errorMessage != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(state.errorMessage!)),
      );
    } else {
      _noteController.clear();
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('เช็กอินเรียบร้อย')),
      );
    }
  }

  Future<void> _handleCheckOut() async {
    final controller = ref.read(
      attendanceControllerProvider(widget.currentUser.fullName).notifier,
    );

    await controller.checkOut();

    final state = ref.read(
      attendanceControllerProvider(widget.currentUser.fullName),
    );

    if (!mounted) return;

    if (state.errorMessage != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(state.errorMessage!)),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('เช็กเอาต์เรียบร้อย')),
      );
    }
  }

  String _statusText(List<AttendanceRecord> records) {
    if (!_hasCheckedInToday(records)) return 'Not Checked In';
    if (_hasCheckedInToday(records) && !_hasCheckedOutToday(records)) {
      return 'Checked In';
    }
    return 'Completed';
  }

  Color _statusColor(List<AttendanceRecord> records) {
    if (!_hasCheckedInToday(records)) return const Color(0xFF6B7280);
    if (_hasCheckedInToday(records) && !_hasCheckedOutToday(records)) {
      return const Color(0xFF2563EB);
    }
    return const Color(0xFF16A34A);
  }

  Duration? _workDuration(AttendanceRecord record) {
    if (record.checkInTime == null || record.checkOutTime == null) return null;
    return record.checkOutTime!.difference(record.checkInTime!);
  }

  String _durationText(Duration? duration) {
    if (duration == null) return '-';
    final hours = duration.inHours;
    final minutes = duration.inMinutes.remainder(60);
    return '${hours}ชม. ${minutes}น.';
  }

  @override
  Widget build(BuildContext context) {
    final attendanceState = ref.watch(
      attendanceControllerProvider(widget.currentUser.fullName),
    );

    final records = attendanceState.records;
    final today = _todayRecord(records);
    final hasCheckedIn = _hasCheckedInToday(records);
    final hasCheckedOut = _hasCheckedOutToday(records);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Attendance'),
        actions: [
          IconButton(
            tooltip: 'สลับขนาดการ์ด',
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
        ],
      ),
      body: attendanceState.isLoading && records.isEmpty
          ? const Center(child: CircularProgressIndicator())
          : ListView(
              padding: const EdgeInsets.all(16),
              children: [
                AnimatedContainer(
                  duration: const Duration(milliseconds: 350),
                  curve: Curves.easeInOut,
                  padding: EdgeInsets.all(_compactMode ? 16 : 20),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [
                        Color(0xFF0F766E),
                        Color(0xFF14B8A6),
                      ],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    borderRadius: BorderRadius.circular(_compactMode ? 18 : 26),
                    boxShadow: const [
                      BoxShadow(
                        color: Color(0x2214B8A6),
                        blurRadius: 18,
                        offset: Offset(0, 8),
                      ),
                    ],
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Icon(
                        Icons.access_time_outlined,
                        color: Colors.white,
                        size: _compactMode ? 34 : 42,
                      ),
                      SizedBox(height: _compactMode ? 10 : 14),
                      Text(
                        'Attendance Management',
                        style: TextStyle(
                          fontSize: _compactMode ? 20 : 24,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'วันนี้: ${_formatDate(DateTime.now())}',
                        style: const TextStyle(
                          color: Colors.white70,
                          height: 1.5,
                        ),
                      ),
                      const SizedBox(height: 10),
                      Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 14,
                              vertical: 10,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.white24,
                              borderRadius: BorderRadius.circular(999),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  Icons.verified_outlined,
                                  size: 16,
                                  color: _statusColor(records),
                                ),
                                const SizedBox(width: 6),
                                Text(
                                  _statusText(records),
                                  style: TextStyle(
                                    color: _statusColor(records),
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),
                if (attendanceState.errorMessage != null)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 16),
                    child: Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: const Color(0xFFFEF2F2),
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: const Color(0xFFFECACA)),
                      ),
                      child: Text(
                        attendanceState.errorMessage!,
                        style: const TextStyle(color: Color(0xFFB42318)),
                      ),
                    ),
                  ),
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(18),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'ลงเวลาวันนี้',
                          style: TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'พนักงาน: ${widget.currentUser.fullName}',
                          style: const TextStyle(
                            color: Colors.black54,
                            height: 1.5,
                          ),
                        ),
                        const SizedBox(height: 18),
                        DropdownButtonFormField<AttendanceLocationType>(
                          value: _selectedLocation,
                          decoration: const InputDecoration(
                            labelText: 'สถานที่ทำงาน',
                            prefixIcon: Icon(Icons.place_outlined),
                          ),
                          items: AttendanceLocationType.values.map((type) {
                            return DropdownMenuItem(
                              value: type,
                              child: Text(_locationLabel(type)),
                            );
                          }).toList(),
                          onChanged: (value) {
                            if (value != null) {
                              setState(() {
                                _selectedLocation = value;
                              });
                            }
                          },
                        ),
                        const SizedBox(height: 16),
                        TextFormField(
                          controller: _noteController,
                          maxLines: 3,
                          decoration: const InputDecoration(
                            labelText: 'หมายเหตุ',
                            hintText: 'เช่น ทำงานที่สำนักงานใหญ่ / remote support',
                            alignLabelWithHint: true,
                            prefixIcon: Icon(Icons.sticky_note_2_outlined),
                          ),
                        ),
                        const SizedBox(height: 18),
                        Row(
                          children: [
                            Expanded(
                              child: ElevatedButton.icon(
                                onPressed:
                                    (hasCheckedIn || attendanceState.isLoading)
                                        ? null
                                        : _handleCheckIn,
                                icon: const Icon(Icons.login_rounded),
                                label: const Text('Check In'),
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: const Color(0xFF0F766E),
                                  foregroundColor: Colors.white,
                                ),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: OutlinedButton.icon(
                                onPressed:
                                    (hasCheckedIn &&
                                            !hasCheckedOut &&
                                            !attendanceState.isLoading)
                                        ? _handleCheckOut
                                        : null,
                                icon: const Icon(Icons.logout_rounded),
                                label: const Text('Check Out'),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 18),
                        AnimatedContainer(
                          duration: const Duration(milliseconds: 300),
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: const Color(0xFFF8FAFC),
                            borderRadius: BorderRadius.circular(18),
                            border: Border.all(
                              color: const Color(0xFFE5E7EB),
                            ),
                          ),
                          child: Row(
                            children: [
                              Expanded(
                                child: _TodayInfoItem(
                                  label: 'Check In',
                                  value: _formatTime(today?.checkInTime),
                                  icon: Icons.login_rounded,
                                ),
                              ),
                              Expanded(
                                child: _TodayInfoItem(
                                  label: 'Check Out',
                                  value: _formatTime(today?.checkOutTime),
                                  icon: Icons.logout_rounded,
                                ),
                              ),
                              Expanded(
                                child: _TodayInfoItem(
                                  label: 'Location',
                                  value: today == null
                                      ? '-'
                                      : _locationLabel(today.locationType),
                                  icon: Icons.place_outlined,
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
                const Text(
                  'ประวัติการลงเวลา',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 12),
                if (records.isEmpty)
                  const _EmptyAttendanceView()
                else
                  ...records.map(
                    (record) => Padding(
                      padding: const EdgeInsets.only(bottom: 14),
                      child: Container(
                        padding: EdgeInsets.all(_compactMode ? 14 : 18),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(
                            _compactMode ? 18 : 22,
                          ),
                          boxShadow: const [
                            BoxShadow(
                              color: Color(0x12000000),
                              blurRadius: 10,
                              offset: Offset(0, 4),
                            ),
                          ],
                        ),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            AnimatedContainer(
                              duration: const Duration(milliseconds: 300),
                              width: _compactMode ? 44 : 52,
                              height: _compactMode ? 44 : 52,
                              decoration: BoxDecoration(
                                color: const Color(0xFFCCFBF1),
                                borderRadius: BorderRadius.circular(16),
                              ),
                              child: Icon(
                                _locationIcon(record.locationType),
                                color: const Color(0xFF0F766E),
                              ),
                            ),
                            const SizedBox(width: 14),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    _formatDate(record.date),
                                    style: TextStyle(
                                      fontSize: _compactMode ? 16 : 18,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  const SizedBox(height: 6),
                                  Text(
                                    'Location: ${_locationLabel(record.locationType)}',
                                    style: const TextStyle(
                                      color: Colors.black54,
                                    ),
                                  ),
                                  const SizedBox(height: 6),
                                  Text(
                                    'Check In: ${_formatDateTime(record.checkInTime)}',
                                    style: const TextStyle(
                                      color: Colors.black54,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    'Check Out: ${_formatDateTime(record.checkOutTime)}',
                                    style: const TextStyle(
                                      color: Colors.black54,
                                    ),
                                  ),
                                  const SizedBox(height: 6),
                                  Text(
                                    'Work Duration: ${_durationText(_workDuration(record))}',
                                    style: const TextStyle(
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                  const SizedBox(height: 10),
                                  Text(
                                    'Note: ${record.note}',
                                    maxLines: _compactMode ? 1 : 2,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(
                                      height: 1.4,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
              ],
            ),
    );
  }
}

class _TodayInfoItem extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;

  const _TodayInfoItem({
    required this.label,
    required this.value,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Icon(icon, color: const Color(0xFF0F766E)),
        const SizedBox(height: 8),
        Text(
          value,
          textAlign: TextAlign.center,
          style: const TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 14,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          label,
          textAlign: TextAlign.center,
          style: const TextStyle(
            color: Colors.black54,
            fontSize: 12,
          ),
        ),
      ],
    );
  }
}

class _EmptyAttendanceView extends StatelessWidget {
  const _EmptyAttendanceView();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(22),
      ),
      child: const Column(
        children: [
          Icon(
            Icons.history_toggle_off_outlined,
            size: 64,
            color: Color(0xFF0F766E),
          ),
          SizedBox(height: 14),
          Text(
            'ยังไม่มีประวัติการลงเวลา',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
            ),
          ),
          SizedBox(height: 8),
          Text(
            'เริ่มต้นด้วยการเช็กอินเพื่อสร้างข้อมูลการลงเวลาวันนี้',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: Colors.black54,
              height: 1.5,
            ),
          ),
        ],
      ),
    );
  }
}