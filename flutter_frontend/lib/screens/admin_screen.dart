import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../main.dart';

class AdminScreen extends StatefulWidget {
  const AdminScreen({super.key});

  @override
  State<AdminScreen> createState() => _AdminScreenState();
}

class _AdminScreenState extends State<AdminScreen> {
  int _currentSection = 0; // 0=Overview,1=Employees,2=Leave,3=Overtime,4=Report

  // Overview
  Map<String, dynamic>? _summary;

  // Employees
  List<dynamic> _employees = [];
  bool _showAddEmployeeForm = false;
  final TextEditingController _addNameController = TextEditingController();
  final TextEditingController _addEmailController = TextEditingController();
  final TextEditingController _addPasswordController = TextEditingController();
  final TextEditingController _addSalaryController = TextEditingController();
  String _addDepartment = 'Tech Dev';
  String _addRole = 'employee';

  // Leave approvals
  List<dynamic> _allLeaves = [];

  // Overtime approvals
  List<dynamic> _allOvertime = [];

  // Monthly report
  List<dynamic> _monthlyReport = [];
  int _reportMonth = DateTime.now().month;
  int _reportYear = DateTime.now().year;

  @override
  void initState() {
    super.initState();
    _loadSummary();
    _loadEmployees();
    _loadLeaves();
    _loadOvertime();
    _loadMonthlyReport();
  }

  @override
  void dispose() {
    _addNameController.dispose();
    _addEmailController.dispose();
    _addPasswordController.dispose();
    _addSalaryController.dispose();
    super.dispose();
  }

  // ---------------------------------------------------------------------------
  // DATA LOADERS
  // ---------------------------------------------------------------------------

  Future<void> _loadSummary() async {
    try {
      final result = await client.hr.getSummary(authToken!);
      if (mounted) {
        setState(() => _summary = result as Map<String, dynamic>?);
      }
    } catch (_) {}
  }

  Future<void> _loadEmployees() async {
    try {
      final result = await client.hr.getEmployees(authToken!);
      if (mounted) {
        setState(() => _employees = (result as List<dynamic>?) ?? []);
      }
    } catch (_) {}
  }

  Future<void> _loadLeaves() async {
    try {
      final result = await client.hr.getAllLeaves(authToken!);
      if (mounted) {
        setState(() => _allLeaves = (result as List<dynamic>?) ?? []);
      }
    } catch (_) {}
  }

  Future<void> _loadOvertime() async {
    try {
      final result = await client.hr.getAllOvertime(authToken!);
      if (mounted) {
        setState(() => _allOvertime = (result as List<dynamic>?) ?? []);
      }
    } catch (_) {}
  }

  Future<void> _loadMonthlyReport() async {
    try {
      final result = await client.hr.getMonthlyReport(authToken!, _reportMonth, _reportYear);
      if (mounted) {
        final data = result as Map<String, dynamic>;
        setState(() => _monthlyReport = (data['employees'] as List<dynamic>?) ?? []);
      }
    } catch (_) {}
  }

  // ---------------------------------------------------------------------------
  // ACTIONS
  // ---------------------------------------------------------------------------

  Future<void> _addEmployee() async {
    try {
      final result = await client.hr.addEmployee(
        authToken!,
        _addNameController.text,
        _addEmailController.text,
        _addPasswordController.text,
        _addDepartment,
        _addRole,
        double.tryParse(_addSalaryController.text) ?? 0,
        14, // default leave balance
      );
      final data = result as Map<String, dynamic>;
      if (data['success'] == true) {
        _addNameController.clear();
        _addEmailController.clear();
        _addPasswordController.clear();
        _addSalaryController.clear();
        setState(() => _showAddEmployeeForm = false);
        _loadEmployees();
        _showSnack('Employee added');
      } else {
        _showSnack(data['message'] as String? ?? 'Failed to add employee');
      }
    } catch (e) {
      _showSnack('Network error: $e');
    }
  }

