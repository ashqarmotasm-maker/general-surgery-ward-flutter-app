import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../data/ward_data.dart';
import 'ward_theme.dart';

// ============================================================================
// PATIENT FILE SCREEN — Screenshots 54, 55, 56, 57 (Single scrollable page)
// ============================================================================

class PatientPage extends StatefulWidget {
  const PatientPage({
    super.key,
    required this.patient,
    required this.data,
    required this.refresh,
  });

  final Patient patient;
  final WardData data;
  final VoidCallback refresh;

  @override
  State<PatientPage> createState() => _PatientPageState();
}

class _PatientPageState extends State<PatientPage> {
  int _filter = 0; // 0: All, 1: Labs, 2: Imaging, 3: Rounds
  bool _expandedSummary = false;

  void _openRoundEntry() async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => RoundEntryPage(
          patient: widget.patient,
          data: widget.data,
          refresh: widget.refresh,
        ),
      ),
    );
    setState(() {});
  }

  void _showCompleteFileSheet() {
    final mrnCtrl = TextEditingController(text: widget.patient.mrn);
    String smoking = 'Never';
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: kCardBg,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setSheet) => Padding(
          padding: EdgeInsets.fromLTRB(
            20,
            20,
            20,
            MediaQuery.of(ctx).viewInsets.bottom + 24,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Complete patient file',
                style: TextStyle(
                  fontSize: 19,
                  fontWeight: FontWeight.w800,
                  color: kNavy,
                ),
              ),
              SizedBox(height: 14),
              Text(
                'MRN',
                style: TextStyle(fontWeight: FontWeight.w700, color: kNavy),
              ),
              SizedBox(height: 8),
              AppInputField(controller: mrnCtrl, hint: 'Enter hospital MRN'),
              SizedBox(height: 14),
              Text(
                'Smoking history',
                style: TextStyle(fontWeight: FontWeight.w700, color: kNavy),
              ),
              SizedBox(height: 8),
              Row(
                children: ['Never', 'Past', 'Current'].map((s) {
                  final active = smoking == s;
                  return Expanded(
                    child: GestureDetector(
                      onTap: () => setSheet(() => smoking = s),
                      child: Container(
                        margin: EdgeInsets.only(right: 6),
                        height: 44,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: active ? kBlue : kInputFill,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          s,
                          style: TextStyle(
                            color: active ? Colors.white : kText,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ),
                  );
                }).toList(),
              ),
              SizedBox(height: 18),
              PrimaryGradientButton(
                label: 'Mark file complete',
                icon: Icons.check_rounded,
                onPressed: () {
                  setState(() {
                    widget.patient.mrn = mrnCtrl.text.trim();
                    widget.patient.incomplete = false;
                    widget.patient.missingFields = [];
                  });
                  widget.refresh();
                  Navigator.pop(ctx);
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showUpdateVitalsSheet() {
    final bpCtrl = TextEditingController(text: widget.patient.vitals['BP'] ?? '');
    final hrCtrl = TextEditingController(text: widget.patient.vitals['HR'] ?? '');
    final tempCtrl =
        TextEditingController(text: widget.patient.vitals['Temp'] ?? '');
    final spo2Ctrl =
        TextEditingController(text: widget.patient.vitals['SpO2'] ?? '');
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: kCardBg,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => Padding(
        padding: EdgeInsets.fromLTRB(
          20,
          20,
          20,
          MediaQuery.of(ctx).viewInsets.bottom + 24,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Update vitals',
              style: TextStyle(
                fontSize: 19,
                fontWeight: FontWeight.w800,
                color: kNavy,
              ),
            ),
            SizedBox(height: 12),
            Row(
              children: [
                Expanded(child: AppInputField(controller: bpCtrl, hint: 'BP')),
                SizedBox(width: 8),
                Expanded(child: AppInputField(controller: hrCtrl, hint: 'HR')),
              ],
            ),
            SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: AppInputField(controller: tempCtrl, hint: 'Temp'),
                ),
                SizedBox(width: 8),
                Expanded(
                  child: AppInputField(controller: spo2Ctrl, hint: 'SpO2'),
                ),
              ],
            ),
            SizedBox(height: 16),
            PrimaryGradientButton(
              label: 'Save vitals',
              icon: Icons.check_rounded,
              onPressed: () {
                setState(() {
                  widget.patient.vitals = {
                    'BP': bpCtrl.text.trim(),
                    'HR': hrCtrl.text.trim(),
                    'Temp': tempCtrl.text.trim(),
                    'SpO2': spo2Ctrl.text.trim(),
                  };
                });
                Navigator.pop(ctx);
              },
            ),
          ],
        ),
      ),
    );
  }

  void _showAddAlertDialog() {
    final ctrl = TextEditingController();
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('Add alert'),
        content: AppInputField(
          controller: ctrl,
          hint: 'e.g. Penicillin allergy, NPO from midnight',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              final text = ctrl.text.trim();
              if (text.isNotEmpty) {
                setState(() {
                  widget.patient.alerts = [...widget.patient.alerts, text];
                });
              }
              Navigator.pop(ctx);
            },
            child: Text('Add'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final p = widget.patient;
    final isNora = p.id == 'p2';

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            // Top bar: < Board ... Edit ... More
            Padding(
              padding: EdgeInsets.fromLTRB(16, 10, 16, 10),
              child: Row(
                children: [
                  InkWell(
                    onTap: () => Navigator.maybePop(context),
                    borderRadius: BorderRadius.circular(10),
                    child: Row(
                      children: [
                        Icon(
                          Icons.chevron_left_rounded,
                          color: kBlue,
                          size: 26,
                        ),
                        Text(
                          'Board',
                          style: TextStyle(
                            color: kBlue,
                            fontSize: 16.5,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const Spacer(),
                  BackSquareButton(
                    icon: Icons.edit_outlined,
                    onTap: () {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Edit patient (design preview)'),
                        ),
                      );
                    },
                  ),
                  SizedBox(width: 10),
                  BackSquareButton(
                    icon: Icons.more_horiz_rounded,
                    onTap: () {
                      showModalBottomSheet(
                        context: context,
                        backgroundColor: kCardBg,
                        shape: const RoundedRectangleBorder(
                          borderRadius: BorderRadius.vertical(
                            top: Radius.circular(24),
                          ),
                        ),
                        builder: (ctx) => Padding(
                          padding: EdgeInsets.fromLTRB(16, 16, 16, 28),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              ListTile(
                                leading: Icon(
                                  Icons.medical_services_outlined,
                                  color: kBlue,
                                ),
                                title: Text('Record ward round'),
                                onTap: () {
                                  Navigator.pop(ctx);
                                  _openRoundEntry();
                                },
                              ),
                              ListTile(
                                leading: Icon(
                                  Icons.warning_amber_rounded,
                                  color: kAmberText,
                                ),
                                title: Text('Add clinical alert'),
                                onTap: () {
                                  Navigator.pop(ctx);
                                  _showAddAlertDialog();
                                },
                              ),
                              ListTile(
                                leading: Icon(
                                  Icons.logout_rounded,
                                  color: kRed,
                                ),
                                title: Text(
                                  'Discharge patient to Archive',
                                  style: TextStyle(color: kRed),
                                ),
                                onTap: () {
                                  Navigator.pop(ctx);
                                  widget.patient.discharged = true;
                                  widget.patient.dischargeDate = 'Sat 5 Dec 2026';
                                  widget.patient.dischargeOutcome = 'Improved';
                                  widget.refresh();
                                  Navigator.maybePop(context);
                                },
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                ],
              ),
            ),

            // Scrollable Patient File content
            Expanded(
              child: ListView(
                padding: EdgeInsets.fromLTRB(16, 4, 16, 24),
                children: [
                  // Patient header card
                  CardBox(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          p.name,
                          style: TextStyle(
                            fontSize: 23,
                            fontWeight: FontWeight.w800,
                            color: kNavy,
                          ),
                        ),
                        SizedBox(height: 6),
                        Text(
                          '${p.age} y · ${p.sex} · ${p.floor} · ${p.ward} · ${p.unit} · ${p.head}',
                          style: TextStyle(
                            fontSize: 13.5,
                            color: kMuted,
                            height: 1.35,
                          ),
                        ),
                        SizedBox(height: 12),
                        Row(
                          children: [
                            PillBadge(
                              label: p.status,
                              bg: p.status == 'Stable'
                                  ? kSoftGreen
                                  : kInputFill,
                              fg: p.status == 'Stable' ? kGreen : kText,
                            ),
                            SizedBox(width: 8),
                            PillBadge(
                              label: 'Day ${p.dayCount}',
                              bg: kSoftBlue,
                              fg: kBlue,
                            ),
                            if (p.postOpDay != null) ...[
                              SizedBox(width: 8),
                              PillBadge(
                                label: 'POD ${p.postOpDay}',
                                bg: kSoftAmber,
                                fg: kAmberText,
                              ),
                            ],
                          ],
                        ),
                      ],
                    ),
                  ),

                  // Latest Vitals card
                  if (p.vitals.isNotEmpty)
                    CardBox(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Text(
                                'Latest vitals',
                                style: TextStyle(
                                  fontSize: 15.5,
                                  fontWeight: FontWeight.w800,
                                  color: kNavy,
                                ),
                              ),
                              const Spacer(),
                              TextButton(
                                onPressed: _showUpdateVitalsSheet,
                                child: Text(
                                  '+ Update',
                                  style: TextStyle(
                                    color: kBlue,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          Row(
                            children: ['BP', 'HR', 'Temp', 'SpO2'].map((k) {
                              return Expanded(
                                child: Container(
                                  margin: EdgeInsets.only(
                                    right: k == 'SpO2' ? 0 : 6,
                                  ),
                                  padding: EdgeInsets.symmetric(
                                    vertical: 8,
                                    horizontal: 6,
                                  ),
                                  decoration: BoxDecoration(
                                    color: kInputFill,
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  child: Column(
                                    children: [
                                      Text(
                                        k,
                                        style: TextStyle(
                                          fontSize: 11.5,
                                          color: kMuted,
                                        ),
                                      ),
                                      SizedBox(height: 3),
                                      Text(
                                        p.vitals[k] ?? '—',
                                        style: TextStyle(
                                          fontSize: 13.5,
                                          fontWeight: FontWeight.w800,
                                          color: kNavy,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              );
                            }).toList(),
                          ),
                        ],
                      ),
                    ),

                  // Alerts card
                  CardBox(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Text(
                              'Alerts',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w800,
                                color: kNavy,
                              ),
                            ),
                            const Spacer(),
                            TextButton.icon(
                              onPressed: _showAddAlertDialog,
                              icon: Icon(
                                Icons.add_rounded,
                                size: 18,
                                color: kBlue,
                              ),
                              label: Text(
                                'Add alert',
                                style: TextStyle(
                                  color: kBlue,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                          ],
                        ),
                        if (p.alerts.isEmpty)
                          Text(
                            'No open alerts.',
                            style: TextStyle(fontSize: 14, color: kMuted),
                          )
                        else
                          Wrap(
                            spacing: 8,
                            runSpacing: 8,
                            children: p.alerts
                                .map(
                                  (a) => PillBadge(
                                    label: a,
                                    icon: Icons.warning_amber_rounded,
                                    bg: kSoftRed,
                                    fg: kRed,
                                  ),
                                )
                                .toList(),
                          ),
                      ],
                    ),
                  ),

                  // Case Summary card
                  CardBox(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'CASE SUMMARY',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                            color: kMuted,
                            letterSpacing: 0.6,
                          ),
                        ),
                        SizedBox(height: 8),
                        Text(
                          p.caseSummary,
                          maxLines: _expandedSummary ? 10 : 3,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 14.5,
                            color: kText,
                            height: 1.45,
                          ),
                        ),
                        SizedBox(height: 10),
                        Row(
                          children: [
                            GestureDetector(
                              onTap: () => setState(
                                () => _expandedSummary = !_expandedSummary,
                              ),
                              child: Text(
                                _expandedSummary ? 'Show less' : 'Read more',
                                style: TextStyle(
                                  color: kBlue,
                                  fontWeight: FontWeight.w700,
                                  fontSize: 14,
                                ),
                              ),
                            ),
                            const Spacer(),
                            InkWell(
                              onTap: () {
                                Clipboard.setData(
                                  ClipboardData(text: p.caseSummary),
                                );
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(
                                    content: Text('Case summary copied'),
                                  ),
                                );
                              },
                              child: Row(
                                children: [
                                  Icon(
                                    Icons.copy_rounded,
                                    size: 16,
                                    color: kBlue,
                                  ),
                                  SizedBox(width: 5),
                                  Text(
                                    'Copy',
                                    style: TextStyle(
                                      color: kBlue,
                                      fontWeight: FontWeight.w700,
                                      fontSize: 14,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                        Padding(
                          padding: EdgeInsets.symmetric(vertical: 12),
                          child: Divider(height: 1, color: kLine),
                        ),
                        _SummaryDetailRow(
                          label: 'PROBLEMS',
                          value: p.diagnosis,
                        ),
                        Padding(
                          padding: EdgeInsets.symmetric(vertical: 12),
                          child: Divider(height: 1, color: kLine),
                        ),
                        _SummaryDetailRow(
                          label: 'BACKGROUND',
                          value: p.background,
                        ),
                        if (p.incomplete) ...[
                          Padding(
                            padding: EdgeInsets.symmetric(vertical: 12),
                            child: Divider(height: 1, color: kLine),
                          ),
                          Text(
                            'COMPLETE FILE · ${p.missingFields.length}',
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                              color: kMuted,
                              letterSpacing: 0.6,
                            ),
                          ),
                          SizedBox(height: 4),
                          InkWell(
                            onTap: _showCompleteFileSheet,
                            child: Row(
                              children: [
                                Expanded(
                                  child: Text(
                                    p.missingFields.join(' · '),
                                    style: TextStyle(
                                      fontSize: 14.5,
                                      fontWeight: FontWeight.w700,
                                      color: kAmberText,
                                    ),
                                  ),
                                ),
                                PillBadge(
                                  label: 'Complete',
                                  bg: kSoftBlue,
                                  fg: kBlue,
                                ),
                              ],
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),

                  SizedBox(height: 4),
                  // Filter pills
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: [
                        _TimelineFilterChip(
                          label: 'All',
                          active: _filter == 0,
                          onTap: () => setState(() => _filter = 0),
                        ),
                        _TimelineFilterChip(
                          label: 'Labs',
                          icon: Icons.science_outlined,
                          active: _filter == 1,
                          onTap: () => setState(() => _filter = 1),
                        ),
                        _TimelineFilterChip(
                          label: 'Imaging',
                          icon: Icons.center_focus_weak_rounded,
                          active: _filter == 2,
                          onTap: () => setState(() => _filter = 2),
                        ),
                        _TimelineFilterChip(
                          label: 'Rounds',
                          icon: Icons.medical_services_outlined,
                          active: _filter == 3,
                          onTap: () => setState(() => _filter = 3),
                        ),
                      ],
                    ),
                  ),
                  SizedBox(height: 16),

                  // TODAY section (filtered by All or Rounds)
                  if (_filter == 0 || _filter == 3) ...[
                  _TimelineDateHeader(
                    date: 'TODAY',
                    sub: 'Sat 5 Dec · Day ${p.dayCount}',
                  ),
                  SizedBox(height: 8),
                  CardBox(
                    color: kSoftAmber,
                    padding: EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 14,
                    ),
                    child: Row(
                      children: [
                        SizedBox(
                          width: 44,
                          child: Text(
                            'Now',
                            style: TextStyle(fontSize: 13.5, color: kMuted),
                          ),
                        ),
                        Container(
                          width: 36,
                          height: 36,
                          decoration: BoxDecoration(
                            color: kCardBg,
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Icon(
                            Icons.medical_services_outlined,
                            color: kBlue,
                            size: 20,
                          ),
                        ),
                        SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Not seen today',
                                style: TextStyle(
                                  fontSize: 15,
                                  fontWeight: FontWeight.w800,
                                  color: kNavy,
                                ),
                              ),
                              Text(
                                p.lastRoundLabel,
                                style: TextStyle(
                                  fontSize: 13,
                                  color: kMuted,
                                ),
                              ),
                            ],
                          ),
                        ),
                        InkWell(
                          onTap: _openRoundEntry,
                          borderRadius: BorderRadius.circular(20),
                          child: Container(
                            padding: EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 8,
                            ),
                            decoration: BoxDecoration(
                              color: kSoftBlue,
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Text(
                              'Round',
                              style: TextStyle(
                                color: kBlue,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  ],

                  if (!isNora && (_filter == 0 || _filter == 2)) ...[
                    SizedBox(height: 8),
                    _TimelineDateHeader(date: 'MON 30 NOV', sub: 'Day 1'),
                    SizedBox(height: 8),
                    CardBox(
                      padding: EdgeInsets.zero,
                      child: Column(
                        children: [
                          _TimelineRow(
                            time: '09:40',
                            icon: Icons.person_add_alt_1_outlined,
                            iconBg: kSoftAmber,
                            iconColor: kAmberText,
                            title: 'Admitted',
                            subtitle:
                                'General Surgery -females · Emergency non...',
                          ),
                          Divider(height: 1, color: kLine),
                          _TimelineRow(
                            time: '09:40',
                            icon: Icons.center_focus_weak_rounded,
                            iconBg: Color(0xFFEDE8FA),
                            iconColor: Color(0xFF5B3FA8),
                            title: 'US abdomen (incl. genitalia)',
                            subtitle: 'heterogeneous liver and dilated intrahepati...',
                          ),
                        ],
                      ),
                    ),
                  ] else ...[
                    SizedBox(height: 8),
                    _TimelineDateHeader(date: 'MON 30 NOV', sub: 'Day 2'),
                    SizedBox(height: 8),
                    CardBox(
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Padding(
                            padding: EdgeInsets.only(top: 10),
                            child: SizedBox(
                              width: 44,
                              child: Text(
                                '09:48',
                                style: TextStyle(fontSize: 13.5, color: kMuted),
                              ),
                            ),
                          ),
                          Container(
                            width: 36,
                            height: 36,
                            margin: EdgeInsets.only(top: 4),
                            decoration: BoxDecoration(
                              color: const Color(0xFFEDE8FA),
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Icon(
                              Icons.center_focus_weak_rounded,
                              color: Color(0xFF5B3FA8),
                              size: 20,
                            ),
                          ),
                          SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'X-ray abdomen',
                                  style: TextStyle(
                                    fontSize: 15.5,
                                    fontWeight: FontWeight.w800,
                                    color: kNavy,
                                  ),
                                ),
                                SizedBox(height: 4),
                                PillBadge(
                                  label: 'Awaiting report',
                                  bg: kSoftRed,
                                  fg: kRed,
                                ),
                                SizedBox(height: 6),
                                Text(
                                  'Requested 30 Nov 09:48\nby Hosam Shaikhkhalil ·\nover 6 h',
                                  style: TextStyle(
                                    fontSize: 13,
                                    color: kMuted,
                                    height: 1.35,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Container(
                            padding: EdgeInsets.symmetric(
                              horizontal: 14,
                              vertical: 9,
                            ),
                            decoration: BoxDecoration(
                              color: kSoftBlue,
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Text(
                              'Add report',
                              style: TextStyle(
                                color: kBlue,
                                fontWeight: FontWeight.w700,
                                fontSize: 13.5,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    SizedBox(height: 8),
                    _TimelineDateHeader(date: 'SUN 29 NOV', sub: 'Day 1'),
                    SizedBox(height: 8),
                    CardBox(
                      padding: EdgeInsets.zero,
                      child: Column(
                        children: [
                          _TimelineRow(
                            time: '18:43',
                            icon: Icons.check_box_outlined,
                            iconBg: kInputFill,
                            iconColor: kNavy,
                            title: 'Consult · Internal medici...',
                            subtitle: 'Gastroenterology consult',
                            trailing: Container(
                              padding: EdgeInsets.symmetric(
                                horizontal: 14,
                                vertical: 8,
                              ),
                              decoration: BoxDecoration(
                                color: kSoftBlue,
                                borderRadius: BorderRadius.circular(20),
                              ),
                              child: Text(
                                'Answer',
                                style: TextStyle(
                                  color: kBlue,
                                  fontWeight: FontWeight.w700,
                                  fontSize: 13.5,
                                ),
                              ),
                            ),
                          ),
                          Divider(height: 1, color: kLine),
                          _TimelineRow(
                            time: '11:27',
                            icon: Icons.science_outlined,
                            iconBg: kSoftGreen,
                            iconColor: kGreen,
                            title: 'Kidney function',
                            richSubtitle: TextSpan(
                              style: TextStyle(fontSize: 13.5, color: kText),
                              children: [
                                TextSpan(text: 'Urea '),
                                TextSpan(
                                  text: '41',
                                  style: TextStyle(fontWeight: FontWeight.w700),
                                ),
                                TextSpan(text: ' · Creatinine '),
                                TextSpan(
                                  text: '0.5 ↓',
                                  style: TextStyle(
                                    color: kRed,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                                TextSpan(text: ' · Na '),
                                TextSpan(
                                  text: '135',
                                  style: TextStyle(fontWeight: FontWeight.w700),
                                ),
                                TextSpan(text: ' · K '),
                                TextSpan(
                                  text: '3.87',
                                  style: TextStyle(fontWeight: FontWeight.w700),
                                ),
                              ],
                            ),
                          ),
                          Divider(height: 1, color: kLine),
                          _TimelineRow(
                            time: '11:27',
                            icon: Icons.medical_services_outlined,
                            iconBg: kSoftBlue,
                            iconColor: kBlue,
                            title: 'Round · Stable',
                            subtitle: 'Sondos Aziz',
                          ),
                          Divider(height: 1, color: kLine),
                          _TimelineRow(
                            time: '11:26',
                            icon: Icons.science_outlined,
                            iconBg: kSoftGreen,
                            iconColor: kGreen,
                            title: 'Liver function',
                            richSubtitle: TextSpan(
                              style: TextStyle(fontSize: 13.5, color: kText),
                              children: [
                                TextSpan(text: 'ALT '),
                                TextSpan(
                                  text: '15',
                                  style: TextStyle(fontWeight: FontWeight.w700),
                                ),
                                TextSpan(text: ' · AST '),
                                TextSpan(
                                  text: '7 ↓',
                                  style: TextStyle(
                                    color: kRed,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                                TextSpan(text: ' · ALP '),
                                TextSpan(
                                  text: '475 ↑',
                                  style: TextStyle(
                                    color: kRed,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Divider(height: 1, color: kLine),
                          _TimelineRow(
                            time: '11:22',
                            icon: Icons.person_add_alt_1_outlined,
                            iconBg: kSoftAmber,
                            iconColor: kAmberText,
                            title: 'Admitted',
                            subtitle:
                                'General Surgery -females · Emergency non...',
                          ),
                          Divider(height: 1, color: kLine),
                          _TimelineRow(
                            time: '11:22',
                            icon: Icons.center_focus_weak_rounded,
                            iconBg: Color(0xFFEDE8FA),
                            iconColor: Color(0xFF5B3FA8),
                            title: 'X-ray abdomen',
                            subtitle: 'no air fluid',
                          ),
                          Divider(height: 1, color: kLine),
                          _TimelineRow(
                            time: '11:22',
                            icon: Icons.science_outlined,
                            iconBg: kSoftGreen,
                            iconColor: kGreen,
                            title: 'CBC',
                            richSubtitle: TextSpan(
                              style: TextStyle(fontSize: 13.5, color: kText),
                              children: [
                                TextSpan(text: 'WBC '),
                                TextSpan(
                                  text: '4.6',
                                  style: TextStyle(fontWeight: FontWeight.w700),
                                ),
                                TextSpan(text: ' · Hb '),
                                TextSpan(
                                  text: '11.6 ↓',
                                  style: TextStyle(
                                    color: kRed,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                                TextSpan(text: ' · PLT '),
                                TextSpan(
                                  text: '286',
                                  style: TextStyle(fontWeight: FontWeight.w700),
                                ),
                                TextSpan(text: ' · HCT '),
                                TextSpan(
                                  text: '36.3',
                                  style: TextStyle(fontWeight: FontWeight.w700),
                                ),
                              ],
                            ),
                          ),
                          Divider(height: 1, color: kLine),
                          _TimelineRow(
                            time: '11:22',
                            icon: Icons.center_focus_weak_rounded,
                            iconBg: Color(0xFFEDE8FA),
                            iconColor: Color(0xFF5B3FA8),
                            title: 'US abdomen (incl. genitalia)',
                            subtitle: 'normal appendix not seen',
                          ),
                        ],
                      ),
                    ),
                  ],
                ],
              ),
            ),

            // Bottom pinned bar: Record round + [+]
            Container(
              padding: EdgeInsets.fromLTRB(16, 10, 16, 14),
              decoration: BoxDecoration(
                color: kBg,
                border: Border(
                  top: BorderSide(color: kLine.withValues(alpha: 0.7)),
                ),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: PrimaryGradientButton(
                      label: 'Record round',
                      icon: Icons.medical_services_outlined,
                      onPressed: _openRoundEntry,
                    ),
                  ),
                  SizedBox(width: 12),
                  InkWell(
                    onTap: () {
                      showModalBottomSheet(
                        context: context,
                        backgroundColor: kCardBg,
                        shape: const RoundedRectangleBorder(
                          borderRadius: BorderRadius.vertical(
                            top: Radius.circular(24),
                          ),
                        ),
                        builder: (ctx) => Padding(
                          padding: EdgeInsets.fromLTRB(16, 16, 16, 28),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              ListTile(
                                leading: Icon(
                                  Icons.add_alert_outlined,
                                  color: kBlue,
                                ),
                                title: Text('Add alert'),
                                onTap: () {
                                  Navigator.pop(ctx);
                                  _showAddAlertDialog();
                                },
                              ),
                              ListTile(
                                leading: Icon(
                                  Icons.science_outlined,
                                  color: kBlue,
                                ),
                                title: Text('Request investigation'),
                                onTap: () {
                                  Navigator.pop(ctx);
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    const SnackBar(
                                      content: Text(
                                        'Investigation request added to timeline.',
                                      ),
                                    ),
                                  );
                                },
                              ),
                              ListTile(
                                leading: Icon(
                                  Icons.content_cut_rounded,
                                  color: kBlue,
                                ),
                                title: Text('Book theatre slot'),
                                onTap: () {
                                  Navigator.pop(ctx);
                                  widget.data.bookings.add({
                                    'day': 'Today',
                                    'patient': widget.patient.name,
                                    'ward': widget.patient.ward,
                                    'procedure': widget.patient.diagnosis,
                                  });
                                  widget.refresh();
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    const SnackBar(
                                      content: Text(
                                        'Booked for Today in Theatre.',
                                      ),
                                    ),
                                  );
                                },
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                    borderRadius: BorderRadius.circular(16),
                    child: Container(
                      width: 54,
                      height: 54,
                      decoration: BoxDecoration(
                        color: kCardBg,
                        borderRadius: BorderRadius.circular(16),
                        boxShadow: kSmallShadow,
                      ),
                      child: Icon(
                        Icons.add_rounded,
                        color: kBlue,
                        size: 26,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SummaryDetailRow extends StatelessWidget {
  const _SummaryDetailRow({required this.label, required this.value});
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: 112,
          child: Text(
            label,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w700,
              color: kMuted,
              letterSpacing: 0.5,
            ),
          ),
        ),
        Expanded(
          child: Text(
            value,
            style: TextStyle(
              fontSize: 14.5,
              color: kNavy,
              fontWeight: FontWeight.w500,
              height: 1.35,
            ),
          ),
        ),
        Icon(Icons.chevron_right_rounded, color: kMuted, size: 20),
      ],
    );
  }
}

class _TimelineFilterChip extends StatelessWidget {
  const _TimelineFilterChip({
    required this.label,
    this.icon,
    required this.active,
    required this.onTap,
  });

  final String label;
  final IconData? icon;
  final bool active;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: EdgeInsets.only(right: 8),
        padding: EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        decoration: BoxDecoration(
          color: active ? kBlue : kCardBg,
          borderRadius: BorderRadius.circular(22),
          boxShadow: active ? null : kSmallShadow,
        ),
        child: Row(
          children: [
            if (icon != null) ...[
              Icon(icon, size: 17, color: active ? Colors.white : kText),
              SizedBox(width: 6),
            ],
            Text(
              label,
              style: TextStyle(
                fontSize: 14,
                fontWeight: active ? FontWeight.w700 : FontWeight.w500,
                color: active ? Colors.white : kText,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _TimelineDateHeader extends StatelessWidget {
  _TimelineDateHeader({required this.date, required this.sub});
  final String date;
  final String sub;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Text(
          date,
          style: TextStyle(
            fontSize: 13.5,
            fontWeight: FontWeight.w800,
            color: kNavy,
          ),
        ),
        SizedBox(width: 10),
        Text(sub, style: TextStyle(fontSize: 13.5, color: kMuted)),
      ],
    );
  }
}

class _TimelineRow extends StatelessWidget {
  _TimelineRow({
    required this.time,
    required this.icon,
    required this.iconBg,
    required this.iconColor,
    required this.title,
    this.subtitle,
    this.richSubtitle,
    this.trailing,
  });

  final String time;
  final IconData icon;
  final Color iconBg;
  final Color iconColor;
  final String title;
  final String? subtitle;
  final TextSpan? richSubtitle;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 14, vertical: 13),
      child: Row(
        children: [
          SizedBox(
            width: 44,
            child: Text(
              time,
              style: TextStyle(fontSize: 13, color: kMuted),
            ),
          ),
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: iconBg,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, color: iconColor, size: 19),
          ),
          SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w800,
                    color: kNavy,
                  ),
                ),
                SizedBox(height: 2),
                if (richSubtitle != null)
                  Text.rich(
                    richSubtitle!,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  )
                else if (subtitle != null)
                  Text(
                    subtitle!,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(fontSize: 13.5, color: kMuted),
                  ),
              ],
            ),
          ),
          if (trailing != null) ...[SizedBox(width: 8), trailing!],
        ],
      ),
    );
  }
}

// ============================================================================
// WARD ROUND LIST SCREEN — Screenshots 16, 17, 31
// ============================================================================

class RoundPage extends StatefulWidget {
  const RoundPage({super.key, required this.data, required this.refresh});
  final WardData data;
  final VoidCallback refresh;

  @override
  State<RoundPage> createState() => _RoundPageState();
}

class _RoundPageState extends State<RoundPage> {
  @override
  Widget build(BuildContext context) {
    final active = widget.data.activePatients;
    final seenCount = active.where((p) => p.seenToday).length;

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            PageHeader(
              title: 'Ward round',
              subtitle: '$seenCount of ${active.length} seen',
            ),
            Expanded(
              child: ListView(
                padding: EdgeInsets.symmetric(horizontal: 16),
                children: [
                  // Date stepper card
                  CardBox(
                    padding: EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 14,
                    ),
                    child: Row(
                      children: [
                        Icon(Icons.chevron_left_rounded, color: kBlue),
                        Expanded(
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(
                                'Sat 5 Dec',
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w800,
                                  color: kNavy,
                                ),
                              ),
                              SizedBox(width: 8),
                              Text(
                                'Today',
                                style: TextStyle(fontSize: 15, color: kMuted),
                              ),
                            ],
                          ),
                        ),
                        Icon(
                          Icons.chevron_right_rounded,
                          color: Color(0xFFCBD7E2),
                        ),
                      ],
                    ),
                  ),
                  SizedBox(height: 6),
                  Row(
                    children: [
                      Expanded(
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(4),
                          child: LinearProgressIndicator(
                            value: active.isEmpty
                                ? 0
                                : seenCount / active.length,
                            minHeight: 5,
                            color: kBlue,
                            backgroundColor: const Color(0xFFD9ECF5),
                          ),
                        ),
                      ),
                      SizedBox(width: 16),
                      InkWell(
                        onTap: () {
                          final unseen = active
                              .where((p) => !p.seenToday)
                              .toList();
                          if (unseen.isEmpty) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text(
                                  'All patients have been seen today.',
                                ),
                              ),
                            );
                            return;
                          }
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => RoundEntryPage(
                                patient: unseen.first,
                                data: widget.data,
                                refresh: widget.refresh,
                              ),
                            ),
                          ).then((_) => setState(() {}));
                        },
                        child: Row(
                          children: [
                            Text(
                              'Next unseen',
                              style: TextStyle(
                                color: kBlue,
                                fontWeight: FontWeight.w700,
                                fontSize: 14.5,
                              ),
                            ),
                            SizedBox(width: 6),
                            Icon(
                              Icons.arrow_forward_rounded,
                              color: kBlue,
                              size: 18,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: 22),
                  Row(
                    children: [
                      Text(
                        'General Surgery -females',
                        style: TextStyle(
                          fontSize: 16.5,
                          fontWeight: FontWeight.w800,
                          color: kNavy,
                        ),
                      ),
                      const Spacer(),
                      Text(
                        '$seenCount of ${active.length} seen',
                        style: TextStyle(
                          fontSize: 14,
                          color: kBlue,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: 12),
                  CardBox(
                    padding: EdgeInsets.zero,
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(20),
                      child: Column(
                        children: [
                          for (int i = 0; i < active.length; i++) ...[
                            if (i > 0) Divider(height: 1, color: kLine),
                            _RoundListRow(
                              patient: active[i],
                              onTap: () => Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => RoundEntryPage(
                                    patient: active[i],
                                    data: widget.data,
                                    refresh: widget.refresh,
                                  ),
                                ),
                              ).then((_) => setState(() {})),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: EdgeInsets.fromLTRB(16, 8, 16, 16),
              child: PrimaryGradientButton(
                label: 'Finish round',
                icon: Icons.flag_outlined,
                onPressed: () => Navigator.maybePop(context),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _RoundListRow extends StatelessWidget {
  const _RoundListRow({required this.patient, required this.onTap});
  final Patient patient;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final isStable = patient.status == 'Stable';
    return InkWell(
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          border: Border(
            left: BorderSide(
              color: isStable ? kGreen : Colors.transparent,
              width: 4,
            ),
          ),
        ),
        padding: EdgeInsets.fromLTRB(14, 14, 16, 14),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    patient.name,
                    style: TextStyle(
                      fontSize: 16.5,
                      fontWeight: FontWeight.w800,
                      color: kNavy,
                    ),
                  ),
                  SizedBox(height: 6),
                  Row(
                    children: [
                      if (patient.icdCode.isNotEmpty) ...[
                        Container(
                          padding: EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 3,
                          ),
                          decoration: BoxDecoration(
                            color: kSoftBlue,
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            patient.icdCode,
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w800,
                              color: kBlue,
                            ),
                          ),
                        ),
                        SizedBox(width: 8),
                      ],
                      Expanded(
                        child: Text(
                          isStable
                              ? '${patient.diagnosis} · Day ${patient.dayCount}'
                              : patient.diagnosis,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(fontSize: 13.5, color: kMuted),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            SizedBox(width: 8),
            PillBadge(
              label: patient.status,
              bg: isStable ? kSoftGreen : kInputFill,
              fg: isStable ? kGreen : kText,
            ),
            SizedBox(width: 10),
            Icon(
              patient.seenToday
                  ? Icons.check_circle_rounded
                  : Icons.radio_button_unchecked_rounded,
              color: patient.seenToday ? kGreen : const Color(0xFFC0CFD9),
              size: 24,
            ),
          ],
        ),
      ),
    );
  }
}

// ============================================================================
// ROUND ENTRY SCREEN — Screenshots 32, 33, 34, 35 (Single scrollable page)
// ============================================================================

class RoundEntryPage extends StatefulWidget {
  const RoundEntryPage({
    super.key,
    required this.patient,
    required this.data,
    required this.refresh,
  });

  final Patient patient;
  final WardData data;
  final VoidCallback refresh;

  @override
  State<RoundEntryPage> createState() => _RoundEntryPageState();
}

class _RoundEntryPageState extends State<RoundEntryPage> {
  String _selectedStatus = '';
  bool _complication = false;
  final _noteCtrl = TextEditingController();

  @override
  void dispose() {
    _noteCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final p = widget.patient;
    final labKeys = ['Hb', 'WBC', 'PLT', 'CRP', 'Urea', 'Creat', 'Na', 'K'];

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            PageHeader(
              title: 'Round · ${p.ward}',
              subtitle: '${p.ward} · Day ${p.dayCount}',
            ),
            Expanded(
              child: ListView(
                padding: EdgeInsets.fromLTRB(16, 4, 16, 20),
                children: [
                  // Patient + Latest Results card
                  CardBox(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Container(
                              width: 58,
                              height: 58,
                              decoration: BoxDecoration(
                                color: kSoftBlue,
                                borderRadius: BorderRadius.circular(14),
                              ),
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Text(
                                    'ROOM',
                                    style: TextStyle(
                                      fontSize: 10.5,
                                      fontWeight: FontWeight.w700,
                                      color: kMuted,
                                    ),
                                  ),
                                  Text(
                                    '—',
                                    style: TextStyle(
                                      fontSize: 18,
                                      fontWeight: FontWeight.w800,
                                      color: kBlue,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            SizedBox(width: 14),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      Text(
                                        p.name,
                                        style: TextStyle(
                                          fontSize: 18.5,
                                          fontWeight: FontWeight.w800,
                                          color: kNavy,
                                        ),
                                      ),
                                      SizedBox(width: 8),
                                      Text(
                                        '${p.age} ${p.shortSex}',
                                        style: TextStyle(
                                          fontSize: 14,
                                          color: kMuted,
                                        ),
                                      ),
                                    ],
                                  ),
                                  SizedBox(height: 3),
                                  Text(
                                    'Day ${p.dayCount} · ${p.consultant}',
                                    style: TextStyle(
                                      fontSize: 13.5,
                                      color: kMuted,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                        SizedBox(height: 14),
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Container(
                              padding: EdgeInsets.symmetric(
                                horizontal: 9,
                                vertical: 4,
                              ),
                              decoration: BoxDecoration(
                                color: kSoftBlue,
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Text(
                                p.icdCode,
                                style: TextStyle(
                                  fontSize: 12.5,
                                  fontWeight: FontWeight.w800,
                                  color: kBlue,
                                ),
                              ),
                            ),
                            SizedBox(width: 10),
                            Expanded(
                              child: Text(
                                p.diagnosis,
                                style: TextStyle(
                                  fontSize: 15,
                                  color: kText,
                                ),
                              ),
                            ),
                          ],
                        ),
                        Padding(
                          padding: EdgeInsets.symmetric(vertical: 14),
                          child: Divider(height: 1, color: kLine),
                        ),
                        Row(
                          children: [
                            Text(
                              'Latest results',
                              style: TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.w800,
                                color: kNavy,
                              ),
                            ),
                            const Spacer(),
                            if (p.labsTimestamp.isNotEmpty)
                              Text(
                                p.labsTimestamp,
                                style: TextStyle(
                                  fontSize: 13,
                                  color: kMuted,
                                ),
                              ),
                          ],
                        ),
                        SizedBox(height: 12),
                        GridView.builder(
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          itemCount: labKeys.length,
                          gridDelegate:
                              const SliverGridDelegateWithFixedCrossAxisCount(
                                crossAxisCount: 4,
                                crossAxisSpacing: 8,
                                mainAxisSpacing: 8,
                                childAspectRatio: 1.25,
                              ),
                          itemBuilder: (_, idx) {
                            final key = labKeys[idx];
                            final val = p.labs[key] ?? '—';
                            final abn = p.abnormalLabs[key];
                            final isAbn = abn != null;
                            return Container(
                              padding: EdgeInsets.all(8),
                              decoration: BoxDecoration(
                                color: isAbn
                                    ? kSoftRed
                                    : kInputFill,
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Text(
                                    key,
                                    style: TextStyle(
                                      fontSize: 12,
                                      color: kMuted,
                                    ),
                                  ),
                                  SizedBox(height: 4),
                                  Text(
                                    isAbn ? '$val ↓' : val,
                                    style: TextStyle(
                                      fontSize: 15.5,
                                      fontWeight: FontWeight.w800,
                                      color: isAbn ? kRed : kNavy,
                                    ),
                                  ),
                                ],
                              ),
                            );
                          },
                        ),
                        if (p.pendingResultName.isNotEmpty) ...[
                          Padding(
                            padding: EdgeInsets.symmetric(vertical: 12),
                            child: Divider(height: 1, color: kLine),
                          ),
                          Row(
                            children: [
                              Icon(
                                Icons.schedule_rounded,
                                size: 17,
                                color: kAmberText,
                              ),
                              SizedBox(width: 8),
                              Expanded(
                                child: Text.rich(
                                  TextSpan(
                                    children: [
                                      TextSpan(
                                        text: '1 pending: ',
                                        style: TextStyle(
                                          fontWeight: FontWeight.w800,
                                          color: kNavy,
                                        ),
                                      ),
                                      TextSpan(
                                        text: p.pendingResultName,
                                        style: TextStyle(color: kText),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                              Text(
                                'All >',
                                style: TextStyle(
                                  color: kBlue,
                                  fontWeight: FontWeight.w700,
                                  fontSize: 13.5,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ],
                    ),
                  ),

                  // 3x2 Quick Action Grid
                  GridView.count(
                    crossAxisCount: 3,
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    crossAxisSpacing: 10,
                    mainAxisSpacing: 10,
                    childAspectRatio: 1.55,
                    children: [
                      _QuickActionCard(
                        icon: Icons.description_outlined,
                        label: 'Open file',
                        onTap: () => Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => PatientPage(
                              patient: p,
                              data: widget.data,
                              refresh: widget.refresh,
                            ),
                          ),
                        ),
                      ),
                      _QuickActionCard(
                        icon: Icons.science_outlined,
                        label: 'Investigation',
                        onTap: () => ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text('Investigation requested for patient.'),
                          ),
                        ),
                      ),
                      _QuickActionCard(
                        icon: Icons.content_cut_rounded,
                        label: 'Operation',
                        onTap: () {
                          widget.data.bookings.add({
                            'day': 'Today',
                            'patient': p.name,
                            'ward': p.ward,
                            'procedure': p.diagnosis,
                          });
                          widget.refresh();
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text('Operation booked for Today.'),
                            ),
                          );
                        },
                      ),
                      _QuickActionCard(
                        icon: Icons.local_shipping_outlined,
                        label: 'Consult',
                        onTap: () => ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text('Specialty consult requested.'),
                          ),
                        ),
                      ),
                      _QuickActionCard(
                        icon: Icons.add_a_photo_outlined,
                        label: 'Photo',
                        onTap: () => ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text('Clinical photo capture (demo).'),
                          ),
                        ),
                      ),
                      _QuickActionCard(
                        icon: Icons.logout_rounded,
                        label: 'Discharge',
                        onTap: () {
                          p.discharged = true;
                          p.dischargeDate = 'Sat 5 Dec 2026';
                          p.dischargeOutcome = 'Improved';
                          widget.refresh();
                          Navigator.maybePop(context);
                        },
                      ),
                    ],
                  ),
                  SizedBox(height: 12),

                  // How is the patient today?
                  CardBox(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'How is the patient today?',
                          style: TextStyle(
                            fontSize: 15.5,
                            fontWeight: FontWeight.w800,
                            color: kNavy,
                          ),
                        ),
                        SizedBox(height: 12),
                        Row(
                          children: ['Stable', 'Better', 'Worse', 'Critical']
                              .map((s) {
                                final active = _selectedStatus == s;
                                return Expanded(
                                  child: GestureDetector(
                                    onTap: () =>
                                        setState(() => _selectedStatus = s),
                                    child: Container(
                                      margin: EdgeInsets.only(right: 6),
                                      height: 46,
                                      alignment: Alignment.center,
                                      decoration: BoxDecoration(
                                        color: active ? kBlue : kInputFill,
                                        borderRadius: BorderRadius.circular(14),
                                        border: Border.all(
                                          color: active
                                              ? kBlue
                                              : kLine,
                                        ),
                                      ),
                                      child: Text(
                                        s,
                                        style: TextStyle(
                                          fontSize: 13.5,
                                          fontWeight: active
                                              ? FontWeight.w700
                                              : FontWeight.w500,
                                          color: active ? Colors.white : kText,
                                        ),
                                      ),
                                    ),
                                  ),
                                );
                              })
                              .toList(),
                        ),
                      ],
                    ),
                  ),

                  // New complication?
                  CardBox(
                    child: Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'New complication?',
                                style: TextStyle(
                                  fontSize: 15.5,
                                  fontWeight: FontWeight.w800,
                                  color: kNavy,
                                ),
                              ),
                              SizedBox(height: 3),
                              Text(
                                'Since the last round',
                                style: TextStyle(fontSize: 13.5, color: kMuted),
                              ),
                            ],
                          ),
                        ),
                        CustomSwitch(
                          value: _complication,
                          onChanged: (v) => setState(() => _complication = v),
                        ),
                      ],
                    ),
                  ),

                  // Plan and tasks
                  CardBox(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Plan and tasks',
                          style: TextStyle(
                            fontSize: 15.5,
                            fontWeight: FontWeight.w800,
                            color: kNavy,
                          ),
                        ),
                        SizedBox(height: 6),
                        Text(
                          'No tasks yet.',
                          style: TextStyle(fontSize: 14, color: kMuted),
                        ),
                        SizedBox(height: 14),
                        Row(
                          children: [
                            Container(
                              width: 30,
                              height: 30,
                              decoration: BoxDecoration(
                                color: kSoftBlue,
                                shape: BoxShape.circle,
                              ),
                              child: Icon(
                                Icons.add_rounded,
                                color: kBlue,
                                size: 18,
                              ),
                            ),
                            SizedBox(width: 10),
                            Text(
                              'Add task',
                              style: TextStyle(
                                color: kBlue,
                                fontWeight: FontWeight.w700,
                                fontSize: 14.5,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),

                  // Note (optional)
                  CardBox(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Note (optional)',
                          style: TextStyle(
                            fontSize: 15.5,
                            fontWeight: FontWeight.w800,
                            color: kNavy,
                          ),
                        ),
                        SizedBox(height: 10),
                        AppInputField(
                          controller: _noteCtrl,
                          hint: 'Anything the next round should know',
                          maxLines: 3,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: EdgeInsets.fromLTRB(16, 8, 16, 14),
              child: PrimaryGradientButton(
                label: 'Save entry',
                icon: Icons.check_rounded,
                onPressed: () {
                  p.seenToday = true;
                  if (_selectedStatus.isNotEmpty) {
                    p.status = _selectedStatus;
                  }
                  widget.refresh();
                  Navigator.maybePop(context);
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _QuickActionCard extends StatelessWidget {
  _QuickActionCard({required this.icon, required this.label, this.onTap});

  final IconData icon;
  final String label;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        decoration: BoxDecoration(
          color: kCardBg,
          borderRadius: BorderRadius.circular(16),
          boxShadow: kSmallShadow,
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: kBlue, size: 22),
            SizedBox(height: 6),
            Text(
              label,
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w700,
                color: kNavy,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
