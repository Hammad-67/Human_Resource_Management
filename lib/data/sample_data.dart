import '../models/models.dart';

class SampleData {
  static const Employee initialEmployee = Employee(
    id: 'EMP-1042',
    name: 'Ahmed Raza',
    role: 'Software Engineer',
    department: 'IT Department',
    joinedDate: '3 March 2022',
    manager: 'Sara Khan',
    location: 'Lahore Head Office',
    shift: '9:00 AM – 6:00 PM',
    email: 'ahmed.raza@company.com',
    phone: '0300-1234567',
    emergencyContact: 'Ayesha Raza — 0321-7654321',
    documents: [
      'CNIC',
      'Offer letter',
      'Tax certificate',
    ],
  );

  static const List<SalaryMonth> salaryMonths = [
    SalaryMonth(
      monthYear: 'October 2026',
      shortMonth: 'Oct',
      netPay: 121000,
      basicPay: 85000,
      allowances: 43000,
      deductions: 7000,
      incomeTax: 6500,
      eobi: 500,
      status: 'Paid',
      creditedDate: '31 Oct 2026',
    ),
    SalaryMonth(
      monthYear: 'September 2026',
      shortMonth: 'Sep',
      netPay: 122400,
      basicPay: 85000,
      allowances: 44400,
      deductions: 7000,
      incomeTax: 6500,
      eobi: 500,
      status: 'Paid',
      creditedDate: '30 Sep 2026',
    ),
    SalaryMonth(
      monthYear: 'August 2026',
      shortMonth: 'Aug',
      netPay: 121000,
      basicPay: 85000,
      allowances: 43000,
      deductions: 7000,
      incomeTax: 6500,
      eobi: 500,
      status: 'Paid',
      creditedDate: '31 Aug 2026',
    ),
    SalaryMonth(
      monthYear: 'July 2026',
      shortMonth: 'Jul',
      netPay: 123200,
      basicPay: 85000,
      allowances: 45200,
      deductions: 7000,
      incomeTax: 6500,
      eobi: 500,
      status: 'Paid',
      creditedDate: '31 Jul 2026',
    ),
    SalaryMonth(
      monthYear: 'June 2026',
      shortMonth: 'Jun',
      netPay: 121000,
      basicPay: 85000,
      allowances: 43000,
      deductions: 7000,
      incomeTax: 6500,
      eobi: 500,
      status: 'Paid',
      creditedDate: '30 Jun 2026',
    ),
    SalaryMonth(
      monthYear: 'May 2026',
      shortMonth: 'May',
      netPay: 118500,
      basicPay: 85000,
      allowances: 40500,
      deductions: 7000,
      incomeTax: 6500,
      eobi: 500,
      status: 'Paid',
      creditedDate: '31 May 2026',
    ),
  ];

  static const List<LeaveBalance> leaveBalances = [
    LeaveBalance(type: 'Annual', remaining: 12, total: 18),
    LeaveBalance(type: 'Sick', remaining: 7, total: 10),
    LeaveBalance(type: 'Casual', remaining: 8, total: 12),
  ];

  static const List<LeaveApplication> leaveApplications = [
    LeaveApplication(
      id: 'LV-109',
      type: 'Annual',
      dates: '2–6 Nov 2026',
      reason: 'Family event and rest',
      status: 'Pending',
      appliedDate: '28 Oct 2026',
    ),
    LeaveApplication(
      id: 'LV-108',
      type: 'Sick',
      dates: '20 Oct 2026',
      reason: 'Seasonal flu and recovery',
      status: 'Approved',
      appliedDate: '19 Oct 2026',
    ),
    LeaveApplication(
      id: 'LV-107',
      type: 'Casual',
      dates: '13 Oct 2026',
      reason: 'Personal urgent errand',
      status: 'Rejected',
      appliedDate: '12 Oct 2026',
    ),
  ];

  static const List<AttendanceDay> recentAttendance = [
    AttendanceDay(
      dayOfWeek: 'Thu',
      date: '29 Oct',
      status: 'Present',
      checkIn: '9:02 AM',
      checkOut: '6:05 PM',
      duration: '9 hrs 3 mins',
      location: 'Office',
    ),
    AttendanceDay(
      dayOfWeek: 'Wed',
      date: '28 Oct',
      status: 'Present',
      checkIn: '9:14 AM',
      checkOut: '6:00 PM',
      duration: '8 hrs 46 mins',
      location: 'Office',
    ),
    AttendanceDay(
      dayOfWeek: 'Tue',
      date: '27 Oct',
      status: 'Late',
      checkIn: '9:42 AM',
      checkOut: '6:10 PM',
      duration: '8 hrs 28 mins',
      location: 'Office',
    ),
    AttendanceDay(
      dayOfWeek: 'Mon',
      date: '26 Oct',
      status: 'Leave',
      checkIn: null,
      checkOut: null,
      duration: null,
      location: 'Office',
    ),
  ];

