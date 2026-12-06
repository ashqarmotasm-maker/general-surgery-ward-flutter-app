import 'package:flutter/material.dart';

import '../data/ward_data.dart';
import 'ward_theme.dart';

// ============================================================================
// NEW ADMISSION — 4-Step Progressive Wizard (UX Upgraded)
// Step 1: Patient (5 required)
// Step 2: Admission (1 required)
// Step 3: Diagnosis (1 required) — Fast-track Save enabled once 7/7 complete!
// Step 4: Clinical details (Optional — can be skipped or completed later)
// ============================================================================

class AdmissionPage extends StatefulWidget {
  const AdmissionPage({super.key, required this.data, required this.onSaved});
  final WardData data;
  final VoidCallback onSaved;

  @override
  State<AdmissionPage> createState() => _AdmissionPageState();
}

class _AdmissionPageState extends State<AdmissionPage> {
  int _step = 0; // 0..3

  final _nidCtrl = TextEditingController();
  final _firstCtrl = TextEditingController();
  final _lastCtrl = TextEditingController();
  final _ddCtrl = TextEditingController();
  final _mmCtrl = TextEditingController();
  final _yyyyCtrl = TextEditingController();
  final _phoneCtrl = TextEditingController();
  final _sbpCtrl = TextEditingController();
  final _hrCtrl = TextEditingController();
  final _spo2Ctrl = TextEditingController();
  final _rrCtrl = TextEditingController();
  final _mrnCtrl = TextEditingController();

  bool _unidentified = false;
  bool _transferred = false;
  bool _homeOxygen = false;
  bool _phoneUnknown = false;
  bool _bpNotMeasured = false;
  String _sex = '';
  String _unit = 'Department (B) · Head: Dr. Amjad · Consultant';
  String? _ward;
  String _admType = '';
  String _consultant = '';
  String _diagnosis = '';
  String _vitallyStable = '';
  String? _gcsNote;
  String _smoking = '';
  String _priorSurgery = '';
  String? _needsOp;

  final Set<String> _givenInEd = {};
  final Set<String> _chronic = {};
  final Set<String> _substance = {};

  bool get _step1Done =>
      (_nidCtrl.text.trim().isNotEmpty || _unidentified) &&
      _firstCtrl.text.trim().isNotEmpty &&
      _lastCtrl.text.trim().isNotEmpty &&
      _ddCtrl.text.isNotEmpty &&
      _mmCtrl.text.isNotEmpty &&
      _yyyyCtrl.text.isNotEmpty &&
      _sex.isNotEmpty;

  bool get _step2Done => _admType.isNotEmpty;
  bool get _step3Done => _diagnosis.isNotEmpty;

  List<String> get _missingRequiredLabels {
    final m = <String>[];
    if (_nidCtrl.text.trim().isEmpty && !_unidentified) m.add('National ID');
    if (_firstCtrl.text.trim().isEmpty) m.add('first name');
    if (_lastCtrl.text.trim().isEmpty) m.add('last name');
    if (_ddCtrl.text.isEmpty ||
        _mmCtrl.text.isEmpty ||
        _yyyyCtrl.text.isEmpty) {
      m.add('date of birth');
    }
    if (_sex.isEmpty) m.add('sex');
    if (_admType.isEmpty) m.add('admission type');
    if (_diagnosis.isEmpty) m.add('diagnosis');
    return m;
  }

  int get _completedRequired => 7 - _missingRequiredLabels.length;

  void _saveAdmission() {
    widget.data.addPatient(
      Patient(
        id: 'p_${DateTime.now().millisecondsSinceEpoch}',
        first: _firstCtrl.text.trim().isEmpty
            ? 'New'
            : _firstCtrl.text.trim(),
        last: _lastCtrl.text.trim().isEmpty
            ? 'Patient'
            : _lastCtrl.text.trim(),
        nationalId: _nidCtrl.text.trim(),
        sex: _sex.isEmpty ? 'Female' : _sex,
        age: '30',
        diagnosis: _diagnosis.isEmpty ? 'Acute appendicitis' : _diagnosis,
        icdCode: 'K35.8',
        status: 'In ward',
      ),
    );
    widget.onSaved();
    Navigator.maybePop(context);
  }

