class Patient {
  Patient({
    required this.id,
    required this.first,
    required this.last,
    required this.nationalId,
    this.mrn = '',
    this.age = '',
    this.sex = '',
    this.unit = 'Department (B)',
    this.ward = 'General Surgery -females',
    this.floor = '2nd floor',
    this.head = 'Head: Dr. Amjad · Consultant',
    this.consultant = 'Amjad Abu Alqomboz',
    this.icdCode = '',
    this.diagnosis = '',
    this.phone = '',
    this.status = 'In ward',
    this.dayCount = 1,
    this.postOpDay,
    this.vitals = const {},
    this.incomplete = false,
    this.missingFields = const [],
    this.discharged = false,
    this.dischargeDate = '',
    this.dischargeOutcome = 'Improved',
    this.admitted = 0,
    this.notes = '',
    this.caseSummary = '',
    this.background = '',
    this.seenToday = false,
    this.lastRoundLabel = 'No round yet',
    this.pendingResultName = '',
    this.labsTimestamp = '',
    this.labs = const {},
    this.abnormalLabs = const {},
    this.alerts = const [],
    this.rounds = const [],
  });

  final String id;
  String first,
      last,
      nationalId,
      mrn,
      age,
      sex,
      unit,
      ward,
      floor,
      head,
      consultant,
      icdCode,
      diagnosis,
      phone,
      status,
      dischargeDate,
      dischargeOutcome,
      notes,
      caseSummary,
      background,
      lastRoundLabel,
      pendingResultName,
      labsTimestamp;
  bool incomplete, discharged, seenToday;
  int admitted, dayCount;
  int? postOpDay;
  Map<String, String> vitals;
  List<String> missingFields, alerts, rounds;
  Map<String, String> labs;
  Map<String, String> abnormalLabs; // 'low' or 'high'

  String get name => '$first $last'.trim();
  String get shortSex => sex.isEmpty ? '' : sex[0].toUpperCase();
}

class TeamMember {
  const TeamMember({
    required this.initials,
    required this.name,
    required this.role,
    required this.unit,
    this.isUnitHead = false,
    this.isYou = false,
    this.subNote = '',
  });

  final String initials;
  final String name;
  final String role;
  final String unit;
  final bool isUnitHead;
  final bool isYou;
  final String subNote;
}

class WardData {
  final List<Patient> patients = [];
  final List<Map<String, String>> bookings = [];
  final List<Map<String, String>> results = [];
  final List<String> tasks = [];
  String staff = 'Dr. Abdelrahman';
  String fullName = 'Abdelrahman Alwali';
  String role = 'Junior trainee';
  String unit = 'Department (B)';
  String shift = 'Night shift';
  String email = 'doctor.demo@ward-example.org';
  int dataMode = 0; // 0: Automatic, 1: On, 2: Off
  bool notifications = false;
  bool biometricLock = false;
  bool showOfflineBanner = false;

  final List<TeamMember> team = const [
    TeamMember(
      initials: 'AA',
      name: 'Amjad Abu Alqomboz',
      role: 'Consultant',
      unit: 'Department (B)',
      isUnitHead: true,
    ),
    TeamMember(
      initials: 'HA',
      name: 'Hamza Mohammed Al-Zog...',
      role: 'Intern',
      unit: 'Department (A)',
      isUnitHead: true,
    ),
    TeamMember(
      initials: 'AA',
      name: 'Abdelrahman Alwali',
      role: 'Junior trainee',
      unit: 'Department (B)',
      isYou: true,
      subNote: 'No end date',
    ),
    TeamMember(
      initials: 'AL',
      name: 'Ahmad Lubbad',
      role: 'Senior trainee',
      unit: 'Department (B)',
    ),
    TeamMember(
      initials: 'DF',
      name: 'Dana Fayyad',
      role: 'Intern',
      unit: 'Department (B)',
    ),
    TeamMember(
      initials: 'ET',
      name: 'Elaf Thabet',
      role: 'Intern',
      unit: 'Department (B)',
    ),
    TeamMember(
      initials: 'HZ',
      name: 'H. M. Z.',
      role: 'Intern',
      unit: 'Department (B)',
    ),
    TeamMember(
      initials: 'HS',
      name: 'Hosam Shaikhkhalil',
      role: 'Junior trainee',
      unit: 'Department (B)',
    ),
    TeamMember(
      initials: 'MW',
      name: 'Moahmmed Abu Ward',
      role: 'Resident',
      unit: 'Department (B)',
    ),
    TeamMember(
      initials: 'MS',
      name: 'Mohammed Abu Shamala',
      role: 'Resident',
      unit: 'Department (B)',
    ),
    TeamMember(
      initials: 'MK',
      name: 'Mohammed Alshaikh Khalil',
      role: 'Intern',
      unit: 'Department (B)',
    ),
    TeamMember(
      initials: 'NR',
      name: 'Naser Radwan',
      role: 'Head of department',
      unit: 'Department (B)',
    ),
  ];

