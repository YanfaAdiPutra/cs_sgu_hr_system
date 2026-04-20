/* AUTOMATICALLY GENERATED CODE DO NOT MODIFY */
/*   To generate run: "serverpod generate"    */

// ignore_for_file: implementation_imports
// ignore_for_file: library_private_types_in_public_api
// ignore_for_file: non_constant_identifier_names
// ignore_for_file: public_member_api_docs
// ignore_for_file: type_literal_in_constant_pattern
// ignore_for_file: use_super_parameters

// ignore_for_file: no_leading_underscores_for_library_prefixes
import 'package:serverpod_client/serverpod_client.dart' as _i1;
import 'dart:async' as _i2;
import 'protocol.dart' as _i3;

/// {@category Endpoint}
class EndpointHr extends _i1.EndpointRef {
  EndpointHr(_i1.EndpointCaller caller) : super(caller);

  @override
  String get name => 'hr';

  _i2.Future<Map<String, dynamic>> login(
    String email,
    String password,
  ) =>
      caller.callServerEndpoint<Map<String, dynamic>>(
        'hr',
        'login',
        {
          'email': email,
          'password': password,
        },
      );

  _i2.Future<Map<String, dynamic>> register(
    String name,
    String email,
    String password,
    String department,
    String role,
    String adminCode,
  ) =>
      caller.callServerEndpoint<Map<String, dynamic>>(
        'hr',
        'register',
        {
          'name': name,
          'email': email,
          'password': password,
          'department': department,
          'role': role,
          'adminCode': adminCode,
        },
      );

  _i2.Future<List<Map<String, dynamic>>> getEmployees(String authToken) =>
      caller.callServerEndpoint<List<Map<String, dynamic>>>(
        'hr',
        'getEmployees',
        {'authToken': authToken},
      );

  _i2.Future<Map<String, dynamic>?> getEmployee(
    String authToken,
    String employeeId,
  ) =>
      caller.callServerEndpoint<Map<String, dynamic>?>(
        'hr',
        'getEmployee',
        {
          'authToken': authToken,
          'employeeId': employeeId,
        },
      );

  _i2.Future<Map<String, dynamic>> addEmployee(
    String authToken,
    String name,
    String email,
    String password,
    String department,
    String role,
    double salary,
    int leaveBalance,
  ) =>
      caller.callServerEndpoint<Map<String, dynamic>>(
        'hr',
        'addEmployee',
        {
          'authToken': authToken,
          'name': name,
          'email': email,
          'password': password,
          'department': department,
          'role': role,
          'salary': salary,
          'leaveBalance': leaveBalance,
        },
      );

  _i2.Future<Map<String, dynamic>> updateEmployee(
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
  ) =>
      caller.callServerEndpoint<Map<String, dynamic>>(
        'hr',
        'updateEmployee',
        {
          'authToken': authToken,
          'employeeId': employeeId,
          'name': name,
          'department': department,
          'role': role,
          'salary': salary,
          'leaveBalance': leaveBalance,
          'isActive': isActive,
          'phone': phone,
          'address': address,
        },
      );

  _i2.Future<Map<String, dynamic>> deactivateEmployee(
    String authToken,
    String employeeId,
  ) =>
      caller.callServerEndpoint<Map<String, dynamic>>(
        'hr',
        'deactivateEmployee',
        {
          'authToken': authToken,
          'employeeId': employeeId,
        },
      );

  _i2.Future<Map<String, dynamic>?> getProfile(
    String authToken,
    String userId,
  ) =>
      caller.callServerEndpoint<Map<String, dynamic>?>(
        'hr',
        'getProfile',
        {
          'authToken': authToken,
          'userId': userId,
        },
      );

  _i2.Future<Map<String, dynamic>> updateProfile(
    String authToken,
    String userId,
    String name,
    String? phone,
    String? address,
  ) =>
      caller.callServerEndpoint<Map<String, dynamic>>(
        'hr',
        'updateProfile',
        {
          'authToken': authToken,
          'userId': userId,
          'name': name,
          'phone': phone,
          'address': address,
        },
      );