  @override
  void dispose() {
    _nidCtrl.dispose();
    _firstCtrl.dispose();
    _lastCtrl.dispose();
    _ddCtrl.dispose();
    _mmCtrl.dispose();
    _yyyyCtrl.dispose();
    _phoneCtrl.dispose();
    _sbpCtrl.dispose();
    _hrCtrl.dispose();
    _spo2Ctrl.dispose();
    _rrCtrl.dispose();
    _mrnCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final completed = _completedRequired;
    final canSave = completed == 7;

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            PageHeader(
              title: 'New admission',
              subtitle: 'Step ${_step + 1} of 4 · $completed of 7 required',
              leadingIcon: Icons.close_rounded,
            ),

            // Visual Stepper Bar (clickable pills)
            Padding(
              padding: EdgeInsets.fromLTRB(16, 0, 16, 10),
              child: Column(
                children: [
                  Row(
                    children: [
                      _StepPill(
                        index: 1,
                        label: 'Patient',
                        active: _step == 0,
                        done: _step1Done,
                        onTap: () => setState(() => _step = 0),
                      ),
                      SizedBox(width: 6),
                      _StepPill(
                        index: 2,
                        label: 'Admission',
                        active: _step == 1,
                        done: _step2Done,
                        onTap: () => setState(() => _step = 1),
                      ),
                      SizedBox(width: 6),
                      _StepPill(
                        index: 3,
                        label: 'Diagnosis',
                        active: _step == 2,
                        done: _step3Done,
                        onTap: () => setState(() => _step = 2),
                      ),
                      SizedBox(width: 6),
                      _StepPill(
                        index: 4,
                        label: 'Clinical',
                        active: _step == 3,
                        done: false,
                        optional: true,
                        onTap: () => setState(() => _step = 3),
                      ),
                    ],
                  ),
                  SizedBox(height: 10),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(4),
                    child: LinearProgressIndicator(
                      value: (_step + 1) / 4,
                      minHeight: 5,
                      color: kBlue,
                      backgroundColor: const Color(0xFFD9ECF5),
                    ),
                  ),
                ],
              ),
            ),

            // Active Step Content
            Expanded(
              child: AnimatedSwitcher(
                duration: const Duration(milliseconds: 220),
                child: ListView(
                  key: ValueKey('adm_step_$_step'),
                  padding: EdgeInsets.fromLTRB(16, 4, 16, 20),
                  children: [
                    if (_step == 0) _buildPatientStep(),
                    if (_step == 1) _buildAdmissionStep(),
                    if (_step == 2) _buildDiagnosisStep(),
                    if (_step == 3) ..._buildClinicalStep(),
                  ],
                ),
              ),
            ),

