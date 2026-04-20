import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../main.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  int _currentSection = 0; // 0=Home, 1=Attendance, 2=Leave, 3=Overtime

  // Home / attendance
  Map<String, dynamic>? _todayRecord;
  bool _isCheckingIn = false;

  // Attendance history
  List<dynamic> _attendanceHistory = [];

  // Leave
  List<dynamic> _leaveHistory = [];
  String _selectedLeaveType = 'annual';
  DateTime? _leaveStartDate;
  DateTime? _leaveEndDate;
  final TextEditingController _leaveReasonController = TextEditingController();
  bool _isLoadingLeave = false;

  // Overtime
  List<dynamic> _overtimeHistory = [];
  double _overtimeBalance = 0;
  final TextEditingController _otDateController = TextEditingController();
  final TextEditingController _otHoursController = TextEditingController();
  final TextEditingController _otReasonController = TextEditingController();

  String get _employeeId => currentUser?['id'] as String? ?? '';

  @override
  void initState() {
    super.initState();
    _loadTodayAttendance();
    _loadAttendanceHistory();
    _loadLeaveHistory();
    _loadOvertimeHistory();
    _loadOvertimeBalance();
  }

  @override
  void dispose() {
    _leaveReasonController.dispose();
    _otDateController.dispose();
    _otHoursController.dispose();
    _otReasonController.dispose();
    super.dispose();
  }

  // ---------------------------------------------------------------------------
  // DATA LOADERS
  // ---------------------------------------------------------------------------

  Future<void> _loadTodayAttendance() async {
    try {
      final result = await client.hr.getTodayAttendance(authToken!, _employeeId);
      if (mounted) {
        setState(() => _todayRecord = result != null ? (result as Map<String, dynamic>) : null);
      }
    } catch (_) {}
  }

  Future<void> _loadAttendanceHistory() async {
    try {
      final result = await client.hr.getMyAttendance(authToken!, _employeeId);
      if (mounted) {
        setState(() => _attendanceHistory = (result as List<dynamic>?) ?? []);
      }
    } catch (_) {}
  }

  Future<void> _loadLeaveHistory() async {
    if (mounted) setState(() => _isLoadingLeave = true);
    try {
      final result = await client.hr.getMyLeaves(authToken!, _employeeId);
      if (mounted) {
        setState(() => _leaveHistory = (result as List<dynamic>?) ?? []);
      }
    } catch (_) {
    } finally {
      if (mounted) setState(() => _isLoadingLeave = false);
    }
  }

  Future<void> _loadOvertimeHistory() async {
    try {
      final result = await client.hr.getMyOvertime(authToken!, _employeeId);
      if (mounted) {
        setState(() => _overtimeHistory = (result as List<dynamic>?) ?? []);
      }
    } catch (_) {}
  }

  Future<void> _loadOvertimeBalance() async {
    try {
      final result = await client.hr.getOvertimeBalance(authToken!, _employeeId);
      if (mounted) {
        final data = result as Map<String, dynamic>;
        setState(() {
          // overtime_balance is a PostgreSQL NUMERIC column — comes back as String
          _overtimeBalance = double.tryParse(data['balance']?.toString() ?? '0') ?? 0;
        });
      }
    } catch (_) {}
  }

  // ---------------------------------------------------------------------------
  // ACTIONS
  // ---------------------------------------------------------------------------

  Future<void> _checkIn() async {
    setState(() => _isCheckingIn = true);
    try {
      final result = await client.hr.checkIn(authToken!, _employeeId);
      final data = result as Map<String, dynamic>;
      if (data['success'] == true && mounted) {
        // Reload today's record so the UI reflects check-in status
        await _loadTodayAttendance();
      } else if (mounted) {
        _showSnack(data['message'] as String? ?? 'Check-in failed');
      }
    } catch (e) {
      if (mounted) _showSnack('Network error: $e');
    } finally {
      if (mounted) setState(() => _isCheckingIn = false);
    }
  }

  Future<void> _checkOut() async {
    setState(() => _isCheckingIn = true);
    try {
      final result = await client.hr.checkOut(authToken!, _employeeId);
      final data = result as Map<String, dynamic>;
      if (data['success'] == true && mounted) {
        await _loadTodayAttendance();
      } else if (mounted) {
        _showSnack(data['message'] as String? ?? 'Check-out failed');
      }
    } catch (e) {
      if (mounted) _showSnack('Network error: $e');
    } finally {
      if (mounted) setState(() => _isCheckingIn = false);
    }
  }

  Future<void> _submitLeave() async {
    if (_leaveStartDate == null || _leaveEndDate == null) {
      _showSnack('Please select start and end dates');
      return;
    }
    try {
      final startStr = _leaveStartDate!.toIso8601String().split('T')[0];
      final endStr = _leaveEndDate!.toIso8601String().split('T')[0];
      final empName = currentUser?['name'] as String? ?? '';

      final result = await client.hr.requestLeave(
        authToken!,
        _employeeId,
        empName,
        startStr,
        endStr,
        _selectedLeaveType,
        _leaveReasonController.text,
      );
      final data = result as Map<String, dynamic>;
      if (data['success'] == true) {
        _leaveReasonController.clear();
        setState(() {
          _leaveStartDate = null;
          _leaveEndDate = null;
          _selectedLeaveType = 'annual';
        });
        _loadLeaveHistory();
        _showSnack('Leave request submitted');
      } else {
        _showSnack(data['message'] as String? ?? 'Request failed');
      }
    } catch (e) {
      _showSnack('Network error: $e');
    }
  }

  Future<void> _cancelLeave(String leaveId) async {
    try {
      final result = await client.hr.cancelLeave(authToken!, leaveId);
      final data = result as Map<String, dynamic>;
      if (data['success'] == true) {
        _loadLeaveHistory();
        _showSnack('Leave cancelled');
      } else {
        _showSnack(data['message'] as String? ?? 'Cancel failed');
      }
    } catch (e) {
      _showSnack('Network error: $e');
    }
  }

  Future<void> _logOvertime() async {
    try {
      final empName = currentUser?['name'] as String? ?? '';
      final result = await client.hr.logOvertime(
        authToken!,
        _employeeId,
        empName,
        _otDateController.text,
        double.tryParse(_otHoursController.text) ?? 0,
        _otReasonController.text,
      );
      final data = result as Map<String, dynamic>;
      if (data['success'] == true) {
        _otDateController.clear();
        _otHoursController.clear();
        _otReasonController.clear();
        _loadOvertimeHistory();
        _showSnack('Overtime logged');
      } else {
        _showSnack(data['message'] as String? ?? 'Log failed');
      }
    } catch (e) {
      _showSnack('Network error: $e');
    }
  }

  Future<void> _convertCompOff(String overtimeId) async {
    try {
      final result = await client.hr.convertCompOff(authToken!, overtimeId);
      final data = result as Map<String, dynamic>;
      if (data['success'] == true) {
        _loadOvertimeHistory();
        _loadLeaveHistory();
        _showSnack('Converted to comp-off leave');
      } else {
        _showSnack(data['message'] as String? ?? 'Conversion failed');
      }
    } catch (e) {
      _showSnack('Network error: $e');
    }
  }

  Future<void> _logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('currentUser');
    await prefs.remove('authToken');
    currentUser = null;
    authToken = null;
    if (!mounted) return;
    Navigator.pushReplacementNamed(context, '/login');
  }

  void _showSnack(String message) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message)));
  }

  // ---------------------------------------------------------------------------
  // SECTION BUILDERS
  // ---------------------------------------------------------------------------

  Widget _buildHome() {
    // Note: currentUser keys are camelCase (from Serverpod endpoint map keys)
    final leaveBalance = currentUser?['leaveBalance'] ?? 0;
    final checkedIn = _todayRecord != null && _todayRecord!['checkIn'] != null;
    final checkedOut = _todayRecord != null && _todayRecord!['checkOut'] != null;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Welcome, ${currentUser?['name'] ?? 'Employee'}',
            style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 16),

          // Stats row
          Row(
            children: [
              Expanded(
                child: _statCard(
                  'Leave Balance',
                  '$leaveBalance days',
                  Icons.calendar_today,
                  Colors.blue,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _statCard(
                  'Overtime Balance',
                  '${_overtimeBalance.toStringAsFixed(1)} hrs',
                  Icons.access_time,
                  Colors.orange,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),

          // Today attendance card
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    "Today's Attendance",
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 12),
                  if (_todayRecord == null)
                    const Text('Not checked in yet', style: TextStyle(color: Colors.grey))
                  else ...[
                    Text('Check In: ${_todayRecord!['checkIn'] ?? '-'}'),
                    Text('Check Out: ${_todayRecord!['checkOut'] ?? 'Not yet'}'),
                    const SizedBox(height: 4),
                    _statusBadge(_todayRecord!['status'] as String? ?? ''),
                  ],
                  const SizedBox(height: 12),
                  if (!checkedIn)
                    ElevatedButton.icon(
                      onPressed: _isCheckingIn ? null : _checkIn,
                      icon: const Icon(Icons.login),
                      label: const Text('Check In'),
                      style: ElevatedButton.styleFrom(backgroundColor: Colors.green),
                    )
                  else if (!checkedOut)
                    ElevatedButton.icon(
                      onPressed: _isCheckingIn ? null : _checkOut,
                      icon: const Icon(Icons.logout),
                      label: const Text('Check Out'),
                      style: ElevatedButton.styleFrom(backgroundColor: Colors.orange),
                    )
                  else
                    const Chip(
                      label: Text('Completed'),
                      backgroundColor: Colors.green,
                      labelStyle: TextStyle(color: Colors.white),
                    ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAttendance() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Attendance History',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 12),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: DataTable(
              columns: const [
                DataColumn(label: Text('Date')),
                DataColumn(label: Text('Check In')),
                DataColumn(label: Text('Check Out')),
                DataColumn(label: Text('Status')),
              ],
              rows: _attendanceHistory.map((record) {
                return DataRow(cells: [
                  DataCell(Text(record['date'] as String? ?? '')),
                  DataCell(Text(record['checkIn'] as String? ?? '-')),
                  DataCell(Text(record['checkOut'] as String? ?? '-')),
                  DataCell(_statusBadge(record['status'] as String? ?? '')),
                ]);
              }).toList(),
            ),
          ),
          if (_attendanceHistory.isEmpty)
            const Padding(
              padding: EdgeInsets.all(16),
              child: Text('No attendance records', style: TextStyle(color: Colors.grey)),
            ),
        ],
      ),
    );
  }

  Widget _buildLeave() {
    if (_isLoadingLeave) {
      return const Center(child: CircularProgressIndicator());
    }

    final leaveTypes = ['annual', 'sick', 'personal', 'emergency'];

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Leave balance card
          Card(
            color: Colors.blue[50],
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  const Icon(Icons.calendar_today, color: Colors.blue),
                  const SizedBox(width: 12),
                  Text(
                    'Leave Balance: ${currentUser?['leaveBalance'] ?? 0} days',
                    style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),

          // Leave request form
          const Text(
            'Request Leave',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),

          // Leave type dropdown
          DropdownButtonFormField<String>(
            value: _selectedLeaveType,
            decoration: const InputDecoration(
              labelText: 'Leave Type',
              border: OutlineInputBorder(),
            ),
            items: leaveTypes.map((t) => DropdownMenuItem(value: t, child: Text(t))).toList(),
            onChanged: (v) => setState(() => _selectedLeaveType = v ?? 'annual'),
          ),
          const SizedBox(height: 10),

          // Date pickers row
          Row(
            children: [
              Expanded(
                child: InkWell(
                  onTap: () async {
                    final picked = await showDatePicker(
                      context: context,
                      initialDate: DateTime.now(),
                      firstDate: DateTime(2024),
                      lastDate: DateTime(2027),
                    );
                    if (picked != null) setState(() => _leaveStartDate = picked);
                  },
                  child: InputDecorator(
                    decoration: const InputDecoration(
                      labelText: 'Start Date',
                      border: OutlineInputBorder(),
                    ),
                    child: Text(
                      _leaveStartDate != null
                          ? _leaveStartDate!.toIso8601String().split('T')[0]
                          : 'Select date',
                      style: TextStyle(
                        color: _leaveStartDate != null ? Colors.black : Colors.grey,
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: InkWell(
                  onTap: () async {
                    final picked = await showDatePicker(
                      context: context,
                      initialDate: _leaveStartDate ?? DateTime.now(),
                      firstDate: DateTime(2024),
                      lastDate: DateTime(2027),
                    );
                    if (picked != null) setState(() => _leaveEndDate = picked);
                  },
                  child: InputDecorator(
                    decoration: const InputDecoration(
                      labelText: 'End Date',
                      border: OutlineInputBorder(),
                    ),
                    child: Text(
                      _leaveEndDate != null
                          ? _leaveEndDate!.toIso8601String().split('T')[0]
                          : 'Select date',
                      style: TextStyle(
                        color: _leaveEndDate != null ? Colors.black : Colors.grey,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),

          TextField(
            controller: _leaveReasonController,
            maxLines: 2,
            decoration: const InputDecoration(
              labelText: 'Reason',
              border: OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 12),

          ElevatedButton(
            onPressed: _submitLeave,
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.indigo,
              foregroundColor: Colors.white,
            ),
            child: const Text('Submit Leave Request'),
          ),
          const SizedBox(height: 20),

          // Leave history
          const Text(
            'Leave History',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          ..._leaveHistory.map((leave) => Card(
                margin: const EdgeInsets.only(bottom: 8),
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            '${leave['type']} leave',
                            style: const TextStyle(fontWeight: FontWeight.bold),
                          ),
                          _statusBadge(leave['status'] as String? ?? ''),
                        ],
                      ),
                      Text('${leave['startDate']} → ${leave['endDate']}'),
                      if (leave['reason'] != null) Text('Reason: ${leave['reason']}'),
                      if (leave['status'] == 'pending')
                        TextButton(
                          onPressed: () => _cancelLeave(leave['id'] as String),
                          child: const Text('Cancel', style: TextStyle(color: Colors.red)),
                        ),
                    ],
                  ),
                ),
              )),
          if (_leaveHistory.isEmpty)
            const Text('No leave records', style: TextStyle(color: Colors.grey)),
        ],
      ),
    );
  }

  Widget _buildOvertime() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Overtime balance card
          Card(
            color: Colors.orange[50],
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  const Icon(Icons.access_time, color: Colors.orange),
                  const SizedBox(width: 12),
                  Text(
                    'Overtime Balance: ${_overtimeBalance.toStringAsFixed(1)} hrs',
                    style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),

          // Log overtime form
          const Text(
            'Log Overtime',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),

          TextField(
            controller: _otDateController,
            decoration: const InputDecoration(
              labelText: 'Date (YYYY-MM-DD)',
              border: OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 10),
          TextField(
            controller: _otHoursController,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            decoration: const InputDecoration(
              labelText: 'Hours',
              border: OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 10),
          TextField(
            controller: _otReasonController,
            decoration: const InputDecoration(
              labelText: 'Reason',
              border: OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 12),

          ElevatedButton(
            onPressed: _logOvertime,
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.orange,
              foregroundColor: Colors.white,
            ),
            child: const Text('Log Overtime'),
          ),
          const SizedBox(height: 20),

          // Overtime history
          const Text(
            'Overtime History',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          ..._overtimeHistory.map((ot) {
            final canConvert = ot['status'] == 'approved' && ot['compOffUsed'] != true;
            return Card(
              margin: const EdgeInsets.only(bottom: 8),
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          '${ot['date']} — ${ot['hours']}h',
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                        _statusBadge(ot['status'] as String? ?? ''),
                      ],
                    ),
                    if (ot['reason'] != null) Text('Reason: ${ot['reason']}'),
                    if (canConvert)
                      TextButton.icon(
                        onPressed: () => _convertCompOff(ot['id'] as String),
                        icon: const Icon(Icons.swap_horiz),
                        label: const Text('→ Comp-Off'),
                        style: TextButton.styleFrom(foregroundColor: Colors.purple),
                      ),
                  ],
                ),
              ),
            );
          }),
          if (_overtimeHistory.isEmpty)
            const Text('No overtime records', style: TextStyle(color: Colors.grey)),
        ],
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // HELPERS
  // ---------------------------------------------------------------------------

  Widget _statusBadge(String status) {
    Color color;
    switch (status.toLowerCase()) {
      case 'present':
      case 'approved':
        color = Colors.green;
        break;
      case 'late':
      case 'pending':
        color = Colors.orange;
        break;
      case 'absent':
      case 'rejected':
        color = Colors.red;
        break;
      default:
        color = Colors.grey;
    }
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: color.withOpacity(0.15),
        border: Border.all(color: color),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(
        status.isEmpty ? 'Unknown' : status,
        style: TextStyle(color: color, fontSize: 12, fontWeight: FontWeight.w500),
      ),
    );
  }

  Widget _statCard(String title, String value, IconData icon, Color color) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, color: color, size: 28),
            const SizedBox(height: 8),
            Text(title, style: TextStyle(fontSize: 12, color: Colors.grey[600])),
            Text(
              value,
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: color),
            ),
          ],
        ),
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // BUILD
  // ---------------------------------------------------------------------------

  @override
  Widget build(BuildContext context) {
    const sections = ['Home', 'Attendance', 'Leave', 'Overtime'];

    return Scaffold(
      appBar: AppBar(
        title: Text(sections[_currentSection]),
        backgroundColor: Colors.indigo,
        foregroundColor: Colors.white,
      ),
      drawer: Drawer(
        child: ListView(
          padding: EdgeInsets.zero,
          children: [
            DrawerHeader(
              decoration: const BoxDecoration(color: Colors.indigo),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  const CircleAvatar(
                    backgroundColor: Colors.white,
                    radius: 24,
                    child: Icon(Icons.person, color: Colors.indigo),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    currentUser?['name'] ?? 'Employee',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  Text(
                    currentUser?['email'] ?? '',
                    style: const TextStyle(color: Colors.white70, fontSize: 12),
                  ),
                ],
              ),
            ),
            ListTile(
              leading: const Icon(Icons.home),
              title: const Text('Home'),
              selected: _currentSection == 0,
              onTap: () {
                setState(() => _currentSection = 0);
                Navigator.pop(context);
              },
            ),
            ListTile(
              leading: const Icon(Icons.access_time),
              title: const Text('Attendance'),
              selected: _currentSection == 1,
              onTap: () {
                setState(() => _currentSection = 1);
                Navigator.pop(context);
              },
            ),
            ListTile(
              leading: const Icon(Icons.calendar_today),
              title: const Text('Leave'),
              selected: _currentSection == 2,
              onTap: () {
                setState(() => _currentSection = 2);
                Navigator.pop(context);
              },
            ),
            ListTile(
              leading: const Icon(Icons.work_history),
              title: const Text('Overtime'),
              selected: _currentSection == 3,
              onTap: () {
                setState(() => _currentSection = 3);
                Navigator.pop(context);
              },
            ),
            const Divider(),
            ListTile(
              leading: const Icon(Icons.logout, color: Colors.red),
              title: const Text('Logout', style: TextStyle(color: Colors.red)),
              onTap: _logout,
            ),
          ],
        ),
      ),
      body: _buildCurrentSection(),
    );
  }

  Widget _buildCurrentSection() {
    switch (_currentSection) {
      case 0:
        return _buildHome();
      case 1:
        return _buildAttendance();
      case 2:
        return _buildLeave();
      case 3:
        return _buildOvertime();
      default:
        return _buildHome();
    }
  }
}
