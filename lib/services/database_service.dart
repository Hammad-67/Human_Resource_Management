import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/models.dart';
import 'supabase_service.dart';

class DatabaseService {
  final SupabaseClient _client = SupabaseService.client;

  // --------------------------------------------------------------------------
  // Employees
  // --------------------------------------------------------------------------
  Future<Employee?> getEmployee(String userId) async {
    try {
      final res = await _client
          .from('employees')
          .select()
          .eq('id', userId)
          .maybeSingle();
      if (res == null) return null;
      return Employee.fromMap(res);
    } catch (e) {
      throw Exception('Database read failed: $e');
    }
  }

  Future<List<Employee>> getAllEmployees() async {
    try {
      final res = await _client.from('employees').select().order('name');
      return (res as List)
          .map((item) => Employee.fromMap(item as Map<String, dynamic>))
          .toList();
    } catch (e) {
      throw Exception('Database read failed: $e');
    }
  }

  Future<void> updateProfile({
    required String userId,
    required String name,
    required String phone,
    required String emergencyContact,
  }) async {
    try {
      await _client.from('employees').update({
        'name': name.trim(),
        'phone': phone.trim(),
        'emergency_contact': emergencyContact.trim(),
      }).eq('id', userId);
    } catch (e) {
      throw Exception('Failed to update profile: $e');
    }
  }

  Future<void> createEmployeeRecord({
    required String id,
    required String empId,
    required String name,
    required String email,
    required String role,
    required String department,
    required String designation,
    required String managerName,
    required String phone,
  }) async {
    try {
      await _client.from('employees').insert({
        'id': id,
        'emp_id': empId,
        'name': name,
        'email': email,
        'role': role,
        'department': department,
        'designation': designation,
        'manager_name': managerName,
        'phone': phone,
        'location': 'Lahore Head Office',
        'shift': 'Morning (09:00 AM - 06:00 PM)',
        'joined_date': 'Today',
      });

      // Also create default leave balances
      await _client.from('leave_balances').insert([
        {
          'employee_id': id,
          'type': 'Annual',
          'remaining': 18,
          'total': 18,
          'year': DateTime.now().year,
        },
        {
          'employee_id': id,
          'type': 'Casual',
          'remaining': 10,
          'total': 10,
          'year': DateTime.now().year,
        },
        {
          'employee_id': id,
          'type': 'Sick',
          'remaining': 12,
          'total': 12,
          'year': DateTime.now().year,
        },
      ]);
    } catch (e) {
      throw Exception('Failed to create employee profile: $e');
    }
  }

  // --------------------------------------------------------------------------
  // Salaries
  // --------------------------------------------------------------------------
  Future<List<SalaryMonth>> getSalaries(String userId) async {
    try {
      final res = await _client
          .from('salaries')
          .select()
          .eq('employee_id', userId)
          .order('created_at', ascending: false);
      return (res as List)
          .map((item) => SalaryMonth.fromMap(item as Map<String, dynamic>))
          .toList();
    } catch (e) {
      throw Exception('Database read failed: $e');
    }
  }

  Future<void> addSalary(SalaryMonth salary, String employeeId) async {
    try {
      await _client
          .from('salaries')
          .insert(salary.toMap(employeeId: employeeId));
    } catch (e) {
      throw Exception('Failed to add salary slip: $e');
    }
  }

  // --------------------------------------------------------------------------
  // Leave Balances & Applications
  // --------------------------------------------------------------------------
  Future<List<LeaveBalance>> getLeaveBalances(String userId) async {
    try {
      final res = await _client
          .from('leave_balances')
          .select()
          .eq('employee_id', userId);
      return (res as List)
          .map((item) => LeaveBalance.fromMap(item as Map<String, dynamic>))
          .toList();
    } catch (e) {
      throw Exception('Database read failed: $e');
    }
  }

  Future<List<LeaveApplication>> getLeaveApplications(String userId) async {
    try {
      final res = await _client
          .from('leave_applications')
          .select()
          .eq('employee_id', userId)
          .order('created_at', ascending: false);
      return (res as List)
          .map((item) => LeaveApplication.fromMap(item as Map<String, dynamic>))
          .toList();
    } catch (e) {
      throw Exception('Database read failed: $e');
    }
  }

  Future<List<LeaveApplication>> getAllLeaveApplications() async {
    try {
      final res = await _client
          .from('leave_applications')
          .select()
          .order('created_at', ascending: false);
      return (res as List)
          .map((item) => LeaveApplication.fromMap(item as Map<String, dynamic>))
          .toList();
    } catch (e) {
      throw Exception('Database read failed: $e');
    }
  }