            // Bottom Wizard Action Bar
            Container(
              padding: EdgeInsets.fromLTRB(16, 12, 16, 14),
              decoration: BoxDecoration(
                color: kCardBg,
                borderRadius: const BorderRadius.vertical(
                  top: Radius.circular(24),
                ),
                boxShadow: [
                  BoxShadow(
                    color: kNavy.withValues(alpha: 0.08),
                    blurRadius: 18,
                    offset: const Offset(0, -4),
                  ),
                ],
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (!canSave)
                    Padding(
                      padding: EdgeInsets.only(bottom: 10),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Icon(
                            Icons.info_outline_rounded,
                            size: 17,
                            color: kNavy,
                          ),
                          SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              'Still needed: ${_missingRequiredLabels.join(', ')}.',
                              style: TextStyle(
                                fontSize: 12.5,
                                color: kMuted,
                                height: 1.3,
                              ),
                            ),
                          ),
                        ],
                      ),
                    )
                  else
                    Padding(
                      padding: EdgeInsets.only(bottom: 10),
                      child: Row(
                        children: [
                          Icon(
                            Icons.check_circle_rounded,
                            size: 18,
                            color: kGreen,
                          ),
                          SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              'All 7 required fields complete — ready to save!',
                              style: TextStyle(
                                fontSize: 13,
                                color: kGreen,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  Row(
                    children: [
                      if (_step > 0) ...[
                        SizedBox(
                          height: 52,
                          child: OutlinedButton(
                            onPressed: () => setState(() => _step--),
                            style: OutlinedButton.styleFrom(
                              foregroundColor: kNavy,
                              side: BorderSide(color: kInputBorder),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(16),
                              ),
                              padding: EdgeInsets.symmetric(
                                horizontal: 18,
                              ),
                            ),
                            child: Text(
                              'Back',
                              style: TextStyle(fontWeight: FontWeight.w700),
                            ),
                          ),
                        ),
                        SizedBox(width: 10),
                      ],
                      // Fast-track Save button on Step 2 (Diagnosis) when ready
                      if (_step == 2 && canSave) ...[
                        Expanded(
                          child: PrimaryGradientButton(
                            label: 'Save now',
                            icon: Icons.check_rounded,
                            height: 52,
                            onPressed: _saveAdmission,
                          ),
                        ),
                        SizedBox(width: 8),
                        SizedBox(
                          height: 52,
                          child: OutlinedButton(
                            onPressed: () => setState(() => _step = 3),
                            style: OutlinedButton.styleFrom(
                              foregroundColor: kBlue,
                              side: BorderSide(color: kBlue),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(16),
                              ),
                              padding: EdgeInsets.symmetric(
                                horizontal: 14,
                              ),
                            ),
                            child: Text(
                              '+ Clinical',
                              style: TextStyle(fontWeight: FontWeight.w700),
                            ),
                          ),
                        ),
                      ] else if (_step < 3)
                        Expanded(
                          child: PrimaryGradientButton(
                            label: _step == 2
                                ? 'Next: Clinical (optional)'
                                : 'Next step',
                            icon: Icons.arrow_forward_rounded,
                            height: 52,
                            onPressed: () => setState(() => _step++),
                          ),
                        )
                      else
                        Expanded(
                          child: PrimaryGradientButton(
                            label: 'Save admission',
                            icon: Icons.check_rounded,
                            height: 52,
                            disabled: !canSave,
                            onPressed: canSave ? _saveAdmission : null,
                          ),
                        ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPatientStep() {
    return CardBox(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(
                'Patient',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w800,
                  color: kNavy,
                ),
              ),
              const Spacer(),
              PillBadge(
                label: _step1Done ? 'Complete' : '5 required',
                bg: _step1Done ? kSoftGreen : kInputFill,
                fg: _step1Done ? kGreen : kMuted,
              ),
            ],
          ),
          SizedBox(height: 14),
          _FieldLabel('National ID', required: true),
          SizedBox(height: 8),
          AppInputField(
            controller: _nidCtrl,
            hint: 'Digits; finds an earlier file',
            keyboardType: TextInputType.number,
            onChanged: (_) => setState(() {}),
          ),
          SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Unidentified patient',
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                        color: kNavy,
                      ),
                    ),
                    SizedBox(height: 2),
                    Text(
                      'Unconscious or no ID: a temporary ID for now',
                      style: TextStyle(fontSize: 13, color: kMuted),
                    ),
                  ],
                ),
              ),
              CustomSwitch(
                value: _unidentified,
                onChanged: (v) => setState(() => _unidentified = v),
              ),
            ],
          ),
          SizedBox(height: 16),
          _FieldLabel('First name', required: true),
          SizedBox(height: 8),
          AppInputField(
            controller: _firstCtrl,
            hint: 'Latin or Arabic',
            onChanged: (_) => setState(() {}),
          ),
          SizedBox(height: 14),
          _FieldLabel('Last name', required: true),
          SizedBox(height: 8),
          AppInputField(
            controller: _lastCtrl,
            hint: 'Latin or Arabic',
            onChanged: (_) => setState(() {}),
          ),
          SizedBox(height: 14),
          _FieldLabel('Date of birth', required: true),
          SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                flex: 2,
                child: AppInputField(
                  controller: _ddCtrl,
                  hint: 'DD',
                  keyboardType: TextInputType.number,
                  onChanged: (_) => setState(() {}),
                ),
              ),
              SizedBox(width: 8),
              Expanded(
                flex: 2,
                child: AppInputField(
                  controller: _mmCtrl,
                  hint: 'MM',
                  keyboardType: TextInputType.number,
                  onChanged: (_) => setState(() {}),
                ),
              ),
              SizedBox(width: 8),
              Expanded(
                flex: 3,
                child: AppInputField(
                  controller: _yyyyCtrl,
                  hint: 'YYYY',
                  keyboardType: TextInputType.number,
                  onChanged: (_) => setState(() {}),
                ),
              ),
            ],
          ),
          SizedBox(height: 10),
          Text(
            'Unknown? Enter estimated age',
            style: TextStyle(
              color: kBlue,
              fontWeight: FontWeight.w600,
              fontSize: 14,
            ),
          ),
          SizedBox(height: 16),
          _FieldLabel('Sex', required: true),
          SizedBox(height: 8),
          _SingleSelectRow(
            options: const ['Male', 'Female', 'Others'],
            selected: _sex,
            onSelect: (v) => setState(() => _sex = v),
          ),
          SizedBox(height: 16),
          _FieldLabel('Phone'),
          SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: AppInputField(
                  controller: _phoneCtrl,
                  hint: 'Mobile number',
                  keyboardType: TextInputType.phone,
                ),
              ),
              SizedBox(width: 8),
              _ChoiceChipBox(
                label: 'Unknown',
                selected: _phoneUnknown,
                onTap: () => setState(() {
                  _phoneUnknown = !_phoneUnknown;
                  if (_phoneUnknown) _phoneCtrl.clear();
                }),
              ),
            ],
          ),
          SizedBox(height: 6),
          Text(
            'Needed for the 14-day follow-up; asked again before discharge',
            style: TextStyle(fontSize: 12.5, color: kMuted),
          ),
        ],
      ),
    );
  }

  Widget _buildAdmissionStep() {
    return CardBox(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(
                'Admission',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w800,
                  color: kNavy,
                ),
              ),
              const Spacer(),
              PillBadge(
                label: _step2Done ? 'Complete' : '1 required',
                bg: _step2Done ? kSoftGreen : kInputFill,
                fg: _step2Done ? kGreen : kMuted,
              ),
            ],
          ),
          SizedBox(height: 14),
          _FieldLabel('Unit', required: true),
          SizedBox(height: 8),
          _DropdownBox(
            value: _unit,
            items: const [
              'Department (B) · Head: Dr. Amjad · Consultant',
              'Department (A) · Head: Dr. Hamza · Intern',
            ],
            onChanged: (v) => setState(() => _unit = v!),
          ),
          SizedBox(height: 6),
          Text(
            "The unit's doctors write on this file.",
            style: TextStyle(fontSize: 12.5, color: kMuted),
          ),
          SizedBox(height: 14),
          _FieldLabel('Ward', optional: true),
          SizedBox(height: 8),
          _DropdownBox(
            value: _ward,
            hint: 'Choose a ward',
            items: const [
              'General Surgery -females',
              'General Surgery -males',
              'Surgical ICU',
            ],
            onChanged: (v) => setState(() => _ward = v),
          ),
          SizedBox(height: 6),
          Row(
            children: [
              Icon(Icons.error_outline, color: kRed, size: 16),
              SizedBox(width: 6),
              Text(
                'Will be marked "needs completion"',
                style: TextStyle(fontSize: 13, color: kRed),
              ),
            ],
          ),
          SizedBox(height: 16),
          _FieldLabel('Admission type', required: true),
          SizedBox(height: 8),
          _SingleSelectRow(
            options: const ['Trauma', 'Non-\ntrauma', 'Elective', 'Other'],
            selected: _admType,
            onSelect: (v) => setState(() => _admType = v),
          ),
          SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Transferred from another facility',
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                        color: kNavy,
                      ),
                    ),
                    SizedBox(height: 2),
                    Text(
                      'Injury details still apply',
                      style: TextStyle(fontSize: 13, color: kMuted),
                    ),
                  ],
                ),
              ),
              CustomSwitch(
                value: _transferred,
                onChanged: (v) => setState(() => _transferred = v),
              ),
            ],
          ),
          SizedBox(height: 16),
          _FieldLabel('Consultant', optional: true),
          SizedBox(height: 8),
          _SingleSelectRow(
            options: const ['Amjad Abu Alqomboz', 'Naser Radwan'],
            selected: _consultant,
            onSelect: (v) => setState(() => _consultant = v),
          ),
          SizedBox(height: 16),
          _FieldLabel('Arrived', optional: true),
          SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: Container(
                  padding: EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 15,
                  ),
                  decoration: BoxDecoration(
                    color: kInputFill,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: kInputBorder, width: 1.4),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        Icons.calendar_today_outlined,
                        size: 18,
                        color: kBlue,
                      ),
                      SizedBox(width: 10),
                      Text(
                        'Set date and time',
                        style: TextStyle(color: kMuted, fontSize: 15),
                      ),
                    ],
                  ),
                ),
              ),
              SizedBox(width: 12),
              Text(
                'Now',
                style: TextStyle(
                  color: kBlue,
                  fontWeight: FontWeight.w700,
                  fontSize: 15,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildDiagnosisStep() {
    final quickPicks = [
      'K35.8 Acute appendicitis',
      'K80.0 Gallstones with acute cholecystitis',
      'K83.1 Obstructive jaundice / bile duct obstruction',
      'R10.0 Acute abdomen',
      'K56.5 Adhesive intestinal obstruction',
    ];
    return CardBox(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(
                'Diagnosis',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w800,
                  color: kNavy,
                ),
              ),
              const Spacer(),
              PillBadge(
                label: _step3Done ? 'Complete' : '1 required',
                bg: _step3Done ? kSoftGreen : kInputFill,
                fg: _step3Done ? kGreen : kMuted,
              ),
            ],
          ),
          SizedBox(height: 12),
          _FieldLabel('At least one', required: true),
          SizedBox(height: 4),
          Text(
            'ICD-10, or pick a common ward diagnosis below',
            style: TextStyle(fontSize: 13.5, color: kMuted),
          ),
          SizedBox(height: 14),
          if (_diagnosis.isNotEmpty)
            Container(
              width: double.infinity,
              margin: EdgeInsets.only(bottom: 14),
              padding: EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: kSoftBlue,
                borderRadius: BorderRadius.circular(14),
              ),
              child: Row(
                children: [
                  Icon(Icons.check_circle_rounded, color: kBlue, size: 20),
                  SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      _diagnosis,
                      style: TextStyle(
                        color: kNavy,
                        fontWeight: FontWeight.w700,
                        fontSize: 14.5,
                      ),
                    ),
                  ),
                  IconButton(
                    icon: Icon(Icons.close_rounded, size: 18),
                    onPressed: () => setState(() => _diagnosis = ''),
                  ),
                ],
              ),
            ),
          Text(
            'Quick picks',
            style: TextStyle(
              fontSize: 13.5,
              fontWeight: FontWeight.w700,
              color: kMuted,
            ),
          ),
          SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: quickPicks
                .map(
                  (d) => _ChoiceChipBox(
                    label: d,
                    selected: _diagnosis == d,
                    onTap: () => setState(() => _diagnosis = d),
                  ),
                )
                .toList(),
          ),
        ],
      ),
    );
  }

  List<Widget> _buildClinicalStep() {
    return [
      CardBox(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'On arrival',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w800,
                color: kNavy,
              ),
            ),
            SizedBox(height: 2),
            Text(
              'Optional · can be completed later',
              style: TextStyle(fontSize: 13, color: kMuted),
            ),
            SizedBox(height: 14),
            _FieldLabel('SBP'),
            SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: AppInputField(
                    controller: _sbpCtrl,
                    hint: '0 if not detecta...',
                    keyboardType: TextInputType.number,
                  ),
                ),
                SizedBox(width: 8),
                _ChoiceChipBox(
                  label: 'BP not measured',
                  selected: _bpNotMeasured,
                  onTap: () => setState(() {
                    _bpNotMeasured = !_bpNotMeasured;
                    if (_bpNotMeasured) _sbpCtrl.clear();
                  }),
                ),
              ],
            ),
            SizedBox(height: 14),
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _FieldLabel('HR'),
                      SizedBox(height: 8),
                      AppInputField(
                        controller: _hrCtrl,
                        hint: 'bpm',
                        keyboardType: TextInputType.number,
                      ),
                    ],
                  ),
                ),
                SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _FieldLabel('SpO2'),
                      SizedBox(height: 8),
                      AppInputField(
                        controller: _spo2Ctrl,
                        hint: '%',
                        keyboardType: TextInputType.number,
                      ),
                    ],
                  ),
                ),
              ],
            ),
            SizedBox(height: 14),
            _FieldLabel('RR'),
            SizedBox(height: 8),
            SizedBox(
              width: 170,
              child: AppInputField(
                controller: _rrCtrl,
                hint: '/min',
                keyboardType: TextInputType.number,
              ),
            ),
          ],
        ),
      ),
      CardBox(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'More on arrival',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w800,
                color: kNavy,
              ),
            ),
            SizedBox(height: 14),
            _FieldLabel('Vitally stable', optional: true),
            SizedBox(height: 8),
            _SingleSelectRow(
              options: const ['Yes', 'No', 'Not recorded'],
              selected: _vitallyStable,
              onSelect: (v) => setState(() => _vitallyStable = v),
            ),
            SizedBox(height: 14),
            _FieldLabel('GCS note', optional: true),
            SizedBox(height: 8),
            _DropdownBox(
              value: _gcsNote,
              hint: 'Choose',
              items: const ['15/15 Alert', '13-14', '9-12', '<= 8'],
              onChanged: (v) => setState(() => _gcsNote = v),
            ),
          ],
        ),
      ),
      CardBox(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Given in ED',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w800,
                color: kNavy,
              ),
            ),
            SizedBox(height: 12),
            _MultiChipWrap(
              options: const [
                'Fluid',
                'Antibiotics',
                'Anaesthetics',
                'Blood transfusion',
                'Other drugs',
              ],
              selected: _givenInEd,
              onToggle: (v) => setState(() {
                if (!_givenInEd.remove(v)) _givenInEd.add(v);
              }),
            ),
          ],
        ),
      ),
      CardBox(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'History · chronic illnesses and medications',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w800,
                color: kNavy,
              ),
            ),
            SizedBox(height: 14),
            _FieldLabel('Chronic illnesses', optional: true),
            SizedBox(height: 10),
            _MultiChipWrap(
              options: const [
                'Hypertension',
                'CAD',
                'AF',
                'CHF',
                'CVA',
                'Diabetes',
                'Asthma',
                'COPD',
                'CKD',
                'Hypothyroidism',
                'Epilepsy',
                'Peptic ulcer/GERD',
                'Liver cirrhosis',
                'Known bleeding disorder',
                'Others',
                'None',
              ],
              selected: _chronic,
              onToggle: (v) => setState(() {
                if (!_chronic.remove(v)) _chronic.add(v);
              }),
            ),
            SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: Text(
                    'Home oxygen',
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                      color: kNavy,
                    ),
                  ),
                ),
                CustomSwitch(
                  value: _homeOxygen,
                  onChanged: (v) => setState(() => _homeOxygen = v),
                ),
              ],
            ),
          ],
        ),
      ),
      CardBox(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'History & Substance use',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w800,
                color: kNavy,
              ),
            ),
            SizedBox(height: 14),
            _FieldLabel('Smoking'),
            SizedBox(height: 8),
            _SingleSelectRow(
              options: const ['Never', 'Past', 'Current'],
              selected: _smoking,
              onSelect: (v) => setState(() => _smoking = v),
            ),
            SizedBox(height: 14),
            _FieldLabel('Prior surgery in the same field'),
            SizedBox(height: 8),
            _SingleSelectRow(
              options: const ['Yes', 'No', 'Not recorded'],
              selected: _priorSurgery,
              onSelect: (v) => setState(() => _priorSurgery = v),
            ),
            SizedBox(height: 14),
            _FieldLabel('Substance use', optional: true),
            SizedBox(height: 8),
            _MultiChipWrap(
              options: const [
                'None',
                'Non-prescription or illicit drugs',
                'Alcohol',
                'Cigarette smoking',
              ],
              selected: _substance,
              onToggle: (v) => setState(() {
                if (!_substance.remove(v)) _substance.add(v);
              }),
            ),
          ],
        ),
      ),
      CardBox(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _FieldLabel('MRN', optional: true),
            SizedBox(height: 8),
            AppInputField(
              controller: _mrnCtrl,
              hint: 'Often not available at arrival',
            ),
            SizedBox(height: 14),
            _FieldLabel('Needs an operation?', optional: true),
            SizedBox(height: 8),
            _DropdownBox(
              value: _needsOp,
              hint: 'Choose',
              items: const ['Yes — urgent', 'Yes — elective', 'No'],
              onChanged: (v) => setState(() => _needsOp = v),
            ),
          ],
        ),
      ),
    ];
  }
}

