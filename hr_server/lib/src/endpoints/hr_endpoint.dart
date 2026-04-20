import 'package:serverpod/serverpod.dart';
import 'package:bcrypt/bcrypt.dart';

class HrEndpoint extends Endpoint {
  static final Map<String, String> _tokens = {};

  static const _uuid = Uuid();

  // ── Authentication ─────────────────────────────────────────────────────────

  Future<Map<String, dynamic>> login(
    Session session,
    String email,
    String password,
  ) async {
    final rows = await session.db.unsafeQuery(
      "SELECT * FROM employees WHERE email = '$email' AND is_active = TRUE",
    );

    if (rows.isEmpty) {
      return {'success': false, 'message': 'Invalid credentials'};
    }

    final row = rows.first.toColumnMap();
    final storedHash = row['password_hash'] as String;

    final match = BCrypt.checkpw(password, storedHash);
    if (!match) {
      return {'success': false, 'message': 'Invalid credentials'};
    }

    final token = _uuid.v4();
    _tokens[token] = row['id'] as String;

    return {
      'success': true,
      'token': token,
      'user': {
        'id': row['id'],
        'name': row['name'],
        'email': row['email'],
        'passwordHash': row['password_hash'],
        'department': row['department'],
        'role': row['role'],
        'phone': row['phone'],
        'address': row['address'],
        'salary': row['salary'],
        'leaveBalance': row['leave_balance'],
        'overtimeBalance': row['overtime_balance'],
        'joinDate': row['join_date']?.toString(),
        'isActive': row['is_active'],
      },
    };
  }

  Future<Map<String, dynamic>> register(
    Session session,
    String name,
    String email,
    String password,
    String department,
    String role,
    String adminCode,
  ) async {
    if (role == 'admin' && adminCode != 'NUSANTARA_ADMIN') {
      return {'success': false, 'message': 'Invalid admin code'};
    }

    final existing = await session.db.unsafeQuery(
      "SELECT id FROM employees WHERE email = '$email'",
    );
    if (existing.isNotEmpty) {
      return {'success': false, 'message': 'Email already registered'};
    }

    final id = _uuid.v4();
    final hash = BCrypt.hashpw(password, BCrypt.gensalt());
    final now = DateTime.now().toUtc().toIso8601String();

    await session.db.unsafeQuery(
      "INSERT INTO employees (id, name, email, password_hash, department, "
      "role, salary, leave_balance, overtime_balance, join_date, is_active) "
      "VALUES ('$id', '$name', '$email', '$hash', "
      "'$department', '$role', 0, 14, 0, '$now', TRUE)",
    );

    return {'success': true, 'message': 'Registration successful'};
  }

  // ── Employee Management ────────────────────────────────────────────────────

  Future<List<Map<String, dynamic>>> getEmployees(
    Session session,
    String authToken,
  ) async {
    final rows = await session.db.unsafeQuery(
      'SELECT * FROM employees ORDER BY name',
    );

    return rows.map((r) {
      final m = r.toColumnMap();
      return {
        'id': m['id'],
        'name': m['name'],
        'email': m['email'],
        'passwordHash': m['password_hash'],
        'department': m['department'],
        'role': m['role'],
        'phone': m['phone'],
        'address': m['address'],
        'salary': m['salary'],
        'leaveBalance': m['leave_balance'],
        'overtimeBalance': m['overtime_balance'],
        'joinDate': m['join_date']?.toString(),
        'isActive': m['is_active'],
      };
    }).toList();
  }

  Future<Map<String, dynamic>?> getEmployee(
    Session session,
    String authToken,
    String employeeId,
  ) async {
    final rows = await session.db.unsafeQuery(
      "SELECT * FROM employees WHERE id = '$employeeId'",
    );
    if (rows.isEmpty) return null;
    final m = rows.first.toColumnMap();
    return {
      'id': m['id'],
      'name': m['name'],
      'email': m['email'],
      'passwordHash': m['password_hash'],
      'department': m['department'],
      'role': m['role'],
      'phone': m['phone'],
      'address': m['address'],
      'salary': m['salary'],
      'leaveBalance': m['leave_balance'],
      'overtimeBalance': m['overtime_balance'],
      'joinDate': m['join_date']?.toString(),
      'isActive': m['is_active'],
    };
  }