  void _editEmployee(Map<String, dynamic> emp) {
    final salaryCtrl = TextEditingController(text: '${emp['salary'] ?? ''}');
    final leaveCtrl = TextEditingController(text: '${emp['leaveBalance'] ?? ''}');

    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('Edit ${emp['name']}'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: salaryCtrl,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(labelText: 'Salary', border: OutlineInputBorder()),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: leaveCtrl,
              keyboardType: TextInputType.number,
              decoration:
                  const InputDecoration(labelText: 'Leave Balance', border: OutlineInputBorder()),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(ctx);
              _submitEdit(
                emp,
                double.tryParse(salaryCtrl.text) ?? 0,
                int.tryParse(leaveCtrl.text) ?? 0,
              );
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );
  }

  Future<void> _submitEdit(Map<String, dynamic> emp, double salary, int leaveBalance) async {
    try {
      // Pass existing values for fields not being edited
      final result = await client.hr.updateEmployee(
        authToken!,
        emp['id'] as String,
        emp['name'] as String,
        emp['department'] as String? ?? '',
        emp['role'] as String,
        salary,
        leaveBalance,
        emp['isActive'] as bool? ?? true,
        emp['phone'] as String?,
        emp['address'] as String?,
      );
      final data = result as Map<String, dynamic>;
      if (data['success'] == true) {
        _loadEmployees();
        _showSnack('Employee updated');
      } else {
        _showSnack(data['message'] as String? ?? 'Update failed');
      }
    } catch (e) {
      _showSnack('Network error: $e');
    }
  }

