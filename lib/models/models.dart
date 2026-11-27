class Employee {
  final String id;
  final String name;
  final String role; // 'employee', 'manager', 'hr_admin'
  final String department;
  final String joinedDate;
  final String manager;
  final String location;
  final String shift;
  final String email;
  final String phone;
  final String emergencyContact;
  final List<String> documents;

  const Employee({
    required this.id,
    required this.name,
    required this.role,
    required this.department,
    required this.joinedDate,
    required this.manager,
    required this.location,
    required this.shift,
    required this.email,
    required this.phone,
    required this.emergencyContact,
    required this.documents,
  });

  bool get isManager => role.toLowerCase() == 'manager';
  bool get isHrAdmin => role.toLowerCase() == 'hr_admin' || role.toLowerCase() == 'hr admin';
  bool get isGeneralEmployee => !isManager && !isHrAdmin;

  String get roleDisplay {
    if (isHrAdmin) return 'HR Admin';
    if (isManager) return 'Manager';
    return 'Employee';
  }

  String get firstName => name.trim().split(' ').first;

  String get initials {
    final parts = name.trim().split(' ');
    if (parts.length >= 2 && parts[0].isNotEmpty && parts[1].isNotEmpty) {
      return '${parts[0][0]}${parts[1][0]}'.toUpperCase();
    }
    return name.isNotEmpty ? name.substring(0, name.length >= 2 ? 2 : 1).toUpperCase() : 'WN';
  }

  Employee copyWith({
    String? id,
    String? name,
    String? role,
    String? department,
    String? joinedDate,
    String? manager,
    String? location,
    String? shift,
    String? email,
    String? phone,
    String? emergencyContact,
    List<String>? documents,
  }) {
    return Employee(
      id: id ?? this.id,
      name: name ?? this.name,
      role: role ?? this.role,
      department: department ?? this.department,
      joinedDate: joinedDate ?? this.joinedDate,
      manager: manager ?? this.manager,
      location: location ?? this.location,
      shift: shift ?? this.shift,
      email: email ?? this.email,
      phone: phone ?? this.phone,
      emergencyContact: emergencyContact ?? this.emergencyContact,
      documents: documents ?? this.documents,
    );
  }

  factory Employee.fromMap(Map<String, dynamic> map) {
    return Employee(
      id: map['emp_id']?.toString() ?? map['id']?.toString() ?? '',
      name: map['name']?.toString() ?? '',
      role: map['role']?.toString() ?? 'employee',
      department: map['department']?.toString() ?? 'Engineering',
      joinedDate: map['joined_date']?.toString() ?? '15 Jan 2024',
      manager: map['manager_name']?.toString() ?? 'Sara Khan',
      location: map['location']?.toString() ?? 'Lahore Head Office',
      shift: map['shift']?.toString() ?? 'Morning (09:00 AM - 06:00 PM)',
      email: map['email']?.toString() ?? '',
      phone: map['phone']?.toString() ?? '',
      emergencyContact: map['emergency_contact']?.toString() ?? '',
      documents: const [
        'Employment_Contract_2024.pdf',
        'CNIC_Verified_Copy.pdf',
        'Degree_HEC_Attested.pdf',
      ],
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'emp_id': id,
      'name': name,
      'role': role,
      'department': department,
      'joined_date': joinedDate,
      'manager_name': manager,
      'location': location,
      'shift': shift,
      'email': email,
      'phone': phone,
      'emergency_contact': emergencyContact,
    };
  }
}

class SalaryMonth {
  final String monthYear;
  final String shortMonth;
  final int netPay;
  final int basicPay;
  final int allowances;
  final int deductions;
  final int incomeTax;
  final int eobi;
  final String status;
  final String creditedDate;
  final String? documentUrl;

  const SalaryMonth({
    required this.monthYear,
    required this.shortMonth,
    required this.netPay,
    required this.basicPay,
    required this.allowances,
    required this.deductions,
    required this.incomeTax,
    required this.eobi,
    required this.status,
    required this.creditedDate,
    this.documentUrl,
  });