  Future<void> submitLeaveApplication({
    required String employeeId,
    required String employeeName,
    required String appCode,
    required String type,
    required String dates,
    required String reason,
    required int days,
  }) async {
    try {
      await _client.from('leave_applications').insert({
        'app_code': appCode,
        'employee_id': employeeId,
        'employee_name': employeeName,
        'type': type,
        'dates': dates,
        'days': days,
        'reason': reason,
        'status': 'Pending',
        'applied_date': 'Today',
      });
    } catch (e) {
      throw Exception('Failed to submit leave application: $e');
    }
  }

  Future<void> reviewLeaveApplication({
    required String applicationId,
    required String employeeId,
    required String leaveType,
    required int days,
    required String status, // 'Approved' or 'Rejected'
    String? rejectionReason,
  }) async {
    try {
      await _client.from('leave_applications').update({
        'status': status,
        'rejection_reason': rejectionReason,
        'reviewed_at': DateTime.now().toIso8601String(),
      }).eq('app_code', applicationId);

      // If approved, deduct remaining from leave_balances
      if (status == 'Approved' && employeeId.isNotEmpty) {
        final balRes = await _client
            .from('leave_balances')
            .select()
            .eq('employee_id', employeeId)
            .eq('type', leaveType)
            .maybeSingle();

        if (balRes != null) {
          final currentRem = (balRes['remaining'] as num).toInt();
          final updated = (currentRem - days).clamp(0, 99);
          await _client
              .from('leave_balances')
              .update({'remaining': updated}).eq('id', balRes['id']);
        }
      }

      // Notify the employee
      if (employeeId.isEmpty) return;
      await _client.from('notifications').insert({
        'recipient_id': employeeId,
        'title': 'Leave Application $status',
        'body':
            'Your $leaveType leave ($applicationId) was $status${rejectionReason != null && rejectionReason.isNotEmpty ? ': $rejectionReason' : '.'}',
        'type': 'leave',
        'date': 'Today',
      });
    } catch (e) {
      throw Exception('Failed to review leave application: $e');
    }
  }

  // --------------------------------------------------------------------------
  // Attendance
  // --------------------------------------------------------------------------
  Future<List<AttendanceDay>> getAttendance(String userId) async {
    try {
      final res = await _client
          .from('attendance')
          .select()
          .eq('employee_id', userId)
          .order('created_at', ascending: false);
      return (res as List)
          .map((item) => AttendanceDay.fromMap(item as Map<String, dynamic>))
          .toList();
    } catch (e) {
      throw Exception('Database read failed: $e');
    }
  }

  /// Inserts a new attendance row, or updates it when [day] already has an
  /// id (check-out). Returns the row id.
  Future<String?> recordAttendance(AttendanceDay day, String employeeId) async {
    try {
      if (day.id != null && day.id!.isNotEmpty) {
        await _client
            .from('attendance')
            .update(day.toMap(empId: employeeId))
            .eq('id', day.id!);
        return day.id;
      }
      final res = await _client
          .from('attendance')
          .insert(day.toMap(empId: employeeId))
          .select('id')
          .single();
      return res['id']?.toString();
    } catch (e) {
      throw Exception('Failed to record attendance: $e');
    }
  }

  // --------------------------------------------------------------------------
  // Polls & Announcements
  // --------------------------------------------------------------------------
  Future<List<Poll>> getPolls(String userId) async {
    try {
      final pollsRes = await _client
          .from('polls')
          .select()
          .order('created_at', ascending: false);
      final List<Poll> list = [];

      for (final p in pollsRes) {
        final pollId = p['id'].toString();
        final optionsRes = await _client
            .from('poll_options')
            .select()
            .eq('poll_id', pollId)
            .order('option_index');

        final totalVotes = (optionsRes as List).fold<int>(
          0,
          (sum, opt) => sum + ((opt['votes'] as num?)?.toInt() ?? 0),
        );

        final options = optionsRes
            .map((opt) => PollOption.fromMap(opt, totalVotes))
            .toList();

        // Check if user voted
        int? userVotedIndex;
        final voteRes = await _client
            .from('poll_votes')
            .select('poll_options(option_index)')
            .eq('poll_id', pollId)
            .eq('employee_id', userId)
            .maybeSingle();

        if (voteRes != null && voteRes['poll_options'] != null) {
          userVotedIndex =
              (voteRes['poll_options']['option_index'] as num?)?.toInt();
        }

        list.add(Poll.fromMap(p, options, userVotedIndex));
      }
      return list;
    } catch (e) {
      throw Exception('Database read failed: $e');
    }
  }

  Future<void> votePoll({
    required String pollId,
    required String optionId,
    required String userId,
  }) async {
    try {
      await _client.from('poll_votes').insert({
        'poll_id': pollId,
        'option_id': optionId,
        'employee_id': userId,
      });

      // Increment vote count on option
      final opt = await _client
          .from('poll_options')
          .select('votes')
          .eq('id', optionId)
          .single();
      final current = (opt['votes'] as num).toInt();
      await _client
          .from('poll_options')
          .update({'votes': current + 1}).eq('id', optionId);
    } catch (e) {
      throw Exception('Failed to submit vote: $e');
    }
  }