  Future<Map<String, dynamic>> addEmployee(
    Session session,
    String authToken,
    String name,
    String email,
    String password,
    String department,
    String role,
    double salary,
    int leaveBalance,
  ) async {
    final existing = await session.db.unsafeQuery(
      "SELECT id FROM employees WHERE email = '$email'",
    );
    if (existing.isNotEmpty) {
      return {'success': false, 'message': 'Email already exists'};
    }

    final id = _uuid.v4();
    final hash = BCrypt.hashpw(password, BCrypt.gensalt());
    final now = DateTime.now().toUtc().toIso8601String();

    await session.db.unsafeQuery(
      "INSERT INTO employees (id, name, email, password_hash, department, "
      "role, salary, leave_balance, overtime_balance, join_date, is_active) "
      "VALUES ('$id', '$name', '$email', '$hash', "
      "'$department', '$role', $salary, $leaveBalance, 0, '$now', TRUE)",
    );

    return {'success': true, 'message': 'Employee added', 'id': id};
  }

  Future<Map<String, dynamic>> updateEmployee(
    Session session,
    String authToken,
    String employeeId,
    String name,
    String department,
    String role,
    double salary,
    int leaveBalance,
    bool isActive,
    String? phone,
    String? address,
  ) async {
    await session.db.unsafeQuery(
      "UPDATE employees SET name='$name', department='$department', "
      "role='$role', salary=$salary, leave_balance=$leaveBalance, "
      "is_active=$isActive, phone=${phone != null ? "'$phone'" : 'NULL'}, "
      "address=${address != null ? "'$address'" : 'NULL'} "
      "WHERE id='$employeeId'",
    );

    return {'success': true, 'message': 'Employee updated'};
  }

  Future<Map<String, dynamic>> deactivateEmployee(
    Session session,
    String authToken,
    String employeeId,
  ) async {
    await session.db.unsafeQuery(
      "UPDATE employees SET is_active=FALSE "
      "WHERE id='$employeeId'",
    );
    return {'success': true, 'message': 'Employee deactivated'};
  }

  // ── Profile ────────────────────────────────────────────────────────────────

  Future<Map<String, dynamic>?> getProfile(
    Session session,
    String authToken,
    String userId,
  ) async {
    final rows = await session.db.unsafeQuery(
      "SELECT * FROM employees WHERE id = '$userId'",
    );
    if (rows.isEmpty) return null;
    final m = rows.first.toColumnMap();
    return {
      'id': m['id'],
      'name': m['name'],
      'email': m['email'],
      'passwordHash': m['password_hash'],
      'department': m['department'],
      'role': m['role'],
      'phone': m['phone'],
      'address': m['address'],
      'salary': m['salary'],
      'leaveBalance': m['leave_balance'],
      'overtimeBalance': m['overtime_balance'],
      'joinDate': m['join_date']?.toString(),
      'isActive': m['is_active'],
    };
  }

  Future<Map<String, dynamic>> updateProfile(
    Session session,
    String authToken,
    String userId,
    String name,
    String? phone,
    String? address,
  ) async {
    await session.db.unsafeQuery(
      "UPDATE employees SET name='$name', "
      "phone=${phone != null ? "'$phone'" : 'NULL'}, "
      "address=${address != null ? "'$address'" : 'NULL'} "
      "WHERE id='$userId'",
    );
    return {'success': true, 'message': 'Profile updated'};
  }

  Future<Map<String, dynamic>> changePassword(
    Session session,
    String authToken,
    String userId,
    String currentPassword,
    String newPassword,
  ) async {
    final rows = await session.db.unsafeQuery(
      "SELECT password_hash FROM employees WHERE id = '$userId'",
    );
    if (rows.isEmpty) {
      return {'success': false, 'message': 'User not found'};
    }

    final storedHash = rows.first.toColumnMap()['password_hash'] as String;
    if (!BCrypt.checkpw(currentPassword, storedHash)) {
      return {'success': false, 'message': 'Current password incorrect'};
    }

    final newHash = BCrypt.hashpw(newPassword, BCrypt.gensalt());
    await session.db.unsafeQuery(
      "UPDATE employees SET password_hash='$newHash' "
      "WHERE id='$userId'",
    );
    return {'success': true, 'message': 'Password changed'};
  }