  factory SalaryMonth.fromMap(Map<String, dynamic> map) {
    return SalaryMonth(
      monthYear: map['month_year']?.toString() ?? 'October 2026',
      shortMonth: map['short_month']?.toString() ?? 'Oct',
      netPay: (map['net_pay'] as num?)?.toInt() ?? 245000,
      basicPay: (map['basic_pay'] as num?)?.toInt() ?? 185000,
      allowances: (map['allowances'] as num?)?.toInt() ?? 75000,
      deductions: (map['deductions'] as num?)?.toInt() ?? 15000,
      incomeTax: (map['income_tax'] as num?)?.toInt() ?? 12500,
      eobi: (map['eobi'] as num?)?.toInt() ?? 2500,
      status: map['status']?.toString() ?? 'Paid',
      creditedDate: map['credited_date']?.toString() ?? '01 Nov 2026',
      documentUrl: map['document_url']?.toString(),
    );
  }

  Map<String, dynamic> toMap({required String employeeId}) {
    return {
      'employee_id': employeeId,
      'month_year': monthYear,
      'short_month': shortMonth,
      'net_pay': netPay,
      'basic_pay': basicPay,
      'allowances': allowances,
      'deductions': deductions,
      'income_tax': incomeTax,
      'eobi': eobi,
      'status': status,
      'credited_date': creditedDate,
      'document_url': documentUrl,
    };
  }
}

class LeaveBalance {
  final String type;
  final int remaining;
  final int total;

  const LeaveBalance({
    required this.type,
    required this.remaining,
    required this.total,
  });

  factory LeaveBalance.fromMap(Map<String, dynamic> map) {
    return LeaveBalance(
      type: map['type']?.toString() ?? 'Annual',
      remaining: (map['remaining'] as num?)?.toInt() ?? 12,
      total: (map['total'] as num?)?.toInt() ?? 18,
    );
  }
}

class LeaveApplication {
  final String id;
  final String type;
  final String dates;
  final String reason;
  final String status;
  final String appliedDate;
  final String? employeeId;
  final String? employeeName;
  final String? rejectionReason;
  final int days;

  const LeaveApplication({
    required this.id,
    required this.type,
    required this.dates,
    required this.reason,
    required this.status,
    required this.appliedDate,
    this.employeeId,
    this.employeeName,
    this.rejectionReason,
    this.days = 1,
  });

  factory LeaveApplication.fromMap(Map<String, dynamic> map) {
    return LeaveApplication(
      id: map['app_code']?.toString() ?? map['id']?.toString() ?? 'LV-000',
      type: map['type']?.toString() ?? 'Annual',
      dates: map['dates']?.toString() ?? '',
      reason: map['reason']?.toString() ?? '',
      status: map['status']?.toString() ?? 'Pending',
      appliedDate: map['applied_date']?.toString() ?? 'Today',
      employeeId: map['employee_id']?.toString(),
      employeeName: map['employee_name']?.toString() ?? 'Team Member',
      rejectionReason: map['rejection_reason']?.toString(),
      days: (map['days'] as num?)?.toInt() ?? 1,
    );
  }

  Map<String, dynamic> toMap({required String empId, required String empName}) {
    return {
      'app_code': id,
      'employee_id': empId,
      'employee_name': empName,
      'type': type,
      'dates': dates,
      'days': days,
      'reason': reason,
      'status': status,
      'applied_date': appliedDate,
      'rejection_reason': rejectionReason,
    };
  }
}

class AttendanceDay {
  final String dayOfWeek;
  final String date;
  final String status;
  final String? checkIn;
  final String? checkOut;
  final String? duration;
  final String location;
  final String? employeeId;

  const AttendanceDay({
    required this.dayOfWeek,
    required this.date,
    required this.status,
    this.checkIn,
    this.checkOut,
    this.duration,
    required this.location,
    this.employeeId,
  });