  Future<void> load() async {
    if (patients.isNotEmpty) return;

    patients.addAll([
      Patient(
        id: 'p1',
        first: 'نعيمة',
        last: 'فرحات',
        nationalId: '401122334',
        age: '69',
        sex: 'Female',
        unit: 'Department (B)',
        ward: 'General Surgery -females',
        floor: '2nd floor',
        head: 'Head: Dr. Amjad · Consultant',
        consultant: 'Amjad Abu Alqomboz',
        icdCode: 'K83.1',
        diagnosis: 'Obstructive jaundice / bile duct obstruction',
        status: 'In ward',
        dayCount: 6,
        postOpDay: 2,
        vitals: const {
          'BP': '128/78',
          'HR': '84',
          'Temp': '37.1°C',
          'SpO2': '98%',
        },
        incomplete: true,
        missingFields: ['MRN', 'Smoking history'],
        caseSummary:
            'A 69-year-old woman presented to the ER on 30 Nov 2026 at 09:40 with obstructive jaundice / bile duct obstruction. Known case of hypertension, diabetes, and pancreatic adenocarcinoma.',
        background: 'Hypertension · Diabetes · Pancreatic adenocarcinoma',
        lastRoundLabel: 'No round yet',
        labs: const {
          'Hb': '—',
          'WBC': '—',
          'PLT': '—',
          'CRP': '—',
          'Urea': '—',
          'Creat': '—',
          'Na': '—',
          'K': '—',
        },
      ),
      Patient(
        id: 'p2',
        first: 'نورا',
        last: 'المجدلاوي',
        nationalId: '409988776',
        mrn: '58912',
        age: '13',
        sex: 'Female',
        unit: 'Department (B)',
        ward: 'General Surgery -females',
        floor: '2nd floor',
        head: 'Head: Dr. Amjad · Consultant',
        consultant: 'Amjad Abu Alqomboz',
        icdCode: 'R10.0',
        diagnosis: 'Acute abdomen',
        status: 'Stable',
        dayCount: 7,
        vitals: const {
          'BP': '95/62',
          'HR': '95',
          'Temp': '36.9°C',
          'SpO2': '100%',
        },
        incomplete: false,
        caseSummary:
            'A 13-year-old girl presented to the ER on 29 Nov 2026 at 11:22 with acute abdomen. On arrival: SBP 95 mmHg, HR 95/min, SpO2 100%. Known case of asthma on salbutamol and home oxygen.',
        background: 'Asthma · salbutamol · home oxygen',
        lastRoundLabel: 'Last round Sun 29 Nov 11:27',
        pendingResultName: 'X-ray abdomen',
        labsTimestamp: '29 Nov 11:27',
        labs: const {
          'Hb': '11.6',
          'WBC': '4.6',
          'PLT': '286',
          'CRP': '—',
          'Urea': '41',
          'Creat': '0.5',
          'Na': '135',
          'K': '3.87',
        },
        abnormalLabs: const {'Hb': 'low', 'Creat': 'low'},
      ),
      // 8 Archived patients from Archive screenshot
      Patient(
        id: 'a1',
        first: 'تغريد',
        last: 'المدني',
        nationalId: '9001',
        age: '49',
        sex: 'Female',
        discharged: true,
        dischargeDate: 'Wed 2 Dec 2026',
        dischargeOutcome: 'Improved',
      ),
      Patient(
        id: 'a2',
        first: 'ريم',
        last: 'ارحيم',
        nationalId: '9002',
        age: '18',
        sex: 'Female',
        discharged: true,
        dischargeDate: 'Mon 30 Nov 2026',
        dischargeOutcome: 'Improved',
      ),
      Patient(
        id: 'a3',
        first: 'حنان',
        last: 'عرفات',
        nationalId: '9003',
        mrn: '56430',
        age: '65',
        sex: 'Female',
        discharged: true,
        dischargeDate: 'Mon 30 Nov 2026',
        dischargeOutcome: 'Improved',
      ),
      Patient(
        id: 'a4',
        first: 'goot',
        last: 'vooz',
        nationalId: '9004',
        mrn: '46802',
        age: '15',
        sex: 'Female',
        discharged: true,
        dischargeDate: 'Thu 26 Nov 2026',
        dischargeOutcome: 'Left against advice',
      ),
      Patient(
        id: 'a5',
        first: 'محمد',
        last: 'جودة',
        nationalId: '9005',
        age: '36',
        sex: 'Male',
        discharged: true,
        dischargeDate: 'Wed 25 Nov 2026',
        dischargeOutcome: 'Died',
      ),
      Patient(
        id: 'a6',
        first: 'حسام',
        last: 'خليل',
        nationalId: '9006',
        age: '15',
        sex: 'Male',
        discharged: true,
        dischargeDate: 'Wed 25 Nov 2026',
        dischargeOutcome: 'Improved',
      ),
      Patient(
        id: 'a7',
        first: 'Sami',
        last: 'wesam',
        nationalId: '9007',
        mrn: '158543',
        age: '71',
        sex: 'Male',
        discharged: true,
        dischargeDate: 'Wed 25 Nov 2026',
        dischargeOutcome: 'Improved',
      ),
      Patient(
        id: 'a8',
        first: 'Mohammed',
        last: 'Alamary',
        nationalId: '9008',
        age: '34',
        sex: 'Male',
        discharged: true,
        dischargeDate: 'Fri 20 Nov 2026',
        dischargeOutcome: 'Improved',
      ),
    ]);

    results.add({
      'test': 'X-ray abdomen',
      'patient': 'نورا المجدلاوي',
      'meta': '13 F',
      'ageText': 'Over 6 h',
      'status': 'Pending',
    });
  }

  Future<void> save() async {}

  Future<void> addPatient(Patient p) async {
    patients.insert(0, p);
    await save();
  }

  Future<void> removePatient(Patient p) async {
    patients.removeWhere((x) => x.id == p.id);
    await save();
  }

  List<Patient> get activePatients =>
      patients.where((p) => !p.discharged).toList();
  List<Patient> get archivedPatients =>
      patients.where((p) => p.discharged).toList();
}