  // ── Attendance ─────────────────────────────────────────────────────────────

  Future<Map<String, dynamic>> checkIn(
    Session session,
    String authToken,
    String employeeId,
  ) async {
    final now = DateTime.now().toLocal();
    final today =
        '${now.year}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}';

    final existing = await session.db.unsafeQuery(
      "SELECT id FROM attendance WHERE employee_id = '$employeeId' "
      "AND date = '$today'",
    );
    if (existing.isNotEmpty) {
      return {'success': false, 'message': 'Already checked in today'};
    }

    final isLate = now.hour >= 9;
    final status = isLate ? 'late' : 'present';

    final id = _uuid.v4();
    final checkInTime = now.toUtc().toIso8601String();
    await session.db.unsafeQuery(
      "INSERT INTO attendance (id, employee_id, date, check_in, status) "
      "VALUES ('$id', '$employeeId', '$today', '$checkInTime', '$status')",
    );

    return {
      'success': true,
      'message': 'Checked in successfully',
      'status': status,
      'checkIn': checkInTime,
    };
  }

  Future<Map<String, dynamic>> checkOut(
    Session session,
    String authToken,
    String employeeId,
  ) async {
    final now = DateTime.now().toLocal();
    final today =
        '${now.year}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}';

    final rows = await session.db.unsafeQuery(
      "SELECT id FROM attendance WHERE employee_id = '$employeeId' "
      "AND date = '$today' AND check_out IS NULL",
    );
    if (rows.isEmpty) {
      return {'success': false, 'message': 'No active check-in found'};
    }

    final attendanceId = rows.first.toColumnMap()['id'];
    final checkOutTime = now.toUtc().toIso8601String();
    await session.db.unsafeQuery(
      "UPDATE attendance SET check_out='$checkOutTime' WHERE id='$attendanceId'",
    );

    return {
      'success': true,
      'message': 'Checked out successfully',
      'checkOut': checkOutTime,
    };
  }

  Future<Map<String, dynamic>?> getTodayAttendance(
    Session session,
    String authToken,
    String employeeId,
  ) async {
    final now = DateTime.now().toLocal();
    final today =
        '${now.year}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}';

    final rows = await session.db.unsafeQuery(
      "SELECT * FROM attendance WHERE employee_id = '$employeeId' "
      "AND date = '$today'",
    );
    if (rows.isEmpty) return null;
    final m = rows.first.toColumnMap();
    return {
      'id': m['id'],
      'employeeId': m['employee_id'],
      'date': m['date']?.toString(),
      'checkIn': m['check_in']?.toString(),
      'checkOut': m['check_out']?.toString(),
      'status': m['status'],
    };
  }

  Future<List<Map<String, dynamic>>> getMyAttendance(
    Session session,
    String authToken,
    String employeeId,
  ) async {
    final rows = await session.db.unsafeQuery(
      "SELECT * FROM attendance WHERE employee_id = '$employeeId' "
      "ORDER BY date DESC",
    );
    return rows.map((r) {
      final m = r.toColumnMap();
      return {
        'id': m['id'],
        'employeeId': m['employee_id'],
        'date': m['date']?.toString(),
        'checkIn': m['check_in']?.toString(),
        'checkOut': m['check_out']?.toString(),
        'status': m['status'],
      };
    }).toList();
  }

  Future<List<Map<String, dynamic>>> getAllAttendance(
    Session session,
    String authToken,
  ) async {
    final rows = await session.db.unsafeQuery(
      'SELECT a.*, e.name as employee_name FROM attendance a '
      'JOIN employees e ON a.employee_id = e.id '
      'ORDER BY a.date DESC',
    );
    return rows.map((r) {
      final m = r.toColumnMap();
      return {
        'id': m['id'],
        'employeeId': m['employee_id'],
        'employeeName': m['employee_name'],
        'date': m['date']?.toString(),
        'checkIn': m['check_in']?.toString(),
        'checkOut': m['check_out']?.toString(),
        'status': m['status'],
      };
    }).toList();
  }

  // ── Leave ──────────────────────────────────────────────────────────────────