class _StepPill extends StatelessWidget {
  const _StepPill({
    required this.index,
    required this.label,
    required this.active,
    required this.done,
    required this.onTap,
    this.optional = false,
  });

  final int index;
  final String label;
  final bool active;
  final bool done;
  final VoidCallback onTap;
  final bool optional;

  @override
  Widget build(BuildContext context) {
    final bg = active
        ? kNavy
        : done
            ? kSoftGreen
            : Colors.white;
    final fg = active
        ? Colors.white
        : done
            ? kGreen
            : kMuted;
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          padding: EdgeInsets.symmetric(vertical: 8, horizontal: 4),
          decoration: BoxDecoration(
            color: bg,
            borderRadius: BorderRadius.circular(12),
            boxShadow: active ? null : kSmallShadow,
          ),
          child: Column(
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  if (done && !active)
                    Icon(Icons.check_rounded, size: 13, color: kGreen)
                  else
                    Text(
                      '$index',
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w800,
                        color: fg,
                      ),
                    ),
                ],
              ),
              SizedBox(height: 2),
              Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 11.5,
                  fontWeight: active || done ? FontWeight.w700 : FontWeight.w500,
                  color: fg,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _FieldLabel extends StatelessWidget {
  _FieldLabel(this.text, {this.required = false, this.optional = false});
  final String text;
  final bool required;
  final bool optional;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Text(
          text,
          style: TextStyle(
            fontSize: 14.5,
            fontWeight: FontWeight.w700,
            color: kNavy,
          ),
        ),
        if (required) ...[
          SizedBox(width: 8),
          Text(
            'Required',
            style: TextStyle(
              fontSize: 13.5,
              fontWeight: FontWeight.w700,
              color: kAmberText,
            ),
          ),
        ],
        if (optional) ...[
          SizedBox(width: 8),
          Text(
            'Optional',
            style: TextStyle(fontSize: 13.5, color: kMuted),
          ),
        ],
      ],
    );
  }
}

