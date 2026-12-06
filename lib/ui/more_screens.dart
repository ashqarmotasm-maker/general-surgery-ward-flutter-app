import 'package:flutter/material.dart';

import '../data/ward_data.dart';
import 'auth_screens.dart';
import 'handover_screen.dart';
import 'ward_theme.dart';

// ============================================================================
// MORE SCREEN — Screenshots 36, 37 & Low Data Mode Dialog 50
// ============================================================================

class MorePage extends StatefulWidget {
  const MorePage({super.key, required this.data, required this.refresh});
  final WardData data;
  final VoidCallback refresh;

  @override
  State<MorePage> createState() => _MorePageState();
}

class _MorePageState extends State<MorePage> {
  String get _dataModeLabel {
    switch (widget.data.dataMode) {
      case 1:
        return 'On: photos load when tapped';
      case 2:
        return 'Off: everything loads as usual';
      default:
        return 'Automatic: on with Data saver or 2G';
    }
  }

  void _showLowDataDialog() {
    showDialog(
      context: context,
      builder: (_) => StatefulBuilder(
        builder: (ctx, setDlg) => Dialog(
          backgroundColor: kCardBg,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(28),
          ),
          child: Padding(
            padding: EdgeInsets.fromLTRB(22, 24, 22, 16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Low data mode',
                  style: TextStyle(
                    fontSize: 23,
                    fontWeight: FontWeight.w500,
                    color: kText,
                  ),
                ),
                SizedBox(height: 16),
                _RadioRow(
                  selected: widget.data.dataMode == 0,
                  title: 'Automatic',
                  subtitle:
                      'On when the phone saves data or the network is 2G',
                  onTap: () {
                    setState(() => widget.data.dataMode = 0);
                    setDlg(() {});
                  },
                ),
                SizedBox(height: 14),
                _RadioRow(
                  selected: widget.data.dataMode == 1,
                  title: 'On',
                  subtitle:
                      'Photos load when tapped; nothing is downloaded ahead for offline',
                  onTap: () {
                    setState(() => widget.data.dataMode = 1);
                    setDlg(() {});
                  },
                ),
                SizedBox(height: 14),
                _RadioRow(
                  selected: widget.data.dataMode == 2,
                  title: 'Off',
                  subtitle: 'Everything loads as usual',
                  onTap: () {
                    setState(() => widget.data.dataMode = 2);
                    setDlg(() {});
                  },
                ),
                SizedBox(height: 16),
                Align(
                  alignment: Alignment.centerRight,
                  child: TextButton(
                    onPressed: () => Navigator.pop(ctx),
                    child: Text(
                      'Close',
                      style: TextStyle(
                        color: kBlue,
                        fontWeight: FontWeight.w700,
                        fontSize: 15,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            PageHeader(
              title: 'More',
              subtitle: '${widget.data.fullName} · ${widget.data.role}',
            ),
            Expanded(
              child: ListView(
                padding: EdgeInsets.fromLTRB(16, 4, 16, 28),
                children: [
                  _SectionLabel('Ward'),
                  CardBox(
                    padding: EdgeInsets.zero,
                    child: Column(
                      children: [
                        _MoreTile(
                          icon: Icons.assignment_turned_in_outlined,
                          title: 'Shift handover (SBAR)',
                          subtitle: 'Summary for the next shift doctor',
                          onTap: () => Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => HandoverPage(data: widget.data),
                            ),
                          ),
                        ),
                        Divider(height: 1, color: kLine),
                        _MoreTile(
                          icon: Icons.history_rounded,
                          title: 'Archive',
                          subtitle: 'Discharged patients · Readmit',
                          onTap: () => Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => ArchivePage(
                                data: widget.data,
                                refresh: widget.refresh,
                              ),
                            ),
                          ),
                        ),
                        Divider(height: 1, color: kLine),
                        _MoreTile(
                          icon: Icons.content_cut_rounded,
                          title: 'Theatre',
                          subtitle: 'Bookings by day',
                          onTap: () => Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => TheatrePage(data: widget.data),
                            ),
                          ),
                        ),
                        Divider(height: 1, color: kLine),
                        _MoreTile(
                          icon: Icons.water_drop_outlined,
                          title: 'Investigations',
                          subtitle:
                              'Lab tests, ranges; imaging types and regions',
                          onTap: () => Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => const InvestigationsPage(),
                            ),
                          ),
                        ),
                        Divider(height: 1, color: kLine),
                        _MoreTile(
                          icon: Icons.search_rounded,
                          title: 'Code lookup',
                          subtitle: 'ICD-10 and ICD-10-PCS',
                          onTap: () => Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => const CodePage(),
                            ),
                          ),
                        ),
                        Divider(height: 1, color: kLine),
                        _MoreTile(
                          icon: Icons.menu_book_outlined,
                          title: 'My logbook',
                          subtitle: 'Your operations and roles',
                          onTap: () => Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => const LogbookPage(),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  _SectionLabel('Team'),
                  CardBox(
                    padding: EdgeInsets.zero,
                    child: _MoreTile(
                      icon: Icons.people_outline_rounded,
                      title: 'Team',
                      subtitle: 'Colleagues, their titles and units',
                      onTap: () => Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => TeamPage(data: widget.data),
                        ),
                      ),
                    ),
                  ),
                  _SectionLabel('This device'),
                  CardBox(
                    child: Row(
                      children: [
                        _CircleIcon(Icons.dark_mode_outlined),
                        SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Night shift dark mode',
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w800,
                                  color: kNavy,
                                ),
                              ),
                              SizedBox(height: 3),
                              Text(
                                'Reduces glare during night rounds.',
                                style: TextStyle(fontSize: 13.5, color: kMuted),
                              ),
                            ],
                          ),
                        ),
                        SizedBox(width: 10),
                        CustomSwitch(
                          value: darkModeNotifier.value,
                          onChanged: (v) {
                            darkModeNotifier.value = v;
                            setState(() {});
                          },
                        ),
                      ],
                    ),
                  ),
                  CardBox(
                    child: Row(
                      children: [
                        _CircleIcon(Icons.fingerprint_rounded),
                        SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Fingerprint / face lock',
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w800,
                                  color: kNavy,
                                ),
                              ),
                              SizedBox(height: 3),
                              Text(
                                'Asked when you come back after 5 minutes away. This device only.',
                                style: TextStyle(
                                  fontSize: 13.5,
                                  color: kMuted,
                                  height: 1.3,
                                ),
                              ),
                            ],
                          ),
                        ),
                        SizedBox(width: 10),
                        CustomSwitch(
                          value: widget.data.biometricLock,
                          onChanged: (v) =>
                              setState(() => widget.data.biometricLock = v),
                        ),
                      ],
                    ),
                  ),
                  CardBox(
                    padding: EdgeInsets.zero,
                    child: Column(
                      children: [
                        _MoreTile(
                          icon: Icons.person_outline_rounded,
                          title: 'Recovery e-mail',
                          subtitle: widget.data.email,
                          onTap: () {
                            final ctrl = TextEditingController(
                              text: widget.data.email,
                            );
                            showDialog(
                              context: context,
                              builder: (ctx) => AlertDialog(
                                title: Text('Recovery e-mail'),
                                content: AppInputField(
                                  controller: ctrl,
                                  hint: 'doctor.demo@ward-example.org',
                                  keyboardType: TextInputType.emailAddress,
                                ),
                                actions: [
                                  TextButton(
                                    onPressed: () => Navigator.pop(ctx),
                                    child: Text('Cancel'),
                                  ),
                                  TextButton(
                                    onPressed: () {
                                      if (ctrl.text.trim().isNotEmpty) {
                                        setState(
                                          () => widget.data.email =
                                              ctrl.text.trim(),
                                        );
                                      }
                                      Navigator.pop(ctx);
                                    },
                                    child: Text('Save'),
                                  ),
                                ],
                              ),
                            );
                          },
                        ),
                        Divider(height: 1, color: kLine),
                        _MoreTile(
                          icon: Icons.notifications_none_rounded,
                          title: 'Notifications',
                          subtitle: 'Alerts on this device',
                          onTap: () => Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) =>
                                  NotificationsPage(data: widget.data),
                            ),
                          ),
                        ),
                        Divider(height: 1, color: kLine),
                        _MoreTile(
                          icon: Icons.cloud_off_rounded,
                          title: 'Low data mode',
                          subtitle: _dataModeLabel,
                          onTap: _showLowDataDialog,
                        ),
                        Divider(height: 1, color: kLine),
                        _MoreTile(
                          icon: Icons.info_outline_rounded,
                          title: 'About',
                          subtitle: 'Version, sources and licences',
                          onTap: () => Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => const AboutPage(),
                            ),
                          ),
                        ),
                        Divider(height: 1, color: kLine),
                        _MoreTile(
                          icon: Icons.lock_outline_rounded,
                          title: 'Sign out',
                          subtitle: 'This device',
                          onTap: () => Navigator.pushAndRemoveUntil(
                            context,
                            MaterialPageRoute(
                              builder: (_) => LoginPage(data: widget.data),
                            ),
                            (_) => false,
                          ),
                        ),
                      ],
                    ),
                  ),
                  SizedBox(height: 10),
                  Center(
                    child: Text(
                      'Version 0.1.0 (1) · build 796044540',
                      style: TextStyle(fontSize: 13.5, color: kMuted),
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

class _SectionLabel extends StatelessWidget {
  _SectionLabel(this.text);
  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(top: 6, bottom: 10),
      child: Text(
        text,
        style: TextStyle(
          fontSize: 17,
          fontWeight: FontWeight.w800,
          color: kNavy,
        ),
      ),
    );
  }
}