  _i2.Future<Map<String, dynamic>> changePassword(
    String authToken,
    String userId,
    String currentPassword,
    String newPassword,
  ) =>
      caller.callServerEndpoint<Map<String, dynamic>>(
        'hr',
        'changePassword',
        {
          'authToken': authToken,
          'userId': userId,
          'currentPassword': currentPassword,
          'newPassword': newPassword,
        },
      );

  _i2.Future<Map<String, dynamic>> checkIn(
    String authToken,
    String employeeId,
  ) =>
      caller.callServerEndpoint<Map<String, dynamic>>(
        'hr',
        'checkIn',
        {
          'authToken': authToken,
          'employeeId': employeeId,
        },
      );

  _i2.Future<Map<String, dynamic>> checkOut(
    String authToken,
    String employeeId,
  ) =>
      caller.callServerEndpoint<Map<String, dynamic>>(
        'hr',
        'checkOut',
        {
          'authToken': authToken,
          'employeeId': employeeId,
        },
      );

  _i2.Future<Map<String, dynamic>?> getTodayAttendance(
    String authToken,
    String employeeId,
  ) =>
      caller.callServerEndpoint<Map<String, dynamic>?>(
        'hr',
        'getTodayAttendance',
        {
          'authToken': authToken,
          'employeeId': employeeId,
        },
      );

  _i2.Future<List<Map<String, dynamic>>> getMyAttendance(
    String authToken,
    String employeeId,
  ) =>
      caller.callServerEndpoint<List<Map<String, dynamic>>>(
        'hr',
        'getMyAttendance',
        {
          'authToken': authToken,
          'employeeId': employeeId,
        },
      );

  _i2.Future<List<Map<String, dynamic>>> getAllAttendance(String authToken) =>
      caller.callServerEndpoint<List<Map<String, dynamic>>>(
        'hr',
        'getAllAttendance',
        {'authToken': authToken},
      );

  _i2.Future<Map<String, dynamic>> requestLeave(
    String authToken,
    String employeeId,
    String employeeName,
    String startDate,
    String endDate,
    String type,
    String reason,
  ) =>
      caller.callServerEndpoint<Map<String, dynamic>>(
        'hr',
        'requestLeave',
        {
          'authToken': authToken,
          'employeeId': employeeId,
          'employeeName': employeeName,
          'startDate': startDate,
          'endDate': endDate,
          'type': type,
          'reason': reason,
        },
      );

  _i2.Future<Map<String, dynamic>> approveLeave(
    String authToken,
    String leaveId,
    String status, {
    String? comments,
  }) =>
      caller.callServerEndpoint<Map<String, dynamic>>(
        'hr',
        'approveLeave',
        {
          'authToken': authToken,
          'leaveId': leaveId,
          'status': status,
          'comments': comments,
        },
      );

  _i2.Future<Map<String, dynamic>> cancelLeave(
    String authToken,
    String leaveId,
  ) =>
      caller.callServerEndpoint<Map<String, dynamic>>(
        'hr',
        'cancelLeave',
        {
          'authToken': authToken,
          'leaveId': leaveId,
        },
      );

  _i2.Future<List<Map<String, dynamic>>> getMyLeaves(
    String authToken,
    String employeeId,
  ) =>
      caller.callServerEndpoint<List<Map<String, dynamic>>>(
        'hr',
        'getMyLeaves',
        {
          'authToken': authToken,
          'employeeId': employeeId,
        },
      );

  _i2.Future<List<Map<String, dynamic>>> getAllLeaves(String authToken) =>
      caller.callServerEndpoint<List<Map<String, dynamic>>>(
        'hr',
        'getAllLeaves',
        {'authToken': authToken},
      );

  _i2.Future<Map<String, dynamic>> getLeaveBalance(
    String authToken,
    String employeeId,
  ) =>
      caller.callServerEndpoint<Map<String, dynamic>>(
        'hr',
        'getLeaveBalance',
        {
          'authToken': authToken,
          'employeeId': employeeId,
        },
      );