  factory AttendanceDay.fromMap(Map<String, dynamic> map) {
    return AttendanceDay(
      dayOfWeek: map['day_of_week']?.toString() ?? 'Mon',
      date: map['date']?.toString() ?? '',
      status: map['status']?.toString() ?? 'Present',
      checkIn: map['check_in']?.toString(),
      checkOut: map['check_out']?.toString(),
      duration: map['duration']?.toString(),
      location: map['location']?.toString() ?? 'Lahore Head Office',
      employeeId: map['employee_id']?.toString(),
    );
  }

  Map<String, dynamic> toMap({required String empId}) {
    return {
      'employee_id': empId,
      'day_of_week': dayOfWeek,
      'date': date,
      'status': status,
      'check_in': checkIn,
      'check_out': checkOut,
      'duration': duration,
      'location': location,
    };
  }
}

class PollOption {
  final String? id;
  final String text;
  final int votes;
  final double percentage;
  final int optionIndex;

  const PollOption({
    this.id,
    required this.text,
    required this.votes,
    required this.percentage,
    this.optionIndex = 0,
  });

  PollOption copyWith({
    String? id,
    String? text,
    int? votes,
    double? percentage,
    int? optionIndex,
  }) {
    return PollOption(
      id: id ?? this.id,
      text: text ?? this.text,
      votes: votes ?? this.votes,
      percentage: percentage ?? this.percentage,
      optionIndex: optionIndex ?? this.optionIndex,
    );
  }

  factory PollOption.fromMap(Map<String, dynamic> map, int totalVotes) {
    final v = (map['votes'] as num?)?.toInt() ?? 0;
    final pct = totalVotes > 0 ? (v / totalVotes) * 100 : 0.0;
    return PollOption(
      id: map['id']?.toString(),
      text: map['text']?.toString() ?? '',
      votes: v,
      percentage: double.parse(pct.toStringAsFixed(1)),
      optionIndex: (map['option_index'] as num?)?.toInt() ?? 0,
    );
  }
}

class Poll {
  final String id;
  final String question;
  final String endsDate;
  final bool isLive;
  final List<PollOption> options;
  final int? userVotedOptionIndex;
  final String? closedResultText;

  const Poll({
    required this.id,
    required this.question,
    required this.endsDate,
    required this.isLive,
    required this.options,
    this.userVotedOptionIndex,
    this.closedResultText,
  });

  Poll copyWith({
    String? id,
    String? question,
    String? endsDate,
    bool? isLive,
    List<PollOption>? options,
    int? userVotedOptionIndex,
    String? closedResultText,
  }) {
    return Poll(
      id: id ?? this.id,
      question: question ?? this.question,
      endsDate: endsDate ?? this.endsDate,
      isLive: isLive ?? this.isLive,
      options: options ?? this.options,
      userVotedOptionIndex: userVotedOptionIndex ?? this.userVotedOptionIndex,
      closedResultText: closedResultText ?? this.closedResultText,
    );
  }

  factory Poll.fromMap(
    Map<String, dynamic> map,
    List<PollOption> options,
    int? userVotedOptionIndex,
  ) {
    return Poll(
      id: map['id']?.toString() ?? '',
      question: map['question']?.toString() ?? '',
      endsDate: map['ends_date']?.toString() ?? 'Ends soon',
      isLive: map['is_live'] == true,
      options: options,
      userVotedOptionIndex: userVotedOptionIndex,
      closedResultText: map['closed_result_text']?.toString(),
    );
  }
}

class Announcement {
  final String id;
  final String title;
  final String content;
  final bool isPinned;
  final String date;
  final String authorName;

  const Announcement({
    required this.id,
    required this.title,
    required this.content,
    required this.isPinned,
    required this.date,
    this.authorName = 'HR Operations',
  });

  factory Announcement.fromMap(Map<String, dynamic> map) {
    return Announcement(
      id: map['id']?.toString() ?? '',
      title: map['title']?.toString() ?? '',
      content: map['content']?.toString() ?? '',
      isPinned: map['is_pinned'] == true,
      date: map['date']?.toString() ?? 'Today',
      authorName: map['author_name']?.toString() ?? 'HR Operations',
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'title': title,
      'content': content,
      'is_pinned': isPinned,
      'date': date,
      'author_name': authorName,
    };
  }
}

