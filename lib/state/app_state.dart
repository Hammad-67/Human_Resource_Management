import 'dart:async';
import 'package:flutter/foundation.dart';
import '../data/sample_data.dart';
import '../models/models.dart';
import '../services/auth_service.dart';
import '../services/database_service.dart';

class AppState extends ChangeNotifier {
  final AuthService _authService = AuthService();
  final DatabaseService _dbService = DatabaseService();
  StreamSubscription? _authSub;

  AppState() {
    _initAuthListener();
  }

  void _initAuthListener() {
    _authSub = _authService.authStateChanges.listen((data) {
      if (data.session != null) {
        _isAuthenticated = true;
        loadUserData();
      } else {
        _isAuthenticated = false;
        _resetToDemoDefaults();
        notifyListeners();
      }
    });

    if (_authService.isAuthenticated) {
      _isAuthenticated = true;
      loadUserData();
    }
  }

  @override
  void dispose() {
    _authSub?.cancel();
    super.dispose();
  }

  // --------------------------------------------------------------------------
  // Navigation
  // --------------------------------------------------------------------------
  int _currentTabIndex = 0;
  int get currentTabIndex => _currentTabIndex;

  void setTabIndex(int index) {
    if (_currentTabIndex != index) {
      _currentTabIndex = index;
      notifyListeners();
    }
  }

  // --------------------------------------------------------------------------
  // Authentication & State
  // --------------------------------------------------------------------------
  bool _isAuthenticated = false;
  bool get isAuthenticated => _isAuthenticated;

  void loginAsDemoUser({Employee? demoEmployee}) {
    _isAuthenticated = true;
    if (demoEmployee != null) {
      _employee = demoEmployee;
    }
    notifyListeners();
  }

  @visibleForTesting
  void setAuthenticatedForTesting(bool value, {Employee? testEmployee}) {
    _isAuthenticated = value;
    if (testEmployee != null) {
      _employee = testEmployee;
    }
    notifyListeners();
  }

  bool _isLoading = false;
  bool get isLoading => _isLoading;

  String? _authError;
  String? get authError => _authError;

  String? _dbError;
  String? get dbError => _dbError;

  Employee _employee = SampleData.initialEmployee;
  Employee get employee => _employee;

  List<Employee> _allEmployees = [];
  List<Employee> get allEmployees => List.unmodifiable(_allEmployees);

  Future<bool> login(String email, String password) async {
    _isLoading = true;
    _authError = null;
    notifyListeners();

    try {
      final res = await _authService.signIn(email: email, password: password);
      _isAuthenticated = res.user != null;
      if (_isAuthenticated) {
        await loadUserData();
      }
      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _isLoading = false;
      _authError = e.toString().replaceAll('Exception: ', '');
      notifyListeners();
      return false;
    }
  }

  Future<void> logout() async {
    _isLoading = true;
    notifyListeners();
    await _authService.signOut();
    _isAuthenticated = false;
    _resetToDemoDefaults();
    _isLoading = false;
    notifyListeners();
  }

  Future<void> resetPassword(String email) async {
    await _authService.resetPassword(email);
  }

  void _resetToDemoDefaults() {
    _employee = SampleData.initialEmployee;
    _salaries = List.from(SampleData.salaryMonths);
    _leaveBalances = List.from(SampleData.leaveBalances);
    _leaveApplications = List.from(SampleData.leaveApplications);
    _teamLeaveApplications = [];
    _recentAttendance = List.from(SampleData.recentAttendance);
    _polls = List.from(SampleData.polls);
    _announcements = List.from(SampleData.announcements);
    _outdoorActivities = List.from(SampleData.outdoorActivities);
    _cases = List.from(SampleData.initialCases);
    _notifications = [];
    _currentTabIndex = 0;
  }