  Future<Map<String, dynamic>> requestLeave(
    Session session,
    String authToken,
    String employeeId,
    String employeeName,
    String startDate,
    String endDate,
    String type,
    String reason,
  ) async {
    final id = _uuid.v4();
    final now = DateTime.now().toUtc().toIso8601String();

    await session.db.unsafeQuery(
      "INSERT INTO leaves (id, employee_id, employee_name, start_date, "
      "end_date, type, reason, status, requested_at) VALUES "
      "('$id', '$employeeId', '$employeeName', '$startDate', '$endDate', "
      "'$type', '$reason', 'pending', '$now')",
    );

    return {'success': true, 'message': 'Leave request submitted', 'id': id};
  }

  Future<Map<String, dynamic>> approveLeave(
    Session session,
    String authToken,
    String leaveId,
    String status, {
    String? comments,
  }) async {
    final approver = _tokens[authToken] ?? 'unknown';
    final now = DateTime.now().toUtc().toIso8601String();
    final commentsClause = comments != null ? ", comments='$comments'" : '';

    await session.db.unsafeQuery(
      "UPDATE leaves SET status='$status', approved_by='$approver', "
      "approved_at='$now'$commentsClause "
      "WHERE id='$leaveId'",
    );

    if (status == 'approved') {
      final leaveRows = await session.db.unsafeQuery(
        "SELECT employee_id, start_date, end_date FROM leaves WHERE id='$leaveId'",
      );
      if (leaveRows.isNotEmpty) {
        final m = leaveRows.first.toColumnMap();
        final start = DateTime.parse(m['start_date'].toString());
        final end = DateTime.parse(m['end_date'].toString());
        final days = end.difference(start).inDays + 1;
        final empId = m['employee_id'];
        await session.db.unsafeQuery(
          "UPDATE employees SET leave_balance = leave_balance - $days "
          "WHERE id='$empId'",
        );
      }
    }

    return {'success': true, 'message': 'Leave $status'};
  }

  Future<Map<String, dynamic>> cancelLeave(
    Session session,
    String authToken,
    String leaveId,
  ) async {
    await session.db.unsafeQuery(
      "DELETE FROM leaves WHERE id='$leaveId' AND status='pending'",
    );
    return {'success': true, 'message': 'Leave cancelled'};
  }

  Future<List<Map<String, dynamic>>> getMyLeaves(
    Session session,
    String authToken,
    String employeeId,
  ) async {
    final rows = await session.db.unsafeQuery(
      "SELECT * FROM leaves WHERE employee_id='$employeeId' ORDER BY requested_at DESC",
    );
    return rows.map((r) {
      final m = r.toColumnMap();
      return {
        'id': m['id'],
        'employeeId': m['employee_id'],
        'employeeName': m['employee_name'],
        'startDate': m['start_date']?.toString(),
        'endDate': m['end_date']?.toString(),
        'type': m['type'],
        'reason': m['reason'],
        'status': m['status'],
        'approvedBy': m['approved_by'],
        'approvedAt': m['approved_at']?.toString(),
        'comments': m['comments'],
      };
    }).toList();
  }

  Future<List<Map<String, dynamic>>> getAllLeaves(
    Session session,
    String authToken,
  ) async {
    final rows = await session.db.unsafeQuery(
      'SELECT * FROM leaves ORDER BY requested_at DESC',
    );
    return rows.map((r) {
      final m = r.toColumnMap();
      return {
        'id': m['id'],
        'employeeId': m['employee_id'],
        'employeeName': m['employee_name'],
        'startDate': m['start_date']?.toString(),
        'endDate': m['end_date']?.toString(),
        'type': m['type'],
        'reason': m['reason'],
        'status': m['status'],
        'approvedBy': m['approved_by'],
        'approvedAt': m['approved_at']?.toString(),
        'comments': m['comments'],
      };
    }).toList();
  }

  Future<Map<String, dynamic>> getLeaveBalance(
    Session session,
    String authToken,
    String employeeId,
  ) async {
    final rows = await session.db.unsafeQuery(
      "SELECT leave_balance FROM employees WHERE id='$employeeId'",
    );
    if (rows.isEmpty) return {'balance': 0};
    return {'balance': rows.first.toColumnMap()['leave_balance']};
  }

  // ── Overtime ───────────────────────────────────────────────────────────────