  Future<void> createPoll({
    required String question,
    required String endsDate,
    required List<String> optionTexts,
    required String creatorId,
  }) async {
    try {
      final pollRes = await _client
          .from('polls')
          .insert({
            'question': question.trim(),
            'ends_date': endsDate.trim(),
            'is_live': true,
            'created_by': creatorId,
          })
          .select()
          .single();

      final pollId = pollRes['id'];
      final optionsToInsert = [];
      for (int i = 0; i < optionTexts.length; i++) {
        optionsToInsert.add({
          'poll_id': pollId,
          'text': optionTexts[i].trim(),
          'votes': 0,
          'option_index': i,
        });
      }
      await _client.from('poll_options').insert(optionsToInsert);
    } catch (e) {
      throw Exception('Failed to create poll: $e');
    }
  }

  Future<List<Announcement>> getAnnouncements() async {
    try {
      final res = await _client
          .from('announcements')
          .select()
          .order('is_pinned', ascending: false)
          .order('created_at', ascending: false);
      return (res as List)
          .map((item) => Announcement.fromMap(item as Map<String, dynamic>))
          .toList();
    } catch (e) {
      throw Exception('Database read failed: $e');
    }
  }

  Future<void> createAnnouncement({
    required String title,
    required String content,
    required bool isPinned,
    required String authorName,
  }) async {
    try {
      await _client.from('announcements').insert({
        'title': title.trim(),
        'content': content.trim(),
        'is_pinned': isPinned,
        'author_name': authorName,
        'date': 'Today',
      });
    } catch (e) {
      throw Exception('Failed to post announcement: $e');
    }
  }

  // --------------------------------------------------------------------------
  // Outdoor Activities
  // --------------------------------------------------------------------------
  Future<List<OutdoorActivity>> getOutdoorActivities(String userId) async {
    try {
      final res = await _client
          .from('outdoor_activities')
          .select()
          .eq('employee_id', userId)
          .order('created_at', ascending: false);
      return (res as List)
          .map((item) => OutdoorActivity.fromMap(item as Map<String, dynamic>))
          .toList();
    } catch (e) {
      throw Exception('Database read failed: $e');
    }
  }

  Future<void> recordOutdoorActivity(
      OutdoorActivity activity, String employeeId) async {
    try {
      await _client
          .from('outdoor_activities')
          .insert(activity.toMap(empId: employeeId));
    } catch (e) {
      throw Exception('Failed to record outdoor activity: $e');
    }
  }

  Future<void> updateOutdoorStatus(String id, String status) async {
    try {
      await _client
          .from('outdoor_activities')
          .update({'status': status}).eq('id', id);
    } catch (e) {
      throw Exception('Failed to update outdoor activity: $e');
    }
  }

  // --------------------------------------------------------------------------
  // Cases
  // --------------------------------------------------------------------------
  Future<List<CaseItem>> getCases({
    required String userId,
    required bool isManagerOrHr,
  }) async {
    try {
      var query = _client.from('cases').select();
      if (!isManagerOrHr) {
        query = query.eq('employee_id', userId);
      }
      final res = await query.order('created_at', ascending: false);
      return (res as List)
          .map((item) => CaseItem.fromMap(item as Map<String, dynamic>))
          .toList();
    } catch (e) {
      throw Exception('Database read failed: $e');
    }
  }

  Future<void> addCase({
    required CaseItem caseItem,
    required String employeeId,
    required String employeeName,
  }) async {
    try {
      await _client
          .from('cases')
          .insert(caseItem.toMap(empId: employeeId, empName: employeeName));
    } catch (e) {
      throw Exception('Failed to raise case: $e');
    }
  }

  Future<void> updateCaseStatus({
    required String caseId,
    required String status,
  }) async {
    try {
      await _client.from('cases').update({
        'status': status,
        'updated_date': 'Today',
      }).eq('id', caseId);
    } catch (e) {
      throw Exception('Failed to update case status: $e');
    }
  }

  // --------------------------------------------------------------------------
  // Notifications
  // --------------------------------------------------------------------------
  Future<List<AppNotification>> getNotifications(String userId) async {
    try {
      final res = await _client
          .from('notifications')
          .select()
          .eq('recipient_id', userId)
          .order('created_at', ascending: false);
      return (res as List)
          .map((item) => AppNotification.fromMap(item as Map<String, dynamic>))
          .toList();
    } catch (e) {
      throw Exception('Database read failed: $e');
    }
  }

  Future<void> markNotificationRead(String id) async {
    try {
      await _client
          .from('notifications')
          .update({'is_read': true}).eq('id', id);
    } catch (_) {}
  }
}