  Future<void> _deactivateEmployee(String empId) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Deactivate Employee'),
        content: const Text('Are you sure you want to deactivate this employee?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancel')),
          ElevatedButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            child: const Text('Deactivate', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
    if (confirmed != true) return;
    try {
      final result = await client.hr.deactivateEmployee(authToken!, empId);
      final data = result as Map<String, dynamic>;
      if (data['success'] == true) {
        _loadEmployees();
        _showSnack('Employee deactivated');
      } else {
        _showSnack(data['message'] as String? ?? 'Deactivate failed');
      }
    } catch (e) {
      _showSnack('Network error: $e');
    }
  }

  Future<void> _approveLeave(String leaveId, String action) async {
    String? comments;
    if (action == 'rejected') {
      comments = await showDialog<String>(
        context: context,
        builder: (ctx) {
          final ctrl = TextEditingController();
          return AlertDialog(
            title: const Text('Rejection Reason'),
            content: TextField(
              controller: ctrl,
              decoration: const InputDecoration(labelText: 'Comments'),
            ),
            actions: [
              TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
              ElevatedButton(
                onPressed: () => Navigator.pop(ctx, ctrl.text),
                child: const Text('Reject'),
              ),
            ],
          );
        },
      );
      if (comments == null) return; // cancelled
    }
    try {
      final result = await client.hr.approveLeave(
        authToken!,
        leaveId,
        action,
        comments: comments,
      );
      final data = result as Map<String, dynamic>;
      if (data['success'] == true) {
        _loadLeaves();
        _showSnack('Leave $action');
      } else {
        _showSnack(data['message'] as String? ?? 'Action failed');
      }
    } catch (e) {
      _showSnack('Network error: $e');
    }
  }

  Future<void> _approveOvertime(String overtimeId, String action) async {
    try {
      final result = await client.hr.approveOvertime(authToken!, overtimeId, action);
      final data = result as Map<String, dynamic>;
      if (data['success'] == true) {
        _loadOvertime();
        _showSnack('Overtime $action');
      } else {
        _showSnack(data['message'] as String? ?? 'Action failed');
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

  Widget _buildOverview() {
    if (_summary == null) {
      return const Center(child: Text('Loading summary...', style: TextStyle(color: Colors.grey)));
    }

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Overview',
            style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 16),
          Wrap(
            spacing: 12,
            runSpacing: 12,
            children: [
              _summaryCard('Total Employees', '${_summary!['totalEmployees'] ?? 0}', Icons.people,
                  Colors.blue),
              _summaryCard('Active Employees', '${_summary!['activeEmployees'] ?? 0}',
                  Icons.check_circle, Colors.green),
              _summaryCard('Today Attendance', '${_summary!['todayAttendance'] ?? 0}', Icons.login,
                  Colors.orange),
              _summaryCard('Pending Leaves', '${_summary!['pendingLeaves'] ?? 0}', Icons.pending,
                  Colors.purple),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildEmployees() {
    final depts = [
      'Tech Dev',
      'Project Management',
      'HR & General Affairs',
      'Creative',
      'Commercial',
    ];

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Employees',
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
              ),
              ElevatedButton.icon(
                onPressed: () => setState(() => _showAddEmployeeForm = !_showAddEmployeeForm),
                icon: Icon(_showAddEmployeeForm ? Icons.close : Icons.add),
                label: Text(_showAddEmployeeForm ? 'Cancel' : 'Add Employee'),
                style: ElevatedButton.styleFrom(backgroundColor: Colors.indigo),
              ),
            ],
          ),

          // Add employee form
          if (_showAddEmployeeForm) ...[
            const SizedBox(height: 16),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Add New Employee',
                        style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                    const SizedBox(height: 12),
                    TextField(
                      controller: _addNameController,
                      decoration:
                          const InputDecoration(labelText: 'Name', border: OutlineInputBorder()),
                    ),
                    const SizedBox(height: 10),
                    TextField(
                      controller: _addEmailController,
                      decoration:
                          const InputDecoration(labelText: 'Email', border: OutlineInputBorder()),
                    ),
                    const SizedBox(height: 10),
                    TextField(
                      controller: _addPasswordController,
                      obscureText: true,
                      decoration: const InputDecoration(
                          labelText: 'Password', border: OutlineInputBorder()),
                    ),
                    const SizedBox(height: 10),
                    TextField(
                      controller: _addSalaryController,
                      keyboardType: TextInputType.number,
                      decoration:
                          const InputDecoration(labelText: 'Salary', border: OutlineInputBorder()),
                    ),
                    const SizedBox(height: 10),
                    DropdownButtonFormField<String>(
                      value: _addDepartment,
                      decoration: const InputDecoration(
                          labelText: 'Department', border: OutlineInputBorder()),
                      items: depts.map((d) => DropdownMenuItem(value: d, child: Text(d))).toList(),
                      onChanged: (v) => setState(() => _addDepartment = v ?? 'Tech Dev'),
                    ),
                    const SizedBox(height: 10),
                    DropdownButtonFormField<String>(
                      value: _addRole,
                      decoration:
                          const InputDecoration(labelText: 'Role', border: OutlineInputBorder()),
                      items: const [
                        DropdownMenuItem(value: 'employee', child: Text('Employee')),
                        DropdownMenuItem(value: 'manager', child: Text('Manager')),
                        DropdownMenuItem(value: 'admin', child: Text('Admin')),
                      ],
                      onChanged: (v) => setState(() => _addRole = v ?? 'employee'),
                    ),
                    const SizedBox(height: 12),
                    ElevatedButton(
                      onPressed: _addEmployee,
                      style: ElevatedButton.styleFrom(backgroundColor: Colors.indigo),
                      child: const Text('Save Employee', style: TextStyle(color: Colors.white)),
                    ),
                  ],
                ),
              ),
            ),
          ],

          const SizedBox(height: 16),

          // Employee list
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: DataTable(
              columns: const [
                DataColumn(label: Text('Name')),
                DataColumn(label: Text('Email')),
                DataColumn(label: Text('Dept')),
                DataColumn(label: Text('Role')),
                DataColumn(label: Text('Salary')),
                DataColumn(label: Text('Leave Bal')),
                DataColumn(label: Text('Actions')),
              ],
              rows: _employees.map((emp) {
                // salary comes back as String from PostgreSQL NUMERIC column — parse it first.
                final salary = double.tryParse(emp['salary']?.toString() ?? '0') ?? 0;
                final salaryStr = 'Rp ${salary.toStringAsFixed(0)}';
                return DataRow(cells: [
                  DataCell(Text(emp['name'] as String? ?? '')),
                  DataCell(Text(emp['email'] as String? ?? '')),
                  DataCell(Text(emp['department'] as String? ?? '')),
                  DataCell(Text(emp['role'] as String? ?? '')),
                  DataCell(Text(salaryStr)),
                  DataCell(Text('${emp['leaveBalance'] ?? 0}')),
                  DataCell(
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        IconButton(
                          icon: const Icon(Icons.edit, size: 18, color: Colors.blue),
                          onPressed: () => _editEmployee(emp as Map<String, dynamic>),
                          tooltip: 'Edit',
                        ),
                        IconButton(
                          icon: const Icon(Icons.block, size: 18, color: Colors.red),
                          onPressed: () => _deactivateEmployee(emp['id'] as String),
                          tooltip: 'Deactivate',
                        ),
                      ],
                    ),
                  ),
                ]);
              }).toList(),
            ),
          ),
          if (_employees.isEmpty)
            const Padding(
              padding: EdgeInsets.all(16),
              child: Text('No employees', style: TextStyle(color: Colors.grey)),
            ),
        ],
      ),
    );
  }

  Widget _buildLeaveApprovals() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Leave Approvals',
            style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 12),
          ..._allLeaves.map((leave) => Card(
                margin: const EdgeInsets.only(bottom: 8),
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  leave['employeeName'] as String? ?? 'Unknown',
                                  style: const TextStyle(fontWeight: FontWeight.bold),
                                ),
                                Text(
                                  '${leave['type']} — ${leave['startDate']} to ${leave['endDate']}',
                                ),
                                if (leave['reason'] != null)
                                  Text('Reason: ${leave['reason']}',
                                      style: TextStyle(color: Colors.grey[600])),
                              ],
                            ),
                          ),
                          _statusBadge(leave['status'] as String? ?? ''),
                        ],
                      ),
                      if (leave['status'] == 'pending') ...[
                        const SizedBox(height: 8),
                        Row(
                          children: [
                            ElevatedButton(
                              onPressed: () => _approveLeave(leave['id'] as String, 'approved'),
                              style: ElevatedButton.styleFrom(
                                  backgroundColor: Colors.green, foregroundColor: Colors.white),
                              child: const Text('Approve'),
                            ),
                            const SizedBox(width: 8),
                            OutlinedButton(
                              onPressed: () => _approveLeave(leave['id'] as String, 'rejected'),
                              style: OutlinedButton.styleFrom(foregroundColor: Colors.red),
                              child: const Text('Reject'),
                            ),
                          ],
                        ),
                      ],
                    ],
                  ),
                ),
              )),
          if (_allLeaves.isEmpty)
            const Text('No leave requests', style: TextStyle(color: Colors.grey)),
        ],
      ),
    );
  }

  Widget _buildOvertimeApprovals() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Overtime Approvals',
            style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 12),
          ..._allOvertime.map((ot) => Card(
                margin: const EdgeInsets.only(bottom: 8),
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  ot['employeeName'] as String? ?? 'Unknown',
                                  style: const TextStyle(fontWeight: FontWeight.bold),
                                ),
                                Text('${ot['date']} — ${ot['hours']}h'),
                                if (ot['reason'] != null)
                                  Text('Reason: ${ot['reason']}',
                                      style: TextStyle(color: Colors.grey[600])),
                              ],
                            ),
                          ),
                          _statusBadge(ot['status'] as String? ?? ''),
                        ],
                      ),
                      if (ot['status'] == 'pending') ...[
                        const SizedBox(height: 8),
                        Row(
                          children: [
                            ElevatedButton(
                              onPressed: () => _approveOvertime(ot['id'] as String, 'approved'),
                              style: ElevatedButton.styleFrom(
                                  backgroundColor: Colors.green, foregroundColor: Colors.white),
                              child: const Text('Approve'),
                            ),
                            const SizedBox(width: 8),
                            OutlinedButton(
                              onPressed: () => _approveOvertime(ot['id'] as String, 'rejected'),
                              style: OutlinedButton.styleFrom(foregroundColor: Colors.red),
                              child: const Text('Reject'),
                            ),
                          ],
                        ),
                      ],
                    ],
                  ),
                ),
              )),
          if (_allOvertime.isEmpty)
            const Text('No overtime records', style: TextStyle(color: Colors.grey)),
        ],
      ),
    );
  }

  Widget _buildMonthlyReport() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Monthly Report',
            style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 12),

          // Month/year selectors
          Row(
            children: [
              Expanded(
                child: DropdownButtonFormField<int>(
                  value: _reportMonth,
                  decoration:
                      const InputDecoration(labelText: 'Month', border: OutlineInputBorder()),
                  items: List.generate(12, (i) => i + 1)
                      .map((m) => DropdownMenuItem(value: m, child: Text('$m')))
                      .toList(),
                  onChanged: (v) => setState(() => _reportMonth = v ?? _reportMonth),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: DropdownButtonFormField<int>(
                  value: _reportYear,
                  decoration:
                      const InputDecoration(labelText: 'Year', border: OutlineInputBorder()),
                  items: [2024, 2025, 2026, 2027]
                      .map((y) => DropdownMenuItem(value: y, child: Text('$y')))
                      .toList(),
                  onChanged: (v) => setState(() => _reportYear = v ?? _reportYear),
                ),
              ),
              const SizedBox(width: 12),
              ElevatedButton(
                onPressed: _loadMonthlyReport,
                style: ElevatedButton.styleFrom(backgroundColor: Colors.indigo),
                child: const Text('Generate', style: TextStyle(color: Colors.white)),
              ),
            ],
          ),
          const SizedBox(height: 16),

          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: DataTable(
              columns: const [
                DataColumn(label: Text('Employee')),
                DataColumn(label: Text('Dept')),
                DataColumn(label: Text('Present')),
                DataColumn(label: Text('Late')),
                DataColumn(label: Text('Absent')),
                DataColumn(label: Text('OT Hrs')),
              ],
              rows: _monthlyReport.map((row) {
                return DataRow(cells: [
                  DataCell(Text(row['name'] as String? ?? '')),
                  DataCell(Text(row['department'] as String? ?? '')),
                  DataCell(Text('${row['presentDays'] ?? 0}')),
                  DataCell(Text('${row['lateDays'] ?? 0}')),
                  DataCell(Text('${row['absentDays'] ?? 0}')),
                  DataCell(Text('${row['overtimeHours'] ?? 0}h')),
                ]);
              }).toList(),
            ),
          ),
          if (_monthlyReport.isEmpty)
            const Padding(
              padding: EdgeInsets.all(16),
              child: Text('No report data. Click Generate to load.',
                  style: TextStyle(color: Colors.grey)),
            ),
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

  Widget _summaryCard(String title, String value, IconData icon, Color color) {
    return SizedBox(
      width: 160,
      child: Card(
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
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: color),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // BUILD
  // ---------------------------------------------------------------------------

  @override
  Widget build(BuildContext context) {
    const sections = ['Overview', 'Employees', 'Leave', 'Overtime', 'Report'];
    final sectionIcons = [
      Icons.dashboard,
      Icons.people,
      Icons.calendar_today,
      Icons.work_history,
      Icons.bar_chart,
    ];

    return Scaffold(
      appBar: AppBar(
        title: Text('Admin — ${sections[_currentSection]}'),
        backgroundColor: Colors.indigo[800],
        foregroundColor: Colors.white,
      ),
      drawer: Drawer(
        child: ListView(
          padding: EdgeInsets.zero,
          children: [
            DrawerHeader(
              decoration: BoxDecoration(color: Colors.indigo[800]),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  const CircleAvatar(
                    backgroundColor: Colors.white,
                    radius: 24,
                    child: Icon(Icons.admin_panel_settings, color: Colors.indigo),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    currentUser?['name'] ?? 'Admin',
                    style: const TextStyle(
                        color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold),
                  ),
                  Text(
                    currentUser?['role'] ?? '',
                    style: const TextStyle(color: Colors.white70, fontSize: 12),
                  ),
                ],
              ),
            ),
            ...List.generate(
                sections.length,
                (i) => ListTile(
                      leading: Icon(sectionIcons[i]),
                      title: Text(sections[i]),
                      selected: _currentSection == i,
                      onTap: () {
                        setState(() => _currentSection = i);
                        Navigator.pop(context);
                      },
                    )),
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
        return _buildOverview();
      case 1:
        return _buildEmployees();
      case 2:
        return _buildLeaveApprovals();
      case 3:
        return _buildOvertimeApprovals();
      case 4:
        return _buildMonthlyReport();
      default:
        return _buildOverview();
    }
  }
}