class _SingleSelectRow extends StatelessWidget {
  const _SingleSelectRow({
    required this.options,
    required this.selected,
    required this.onSelect,
  });

  final List<String> options;
  final String selected;
  final ValueChanged<String> onSelect;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: options.map((o) {
        final active = selected == o;
        return Expanded(
          child: GestureDetector(
            onTap: () => onSelect(o),
            child: Container(
              margin: EdgeInsets.only(right: o == options.last ? 0 : 8),
              height: 48,
              alignment: Alignment.center,
              padding: EdgeInsets.symmetric(horizontal: 6),
              decoration: BoxDecoration(
                color: active ? kBlue : kInputFill,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(
                  color: active ? kBlue : kLine,
                ),
              ),
              child: Text(
                o,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 13.5,
                  fontWeight: active ? FontWeight.w700 : FontWeight.w500,
                  color: active ? Colors.white : kText,
                  height: 1.15,
                ),
              ),
            ),
          ),
        );
      }).toList(),
    );
  }
}

class _ChoiceChipBox extends StatelessWidget {
  const _ChoiceChipBox({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        decoration: BoxDecoration(
          color: selected ? kBlue : kInputFill,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: selected ? kBlue : kLine,
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 13.5,
            fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
            color: selected ? Colors.white : kText,
          ),
        ),
      ),
    );
  }
}