  // --------------------------------------------------------------------------
  // Data Loading & Syncing
  // --------------------------------------------------------------------------
  Future<void> loadUserData() async {
    final userId = _authService.currentUserId;
    if (userId == null) return;

    _isLoading = true;
    _dbError = null;
    notifyListeners();

    try {
      // 1. Load Employee Profile
      final emp = await _dbService.getEmployee(userId);
      if (emp != null) {
        _employee = emp;
      } else {
        // Fallback for demo users based on email
        final email = _authService.currentUser?.email ?? '';
        if (email.contains('admin')) {
          _employee = const Employee(
            id: 'EMP-1001',
            name: 'Zainab Malik',
            role: 'hr_admin',
            department: 'People & Culture',
            joinedDate: '10 Jan 2022',
            manager: 'Board of Directors',
            location: 'Lahore Head Office',
            shift: '09:00 AM - 06:00 PM',
            email: 'hr.admin@demo.worknest',
            phone: '+92 301 1111001',
            emergencyContact: 'Family Contact',
            documents: ['HR_Charter.pdf'],
          );
        } else if (email.contains('sara') || email.contains('manager')) {
          _employee = const Employee(
            id: 'EMP-1020',
            name: 'Sara Khan',
            role: 'manager',
            department: 'Engineering',
            joinedDate: '15 Feb 2023',
            manager: 'Zainab Malik',
            location: 'Lahore Head Office',
            shift: '09:00 AM - 06:00 PM',
            email: 'sara.khan@demo.worknest',
            phone: '+92 301 2222020',
            emergencyContact: 'Family Contact',
            documents: ['Leadership_Contract.pdf'],
          );
        }
      }

      // 2. Load Salaries
      final dbSalaries = await _dbService.getSalaries(userId);
      if (dbSalaries.isNotEmpty) {
        _salaries = dbSalaries;
      } else if (_employee.id == 'EMP-1042') {
        _salaries = List.from(SampleData.salaryMonths);
      }

      // 3. Load Leave Balances & Applications
      final dbBalances = await _dbService.getLeaveBalances(userId);
      if (dbBalances.isNotEmpty) {
        _leaveBalances = dbBalances;
      }

      final dbLeaves = await _dbService.getLeaveApplications(userId);
      if (dbLeaves.isNotEmpty) {
        _leaveApplications = dbLeaves;
      }

      // If Manager or HR Admin, load all team leave applications
      if (_employee.isManager || _employee.isHrAdmin) {
        final allLeaves = await _dbService.getAllLeaveApplications();
        if (allLeaves.isNotEmpty) {
          _teamLeaveApplications = allLeaves;
        }
      }

      // 4. Load Attendance
      final dbAttendance = await _dbService.getAttendance(userId);
      if (dbAttendance.isNotEmpty) {
        _recentAttendance = dbAttendance;
        final latest = dbAttendance.first;
        _isCheckedIn = latest.checkOut == null && latest.checkIn != null;
        if (latest.checkIn != null) _todayCheckInTime = latest.checkIn!;
        if (latest.checkOut != null) _todayCheckOutTime = latest.checkOut!;
        if (latest.duration != null) _todayDuration = latest.duration!;
      }

      // 5. Load Polls & Announcements
      final dbPolls = await _dbService.getPolls(userId);
      if (dbPolls.isNotEmpty) {
        _polls = dbPolls;
      }

      final dbAnnounce = await _dbService.getAnnouncements();
      if (dbAnnounce.isNotEmpty) {
        _announcements = dbAnnounce;
      }

      // 6. Outdoor Activities
      final dbOutdoor = await _dbService.getOutdoorActivities(userId);
      if (dbOutdoor.isNotEmpty) {
        _outdoorActivities = dbOutdoor;
      }

      // 7. Cases
      final dbCases = await _dbService.getCases(
        userId: userId,
        isManagerOrHr: _employee.isManager || _employee.isHrAdmin,
      );
      if (dbCases.isNotEmpty) {
        _cases = dbCases;
      }

      // 8. Notifications
      final dbNotifs = await _dbService.getNotifications(userId);
      _notifications = dbNotifs;

      // 9. All employees (for HR admin directory)
      if (_employee.isHrAdmin) {
        _allEmployees = await _dbService.getAllEmployees();
      }
    } catch (e) {
      _dbError = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // --------------------------------------------------------------------------
  // Profile Edits
  // --------------------------------------------------------------------------
  Future<void> updateProfile({
    required String name,
    required String phone,
    required String emergencyContact,
  }) async {
    _employee = _employee.copyWith(
      name: name.trim(),
      phone: phone.trim(),
      emergencyContact: emergencyContact.trim(),
    );
    notifyListeners();

    final userId = _authService.currentUserId;
    if (userId != null) {
      try {
        await _dbService.updateProfile(
          userId: userId,
          name: name,
          phone: phone,
          emergencyContact: emergencyContact,
        );
      } catch (_) {}
    }
  }

  // --------------------------------------------------------------------------
  // Salary
  // --------------------------------------------------------------------------
  List<SalaryMonth> _salaries = List.from(SampleData.salaryMonths);
  List<SalaryMonth> get salaryMonths => List.unmodifiable(_salaries);

  SalaryMonth get currentSalary =>
      _salaries.isNotEmpty ? _salaries.first : SampleData.salaryMonths.first;

  int get sixMonthsTotal =>
      _salaries.fold<int>(0, (sum, month) => sum + month.netPay);

  Future<void> addSalarySlip({
    required String targetEmployeeId,
    required SalaryMonth salary,
  }) async {
    await _dbService.addSalary(salary, targetEmployeeId);
    if (targetEmployeeId == _authService.currentUserId) {
      _salaries.insert(0, salary);
      notifyListeners();
    }
  }

  // --------------------------------------------------------------------------
  // Leave
  // --------------------------------------------------------------------------
  List<LeaveBalance> _leaveBalances = List.from(SampleData.leaveBalances);
  List<LeaveBalance> get leaveBalances => List.unmodifiable(_leaveBalances);

  List<LeaveApplication> _leaveApplications =
      List.from(SampleData.leaveApplications);
  List<LeaveApplication> get leaveApplications =>
      List.unmodifiable(_leaveApplications);

  List<LeaveApplication> _teamLeaveApplications = [];
  List<LeaveApplication> get teamLeaveApplications =>
      List.unmodifiable(_teamLeaveApplications);

  int get pendingTeamLeavesCount =>
      _teamLeaveApplications.where((l) => l.status == 'Pending').length;

  Future<void> applyLeave({
    required String type,
    required String dates,
    required String reason,
    int days = 1,
  }) async {
    final nextIdNum = 110 + _leaveApplications.length;
    final appCode = 'LV-$nextIdNum';
    final newApp = LeaveApplication(
      id: appCode,
      type: type,
      dates: dates,
      reason: reason,
      status: 'Pending',
      appliedDate: 'Today',
      days: days,
      employeeId: _authService.currentUserId,
      employeeName: _employee.name,
    );

    _leaveApplications.insert(0, newApp);
    notifyListeners();

    final userId = _authService.currentUserId;
    if (userId != null) {
      try {
        await _dbService.submitLeaveApplication(
          employeeId: userId,
          employeeName: _employee.name,
          appCode: appCode,
          type: type,
          dates: dates,
          reason: reason,
          days: days,
        );
      } catch (_) {}
    }
  }

  Future<void> reviewLeave({
    required String applicationId,
    required String employeeId,
    required String leaveType,
    required int days,
    required String status, // 'Approved' or 'Rejected'
    String? rejectionReason,
  }) async {
    // Optimistic UI update in team leaves
    final idx = _teamLeaveApplications.indexWhere((l) => l.id == applicationId);
    if (idx != -1) {
      final old = _teamLeaveApplications[idx];
      _teamLeaveApplications[idx] = LeaveApplication(
        id: old.id,
        type: old.type,
        dates: old.dates,
        reason: old.reason,
        status: status,
        appliedDate: old.appliedDate,
        employeeId: old.employeeId,
        employeeName: old.employeeName,
        rejectionReason: rejectionReason,
        days: old.days,
      );
      notifyListeners();
    }

    try {
      await _dbService.reviewLeaveApplication(
        applicationId: applicationId,
        employeeId: employeeId,
        leaveType: leaveType,
        days: days,
        status: status,
        rejectionReason: rejectionReason,
      );
    } catch (_) {}
  }

  // --------------------------------------------------------------------------
  // Attendance
  // --------------------------------------------------------------------------
  bool _isCheckedIn = true;
  bool get isCheckedIn => _isCheckedIn;

  String _todayCheckInTime = '9:02 AM';
  String get todayCheckInTime => _todayCheckInTime;

  String _todayCheckOutTime = '6:05 PM';
  String get todayCheckOutTime => _todayCheckOutTime;

  String _todayDuration = '9 hrs 3 mins';
  String get todayDuration => _todayDuration;

  int get presentCount =>
      _recentAttendance.where((a) => a.status == 'Present').length + 15;
  int get lateCount =>
      _recentAttendance.where((a) => a.status == 'Late').length + 1;
  int get absentCount => 1;
  int get leaveCount => 2;

  List<AttendanceDay> _recentAttendance =
      List.from(SampleData.recentAttendance);
  List<AttendanceDay> get recentAttendance =>
      List.unmodifiable(_recentAttendance);

  Future<void> toggleAttendanceCheckInOut() async {
    _isCheckedIn = !_isCheckedIn;

    if (!_isCheckedIn) {
      _todayCheckOutTime = '6:05 PM';
      _todayDuration = '9 hrs 3 mins';
      if (_recentAttendance.isNotEmpty) {
        _recentAttendance[0] = AttendanceDay(
          dayOfWeek: 'Thu',
          date: '29 Oct',
          status: 'Present',
          checkIn: _todayCheckInTime,
          checkOut: _todayCheckOutTime,
          duration: _todayDuration,
          location: 'Lahore Head Office',
        );
      }
    } else {
      _todayCheckInTime = '9:02 AM';
      if (_recentAttendance.isNotEmpty) {
        _recentAttendance[0] = AttendanceDay(
          dayOfWeek: 'Thu',
          date: '29 Oct',
          status: 'Present',
          checkIn: _todayCheckInTime,
          checkOut: null,
          duration: null,
          location: 'Lahore Head Office',
        );
      }
    }
    notifyListeners();

    final userId = _authService.currentUserId;
    if (userId != null && _recentAttendance.isNotEmpty) {
      try {
        await _dbService.recordAttendance(_recentAttendance.first, userId);
      } catch (_) {}
    }
  }

  // --------------------------------------------------------------------------
  // Polls
  // --------------------------------------------------------------------------
  List<Poll> _polls = List.from(SampleData.polls);
  List<Poll> get polls => List.unmodifiable(_polls);

  Future<void> votePoll(String pollId, int optionIndex) async {
    final index = _polls.indexWhere((p) => p.id == pollId);
    if (index == -1) return;

    final poll = _polls[index];
    if (!poll.isLive || poll.userVotedOptionIndex != null) return;

    final updatedOptions = List<PollOption>.from(poll.options);
    if (optionIndex >= 0 && optionIndex < updatedOptions.length) {
      final selectedOption = updatedOptions[optionIndex];
      final updatedVotes = selectedOption.votes + 1;
      updatedOptions[optionIndex] = selectedOption.copyWith(
        votes: updatedVotes,
      );

      final totalVotes =
          updatedOptions.fold<int>(0, (sum, o) => sum + o.votes);
      for (int i = 0; i < updatedOptions.length; i++) {
        final pct = (updatedOptions[i].votes / totalVotes) * 100;
        updatedOptions[i] = updatedOptions[i].copyWith(
          percentage: double.parse(pct.toStringAsFixed(1)),
        );
      }

      _polls[index] = poll.copyWith(
        options: updatedOptions,
        userVotedOptionIndex: optionIndex,
      );
      notifyListeners();

      final userId = _authService.currentUserId;
      if (userId != null && selectedOption.id != null) {
        try {
          await _dbService.votePoll(
            pollId: pollId,
            optionId: selectedOption.id!,
            userId: userId,
          );
        } catch (_) {}
      }
    }
  }

  Future<void> createPoll({
    required String question,
    required String endsDate,
    required List<String> options,
  }) async {
    final creatorId = _authService.currentUserId ?? '';
    await _dbService.createPoll(
      question: question,
      endsDate: endsDate,
      optionTexts: options,
      creatorId: creatorId,
    );
    await loadUserData();
  }

  // --------------------------------------------------------------------------
  // Announcements
  // --------------------------------------------------------------------------
  List<Announcement> _announcements = List.from(SampleData.announcements);
  List<Announcement> get announcements => List.unmodifiable(_announcements);

  Future<void> postAnnouncement({
    required String title,
    required String content,
    required bool isPinned,
  }) async {
    final author = _employee.name;
    await _dbService.createAnnouncement(
      title: title,
      content: content,
      isPinned: isPinned,
      authorName: author,
    );
    final newAnnounce = Announcement(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      title: title,
      content: content,
      isPinned: isPinned,
      date: 'Today',
      authorName: author,
    );
    _announcements.insert(0, newAnnounce);
    notifyListeners();
  }

  // --------------------------------------------------------------------------
  // Outdoor Activities
  // --------------------------------------------------------------------------
  bool _isOutdoorCheckedIn = false;
  bool get isOutdoorCheckedIn => _isOutdoorCheckedIn;

  List<OutdoorActivity> _outdoorActivities =
      List.from(SampleData.outdoorActivities);
  List<OutdoorActivity> get outdoorActivities =>
      List.unmodifiable(_outdoorActivities);

  Future<void> checkInOutdoorLocation() async {
    _isOutdoorCheckedIn = true;
    final index = _outdoorActivities.indexWhere((a) => a.isFieldVisit);
    if (index != -1) {
      _outdoorActivities[index] = _outdoorActivities[index].copyWith(
        status: 'Checked in • 10:00 AM',
      );
      final item = _outdoorActivities[index];
      if (item.id.isNotEmpty) {
        try {
          await _dbService.updateOutdoorStatus(item.id, 'Checked in • 10:00 AM');
        } catch (_) {}
      }
    }
    notifyListeners();
  }

  Future<void> recordOutdoorActivity({
    required String title,
    required String location,
    required String time,
    required bool isFieldVisit,
  }) async {
    final act = OutdoorActivity(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      title: title,
      location: location,
      time: time,
      status: 'Scheduled',
      isFieldVisit: isFieldVisit,
    );
    _outdoorActivities.insert(0, act);
    notifyListeners();

    final userId = _authService.currentUserId;
    if (userId != null) {
      try {
        await _dbService.recordOutdoorActivity(act, userId);
      } catch (_) {}
    }
  }

  // --------------------------------------------------------------------------
  // Cases
  // --------------------------------------------------------------------------
  List<CaseItem> _cases = List.from(SampleData.initialCases);
  List<CaseItem> get cases => List.unmodifiable(_cases);

  int get openCasesCount =>
      _cases.where((c) => c.status != 'Resolved' && c.status != 'Closed').length;

  Future<void> addCase({
    required String category,
    required String title,
    required String description,
  }) async {
    String prefix;
    String desk;

    if (category.toLowerCase().contains('hr')) {
      prefix = 'HR';
      desk = 'HR Desk';
    } else if (category.toLowerCase().contains('admin') ||
        category.toLowerCase().contains('facilities')) {
      prefix = 'ADM';
      desk = 'Admin Desk';
    } else {
      prefix = 'IT';
      desk = 'IT Desk';
    }

    int maxSeq = 0;
    for (final c in _cases) {
      if (c.id.startsWith('$prefix-')) {
        final numPart = c.id.substring(prefix.length + 1);
        final val = int.tryParse(numPart);
        if (val != null && val > maxSeq) {
          maxSeq = val;
        }
      }
    }

    final newSeq = maxSeq > 0 ? maxSeq + 1 : 105;
    final formattedSeq =
        newSeq < 100 ? newSeq.toString().padLeft(3, '0') : '$newSeq';
    final newId = '$prefix-$formattedSeq';

    final newCase = CaseItem(
      id: newId,
      title: title.trim(),
      category: category,
      status: 'Open',
      assignedDesk: desk,
      updatedDate: 'Today',
      description: description.trim(),
      employeeId: _authService.currentUserId,
      employeeName: _employee.name,
    );

    _cases.insert(0, newCase);
    notifyListeners();

    final userId = _authService.currentUserId;
    if (userId != null) {
      try {
        await _dbService.addCase(
          caseItem: newCase,
          employeeId: userId,
          employeeName: _employee.name,
        );
      } catch (_) {}
    }
  }

  Future<void> updateCaseStatus(String caseId, String newStatus) async {
    final idx = _cases.indexWhere((c) => c.id == caseId);
    if (idx != -1) {
      final old = _cases[idx];
      _cases[idx] = CaseItem(
        id: old.id,
        title: old.title,
        category: old.category,
        status: newStatus,
        assignedDesk: old.assignedDesk,
        updatedDate: 'Today',
        description: old.description,
        employeeId: old.employeeId,
        employeeName: old.employeeName,
      );
      notifyListeners();

      try {
        await _dbService.updateCaseStatus(
          caseId: caseId,
          status: newStatus,
        );
      } catch (_) {}
    }
  }

  // --------------------------------------------------------------------------
  // Notifications
  // --------------------------------------------------------------------------
  List<AppNotification> _notifications = [];
  List<AppNotification> get notifications =>
      List.unmodifiable(_notifications);

  int get unreadNotificationsCount =>
      _notifications.where((n) => !n.isRead).length;

  Future<void> markNotificationAsRead(String id) async {
    final idx = _notifications.indexWhere((n) => n.id == id);
    if (idx != -1) {
      final old = _notifications[idx];
      _notifications[idx] = AppNotification(
        id: old.id,
        recipientId: old.recipientId,
        title: old.title,
        body: old.body,
        type: old.type,
        date: old.date,
        isRead: true,
      );
      notifyListeners();
      await _dbService.markNotificationRead(id);
    }
  }

  // --------------------------------------------------------------------------
  // HR Admin Employee Directory
  // --------------------------------------------------------------------------
  Future<void> createEmployee({
    required String name,
    required String email,
    required String role,
    required String department,
    required String designation,
    required String managerName,
    required String phone,
  }) async {
    final empId = 'EMP-${1000 + _allEmployees.length + 1}';
    final dummyId = 'temp-${DateTime.now().millisecondsSinceEpoch}';
    await _dbService.createEmployeeRecord(
      id: dummyId,
      empId: empId,
      name: name,
      email: email,
      role: role,
      department: department,
      designation: designation,
      managerName: managerName,
      phone: phone,
    );
    await loadUserData();
  }
}