  Future<Map<String, dynamic>> logOvertime(
    Session session,
    String authToken,
    String employeeId,
    String employeeName,
    String date,
    double hours,
    String reason,
  ) async {
    final id = _uuid.v4();
    final now = DateTime.now().toUtc().toIso8601String();

    await session.db.unsafeQuery(
      "INSERT INTO overtime (id, employee_id, employee_name, date, hours, "
      "reason, status, comp_off_used, created_at) VALUES "
      "('$id', '$employeeId', '$employeeName', '$date', $hours, '$reason', "
      "'pending', FALSE, '$now')",
    );

    return {'success': true, 'message': 'Overtime logged', 'id': id};
  }

  Future<Map<String, dynamic>> approveOvertime(
    Session session,
    String authToken,
    String overtimeId,
    String status, {
    String? comments,
  }) async {
    final approver = _tokens[authToken] ?? 'unknown';
    final now = DateTime.now().toUtc().toIso8601String();
    final commentsClause = comments != null ? ", comments='$comments'" : '';

    await session.db.unsafeQuery(
      "UPDATE overtime SET status='$status', approved_by='$approver', "
      "approved_at='$now'$commentsClause "
      "WHERE id='$overtimeId'",
    );

    if (status == 'approved') {
      final rows = await session.db.unsafeQuery(
        "SELECT employee_id, hours FROM overtime WHERE id='$overtimeId'",
      );
      if (rows.isNotEmpty) {
        final m = rows.first.toColumnMap();
        final empId = m['employee_id'];
        final hrs = m['hours'];
        await session.db.unsafeQuery(
          "UPDATE employees SET overtime_balance = overtime_balance + $hrs "
          "WHERE id='$empId'",
        );
      }
    }

    return {'success': true, 'message': 'Overtime $status'};
  }

  Future<Map<String, dynamic>> convertCompOff(
    Session session,
    String authToken,
    String overtimeId,
  ) async {
    final rows = await session.db.unsafeQuery(
      "SELECT employee_id, hours FROM overtime WHERE id='$overtimeId'",
    );
    if (rows.isEmpty) {
      return {'success': false, 'message': 'Overtime record not found'};
    }

    final m = rows.first.toColumnMap();
    final empId = m['employee_id'];
    final hrs = double.parse(m['hours'].toString());
    final days = (hrs / 8).ceil();

    await session.db.unsafeQuery(
      "UPDATE overtime SET comp_off_used=TRUE "
      "WHERE id='$overtimeId'",
    );
    await session.db.unsafeQuery(
      "UPDATE employees SET leave_balance = leave_balance + $days, "
      "overtime_balance = overtime_balance - $hrs "
      "WHERE id='$empId'",
    );

    return {'success': true, 'message': 'Comp-off converted', 'daysAdded': days};
  }

  Future<List<Map<String, dynamic>>> getMyOvertime(
    Session session,
    String authToken,
    String employeeId,
  ) async {
    final rows = await session.db.unsafeQuery(
      "SELECT * FROM overtime WHERE employee_id='$employeeId' "
      "ORDER BY created_at DESC",
    );
    return _overtimeRows(rows);
  }

  Future<List<Map<String, dynamic>>> getAllOvertime(
    Session session,
    String authToken,
  ) async {
    final rows = await session.db.unsafeQuery(
      'SELECT * FROM overtime ORDER BY created_at DESC',
    );
    return _overtimeRows(rows);
  }

  Future<Map<String, dynamic>> getOvertimeBalance(
    Session session,
    String authToken,
    String employeeId,
  ) async {
    final rows = await session.db.unsafeQuery(
      "SELECT overtime_balance FROM employees WHERE id='$employeeId'",
    );
    if (rows.isEmpty) return {'balance': 0.0};
    return {'balance': rows.first.toColumnMap()['overtime_balance']};
  }

  Future<Map<String, dynamic>> cancelOvertime(
    Session session,
    String authToken,
    String overtimeId,
  ) async {
    await session.db.unsafeQuery(
      "DELETE FROM overtime WHERE id='$overtimeId' AND status='pending'",
    );
    return {'success': true, 'message': 'Overtime request cancelled'};
  }

  // ── Reports ────────────────────────────────────────────────────────────────

