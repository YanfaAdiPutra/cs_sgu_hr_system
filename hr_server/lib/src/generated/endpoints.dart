/* AUTOMATICALLY GENERATED CODE DO NOT MODIFY */
/*   To generate run: "serverpod generate"    */

// ignore_for_file: implementation_imports
// ignore_for_file: library_private_types_in_public_api
// ignore_for_file: non_constant_identifier_names
// ignore_for_file: public_member_api_docs
// ignore_for_file: type_literal_in_constant_pattern
// ignore_for_file: use_super_parameters

// ignore_for_file: no_leading_underscores_for_library_prefixes
import 'package:serverpod/serverpod.dart' as _i1;
import '../endpoints/hr_endpoint.dart' as _i2;

class Endpoints extends _i1.EndpointDispatch {
  @override
  void initializeEndpoints(_i1.Server server) {
    var endpoints = <String, _i1.Endpoint>{
      'hr': _i2.HrEndpoint()
        ..initialize(
          server,
          'hr',
          null,
        )
    };
    connectors['hr'] = _i1.EndpointConnector(
      name: 'hr',
      endpoint: endpoints['hr']!,
      methodConnectors: {
        'login': _i1.MethodConnector(
          name: 'login',
          params: {
            'email': _i1.ParameterDescription(
              name: 'email',
              type: _i1.getType<String>(),
              nullable: false,
            ),
            'password': _i1.ParameterDescription(
              name: 'password',
              type: _i1.getType<String>(),
              nullable: false,
            ),
          },
          call: (
            _i1.Session session,
            Map<String, dynamic> params,
          ) async =>
              (endpoints['hr'] as _i2.HrEndpoint).login(
            session,
            params['email'],
            params['password'],
          ),
        ),
        'register': _i1.MethodConnector(
          name: 'register',
          params: {
            'name': _i1.ParameterDescription(
              name: 'name',
              type: _i1.getType<String>(),
              nullable: false,
            ),
            'email': _i1.ParameterDescription(
              name: 'email',
              type: _i1.getType<String>(),
              nullable: false,
            ),
            'password': _i1.ParameterDescription(
              name: 'password',
              type: _i1.getType<String>(),
              nullable: false,
            ),
            'department': _i1.ParameterDescription(
              name: 'department',
              type: _i1.getType<String>(),
              nullable: false,
            ),
            'role': _i1.ParameterDescription(
              name: 'role',
              type: _i1.getType<String>(),
              nullable: false,
            ),
            'adminCode': _i1.ParameterDescription(
              name: 'adminCode',
              type: _i1.getType<String>(),
              nullable: false,
            ),
          },
          call: (
            _i1.Session session,
            Map<String, dynamic> params,
          ) async =>
              (endpoints['hr'] as _i2.HrEndpoint).register(
            session,
            params['name'],
            params['email'],
            params['password'],
            params['department'],
            params['role'],
            params['adminCode'],
          ),
        ),
        'getEmployees': _i1.MethodConnector(
          name: 'getEmployees',
          params: {
            'authToken': _i1.ParameterDescription(
              name: 'authToken',
              type: _i1.getType<String>(),
              nullable: false,
            )
          },
          call: (
            _i1.Session session,
            Map<String, dynamic> params,
          ) async =>
              (endpoints['hr'] as _i2.HrEndpoint).getEmployees(
            session,
            params['authToken'],
          ),
        ),
        'getEmployee': _i1.MethodConnector(
          name: 'getEmployee',
          params: {
            'authToken': _i1.ParameterDescription(
              name: 'authToken',
              type: _i1.getType<String>(),
              nullable: false,
            ),
            'employeeId': _i1.ParameterDescription(
              name: 'employeeId',
              type: _i1.getType<String>(),
              nullable: false,
            ),
          },
          call: (
            _i1.Session session,
            Map<String, dynamic> params,
          ) async =>
              (endpoints['hr'] as _i2.HrEndpoint).getEmployee(
            session,
            params['authToken'],
            params['employeeId'],
          ),
        ),
        'addEmployee': _i1.MethodConnector(
          name: 'addEmployee',
          params: {
            'authToken': _i1.ParameterDescription(
              name: 'authToken',
              type: _i1.getType<String>(),
              nullable: false,
            ),
            'name': _i1.ParameterDescription(
              name: 'name',
              type: _i1.getType<String>(),
              nullable: false,
            ),
            'email': _i1.ParameterDescription(
              name: 'email',
              type: _i1.getType<String>(),
              nullable: false,
            ),
            'password': _i1.ParameterDescription(
              name: 'password',
              type: _i1.getType<String>(),
              nullable: false,
            ),
            'department': _i1.ParameterDescription(
              name: 'department',
              type: _i1.getType<String>(),
              nullable: false,
            ),
            'role': _i1.ParameterDescription(
              name: 'role',
              type: _i1.getType<String>(),
              nullable: false,
            ),
            'salary': _i1.ParameterDescription(
              name: 'salary',
              type: _i1.getType<double>(),
              nullable: false,
            ),
            'leaveBalance': _i1.ParameterDescription(
              name: 'leaveBalance',
              type: _i1.getType<int>(),
              nullable: false,
            ),
          },
          call: (
            _i1.Session session,
            Map<String, dynamic> params,
          ) async =>
              (endpoints['hr'] as _i2.HrEndpoint).addEmployee(
            session,
            params['authToken'],
            params['name'],
            params['email'],
            params['password'],
            params['department'],
            params['role'],
            params['salary'],
            params['leaveBalance'],
          ),
        ),
        'updateEmployee': _i1.MethodConnector(
          name: 'updateEmployee',
          params: {
            'authToken': _i1.ParameterDescription(
              name: 'authToken',
              type: _i1.getType<String>(),
              nullable: false,
            ),
            'employeeId': _i1.ParameterDescription(
              name: 'employeeId',
              type: _i1.getType<String>(),
              nullable: false,
            ),
            'name': _i1.ParameterDescription(
              name: 'name',
              type: _i1.getType<String>(),
              nullable: false,
            ),
            'department': _i1.ParameterDescription(
              name: 'department',
              type: _i1.getType<String>(),
              nullable: false,
            ),
            'role': _i1.ParameterDescription(
              name: 'role',
              type: _i1.getType<String>(),
              nullable: false,
            ),
            'salary': _i1.ParameterDescription(
              name: 'salary',
              type: _i1.getType<double>(),
              nullable: false,
            ),
            'leaveBalance': _i1.ParameterDescription(
              name: 'leaveBalance',
              type: _i1.getType<int>(),
              nullable: false,
            ),
            'isActive': _i1.ParameterDescription(
              name: 'isActive',
              type: _i1.getType<bool>(),
              nullable: false,
            ),
            'phone': _i1.ParameterDescription(
              name: 'phone',
              type: _i1.getType<String?>(),
              nullable: true,
            ),
            'address': _i1.ParameterDescription(
              name: 'address',
              type: _i1.getType<String?>(),
              nullable: true,
            ),
          },
          call: (
            _i1.Session session,
            Map<String, dynamic> params,
          ) async =>
              (endpoints['hr'] as _i2.HrEndpoint).updateEmployee(
            session,
            params['authToken'],
            params['employeeId'],
            params['name'],
            params['department'],
            params['role'],
            params['salary'],
            params['leaveBalance'],
            params['isActive'],
            params['phone'],
            params['address'],
          ),
        ),
        'deactivateEmployee': _i1.MethodConnector(
          name: 'deactivateEmployee',
          params: {
            'authToken': _i1.ParameterDescription(
              name: 'authToken',
              type: _i1.getType<String>(),
              nullable: false,
            ),
            'employeeId': _i1.ParameterDescription(
              name: 'employeeId',
              type: _i1.getType<String>(),
              nullable: false,
            ),
          },
          call: (
            _i1.Session session,
            Map<String, dynamic> params,
          ) async =>
              (endpoints['hr'] as _i2.HrEndpoint).deactivateEmployee(
            session,
            params['authToken'],
            params['employeeId'],
          ),
        ),
        'getProfile': _i1.MethodConnector(
          name: 'getProfile',
          params: {
            'authToken': _i1.ParameterDescription(
              name: 'authToken',
              type: _i1.getType<String>(),
              nullable: false,
            ),
            'userId': _i1.ParameterDescription(
              name: 'userId',
              type: _i1.getType<String>(),
              nullable: false,
            ),
          },
          call: (
            _i1.Session session,
            Map<String, dynamic> params,
          ) async =>
              (endpoints['hr'] as _i2.HrEndpoint).getProfile(
            session,
            params['authToken'],
            params['userId'],
          ),
        ),
        'updateProfile': _i1.MethodConnector(
          name: 'updateProfile',
          params: {
            'authToken': _i1.ParameterDescription(
              name: 'authToken',
              type: _i1.getType<String>(),
              nullable: false,
            ),
            'userId': _i1.ParameterDescription(
              name: 'userId',
              type: _i1.getType<String>(),
              nullable: false,
            ),
            'name': _i1.ParameterDescription(
              name: 'name',
              type: _i1.getType<String>(),
              nullable: false,
            ),
            'phone': _i1.ParameterDescription(
              name: 'phone',
              type: _i1.getType<String?>(),
              nullable: true,
            ),
            'address': _i1.ParameterDescription(
              name: 'address',
              type: _i1.getType<String?>(),
              nullable: true,
            ),
          },
          call: (
            _i1.Session session,
            Map<String, dynamic> params,
          ) async =>
              (endpoints['hr'] as _i2.HrEndpoint).updateProfile(
            session,
            params['authToken'],
            params['userId'],
            params['name'],
            params['phone'],
            params['address'],
          ),
        ),
        'changePassword': _i1.MethodConnector(
          name: 'changePassword',
          params: {
            'authToken': _i1.ParameterDescription(
              name: 'authToken',
              type: _i1.getType<String>(),
              nullable: false,
            ),
            'userId': _i1.ParameterDescription(
              name: 'userId',
              type: _i1.getType<String>(),
              nullable: false,
            ),
            'currentPassword': _i1.ParameterDescription(
              name: 'currentPassword',
              type: _i1.getType<String>(),
              nullable: false,
            ),
            'newPassword': _i1.ParameterDescription(
              name: 'newPassword',
              type: _i1.getType<String>(),
              nullable: false,
            ),
          },
          call: (
            _i1.Session session,
            Map<String, dynamic> params,
          ) async =>
              (endpoints['hr'] as _i2.HrEndpoint).changePassword(
            session,
            params['authToken'],
            params['userId'],
            params['currentPassword'],
            params['newPassword'],
          ),
        ),
        'checkIn': _i1.MethodConnector(
          name: 'checkIn',
          params: {
            'authToken': _i1.ParameterDescription(
              name: 'authToken',
              type: _i1.getType<String>(),
              nullable: false,
            ),
            'employeeId': _i1.ParameterDescription(
              name: 'employeeId',
              type: _i1.getType<String>(),
              nullable: false,
            ),
          },
          call: (
            _i1.Session session,
            Map<String, dynamic> params,
          ) async =>
              (endpoints['hr'] as _i2.HrEndpoint).checkIn(
            session,
            params['authToken'],
            params['employeeId'],
          ),
        ),
        'checkOut': _i1.MethodConnector(
          name: 'checkOut',
          params: {
            'authToken': _i1.ParameterDescription(
              name: 'authToken',
              type: _i1.getType<String>(),
              nullable: false,
            ),
            'employeeId': _i1.ParameterDescription(
              name: 'employeeId',
              type: _i1.getType<String>(),
              nullable: false,
            ),
          },
          call: (
            _i1.Session session,
            Map<String, dynamic> params,
          ) async =>
              (endpoints['hr'] as _i2.HrEndpoint).checkOut(
            session,
            params['authToken'],
            params['employeeId'],
          ),
        ),
        'getTodayAttendance': _i1.MethodConnector(
          name: 'getTodayAttendance',
          params: {
            'authToken': _i1.ParameterDescription(
              name: 'authToken',
              type: _i1.getType<String>(),
              nullable: false,
            ),
            'employeeId': _i1.ParameterDescription(
              name: 'employeeId',
              type: _i1.getType<String>(),
              nullable: false,
            ),
          },
          call: (
            _i1.Session session,
            Map<String, dynamic> params,
          ) async =>
              (endpoints['hr'] as _i2.HrEndpoint).getTodayAttendance(
            session,
            params['authToken'],
            params['employeeId'],
          ),
        ),
        'getMyAttendance': _i1.MethodConnector(
          name: 'getMyAttendance',
          params: {
            'authToken': _i1.ParameterDescription(
              name: 'authToken',
              type: _i1.getType<String>(),
              nullable: false,
            ),
            'employeeId': _i1.ParameterDescription(
              name: 'employeeId',
              type: _i1.getType<String>(),
              nullable: false,
            ),
          },
          call: (
            _i1.Session session,
            Map<String, dynamic> params,
          ) async =>
              (endpoints['hr'] as _i2.HrEndpoint).getMyAttendance(
            session,
            params['authToken'],
            params['employeeId'],
          ),
        ),
        'getAllAttendance': _i1.MethodConnector(
          name: 'getAllAttendance',
          params: {
            'authToken': _i1.ParameterDescription(
              name: 'authToken',
              type: _i1.getType<String>(),
              nullable: false,
            )
          },
          call: (
            _i1.Session session,
            Map<String, dynamic> params,
          ) async =>
              (endpoints['hr'] as _i2.HrEndpoint).getAllAttendance(
            session,
            params['authToken'],
          ),
        ),
        'requestLeave': _i1.MethodConnector(
          name: 'requestLeave',
          params: {
            'authToken': _i1.ParameterDescription(
              name: 'authToken',
              type: _i1.getType<String>(),
              nullable: false,
            ),
            'employeeId': _i1.ParameterDescription(
              name: 'employeeId',
              type: _i1.getType<String>(),
              nullable: false,
            ),
            'employeeName': _i1.ParameterDescription(
              name: 'employeeName',
              type: _i1.getType<String>(),
              nullable: false,
            ),
            'startDate': _i1.ParameterDescription(
              name: 'startDate',
              type: _i1.getType<String>(),
              nullable: false,
            ),
            'endDate': _i1.ParameterDescription(
              name: 'endDate',
              type: _i1.getType<String>(),
              nullable: false,
            ),
            'type': _i1.ParameterDescription(
              name: 'type',
              type: _i1.getType<String>(),
              nullable: false,
            ),
            'reason': _i1.ParameterDescription(
              name: 'reason',
              type: _i1.getType<String>(),
              nullable: false,
            ),
          },
          call: (
            _i1.Session session,
            Map<String, dynamic> params,
          ) async =>
              (endpoints['hr'] as _i2.HrEndpoint).requestLeave(
            session,
            params['authToken'],
            params['employeeId'],
            params['employeeName'],
            params['startDate'],
            params['endDate'],
            params['type'],
            params['reason'],
          ),
        ),
        'approveLeave': _i1.MethodConnector(
          name: 'approveLeave',
          params: {
            'authToken': _i1.ParameterDescription(
              name: 'authToken',
              type: _i1.getType<String>(),
              nullable: false,
            ),
            'leaveId': _i1.ParameterDescription(
              name: 'leaveId',
              type: _i1.getType<String>(),
              nullable: false,
            ),
            'status': _i1.ParameterDescription(
              name: 'status',
              type: _i1.getType<String>(),
              nullable: false,
            ),
            'comments': _i1.ParameterDescription(
              name: 'comments',
              type: _i1.getType<String?>(),
              nullable: true,
            ),
          },
          call: (
            _i1.Session session,
            Map<String, dynamic> params,
          ) async =>
              (endpoints['hr'] as _i2.HrEndpoint).approveLeave(
            session,
            params['authToken'],
            params['leaveId'],
            params['status'],
            comments: params['comments'],
          ),
        ),
        'cancelLeave': _i1.MethodConnector(
          name: 'cancelLeave',
          params: {
            'authToken': _i1.ParameterDescription(
              name: 'authToken',
              type: _i1.getType<String>(),
              nullable: false,
            ),
            'leaveId': _i1.ParameterDescription(
              name: 'leaveId',
              type: _i1.getType<String>(),
              nullable: false,
            ),
          },
          call: (
            _i1.Session session,
            Map<String, dynamic> params,
          ) async =>
              (endpoints['hr'] as _i2.HrEndpoint).cancelLeave(
            session,
            params['authToken'],
            params['leaveId'],
          ),
        ),
        'getMyLeaves': _i1.MethodConnector(
          name: 'getMyLeaves',
          params: {
            'authToken': _i1.ParameterDescription(
              name: 'authToken',
              type: _i1.getType<String>(),
              nullable: false,
            ),
            'employeeId': _i1.ParameterDescription(
              name: 'employeeId',
              type: _i1.getType<String>(),
              nullable: false,
            ),
          },
          call: (
            _i1.Session session,
            Map<String, dynamic> params,
          ) async =>
              (endpoints['hr'] as _i2.HrEndpoint).getMyLeaves(
            session,
            params['authToken'],
            params['employeeId'],
          ),
        ),
        'getAllLeaves': _i1.MethodConnector(
          name: 'getAllLeaves',
          params: {
            'authToken': _i1.ParameterDescription(
              name: 'authToken',
              type: _i1.getType<String>(),
              nullable: false,
            )
          },
          call: (
            _i1.Session session,
            Map<String, dynamic> params,
          ) async =>
              (endpoints['hr'] as _i2.HrEndpoint).getAllLeaves(
            session,
            params['authToken'],
          ),
        ),
        'getLeaveBalance': _i1.MethodConnector(
          name: 'getLeaveBalance',
          params: {
            'authToken': _i1.ParameterDescription(
              name: 'authToken',
              type: _i1.getType<String>(),
              nullable: false,
            ),
            'employeeId': _i1.ParameterDescription(
              name: 'employeeId',
              type: _i1.getType<String>(),
              nullable: false,
            ),
          },
          call: (
            _i1.Session session,
            Map<String, dynamic> params,
          ) async =>
              (endpoints['hr'] as _i2.HrEndpoint).getLeaveBalance(
            session,
            params['authToken'],
            params['employeeId'],
          ),
        ),
        'logOvertime': _i1.MethodConnector(
          name: 'logOvertime',
          params: {
            'authToken': _i1.ParameterDescription(
              name: 'authToken',
              type: _i1.getType<String>(),
              nullable: false,
            ),
            'employeeId': _i1.ParameterDescription(
              name: 'employeeId',
              type: _i1.getType<String>(),
              nullable: false,
            ),
            'employeeName': _i1.ParameterDescription(
              name: 'employeeName',
              type: _i1.getType<String>(),
              nullable: false,
            ),
            'date': _i1.ParameterDescription(
              name: 'date',
              type: _i1.getType<String>(),
              nullable: false,
            ),
            'hours': _i1.ParameterDescription(
              name: 'hours',
              type: _i1.getType<double>(),
              nullable: false,
            ),
            'reason': _i1.ParameterDescription(
              name: 'reason',
              type: _i1.getType<String>(),
              nullable: false,
            ),
          },
          call: (
            _i1.Session session,
            Map<String, dynamic> params,
          ) async =>
              (endpoints['hr'] as _i2.HrEndpoint).logOvertime(
            session,
            params['authToken'],
            params['employeeId'],
            params['employeeName'],
            params['date'],
            params['hours'],
            params['reason'],
          ),
        ),
        'approveOvertime': _i1.MethodConnector(
          name: 'approveOvertime',
          params: {
            'authToken': _i1.ParameterDescription(
              name: 'authToken',
              type: _i1.getType<String>(),
              nullable: false,
            ),
            'overtimeId': _i1.ParameterDescription(
              name: 'overtimeId',
              type: _i1.getType<String>(),
              nullable: false,
            ),
            'status': _i1.ParameterDescription(
              name: 'status',
              type: _i1.getType<String>(),
              nullable: false,
            ),
            'comments': _i1.ParameterDescription(
              name: 'comments',
              type: _i1.getType<String?>(),
              nullable: true,
            ),
          },
          call: (
            _i1.Session session,
            Map<String, dynamic> params,
          ) async =>
              (endpoints['hr'] as _i2.HrEndpoint).approveOvertime(
            session,
            params['authToken'],
            params['overtimeId'],
            params['status'],
            comments: params['comments'],
          ),
        ),
        'convertCompOff': _i1.MethodConnector(
          name: 'convertCompOff',
          params: {
            'authToken': _i1.ParameterDescription(
              name: 'authToken',
              type: _i1.getType<String>(),
              nullable: false,
            ),
            'overtimeId': _i1.ParameterDescription(
              name: 'overtimeId',
              type: _i1.getType<String>(),
              nullable: false,
            ),
          },
          call: (
            _i1.Session session,
            Map<String, dynamic> params,
          ) async =>
              (endpoints['hr'] as _i2.HrEndpoint).convertCompOff(
            session,
            params['authToken'],
            params['overtimeId'],
          ),
        ),
        'getMyOvertime': _i1.MethodConnector(
          name: 'getMyOvertime',
          params: {
            'authToken': _i1.ParameterDescription(
              name: 'authToken',
              type: _i1.getType<String>(),
              nullable: false,
            ),
            'employeeId': _i1.ParameterDescription(
              name: 'employeeId',
              type: _i1.getType<String>(),
              nullable: false,
            ),
          },
          call: (
            _i1.Session session,
            Map<String, dynamic> params,
          ) async =>
              (endpoints['hr'] as _i2.HrEndpoint).getMyOvertime(
            session,
            params['authToken'],
            params['employeeId'],
          ),
        ),
        'getAllOvertime': _i1.MethodConnector(
          name: 'getAllOvertime',
          params: {
            'authToken': _i1.ParameterDescription(
              name: 'authToken',
              type: _i1.getType<String>(),
              nullable: false,
            )
          },
          call: (
            _i1.Session session,
            Map<String, dynamic> params,
          ) async =>
              (endpoints['hr'] as _i2.HrEndpoint).getAllOvertime(
            session,
            params['authToken'],
          ),
        ),
        'getOvertimeBalance': _i1.MethodConnector(
          name: 'getOvertimeBalance',
          params: {
            'authToken': _i1.ParameterDescription(
              name: 'authToken',
              type: _i1.getType<String>(),
              nullable: false,
            ),
            'employeeId': _i1.ParameterDescription(
              name: 'employeeId',
              type: _i1.getType<String>(),
              nullable: false,
            ),
          },
          call: (
            _i1.Session session,
            Map<String, dynamic> params,
          ) async =>
              (endpoints['hr'] as _i2.HrEndpoint).getOvertimeBalance(
            session,
            params['authToken'],
            params['employeeId'],
          ),
        ),
        'cancelOvertime': _i1.MethodConnector(
          name: 'cancelOvertime',
          params: {
            'authToken': _i1.ParameterDescription(
              name: 'authToken',
              type: _i1.getType<String>(),
              nullable: false,
            ),
            'overtimeId': _i1.ParameterDescription(
              name: 'overtimeId',
              type: _i1.getType<String>(),
              nullable: false,
            ),
          },
          call: (
            _i1.Session session,
            Map<String, dynamic> params,
          ) async =>
              (endpoints['hr'] as _i2.HrEndpoint).cancelOvertime(
            session,
            params['authToken'],
            params['overtimeId'],
          ),
        ),
        'getSummary': _i1.MethodConnector(
          name: 'getSummary',
          params: {
            'authToken': _i1.ParameterDescription(
              name: 'authToken',
              type: _i1.getType<String>(),
              nullable: false,
            )
          },
          call: (
            _i1.Session session,
            Map<String, dynamic> params,
          ) async =>
              (endpoints['hr'] as _i2.HrEndpoint).getSummary(
            session,
            params['authToken'],
          ),
        ),
        'getMonthlyReport': _i1.MethodConnector(
          name: 'getMonthlyReport',
          params: {
            'authToken': _i1.ParameterDescription(
              name: 'authToken',
              type: _i1.getType<String>(),
              nullable: false,
            ),
            'month': _i1.ParameterDescription(
              name: 'month',
              type: _i1.getType<int>(),
              nullable: false,
            ),
            'year': _i1.ParameterDescription(
              name: 'year',
              type: _i1.getType<int>(),
              nullable: false,
            ),
          },
          call: (
            _i1.Session session,
            Map<String, dynamic> params,
          ) async =>
              (endpoints['hr'] as _i2.HrEndpoint).getMonthlyReport(
            session,
            params['authToken'],
            params['month'],
            params['year'],
          ),
        ),
      },
    );
  }
}