  _i2.Future<Map<String, dynamic>> logOvertime(
    String authToken,
    String employeeId,
    String employeeName,
    String date,
    double hours,
    String reason,
  ) =>
      caller.callServerEndpoint<Map<String, dynamic>>(
        'hr',
        'logOvertime',
        {
          'authToken': authToken,
          'employeeId': employeeId,
          'employeeName': employeeName,
          'date': date,
          'hours': hours,
          'reason': reason,
        },
      );

  _i2.Future<Map<String, dynamic>> approveOvertime(
    String authToken,
    String overtimeId,
    String status, {
    String? comments,
  }) =>
      caller.callServerEndpoint<Map<String, dynamic>>(
        'hr',
        'approveOvertime',
        {
          'authToken': authToken,
          'overtimeId': overtimeId,
          'status': status,
          'comments': comments,
        },
      );

  _i2.Future<Map<String, dynamic>> convertCompOff(
    String authToken,
    String overtimeId,
  ) =>
      caller.callServerEndpoint<Map<String, dynamic>>(
        'hr',
        'convertCompOff',
        {
          'authToken': authToken,
          'overtimeId': overtimeId,
        },
      );

  _i2.Future<List<Map<String, dynamic>>> getMyOvertime(
    String authToken,
    String employeeId,
  ) =>
      caller.callServerEndpoint<List<Map<String, dynamic>>>(
        'hr',
        'getMyOvertime',
        {
          'authToken': authToken,
          'employeeId': employeeId,
        },
      );

  _i2.Future<List<Map<String, dynamic>>> getAllOvertime(String authToken) =>
      caller.callServerEndpoint<List<Map<String, dynamic>>>(
        'hr',
        'getAllOvertime',
        {'authToken': authToken},
      );

  _i2.Future<Map<String, dynamic>> getOvertimeBalance(
    String authToken,
    String employeeId,
  ) =>
      caller.callServerEndpoint<Map<String, dynamic>>(
        'hr',
        'getOvertimeBalance',
        {
          'authToken': authToken,
          'employeeId': employeeId,
        },
      );

  _i2.Future<Map<String, dynamic>> cancelOvertime(
    String authToken,
    String overtimeId,
  ) =>
      caller.callServerEndpoint<Map<String, dynamic>>(
        'hr',
        'cancelOvertime',
        {
          'authToken': authToken,
          'overtimeId': overtimeId,
        },
      );

  _i2.Future<Map<String, dynamic>> getSummary(String authToken) =>
      caller.callServerEndpoint<Map<String, dynamic>>(
        'hr',
        'getSummary',
        {'authToken': authToken},
      );

  _i2.Future<Map<String, dynamic>> getMonthlyReport(
    String authToken,
    int month,
    int year,
  ) =>
      caller.callServerEndpoint<Map<String, dynamic>>(
        'hr',
        'getMonthlyReport',
        {
          'authToken': authToken,
          'month': month,
          'year': year,
        },
      );
}

class Client extends _i1.ServerpodClientShared {
  Client(
    String host, {
    dynamic securityContext,
    _i1.AuthenticationKeyManager? authenticationKeyManager,
    Duration? streamingConnectionTimeout,
    Duration? connectionTimeout,
    Function(
      _i1.MethodCallContext,
      Object,
      StackTrace,
    )? onFailedCall,
    Function(_i1.MethodCallContext)? onSucceededCall,
    bool? disconnectStreamsOnLostInternetConnection,
  }) : super(
          host,
          _i3.Protocol(),
          securityContext: securityContext,
          authenticationKeyManager: authenticationKeyManager,
          streamingConnectionTimeout: streamingConnectionTimeout,
          connectionTimeout: connectionTimeout,
          onFailedCall: onFailedCall,
          onSucceededCall: onSucceededCall,
          disconnectStreamsOnLostInternetConnection:
              disconnectStreamsOnLostInternetConnection,
        ) {
    hr = EndpointHr(this);
  }

  late final EndpointHr hr;

  @override
  Map<String, _i1.EndpointRef> get endpointRefLookup => {'hr': hr};

  @override
  Map<String, _i1.ModuleEndpointCaller> get moduleLookup => {};
}