  Future<Map<String, dynamic>> getSummary(
    Session session,
    String authToken,
  ) async {
    final empRows = await session.db.unsafeQuery(
      'SELECT COUNT(*) as total, '
      'SUM(CASE WHEN is_active THEN 1 ELSE 0 END) as active '
      'FROM employees',
    );

    final today = DateTime.now().toLocal();
    final todayStr =
        '${today.year}-${today.month.toString().padLeft(2, '0')}-${today.day.toString().padLeft(2, '0')}';
    final attRows = await session.db.unsafeQuery(
      "SELECT COUNT(*) as count FROM attendance WHERE date='$todayStr'",
    );

    final leaveRows = await session.db.unsafeQuery(
      "SELECT COUNT(*) as count FROM leaves WHERE status='pending'",
    );

    final empMap = empRows.first.toColumnMap();
    return {
      'totalEmployees': empMap['total'],
      'activeEmployees': empMap['active'],
      'todayAttendance': attRows.first.toColumnMap()['count'],
      'pendingLeaves': leaveRows.first.toColumnMap()['count'],
    };
  }

  Future<Map<String, dynamic>> getMonthlyReport(
    Session session,
    String authToken,
    int month,
    int year,
  ) async {
    final employees = await session.db.unsafeQuery(
      'SELECT id, name, department FROM employees WHERE is_active=TRUE',
    );

    final reportData = <Map<String, dynamic>>[];

    for (final empRow in employees) {
      final emp = empRow.toColumnMap();
      final empId = emp['id'] as String;

      final attSummary = await _getAttendanceSummary(session, empId, month, year);
      final otSummary = await _getOvertimeSummary(session, empId, month, year);

      reportData.add({
        'employeeId': empId,
        'name': emp['name'],
        'department': emp['department'],
        'presentDays': attSummary['presentDays'],
        'lateDays': attSummary['lateDays'],
        'absentDays': attSummary['absentDays'],
        'overtimeHours': otSummary['totalHours'],
      });
    }

    return {'month': month, 'year': year, 'employees': reportData};
  }

  // ── Private helpers ────────────────────────────────────────────────────────

  Future<Map<String, dynamic>> _getAttendanceSummary(
    Session session,
    String employeeId,
    int month,
    int year,
  ) async {
    final rows = await session.db.unsafeQuery(
      "SELECT status, COUNT(*) as count FROM attendance "
      "WHERE employee_id = '$employeeId' "
      "AND EXTRACT(MONTH FROM date) = $month "
      "AND EXTRACT(YEAR FROM date) = $year "
      "GROUP BY status",
    );

    int present = 0, late = 0, absent = 0;
    for (final r in rows) {
      final m = r.toColumnMap();
      final status = m['status'] as String;
      final count = int.parse(m['count'].toString());
      if (status == 'present') present = count;
      if (status == 'late') late = count;
      if (status == 'absent') absent = count;
    }

    return {'presentDays': present, 'lateDays': late, 'absentDays': absent};
  }

  Future<Map<String, dynamic>> _getOvertimeSummary(
    Session session,
    String employeeId,
    int month,
    int year,
  ) async {
    final rows = await session.db.unsafeQuery(
      "SELECT COALESCE(SUM(hours), 0) as total_hours FROM overtime "
      "WHERE employee_id = '$employeeId' "
      "AND status = 'approved' "
      "AND EXTRACT(MONTH FROM date) = $month "
      "AND EXTRACT(YEAR FROM date) = $year",
    );

    final total =
        rows.isEmpty ? 0.0 : double.parse(rows.first.toColumnMap()['total_hours'].toString());

    return {'totalHours': total};
  }

  List<Map<String, dynamic>> _overtimeRows(List<dynamic> rows) {
    return rows.map((r) {
      final m = (r as dynamic).toColumnMap() as Map<String, dynamic>;
      return {
        'id': m['id'],
        'employeeId': m['employee_id'],
        'employeeName': m['employee_name'],
        'date': m['date']?.toString(),
        'hours': m['hours'],
        'reason': m['reason'],
        'status': m['status'],
        'approvedBy': m['approved_by'],
        'approvedAt': m['approved_at']?.toString(),
        'comments': m['comments'],
        'compOffUsed': m['comp_off_used'],
        'createdAt': m['created_at']?.toString(),
      };
    }).toList();
  }
}