  static const List<Poll> polls = [
    Poll(
      id: 'POLL-01',
      question: 'Annual dinner venue?',
      endsDate: '31 Oct',
      isLive: true,
      options: [
        PollOption(text: 'Pearl Continental', votes: 62, percentage: 62.0),
        PollOption(text: 'Serena Hotel', votes: 25, percentage: 25.0),
        PollOption(text: 'Local restaurant', votes: 13, percentage: 13.0),
      ],
      userVotedOptionIndex: null,
    ),
    Poll(
      id: 'POLL-02',
      question: 'Work-from-home Friday?',
      endsDate: 'Ended 15 Oct',
      isLive: false,
      options: [
        PollOption(text: 'Yes', votes: 68, percentage: 68.0),
        PollOption(text: 'No', votes: 32, percentage: 32.0),
      ],
      userVotedOptionIndex: null,
      closedResultText: '68% voted Yes',
    ),
  ];

  static const List<Announcement> announcements = [
    Announcement(
      id: 'ANN-01',
      title: 'Winter office timings',
      content: 'Office: 9:00 AM – 5:30 PM from 1 Nov.',
      isPinned: true,
      date: '29 Oct 2026',
    ),
    Announcement(
      id: 'ANN-02',
      title: 'New health insurance cards',
      content: 'Collect from HR by 5 Nov.',
      isPinned: false,
      date: '28 Oct 2026',
    ),
    Announcement(
      id: 'ANN-03',
      title: 'Annual dinner poll is live',
      content: 'Vote before 31 Oct in Polls.',
      isPinned: false,
      date: '27 Oct 2026',
    ),
  ];

  static const List<OutdoorActivity> outdoorActivities = [
    OutdoorActivity(
      id: 'OUT-01',
      title: 'Client site, Gulberg, Lahore',
      location: 'Gulberg III, Lahore',
      time: '10:00 AM – 2:00 PM',
      status: 'Field Visit',
      isFieldVisit: true,
    ),
    OutdoorActivity(
      id: 'OUT-02',
      title: 'Team Outing to Murree',
      location: 'Murree Hills',
      time: 'Sat 7 Nov',
      status: 'Upcoming',
      attendeesCount: 42,
      isFieldVisit: false,
    ),
    OutdoorActivity(
      id: 'OUT-03',
      title: 'Cricket Match (IT vs HR)',
      location: 'Lahore Sports Complex',
      time: 'Fri 13 Nov, 4:00 PM',
      status: 'Upcoming',
      attendeesCount: 22,
      isFieldVisit: false,
    ),
    OutdoorActivity(
      id: 'OUT-04',
      title: 'Site visit, DHA Office',
      location: 'DHA Phase 5, Lahore',
      time: '28 Oct',
      status: 'Completed',
      isFieldVisit: false,
    ),
    OutdoorActivity(
      id: 'OUT-05',
      title: 'Charity drive, Team',
      location: 'Lahore Relief Center',
      time: '24 Oct',
      status: 'Completed',
      isFieldVisit: false,
    ),
  ];

  static const List<CaseItem> initialCases = [
    CaseItem(
      id: 'IT-104',
      title: 'Laptop charger not working',
      category: 'IT',
      status: 'In Progress',
      assignedDesk: 'IT Desk',
      updatedDate: '28 Oct',
      description: 'The 65W USB-C charger stopped delivering power after power surge.',
    ),
    CaseItem(
      id: 'HR-089',
      title: 'Salary slip correction — Sep',
      category: 'HR',
      status: 'Open',
      assignedDesk: 'HR Desk',
      updatedDate: '28 Oct',
      description: 'Medical allowance deduction adjustment requested for September slip.',
    ),
    CaseItem(
      id: 'ADM-041',
      title: 'Parking card replacement',
      category: 'Admin',
      status: 'Resolved',
      assignedDesk: 'Admin Desk',
      updatedDate: '28 Oct',
      description: 'RFID parking barrier card lost; issued new access pass.',
    ),
    CaseItem(
      id: 'IT-098',
      title: 'VPN access for field visit',
      category: 'IT',
      status: 'Resolved',
      assignedDesk: 'IT Desk',
      updatedDate: '28 Oct',
      description: 'Configured OpenVPN certificate for remote access during client audits.',
    ),
  ];
}

