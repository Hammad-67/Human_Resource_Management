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
        if (_isDemoMode) return;
        _isAuthenticated = true;
        loadUserData();
      } else if (!_isDemoMode) {
        _isAuthenticated = false;
        _clearUserData();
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

  bool _isDemoMode = false;

  /// True only for the offline demo (sample data). A real Supabase session
  /// never shows sample data: lists are replaced with whatever the database
  /// returns, including empty lists.
  bool get isDemoMode => _isDemoMode;

  void loginAsDemoUser({Employee? demoEmployee}) {
    _isDemoMode = true;
    _isAuthenticated = true;
    _seedDemoData(demoEmployee);
    notifyListeners();
  }

  @visibleForTesting
  void setAuthenticatedForTesting(bool value, {Employee? testEmployee}) {
    _isAuthenticated = value;
    if (value) {
      _isDemoMode = true;
      _seedDemoData(testEmployee);
    } else {
      _isDemoMode = false;
      _clearUserData();
    }
    notifyListeners();
  }

  @visibleForTesting
  void addTeamLeaveForTesting(LeaveApplication leave) {
    _teamLeaveApplications = [leave, ..._teamLeaveApplications];
    notifyListeners();
  }

  void _seedDemoData(Employee? demoEmployee) {
    _employee = demoEmployee ?? SampleData.initialEmployee;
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
    _allEmployees = [];
    _isCheckedIn = true;
    _todayCheckInTime = '9:02 AM';
    _todayCheckOutTime = '--';
    _todayDuration = '--';
    _isOutdoorCheckedIn = false;
    _currentTabIndex = 0;
    _dbError = null;
  }

  static const Employee _placeholderEmployee = Employee(
    id: '',
    name: '',
    role: 'employee',
    department: '',
    joinedDate: '',
    manager: '',
    location: '',
    shift: '',
    email: '',
    phone: '',
    emergencyContact: '',
    documents: [],
  );

  void _clearUserData() {
    _employee = _placeholderEmployee;
    _salaries = [];
    _leaveBalances = [];
    _leaveApplications = [];
    _teamLeaveApplications = [];
    _recentAttendance = [];
    _polls = [];
    _announcements = [];
    _outdoorActivities = [];
    _cases = [];
    _notifications = [];
    _allEmployees = [];
    _isCheckedIn = false;
    _todayCheckInTime = '--';
    _todayCheckOutTime = '--';
    _todayDuration = '--';
    _isOutdoorCheckedIn = false;
    _currentTabIndex = 0;
  }

  bool _isLoading = false;
  bool get isLoading => _isLoading;

  String? _authError;
  String? get authError => _authError;

  String? _dbError;
  String? get dbError => _dbError;

  Employee _employee = _placeholderEmployee;
  Employee get employee => _employee;

  List<Employee> _allEmployees = [];
  List<Employee> get allEmployees => List.unmodifiable(_allEmployees);

  Future<bool> login(String email, String password) async {
    _isLoading = true;
    _authError = null;
    notifyListeners();

    try {
      final res = await _authService.signIn(email: email, password: password);
      _isAuthenticated = res.user != null && res.session != null;
      if (!_isAuthenticated) {
        _authError = 'Sign-in did not create a session. Please try again.';
        _isLoading = false;
        notifyListeners();
        return false;
      }
      _isDemoMode = false;
      _clearUserData();
      await loadUserData();
      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _isLoading = false;
      _isAuthenticated = false;
      _authError = e.toString().replaceAll('Exception: ', '');
      notifyListeners();
      return false;
    }
  }

  Future<void> logout() async {
    _isLoading = true;
    notifyListeners();
    if (!_isDemoMode) {
      await _authService.signOut();
    }
    _isDemoMode = false;
    _isAuthenticated = false;
    _clearUserData();
    _dbError = null;
    _isLoading = false;
    notifyListeners();
  }

  Future<void> resetPassword(String email) async {
    await _authService.resetPassword(email);
  }

  // --------------------------------------------------------------------------
  // Data Loading & Syncing
  // --------------------------------------------------------------------------
  Future<void>? _loadFuture;

  /// Loads the signed-in user's real data. Every list is replaced with
  /// whatever the database returns — including empty lists — so sample/demo
  /// data can never masquerade as a real employee's records. A failing
  /// section is reported in [dbError] without hiding the sections that loaded.
  Future<void> loadUserData() {
    if (_isDemoMode) return Future.value();
    final userId = _authService.currentUserId;
    if (userId == null) return Future.value();
    return _loadFuture ??= _loadUserData(userId).whenComplete(() {
      _loadFuture = null;
    });
  }

  Future<void> _loadUserData(String userId) async {
    _isLoading = true;
    _dbError = null;
    notifyListeners();
    final errors = <String>[];

    Future<T?> section<T>(String label, Future<T> Function() fetch) async {
      try {
        return await fetch();
      } catch (e) {
        errors.add('$label: ${e.toString().replaceAll('Exception: ', '')}');
        return null;
      }
    }

    // 1. Employee profile
    final emp = await section('profile', () => _dbService.getEmployee(userId));
    if (emp != null) {
      _employee = emp;
    } else {
      final email = _authService.currentUser?.email ?? '';
      _employee = _fallbackEmployee(email, userId);
      errors.add(
        'No employee profile found for $email. Ask HR to complete your '
        'onboarding; showing limited data until then.',
      );
    }

    // 2-8. Personal + company data (empty results stay empty)
    final salaries =
        await section('salary', () => _dbService.getSalaries(userId));
    if (salaries != null) _salaries = salaries;

    final balances = await section(
        'leave balances', () => _dbService.getLeaveBalances(userId));
    if (balances != null) _leaveBalances = balances;

    final leaves = await section(
        'leave applications', () => _dbService.getLeaveApplications(userId));
    if (leaves != null) _leaveApplications = leaves;

    if (_employee.isManager || _employee.isHrAdmin) {
      final team = await section(
          'team leave', () => _dbService.getAllLeaveApplications());
      if (team != null) _teamLeaveApplications = team;
    } else {
      _teamLeaveApplications = [];
    }

    final attendance =
        await section('attendance', () => _dbService.getAttendance(userId));
    if (attendance != null) {
      _recentAttendance = attendance;
      _syncTodayAttendance();
    }

    final polls = await section('polls', () => _dbService.getPolls(userId));
    if (polls != null) _polls = polls;

    final announcements =
        await section('announcements', () => _dbService.getAnnouncements());
    if (announcements != null) _announcements = announcements;

    final outdoor = await section(
        'outdoor activities', () => _dbService.getOutdoorActivities(userId));
    if (outdoor != null) _outdoorActivities = outdoor;

    final cases = await section(
      'cases',
      () => _dbService.getCases(
        userId: userId,
        isManagerOrHr: _employee.isManager || _employee.isHrAdmin,
      ),
    );
    if (cases != null) _cases = cases;

    final notifs = await section(
        'notifications', () => _dbService.getNotifications(userId));
    if (notifs != null) _notifications = notifs;

    if (_employee.isHrAdmin) {
      final all =
          await section('staff directory', () => _dbService.getAllEmployees());
      if (all != null) _allEmployees = all;
    } else {
      _allEmployees = [];
    }

    _dbError = errors.isEmpty ? null : errors.join('\n');
    _isLoading = false;
    notifyListeners();
  }

  Employee _fallbackEmployee(String email, String userId) {
    // Exact demo accounts keep their role if the seed profile is missing;
    // anyone else gets an honest placeholder, never someone else's identity.
    if (email == 'hr.admin@demo.worknest') {
      return const Employee(
        id: 'EMP-1001',
        name: 'Zainab Malik',
        role: 'hr_admin',
        designation: 'Director of HR',
        department: 'People & Culture',
        joinedDate: '',
        manager: 'Board of Directors',
        location: '',
        shift: '',
        email: 'hr.admin@demo.worknest',
        phone: '',
        emergencyContact: '',
        documents: [],
      );
    }
    if (email == 'sara.khan@demo.worknest') {
      return const Employee(
        id: 'EMP-1020',
        name: 'Sara Khan',
        role: 'manager',
        designation: 'Engineering Lead',
        department: 'Engineering',
        joinedDate: '',
        manager: 'Zainab Malik',
        location: '',
        shift: '',
        email: 'sara.khan@demo.worknest',
        phone: '',
        emergencyContact: '',
        documents: [],
      );
    }
    final localPart = email.split('@').first.replaceAll('.', ' ').trim();
    return Employee(
      id: '',
      authId: userId,
      name: localPart.isEmpty ? 'Employee' : localPart,
      role: 'employee',
      department: '',
      joinedDate: '',
      manager: '',
      location: '',
      shift: '',
      email: email,
      phone: '',
      emergencyContact: '',
      documents: const [],
    );
  }

  static String formatTime(DateTime dt) {
    final hour12 = dt.hour % 12 == 0 ? 12 : dt.hour % 12;
    final minute = dt.minute.toString().padLeft(2, '0');
    return '$hour12:$minute ${dt.hour >= 12 ? 'PM' : 'AM'}';
  }

  static String formatDayLabel(DateTime dt) {
    const months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec'
    ];
    return '${dt.day} ${months[dt.month - 1]}';
  }

  static String formatWeekday(DateTime dt) =>
      const ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'][dt.weekday - 1];

  void _syncTodayAttendance() {
    final todayLabel = formatDayLabel(DateTime.now());
    AttendanceDay? today;
    for (final day in _recentAttendance) {
      if (day.date == todayLabel) {
        today = day;
        break;
      }
    }
    if (today == null) {
      _isCheckedIn = false;
      _todayCheckInTime = '--';
      _todayCheckOutTime = '--';
      _todayDuration = '--';
      return;
    }
    _todayCheckInTime = today.checkIn ?? '--';
    _todayCheckOutTime = today.checkOut ?? '--';
    _todayDuration = today.duration ?? '--';
    _isCheckedIn = today.checkIn != null && today.checkOut == null;
  }

  // --------------------------------------------------------------------------
  // Profile Edits
  // --------------------------------------------------------------------------
  Future<void> updateProfile({
    required String name,
    required String phone,
    required String emergencyContact,
  }) async {
    final userId = _authService.currentUserId;
    if (!_isDemoMode && userId != null) {
      await _dbService.updateProfile(
        userId: userId,
        name: name,
        phone: phone,
        emergencyContact: emergencyContact,
      );
    }
    _employee = _employee.copyWith(
      name: name.trim(),
      phone: phone.trim(),
      emergencyContact: emergencyContact.trim(),
    );
    notifyListeners();
  }

  // --------------------------------------------------------------------------
  // Salary
  // --------------------------------------------------------------------------
  List<SalaryMonth> _salaries = [];
  List<SalaryMonth> get salaryMonths => List.unmodifiable(_salaries);

  SalaryMonth? get currentSalary =>
      _salaries.isNotEmpty ? _salaries.first : null;

  int get sixMonthsTotal =>
      _salaries.take(6).fold<int>(0, (sum, month) => sum + month.netPay);

  Future<void> addSalarySlip({
    required String targetEmployeeId,
    required SalaryMonth salary,
  }) async {
    await _dbService.addSalary(salary, targetEmployeeId);
    if (targetEmployeeId == _authService.currentUserId && !_isDemoMode) {
      _salaries.insert(0, salary);
      notifyListeners();
    }
  }

  // --------------------------------------------------------------------------
  // Leave
  // --------------------------------------------------------------------------
  List<LeaveBalance> _leaveBalances = [];
  List<LeaveBalance> get leaveBalances => List.unmodifiable(_leaveBalances);

  List<LeaveApplication> _leaveApplications = [];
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
    if (days < 1) {
      throw Exception('Leave must be at least 1 day.');
    }
    // Balance guard when balances are known (real data or demo seed).
    for (final balance in _leaveBalances) {
      if (balance.type == type && days > balance.remaining) {
        throw Exception(
          'Only ${balance.remaining} $type day(s) remaining; '
          'you requested $days.',
        );
      }
    }
    final nextIdNum =
        110 + _leaveApplications.length + _teamLeaveApplications.length;
    final appCode = 'LV-$nextIdNum';
    final now = DateTime.now();
    final newApp = LeaveApplication(
      id: appCode,
      type: type,
      dates: dates,
      reason: reason,
      status: 'Pending',
      appliedDate: '${formatDayLabel(now)} ${now.year}',
      days: days,
      employeeId: _authService.currentUserId,
      employeeName: _employee.name,
    );

    final userId = _authService.currentUserId;
    if (!_isDemoMode && userId != null) {
      await _dbService.submitLeaveApplication(
        employeeId: userId,
        employeeName: _employee.name,
        appCode: appCode,
        type: type,
        dates: dates,
        reason: reason,
        days: days,
      );
    }
    _leaveApplications.insert(0, newApp);
    notifyListeners();
  }

  Future<void> reviewLeave({
    required String applicationId,
    required String employeeId,
    required String leaveType,
    required int days,
    required String status, // 'Approved' or 'Rejected'
    String? rejectionReason,
  }) async {
    final idx = _teamLeaveApplications.indexWhere((l) => l.id == applicationId);
    final previous = idx != -1 ? _teamLeaveApplications[idx] : null;
    if (previous != null && previous.status != 'Pending') {
      throw Exception(
          'This request was already ${previous.status.toLowerCase()}.');
    }
    if (idx != -1) {
      _teamLeaveApplications[idx] = previous!.copyWith(
        status: status,
        rejectionReason: rejectionReason,
      );
      notifyListeners();
    }
    try {
      if (!_isDemoMode && _authService.currentUserId != null) {
        await _dbService.reviewLeaveApplication(
          applicationId: applicationId,
          employeeId: employeeId,
          leaveType: leaveType,
          days: days,
          status: status,
          rejectionReason: rejectionReason,
        );
      }
    } catch (e) {
      if (idx != -1 && previous != null) {
        _teamLeaveApplications[idx] = previous;
        notifyListeners();
      }
      rethrow;
    }
  }

  // --------------------------------------------------------------------------
  // Attendance
  // --------------------------------------------------------------------------
  bool _isCheckedIn = false;
  bool get isCheckedIn => _isCheckedIn;

  String _todayCheckInTime = '--';
  String get todayCheckInTime => _todayCheckInTime;

  String _todayCheckOutTime = '--';
  String get todayCheckOutTime => _todayCheckOutTime;

  String _todayDuration = '--';
  String get todayDuration => _todayDuration;

  int get presentCount =>
      _recentAttendance.where((a) => a.status == 'Present').length;
  int get lateCount =>
      _recentAttendance.where((a) => a.status == 'Late').length;
  int get absentCount =>
      _recentAttendance.where((a) => a.status == 'Absent').length;
  int get leaveCount => _recentAttendance
      .where((a) => a.status == 'On Leave' || a.status == 'Leave')
      .length;

  List<AttendanceDay> _recentAttendance = [];
  List<AttendanceDay> get recentAttendance =>
      List.unmodifiable(_recentAttendance);

  Future<void> toggleAttendanceCheckInOut() async {
    final now = DateTime.now();
    final timeLabel = formatTime(now);
    final todayLabel = formatDayLabel(now);
    final todayIndex =
        _recentAttendance.indexWhere((a) => a.date == todayLabel);
    final userId = _authService.currentUserId;
    final useDb = !_isDemoMode && userId != null;

    if (!_isCheckedIn) {
      // Check in: create (or reopen) today's row with the real time.
      final status = (now.hour > 9 || (now.hour == 9 && now.minute > 15))
          ? 'Late'
          : 'Present';
      var day = AttendanceDay(
        id: todayIndex != -1 ? _recentAttendance[todayIndex].id : null,
        dayOfWeek: formatWeekday(now),
        date: todayLabel,
        status: status,
        checkIn: timeLabel,
        location: _employee.location.isEmpty
            ? 'Lahore Head Office'
            : _employee.location,
        employeeId: userId,
      );
      if (useDb) {
        final rowId = await _dbService.recordAttendance(day, userId);
        day = day.copyWith(id: rowId);
      }
      if (todayIndex != -1) {
        _recentAttendance[todayIndex] = day;
      } else {
        _recentAttendance.insert(0, day);
      }
      _isCheckedIn = true;
      _todayCheckInTime = timeLabel;
      _todayCheckOutTime = '--';
      _todayDuration = '--';
    } else {
      // Check out: update today's row; duration from the stored check-in.
      final existing = todayIndex != -1 ? _recentAttendance[todayIndex] : null;
      final checkInLabel = existing?.checkIn ?? _todayCheckInTime;
      final duration = _durationLabel(checkInLabel, now);
      var day = AttendanceDay(
        id: existing?.id,
        dayOfWeek: existing?.dayOfWeek ?? formatWeekday(now),
        date: todayLabel,
        status: existing?.status ?? 'Present',
        checkIn: checkInLabel == '--' ? null : checkInLabel,
        checkOut: timeLabel,
        duration: duration,
        location: existing?.location ??
            (_employee.location.isEmpty
                ? 'Lahore Head Office'
                : _employee.location),
        employeeId: userId,
      );
      if (useDb) {
        final rowId = await _dbService.recordAttendance(day, userId);
        day = day.copyWith(id: rowId);
      }
      if (todayIndex != -1) {
        _recentAttendance[todayIndex] = day;
      } else {
        _recentAttendance.insert(0, day);
      }
      _isCheckedIn = false;
      _todayCheckOutTime = timeLabel;
      _todayDuration = duration ?? '--';
    }
    notifyListeners();
  }

  String? _durationLabel(String checkInLabel, DateTime checkOut) {
    final match = RegExp(r'^(\d{1,2}):(\d{2})\s*(AM|PM)$', caseSensitive: false)
        .firstMatch(checkInLabel.trim());
    if (match == null) return null;
    var hour = int.parse(match.group(1)!);
    final minute = int.parse(match.group(2)!);
    final isPm = match.group(3)!.toUpperCase() == 'PM';
    if (isPm && hour != 12) hour += 12;
    if (!isPm && hour == 12) hour = 0;
    final start =
        DateTime(checkOut.year, checkOut.month, checkOut.day, hour, minute);
    final diff = checkOut.difference(start);
    if (diff.isNegative) return null;
    return '${diff.inHours} hrs ${diff.inMinutes % 60} mins';
  }

  // --------------------------------------------------------------------------
  // Polls
  // --------------------------------------------------------------------------
  List<Poll> _polls = [];
  List<Poll> get polls => List.unmodifiable(_polls);

  Future<void> votePoll(String pollId, int optionIndex) async {
    final index = _polls.indexWhere((p) => p.id == pollId);
    if (index == -1) return;
    final poll = _polls[index];
    if (!poll.isLive || poll.userVotedOptionIndex != null) return;
    if (optionIndex < 0 || optionIndex >= poll.options.length) return;

    final selectedOption = poll.options[optionIndex];
    final userId = _authService.currentUserId;
    if (!_isDemoMode && userId != null) {
      if (selectedOption.id == null) {
        throw Exception('This poll is not available for voting yet.');
      }
      await _dbService.votePoll(
        pollId: pollId,
        optionId: selectedOption.id!,
        userId: userId,
      );
    }

    final updatedOptions = List<PollOption>.from(poll.options);
    updatedOptions[optionIndex] =
        selectedOption.copyWith(votes: selectedOption.votes + 1);
    final totalVotes = updatedOptions.fold<int>(0, (sum, o) => sum + o.votes);
    for (int i = 0; i < updatedOptions.length; i++) {
      final pct =
          totalVotes == 0 ? 0.0 : (updatedOptions[i].votes / totalVotes) * 100;
      updatedOptions[i] = updatedOptions[i]
          .copyWith(percentage: double.parse(pct.toStringAsFixed(1)));
    }
    _polls[index] = poll.copyWith(
      options: updatedOptions,
      userVotedOptionIndex: optionIndex,
    );
    notifyListeners();
  }

  Future<void> createPoll({
    required String question,
    required String endsDate,
    required List<String> options,
  }) async {
    if (_isDemoMode) {
      _polls.insert(
        0,
        Poll(
          id: 'demo-${DateTime.now().millisecondsSinceEpoch}',
          question: question.trim(),
          endsDate: endsDate.trim(),
          isLive: true,
          options: [
            for (var i = 0; i < options.length; i++)
              PollOption(
                  text: options[i].trim(),
                  votes: 0,
                  percentage: 0,
                  optionIndex: i),
          ],
        ),
      );
      notifyListeners();
      return;
    }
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
  List<Announcement> _announcements = [];
  List<Announcement> get announcements => List.unmodifiable(_announcements);

  Future<void> postAnnouncement({
    required String title,
    required String content,
    required bool isPinned,
  }) async {
    final author = _employee.name;
    if (!_isDemoMode) {
      await _dbService.createAnnouncement(
        title: title,
        content: content,
        isPinned: isPinned,
        authorName: author,
      );
    }
    final now = DateTime.now();
    final newAnnounce = Announcement(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      title: title,
      content: content,
      isPinned: isPinned,
      date: '${formatDayLabel(now)} ${now.year}',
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

  List<OutdoorActivity> _outdoorActivities = [];
  List<OutdoorActivity> get outdoorActivities =>
      List.unmodifiable(_outdoorActivities);

  Future<void> checkInOutdoorLocation() async {
    final index = _outdoorActivities.indexWhere((a) => a.isFieldVisit);
    if (index == -1) {
      throw Exception('No field visit scheduled to check in to.');
    }
    final status = 'Checked in • ${formatTime(DateTime.now())}';
    final item = _outdoorActivities[index];
    if (!_isDemoMode && _authService.currentUserId != null) {
      await _dbService.updateOutdoorStatus(item.id, status);
    }
    _outdoorActivities[index] = item.copyWith(status: status);
    _isOutdoorCheckedIn = true;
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
    final userId = _authService.currentUserId;
    if (!_isDemoMode && userId != null) {
      await _dbService.recordOutdoorActivity(act, userId);
      await loadUserData();
      return;
    }
    _outdoorActivities.insert(0, act);
    notifyListeners();
  }

  // --------------------------------------------------------------------------
  // Cases
  // --------------------------------------------------------------------------
  List<CaseItem> _cases = [];
  List<CaseItem> get cases => List.unmodifiable(_cases);

  int get openCasesCount => _cases
      .where((c) => c.status != 'Resolved' && c.status != 'Closed')
      .length;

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

    final userId = _authService.currentUserId;
    if (!_isDemoMode && userId != null) {
      await _dbService.addCase(
        caseItem: newCase,
        employeeId: userId,
        employeeName: _employee.name,
      );
    }
    _cases.insert(0, newCase);
    notifyListeners();
  }

  Future<void> updateCaseStatus(String caseId, String newStatus) async {
    final idx = _cases.indexWhere((c) => c.id == caseId);
    if (idx == -1) return;
    final old = _cases[idx];
    _cases[idx] = old.copyWith(status: newStatus, updatedDate: 'Today');
    notifyListeners();
    try {
      if (!_isDemoMode && _authService.currentUserId != null) {
        await _dbService.updateCaseStatus(caseId: caseId, status: newStatus);
      }
    } catch (e) {
      _cases[idx] = old;
      notifyListeners();
      rethrow;
    }
  }

  // --------------------------------------------------------------------------
  // Notifications
  // --------------------------------------------------------------------------
  List<AppNotification> _notifications = [];
  List<AppNotification> get notifications => List.unmodifiable(_notifications);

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
      if (!_isDemoMode) await _dbService.markNotificationRead(id);
    }
  }

  // --------------------------------------------------------------------------
  // HR Admin Employee Directory
  // --------------------------------------------------------------------------
  Future<void> createEmployee({
    required String name,
    required String email,
    required String password,
    required String role,
    required String department,
    required String designation,
    required String managerName,
    required String phone,
  }) async {
    if (_isDemoMode) {
      _allEmployees = [
        Employee(
          id: 'EMP-${1000 + _allEmployees.length + 1}',
          name: name,
          role: role,
          designation: designation,
          department: department,
          joinedDate: 'Today',
          manager: managerName,
          location: 'Lahore Head Office',
          shift: '09:00 AM - 06:00 PM',
          email: email,
          phone: phone,
          emergencyContact: '',
          documents: const [],
        ),
        ..._allEmployees,
      ];
      notifyListeners();
      return;
    }
    // 1. Create the login account (secondary client; HR session untouched).
    final newUserId =
        await _authService.createUserAccount(email: email, password: password);
    // 2. Create the profile row keyed by that auth user id (schema FK).
    final empId = 'EMP-${1000 + _allEmployees.length + 1}';
    await _dbService.createEmployeeRecord(
      id: newUserId,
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