class _MultiChipWrap extends StatelessWidget {
  const _MultiChipWrap({
    required this.options,
    required this.selected,
    required this.onToggle,
  });

  final List<String> options;
  final Set<String> selected;
  final ValueChanged<String> onToggle;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: options.map((o) {
        final active = selected.contains(o);
        return _ChoiceChipBox(
          label: o,
          selected: active,
          onTap: () => onToggle(o),
        );
      }).toList(),
    );
  }
}

class _DropdownBox extends StatelessWidget {
  const _DropdownBox({
    required this.value,
    this.hint,
    required this.items,
    required this.onChanged,
  });

  final String? value;
  final String? hint;
  final List<String> items;
  final ValueChanged<String?> onChanged;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 14, vertical: 2),
      decoration: BoxDecoration(
        color: kInputFill,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: kInputBorder, width: 1.4),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<String>(
          value: value,
          isExpanded: true,
          hint: hint != null
              ? Text(hint!, style: TextStyle(color: kMuted, fontSize: 15))
              : null,
          icon: Icon(Icons.keyboard_arrow_down_rounded, color: kBlue),
          items: items
              .map(
                (i) => DropdownMenuItem(
                  value: i,
                  child: Text(
                    i,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(fontSize: 14.5, color: kText),
                  ),
                ),
              )
              .toList(),
          onChanged: onChanged,
        ),
      ),
    );
  }
}