class _CircleIcon extends StatelessWidget {
  _CircleIcon(this.icon);
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 40,
      height: 40,
      decoration: BoxDecoration(
        color: kSoftBlue,
        shape: BoxShape.circle,
      ),
      child: Icon(icon, color: kBlue, size: 21),
    );
  }
}

class _MoreTile extends StatelessWidget {
  const _MoreTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        child: Row(
          children: [
            _CircleIcon(icon),
            SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w800,
                      color: kNavy,
                    ),
                  ),
                  SizedBox(height: 2),
                  Text(
                    subtitle,
                    style: TextStyle(fontSize: 13.5, color: kMuted),
                  ),
                ],
              ),
            ),
            Icon(Icons.chevron_right_rounded, color: kMuted),
          ],
        ),
      ),
    );
  }
}

class _RadioRow extends StatelessWidget {
  const _RadioRow({
    required this.selected,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  final bool selected;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            selected
                ? Icons.radio_button_checked_rounded
                : Icons.radio_button_off_rounded,
            color: kNavy,
            size: 22,
          ),
          SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    fontSize: 15.5,
                    fontWeight: FontWeight.w600,
                    color: kText,
                  ),
                ),
                SizedBox(height: 2),
                Text(
                  subtitle,
                  style: TextStyle(
                    fontSize: 13.5,
                    color: kMuted,
                    height: 1.3,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ============================================================================
// ARCHIVE SCREEN — Screenshot 38
// ============================================================================

class ArchivePage extends StatefulWidget {
  const ArchivePage({super.key, required this.data, required this.refresh});
  final WardData data;
  final VoidCallback refresh;

  @override
  State<ArchivePage> createState() => _ArchivePageState();
}

class _ArchivePageState extends State<ArchivePage> {
  String _query = '';

  Color _outcomeColor(String outcome) {
    if (outcome == 'Died') return kRed;
    if (outcome == 'Left against advice') return kAmberText;
    return kGreen;
  }

  @override
  Widget build(BuildContext context) {
    final list = widget.data.archivedPatients.where((p) {
      if (_query.isEmpty) return true;
      return p.name.toLowerCase().contains(_query.toLowerCase()) ||
          p.mrn.contains(_query);
    }).toList();

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            PageHeader(
              title: 'Archive',
              subtitle: '${widget.data.archivedPatients.length} discharged patients',
            ),
            Padding(
              padding: EdgeInsets.fromLTRB(16, 0, 16, 14),
              child: Container(
                decoration: BoxDecoration(
                  color: kCardBg,
                  borderRadius: BorderRadius.circular(24),
                  boxShadow: kSmallShadow,
                ),
                child: TextField(
                  onChanged: (v) => setState(() => _query = v),
                  decoration: InputDecoration(
                    prefixIcon: Icon(Icons.search_rounded, color: kMuted),
                    hintText: 'Name, MRN or national ID',
                    hintStyle: TextStyle(color: kMuted, fontSize: 15),
                    border: InputBorder.none,
                    contentPadding: EdgeInsets.symmetric(vertical: 14),
                  ),
                ),
              ),
            ),
            Expanded(
              child: ListView(
                padding: EdgeInsets.fromLTRB(16, 0, 16, 20),
                children: [
                  CardBox(
                    padding: EdgeInsets.zero,
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(20),
                      child: Column(
                        children: [
                          for (int i = 0; i < list.length; i++) ...[
                            if (i > 0) Divider(height: 1, color: kLine),
                            Container(
                              decoration: BoxDecoration(
                                border: Border(
                                  left: BorderSide(
                                    color: _outcomeColor(
                                      list[i].dischargeOutcome,
                                    ),
                                    width: 4,
                                  ),
                                ),
                              ),
                              padding: EdgeInsets.fromLTRB(14, 14, 14, 14),
                              child: Row(
                                children: [
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          list[i].name,
                                          style: TextStyle(
                                            fontSize: 16.5,
                                            fontWeight: FontWeight.w800,
                                            color: kNavy,
                                          ),
                                        ),
                                        SizedBox(height: 4),
                                        Text.rich(
                                          TextSpan(
                                            children: [
                                              TextSpan(
                                                text:
                                                    '${list[i].age} ${list[i].shortSex}${list[i].mrn.isNotEmpty ? ' · MRN ${list[i].mrn}' : ''} · ${list[i].dischargeDate} · ',
                                                style: TextStyle(
                                                  fontSize: 13,
                                                  color: kMuted,
                                                ),
                                              ),
                                              TextSpan(
                                                text: list[i].dischargeOutcome,
                                                style: TextStyle(
                                                  fontSize: 13,
                                                  fontWeight: FontWeight.w700,
                                                  color: _outcomeColor(
                                                    list[i].dischargeOutcome,
                                                  ),
                                                ),
                                              ),
                                            ],
                                          ),
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                      ],
                                    ),
                                  ),
                                  SizedBox(width: 10),
                                  InkWell(
                                    onTap: () {
                                      setState(() => list[i].discharged = false);
                                      widget.refresh();
                                    },
                                    borderRadius: BorderRadius.circular(20),
                                    child: Container(
                                      padding: EdgeInsets.symmetric(
                                        horizontal: 14,
                                        vertical: 9,
                                      ),
                                      decoration: BoxDecoration(
                                        color: kSoftBlue,
                                        borderRadius: BorderRadius.circular(20),
                                      ),
                                      child: Text(
                                        'Readmit',
                                        style: TextStyle(
                                          color: kBlue,
                                          fontWeight: FontWeight.w700,
                                          fontSize: 13.5,
                                        ),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ],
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

// ============================================================================
// THEATRE SCREEN — Screenshots 9, 10, 11, 12, 39, 40
// ============================================================================

class TheatrePage extends StatefulWidget {
  const TheatrePage({super.key, required this.data});
  final WardData data;

  @override
  State<TheatrePage> createState() => _TheatrePageState();
}

class _TheatrePageState extends State<TheatrePage> {
  int _tab = 0; // 0: Today, 1: Tomorrow

  void _showBookDialog() {
    showDialog(
      context: context,
      builder: (ctx) => Dialog(
        backgroundColor: kCardBg,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(28)),
        child: Padding(
          padding: EdgeInsets.fromLTRB(22, 24, 22, 22),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Book for which patient?',
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.w500,
                  color: kText,
                ),
              ),
              SizedBox(height: 18),
              ...widget.data.activePatients.map(
                (p) => InkWell(
                  onTap: () {
                    setState(() {
                      widget.data.bookings.add({
                        'day': _tab == 0 ? 'Today' : 'Tomorrow',
                        'patient': p.name,
                        'ward': p.ward,
                        'procedure': p.diagnosis,
                      });
                    });
                    Navigator.pop(ctx);
                  },
                  child: Padding(
                    padding: EdgeInsets.symmetric(vertical: 10),
                    child: Text(
                      '${p.name} · ${p.ward}',
                      style: TextStyle(fontSize: 15.5, color: kText),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final dayLabel = _tab == 0 ? 'Today' : 'Tomorrow';
    return Scaffold(
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            PageHeader(
              title: 'Theatre',
              subtitle: dayLabel,
              trailing: Row(
                children: [
                  TextButton.icon(
                    onPressed: () {
                      final count = widget.data.bookings
                          .where((b) => b['day'] == dayLabel)
                          .length;
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(
                            count == 0
                                ? 'No operations on $dayLabel to print.'
                                : 'Prepared printable list ($count cases for $dayLabel).',
                          ),
                        ),
                      );
                    },
                    icon: Icon(
                      Icons.print_outlined,
                      color: kBlue,
                      size: 19,
                    ),
                    label: Text(
                      'Daily list',
                      style: TextStyle(
                        color: kBlue,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  SizedBox(width: 4),
                  BackSquareButton(
                    icon: Icons.add_rounded,
                    onTap: _showBookDialog,
                  ),
                ],
              ),
            ),
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 16),
              child: Row(
                children: [
                  _TheatrePill(
                    label: 'Today',
                    active: _tab == 0,
                    onTap: () => setState(() => _tab = 0),
                  ),
                  _TheatrePill(
                    label: 'Tomorrow',
                    active: _tab == 1,
                    onTap: () => setState(() => _tab = 1),
                  ),
                  _TheatrePill(
                    label: 'Pick date',
                    icon: Icons.calendar_today_outlined,
                    active: false,
                    onTap: () => showDatePicker(
                      context: context,
                      initialDate: DateTime(2026, 12, 5),
                      firstDate: DateTime(2025),
                      lastDate: DateTime(2028),
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: EdgeInsets.fromLTRB(18, 20, 18, 24),
              child: Text(
                dayLabel,
                style: TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.w800,
                  color: kNavy,
                ),
              ),
            ),
            Builder(
              builder: (_) {
                final dayBookings = widget.data.bookings
                    .where((b) => b['day'] == dayLabel)
                    .toList();
                if (dayBookings.isEmpty) {
                  return Center(
                    child: Text(
                      'Nothing booked for this day.',
                      style: TextStyle(color: kMuted, fontSize: 15),
                    ),
                  );
                }
                return Expanded(
                  child: ListView(
                    padding: EdgeInsets.symmetric(horizontal: 16),
                    children: dayBookings
                        .map(
                          (b) => CardBox(
                            child: Row(
                              children: [
                                Icon(
                                  Icons.content_cut_rounded,
                                  color: kBlue,
                                ),
                                SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        b['patient'] ?? '',
                                        style: TextStyle(
                                          fontSize: 16,
                                          fontWeight: FontWeight.w800,
                                          color: kNavy,
                                        ),
                                      ),
                                      SizedBox(height: 2),
                                      Text(
                                        b['procedure'] ?? '',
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
                          ),
                        )
                        .toList(),
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}

class _TheatrePill extends StatelessWidget {
  const _TheatrePill({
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
        margin: EdgeInsets.only(right: 10),
        padding: EdgeInsets.symmetric(horizontal: 16, vertical: 11),
        decoration: BoxDecoration(
          color: active ? kBlue : kCardBg,
          borderRadius: BorderRadius.circular(24),
          boxShadow: active ? null : kSmallShadow,
        ),
        child: Row(
          children: [
            if (icon != null) ...[
              Icon(icon, size: 16, color: active ? Colors.white : kText),
              SizedBox(width: 7),
            ],
            Text(
              label,
              style: TextStyle(
                fontSize: 14.5,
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

// ============================================================================
// INVESTIGATIONS SCREEN — Screenshots 41, 42, 43 (Single scrollable page)
// ============================================================================

class InvestigationsPage extends StatelessWidget {
  const InvestigationsPage({super.key});

  static const _labTests = [
    ('CBC', 'Values · WBC, Hb, PLT, HCT, RBC, MCV · Attachment'),
    ('Kidney function', 'Values · Urea, Creatinine, Na, K, Cl, iCa, Mg, HCO3 · Attac...'),
    ('Liver function', 'Values · ALT, AST, ALP, Total bilirubin, Direct bilirubin, Alb...'),
    ('Coagulation', 'Values · PT, INR, aPTT · Attachment'),
    ('ABG', 'Values · pH, pCO2, pO2 (room air), HCO3, BE, Lactate, SaO...'),
    ('Random blood glucose', 'Values · Glucose · Attachment'),
    ('HbA1c', 'Values · HbA1c · Attachment'),
    ('CRP', 'Values · CRP · Attachment'),
    ('Amylase', 'Values · Amylase · Attachment'),
    ('Lipase', 'Values · Lipase · Attachment'),
    ('Troponin', 'Values · Troponin · Attachment'),
    ('Blood group', 'A+ / A- / B+ / B- / AB+ / AB- / O+ / O-'),
    ('Crossmatch', '0 units ready / 1 unit ready / 2 units ready / 3 units rea...'),
    ('β-hCG', 'Positive / Negative'),
    ('Urinalysis', 'Text / report'),
    ('Culture & sensitivity', 'Text / report'),
    ('Lipid profile', 'Values · Triglycerides, Cholesterol · Attachment'),
  ];

  static const _imagingTests = [
    ('CT (head / chest / abdomen-pelvis / whole body)', 'Text / report · Attachment'),
    ('X-ray (CXR / pelvis / limb)', 'Text / report · Attachment'),
    ('FAST', 'Negative / Positive: peritoneal / Positive: chest / Positi...'),
    ('Ultrasound', 'Text / report · Attachment'),
    ('Echo', 'Text / report · Attachment'),
    ('MRI', 'Text / report · Attachment'),
  ];

  static const _regions = [
    ('CT · CT', 'head, cervical spine, chest, abdomen-pelvis, angiography, whole body'),
    ('X-ray · XR', 'chest, abdomen, abdomen (incl. pelvis), pelvis, limb, spine'),
    ('US · US', 'abdomen (incl. genitalia), chest, neck, lower limbs, pelvis, soft tissue, Doppler'),
    ('FAST · FAST', 'No regions (the type names the study)'),
    ('MRI · MRI', 'brain, spine, abdomen'),
    ('Echo · ECHO', 'No regions (the type names the study)'),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            PageHeader(title: 'Investigations', subtitle: '23 tests'),
            Expanded(
              child: ListView(
                padding: EdgeInsets.fromLTRB(16, 0, 16, 28),
                children: [
                  Text(
                    'Ranges are general adult defaults; adjust to your lab.',
                    style: TextStyle(fontSize: 14, color: kMuted),
                  ),
                  SizedBox(height: 12),
                  Container(
                    padding: EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: kSoftAmber,
                      borderRadius: BorderRadius.circular(18),
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Icon(
                          Icons.info_outline_rounded,
                          color: kAmberText,
                          size: 20,
                        ),
                        SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            "Default catalog (reviewed by the head, 20 Nov). The head taps Save to make it the department's.",
                            style: TextStyle(
                              fontSize: 13.5,
                              color: kAmberText,
                              height: 1.35,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  SizedBox(height: 16),
                  _SectionLabel('Lab'),
                  _CatalogCard(items: _labTests),
                  _SectionLabel('Imaging'),
                  _CatalogCard(items: _imagingTests),
                  _SectionLabel('Imaging types and regions'),
                  _CatalogCard(items: _regions),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _CatalogCard extends StatelessWidget {
  const _CatalogCard({required this.items});
  final List<(String, String)> items;

  @override
  Widget build(BuildContext context) {
    return CardBox(
      padding: EdgeInsets.zero,
      child: Column(
        children: [
          for (int i = 0; i < items.length; i++) ...[
            if (i > 0) Divider(height: 1, color: kLine),
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 16, vertical: 14),
              child: SizedBox(
                width: double.infinity,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      items[i].$1,
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w800,
                        color: kNavy,
                      ),
                    ),
                    SizedBox(height: 4),
                    Text(
                      items[i].$2,
                      style: TextStyle(
                        fontSize: 13.5,
                        color: kMuted,
                        height: 1.3,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

// ============================================================================
// CODE LOOKUP SCREEN — Screenshots 44 & 45
// ============================================================================

class CodePage extends StatefulWidget {
  const CodePage({super.key});

  @override
  State<CodePage> createState() => _CodePageState();
}

class _CodePageState extends State<CodePage> {
  int _tab = 0; // 0: Diagnosis ICD-10, 1: Procedure PCS
  String _query = '';

  static const _icd = [
    ('K35.8', 'Acute appendicitis', false, false),
    ('K35.2', 'Acute appendicitis with generalized peritonitis', false, false),
    ('K65.0', 'Acute peritonitis / intra-abdominal abscess', false, false),
    ('K56.5', 'Adhesive intestinal obstruction', false, false),
    ('K91.8', 'Anastomotic leak', true, true),
    ('S36.5', 'Colon injury', false, false),
    ('K80.2', 'Gallstones (symptomatic, no cholecystitis)', false, false),
    ('K80.0', 'Gallstones with acute cholecystitis', false, false),
  ];

  static const _pcs = [
    ('0W3G0ZZ', 'Damage control laparotomy / haemorrhage control', false, true),
    ('0J9B0ZZ', 'Drainage of perianal / ischiorectal abscess', false, true),
    ('0D1N0Z4', 'End colostomy (sigmoid)', false, false),
    ('0WJG0ZZ', 'Exploratory laparotomy', false, false),
    ('0FQ00ZZ', 'Hepatorrhaphy (liver repair)', false, false),
    ('0DTJ4ZZ', 'Laparoscopic appendectomy', false, false),
    ('0FT44ZZ', 'Laparoscopic cholecystectomy', false, false),
    ('0W9B30Z', 'Left chest tube insertion', false, false),
  ];

  @override
  Widget build(BuildContext context) {
    final list = (_tab == 0 ? _icd : _pcs).where((e) {
      if (_query.isEmpty) return true;
      final q = _query.toLowerCase();
      return e.$1.toLowerCase().contains(q) || e.$2.toLowerCase().contains(q);
    }).toList();

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            PageHeader(
              title: 'Code lookup',
              subtitle: _tab == 0 ? 'WHO ICD-10 (2019)' : 'ICD-10-PCS (FY2022)',
            ),
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 16),
              child: Column(
                children: [
                  Container(
                    decoration: BoxDecoration(
                      color: kCardBg,
                      borderRadius: BorderRadius.circular(24),
                      boxShadow: kSmallShadow,
                    ),
                    child: TextField(
                      onChanged: (v) => setState(() => _query = v),
                      decoration: InputDecoration(
                        prefixIcon:
                            Icon(Icons.search_rounded, color: kMuted),
                        hintText: _tab == 0
                            ? 'Diagnosis, synonym or code'
                            : 'Procedure, synonym or code',
                        hintStyle: TextStyle(color: kMuted, fontSize: 15),
                        border: InputBorder.none,
                        contentPadding: EdgeInsets.symmetric(vertical: 14),
                      ),
                    ),
                  ),
                  SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: _SegBtn(
                          label: 'Diagnosis · ICD-10',
                          active: _tab == 0,
                          onTap: () => setState(() => _tab = 0),
                        ),
                      ),
                      SizedBox(width: 8),
                      Expanded(
                        child: _SegBtn(
                          label: 'Procedure · PCS',
                          active: _tab == 1,
                          onTap: () => setState(() => _tab = 1),
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: 18),
                  Row(
                    children: [
                      Text(
                        'Common picks',
                        style: TextStyle(
                          fontSize: 16.5,
                          fontWeight: FontWeight.w800,
                          color: kNavy,
                        ),
                      ),
                      Spacer(),
                      Text(
                        'Most used',
                        style: TextStyle(
                          fontSize: 14.5,
                          color: kBlue,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: 10),
                ],
              ),
            ),
            Expanded(
              child: ListView(
                padding: EdgeInsets.fromLTRB(16, 0, 16, 20),
                children: [
                  CardBox(
                    padding: EdgeInsets.zero,
                    child: Column(
                      children: [
                        for (int i = 0; i < list.length; i++) ...[
                          if (i > 0) Divider(height: 1, color: kLine),
                          Padding(
                            padding: EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 14,
                            ),
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                SizedBox(
                                  width: 82,
                                  child: Text(
                                    list[i].$1,
                                    style: TextStyle(
                                      fontSize: 14,
                                      fontWeight: FontWeight.w800,
                                      color: kBlue,
                                    ),
                                  ),
                                ),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        list[i].$2,
                                        style: TextStyle(
                                          fontSize: 15,
                                          color: kText,
                                          height: 1.3,
                                        ),
                                      ),
                                      if (list[i].$3 || list[i].$4) ...[
                                        SizedBox(height: 8),
                                        Wrap(
                                          spacing: 8,
                                          runSpacing: 6,
                                          children: [
                                            if (list[i].$3)
                                              PillBadge(
                                                label: 'Complication',
                                                icon: Icons
                                                    .warning_amber_rounded,
                                                bg: kSoftRed,
                                                fg: kRed,
                                              ),
                                            if (list[i].$4)
                                              PillBadge(
                                                label: 'Coder review',
                                                icon: Icons.flag_outlined,
                                                bg: kSoftAmber,
                                                fg: kAmberText,
                                              ),
                                          ],
                                        ),
                                      ],
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ],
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

class _SegBtn extends StatelessWidget {
  const _SegBtn({
    required this.label,
    required this.active,
    required this.onTap,
  });

  final String label;
  final bool active;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: 48,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: active ? kBlue : kInputFill,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: active ? kBlue : kLine,
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 14,
            fontWeight: active ? FontWeight.w700 : FontWeight.w500,
            color: active ? Colors.white : kText,
          ),
        ),
      ),
    );
  }
}

// ============================================================================
// MY LOGBOOK SCREEN — Screenshots 46 & 47
// ============================================================================

class LogbookPage extends StatefulWidget {
  const LogbookPage({super.key});

  @override
  State<LogbookPage> createState() => _LogbookPageState();
}

class _LogbookPageState extends State<LogbookPage> {
  String _selected = 'All dates';

  @override
  Widget build(BuildContext context) {
    final filters = [
      'All dates',
      'Lead surgeon',
      'Supervised',
      'Supervisor',
      'Assistant',
      'Observer',
    ];
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            PageHeader(
              title: 'My logbook',
              subtitle: '0 procedures · 0 operations',
              trailing: BackSquareButton(
                icon: Icons.download_rounded,
                onTap: () {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Logbook export (0 procedures) ready.'),
                    ),
                  );
                },
              ),
            ),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              padding: EdgeInsets.symmetric(horizontal: 16),
              child: Row(
                children: filters.map((f) {
                  final active = _selected == f;
                  return GestureDetector(
                    onTap: () => setState(() => _selected = f),
                    child: Container(
                      margin: EdgeInsets.only(right: 8),
                      padding: EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 10,
                      ),
                      decoration: BoxDecoration(
                        color: active ? kBlue : kCardBg,
                        borderRadius: BorderRadius.circular(22),
                        boxShadow: active ? null : kSmallShadow,
                      ),
                      child: Row(
                        children: [
                          Text(
                            f,
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight:
                                  active ? FontWeight.w700 : FontWeight.w500,
                              color: active ? Colors.white : kText,
                            ),
                          ),
                          if (f == 'All dates') ...[
                            SizedBox(width: 4),
                            Icon(
                              Icons.keyboard_arrow_down_rounded,
                              size: 18,
                              color: active ? Colors.white : kText,
                            ),
                          ],
                        ],
                      ),
                    ),
                  );
                }).toList(),
              ),
            ),
            SizedBox(height: 18),
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 16),
              child: CardBox(
                padding: EdgeInsets.symmetric(
                  vertical: 30,
                  horizontal: 22,
                ),
                child: Column(
                  children: [
                    Container(
                      width: 52,
                      height: 52,
                      decoration: BoxDecoration(
                        color: kSoftBlue,
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        Icons.menu_book_outlined,
                        color: kBlue,
                        size: 26,
                      ),
                    ),
                    SizedBox(height: 14),
                    Text(
                      'No operations yet',
                      style: TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.w800,
                        color: kNavy,
                      ),
                    ),
                    SizedBox(height: 6),
                    Text(
                      'Operations where you are on the team appear here, one line per procedure.',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 14,
                        color: kMuted,
                        height: 1.35,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ============================================================================
// TEAM SCREEN — Screenshot 48
// ============================================================================

class TeamPage extends StatelessWidget {
  const TeamPage({super.key, required this.data});
  final WardData data;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            PageHeader(
              title: 'Team',
              subtitle: 'Who has access, and until when',
            ),
            Expanded(
              child: ListView(
                padding: EdgeInsets.fromLTRB(16, 4, 16, 24),
                children: [
                  CardBox(
                    padding: EdgeInsets.zero,
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(20),
                      child: Column(
                        children: [
                          for (int i = 0; i < data.team.length; i++) ...[
                            if (i > 0) Divider(height: 1, color: kLine),
                            Container(
                              decoration: BoxDecoration(
                                border: Border(
                                  left: BorderSide(
                                    color: data.team[i].isUnitHead
                                        ? kBlue
                                        : kGreen,
                                    width: 4,
                                  ),
                                ),
                              ),
                              padding: EdgeInsets.fromLTRB(14, 14, 14, 14),
                              child: Row(
                                children: [
                                  Container(
                                    width: 38,
                                    height: 38,
                                    decoration: BoxDecoration(
                                      color: kSoftBlue,
                                      shape: BoxShape.circle,
                                    ),
                                    alignment: Alignment.center,
                                    child: Text(
                                      data.team[i].initials,
                                      style: TextStyle(
                                        color: kNavy,
                                        fontSize: 13.5,
                                        fontWeight: FontWeight.w800,
                                      ),
                                    ),
                                  ),
                                  SizedBox(width: 12),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          data.team[i].name,
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: TextStyle(
                                            fontSize: 15.5,
                                            fontWeight: FontWeight.w800,
                                            color: kNavy,
                                          ),
                                        ),
                                        SizedBox(height: 2),
                                        Text(
                                          '${data.team[i].role} · ${data.team[i].unit}${data.team[i].isYou ? ' · you' : ''}',
                                          style: TextStyle(
                                            fontSize: 13.5,
                                            color: kMuted,
                                          ),
                                        ),
                                        if (data.team[i].subNote.isNotEmpty) ...[
                                          SizedBox(height: 2),
                                          Text(
                                            data.team[i].subNote,
                                            style: TextStyle(
                                              fontSize: 13,
                                              color: kText,
                                            ),
                                          ),
                                        ],
                                      ],
                                    ),
                                  ),
                                  if (data.team[i].isUnitHead) ...[
                                    SizedBox(width: 8),
                                    PillBadge(label: 'Unit head'),
                                  ],
                                ],
                              ),
                            ),
                          ],
                        ],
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

// ============================================================================
// NOTIFICATIONS SCREEN — Screenshot 49
// ============================================================================

class NotificationsPage extends StatefulWidget {
  const NotificationsPage({super.key, required this.data});
  final WardData data;

  @override
  State<NotificationsPage> createState() => _NotificationsPageState();
}

class _NotificationsPageState extends State<NotificationsPage> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            PageHeader(
              title: 'Notifications',
              subtitle: 'On this device',
            ),
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 16),
              child: Column(
                children: [
                  CardBox(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          widget.data.notifications
                              ? 'On for this device'
                              : 'Off for this device',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w800,
                            color: kNavy,
                          ),
                        ),
                        SizedBox(height: 8),
                        Text(
                          'Get a notification on this device when a colleague adds an important alert. The browser will ask for your permission.',
                          style: TextStyle(
                            fontSize: 14.5,
                            color: kText,
                            height: 1.4,
                          ),
                        ),
                        SizedBox(height: 18),
                        PrimaryGradientButton(
                          label: widget.data.notifications
                              ? 'Turn off notifications'
                              : 'Turn on notifications',
                          icon: Icons.notifications_none_rounded,
                          onPressed: () => setState(
                            () => widget.data.notifications =
                                !widget.data.notifications,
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
                          'What a notification says',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w800,
                            color: kNavy,
                          ),
                        ),
                        SizedBox(height: 8),
                        Text(
                          'Only "Important alert" and "Open the ward app to see it.". Notifications pass through Google, so they never carry a patient name, ID, diagnosis or any clinical detail. Open the app to see the alert.',
                          style: TextStyle(
                            fontSize: 14,
                            color: kMuted,
                            height: 1.4,
                          ),
                        ),
                      ],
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

// ============================================================================
// ABOUT SCREEN — Screenshots 51 & 52 (Single scrollable page)
// ============================================================================

class AboutPage extends StatelessWidget {
  const AboutPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            PageHeader(
              title: 'About',
              subtitle: 'Version, sources and licences',
            ),
            Expanded(
              child: ListView(
                padding: EdgeInsets.fromLTRB(16, 4, 16, 28),
                children: [
                  CardBox(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'General Surgery Ward',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w800,
                            color: kNavy,
                          ),
                        ),
                        SizedBox(height: 8),
                        Text(
                          'Version 0.1.0 (1) · build 796044540',
                          style: TextStyle(fontSize: 14.5, color: kText),
                        ),
                      ],
                    ),
                  ),
                  CardBox(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Drug dictionary: RxNorm',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w800,
                            color: kNavy,
                          ),
                        ),
                        SizedBox(height: 10),
                        Text(
                          'RxNorm Current Prescribable Content, release 2 Nov 2026, U.S. National Library of Medicine. Public domain.',
                          style: TextStyle(
                            fontSize: 14.5,
                            color: kText,
                            height: 1.45,
                          ),
                        ),
                        SizedBox(height: 12),
                        Text(
                          'This product uses publicly available data from the U.S. National Library of Medicine (NLM), National Institutes of Health, Department of Health and Human Services; NLM is not responsible for the product and does not endorse or recommend this or any other product.',
                          style: TextStyle(
                            fontSize: 14.5,
                            color: kText,
                            height: 1.45,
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
                          'Drug dictionary: WHO Essential Medicines',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w800,
                            color: kNavy,
                          ),
                        ),
                        SizedBox(height: 10),
                        Text(
                          'WHO electronic Essential Medicines List (eEML), World Health Organization, 2020. https://list.essentialmeds.org/ (beta version 1.0). Licence: CC BY 3.0 IGO.',
                          style: TextStyle(
                            fontSize: 14.5,
                            color: kText,
                            height: 1.45,
                          ),
                        ),
                        SizedBox(height: 12),
                        Text(
                          'Based on: The selection and use of essential medicines, 2025: WHO Model List of Essential Medicines, 24th list. Geneva: World Health Organization; 2025. Licence: CC BY-NC-SA 3.0 IGO.',
                          style: TextStyle(
                            fontSize: 14.5,
                            color: kText,
                            height: 1.45,
                          ),
                        ),
                        SizedBox(height: 12),
                        Text(
                          'This is an adaptation of an original work by World Health Organization (WHO). Views and opinions expressed in the adaptation are the sole responsibility of the author or authors of the adaptation and are not endorsed by World Health Organization (WHO).',
                          style: TextStyle(
                            fontSize: 14.5,
                            color: kText,
                            height: 1.45,
                          ),
                        ),
                        SizedBox(height: 12),
                        Text(
                          'Medicine names only. The app gives no dosing advice.',
                          style: TextStyle(
                            fontSize: 14.5,
                            color: kText,
                            height: 1.45,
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
                          'Codes',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w800,
                            color: kNavy,
                          ),
                        ),
                        SizedBox(height: 8),
                        Text(
                          'ICD-10 (WHO, 2019) diagnosis codes and ICD-10-PCS (CMS, FY2022) procedure codes, a department subset.',
                          style: TextStyle(
                            fontSize: 14.5,
                            color: kText,
                            height: 1.45,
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
                          'Fonts and icons',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w800,
                            color: kNavy,
                          ),
                        ),
                        SizedBox(height: 8),
                        Text(
                          'Ward Sans (a subset of Raleway) and Noto Sans Arabic: SIL Open Font License 1.1.\n\nTabler Icons: MIT License.',
                          style: TextStyle(
                            fontSize: 14.5,
                            color: kText,
                            height: 1.45,
                          ),
                        ),
                      ],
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