class OutdoorActivity {
  final String id;
  final String title;
  final String location;
  final String time;
  final String status;
  final int? attendeesCount;
  final bool isFieldVisit;
  final String? employeeId;

  const OutdoorActivity({
    required this.id,
    required this.title,
    required this.location,
    required this.time,
    required this.status,
    this.attendeesCount,
    required this.isFieldVisit,
    this.employeeId,
  });

  OutdoorActivity copyWith({
    String? id,
    String? title,
    String? location,
    String? time,
    String? status,
    int? attendeesCount,
    bool? isFieldVisit,
    String? employeeId,
  }) {
    return OutdoorActivity(
      id: id ?? this.id,
      title: title ?? this.title,
      location: location ?? this.location,
      time: time ?? this.time,
      status: status ?? this.status,
      attendeesCount: attendeesCount ?? this.attendeesCount,
      isFieldVisit: isFieldVisit ?? this.isFieldVisit,
      employeeId: employeeId ?? this.employeeId,
    );
  }

  factory OutdoorActivity.fromMap(Map<String, dynamic> map) {
    return OutdoorActivity(
      id: map['id']?.toString() ?? '',
      title: map['title']?.toString() ?? '',
      location: map['location']?.toString() ?? '',
      time: map['time']?.toString() ?? '',
      status: map['status']?.toString() ?? 'Scheduled',
      attendeesCount: (map['attendees_count'] as num?)?.toInt(),
      isFieldVisit: map['is_field_visit'] == true,
      employeeId: map['employee_id']?.toString(),
    );
  }

  Map<String, dynamic> toMap({required String empId}) {
    return {
      'employee_id': empId,
      'title': title,
      'location': location,
      'time': time,
      'status': status,
      'attendees_count': attendeesCount,
      'is_field_visit': isFieldVisit,
    };
  }
}

class CaseItem {
  final String id;
  final String title;
  final String category;
  final String status;
  final String assignedDesk;
  final String updatedDate;
  final String description;
  final String? employeeId;
  final String? employeeName;

  const CaseItem({
    required this.id,
    required this.title,
    required this.category,
    required this.status,
    required this.assignedDesk,
    required this.updatedDate,
    required this.description,
    this.employeeId,
    this.employeeName,
  });

  factory CaseItem.fromMap(Map<String, dynamic> map) {
    return CaseItem(
      id: map['id']?.toString() ?? '',
      title: map['title']?.toString() ?? '',
      category: map['category']?.toString() ?? 'IT Support',
      status: map['status']?.toString() ?? 'Open',
      assignedDesk: map['assigned_desk']?.toString() ?? 'IT Desk',
      updatedDate: map['updated_date']?.toString() ?? 'Today',
      description: map['description']?.toString() ?? '',
      employeeId: map['employee_id']?.toString(),
      employeeName: map['employee_name']?.toString() ?? 'Team Member',
    );
  }

  Map<String, dynamic> toMap({required String empId, required String empName}) {
    return {
      'id': id,
      'employee_id': empId,
      'employee_name': empName,
      'title': title,
      'category': category,
      'status': status,
      'assigned_desk': assignedDesk,
      'updated_date': updatedDate,
      'description': description,
    };
  }
}

class AppNotification {
  final String id;
  final String recipientId;
  final String title;
  final String body;
  final String type;
  final String date;
  final bool isRead;

  const AppNotification({
    required this.id,
    required this.recipientId,
    required this.title,
    required this.body,
    required this.type,
    required this.date,
    required this.isRead,
  });

  factory AppNotification.fromMap(Map<String, dynamic> map) {
    return AppNotification(
      id: map['id']?.toString() ?? '',
      recipientId: map['recipient_id']?.toString() ?? '',
      title: map['title']?.toString() ?? '',
      body: map['body']?.toString() ?? '',
      type: map['type']?.toString() ?? 'general',
      date: map['date']?.toString() ?? 'Just now',
      isRead: map['is_read'] == true,
    );
  }
}
