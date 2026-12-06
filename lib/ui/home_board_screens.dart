import 'package:flutter/material.dart';

import '../data/ward_data.dart';
import 'admission_screen.dart';
import 'handover_screen.dart';
import 'more_screens.dart';
import 'patient_round_screens.dart';
import 'ward_theme.dart';

class Shell extends StatefulWidget {
  const Shell({super.key, required this.data, this.initialIndex = 0});
  final WardData data;
  final int initialIndex;

  @override
  State<Shell> createState() => _ShellState();
}

class _ShellState extends State<Shell> {
  late int _index;
  int _boardInitialUnit = 0;

  @override
  void initState() {
    super.initState();
    _index = widget.initialIndex;
  }

  void _refresh() => setState(() {});

  void _openBoardWithUnit(int unitTab) {
    setState(() {
      _boardInitialUnit = unitTab;
      _index = 1;
    });
  }

  void _openAdmit() async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => AdmissionPage(data: widget.data, onSaved: _refresh),
      ),
    );
    _refresh();
  }

  void _openRound() async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => RoundPage(data: widget.data, refresh: _refresh),
      ),
    );
    _refresh();
  }

  void _openMore() async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => MorePage(data: widget.data, refresh: _refresh),
      ),
    );
    _refresh();
  }

  @override
  Widget build(BuildContext context) {
    final body = _index == 0
        ? HomePage(
            data: widget.data,
            refresh: _refresh,
            onOpenBoard: _openBoardWithUnit,
            onOpenRound: _openRound,
            onOpenAdmit: _openAdmit,
          )
        : WardPage(
            key: ValueKey('board_$_boardInitialUnit'),
            data: widget.data,
            refresh: _refresh,
            initialUnitTab: _boardInitialUnit,
          );

    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Scaffold(
      extendBody: true,
      body: SafeArea(bottom: false, child: body),
      bottomNavigationBar: SafeArea(
        child: Container(
          margin: EdgeInsets.fromLTRB(16, 0, 16, 12),
          padding: EdgeInsets.symmetric(horizontal: 10, vertical: 8),
          decoration: BoxDecoration(
            color: isDark ? const Color(0xFF142033) : Colors.white,
            borderRadius: BorderRadius.circular(28),
            border: isDark
                ? Border.all(color: const Color(0xFF1F3452), width: 1)
                : null,
            boxShadow: [
              BoxShadow(
                color: isDark
                    ? const Color(0xFF020814).withValues(alpha: 0.45)
                    : const Color(0xFF061B4E).withValues(alpha: 0.10),
                blurRadius: 14,
                offset: const Offset(0, 5),
              ),
            ],
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _NavItem(
                icon: Icons.local_hospital_outlined,
                label: 'Home',
                active: _index == 0,
                onTap: () => setState(() => _index = 0),
              ),
              _NavItem(
                icon: Icons.grid_view_rounded,
                label: 'Board',
                active: _index == 1,
                onTap: () => setState(() => _index = 1),
              ),
              // Center elevated Admit button
              GestureDetector(
                onTap: _openAdmit,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 56,
                      height: 36,
                      decoration: BoxDecoration(
                        gradient: kAdmitGradient,
                        borderRadius: BorderRadius.circular(14),
                        boxShadow: [
                          BoxShadow(
                            color: kTeal.withValues(alpha: 0.28),
                            blurRadius: 10,
                            offset: const Offset(0, 4),
                          ),
                        ],
                      ),
                      child: Icon(
                        Icons.add_rounded,
                        color: Colors.white,
                        size: 26,
                      ),
                    ),
                    SizedBox(height: 4),
                    Text(
                      'Admit',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: kNavy,
                      ),
                    ),
                  ],
                ),
              ),
              _NavItem(
                icon: Icons.medical_services_outlined,
                label: 'Round',
                active: false,
                onTap: _openRound,
              ),
              _NavItem(
                icon: Icons.more_horiz_rounded,
                label: 'More',
                active: false,
                onTap: _openMore,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _NavItem extends StatelessWidget {
  const _NavItem({
    required this.icon,
    required this.label,
    required this.active,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final bool active;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: SizedBox(
        width: 60,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 44,
              height: 32,
              decoration: BoxDecoration(
                color: active ? kSoftBlue : Colors.transparent,
                borderRadius: BorderRadius.circular(14),
              ),
              child: Icon(
                icon,
                color: active ? kBlue : kMuted,
                size: 22,
              ),
            ),
            SizedBox(height: 4),
            Text(
              label,
              style: TextStyle(
                fontSize: 12,
                fontWeight: active ? FontWeight.w700 : FontWeight.w500,
                color: active ? kBlue : kMuted,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class HomePage extends StatefulWidget {
  const HomePage({
    super.key,
    required this.data,
    required this.refresh,
    required this.onOpenBoard,
    required this.onOpenRound,
    required this.onOpenAdmit,
  });

  final WardData data;
  final VoidCallback refresh;
  final ValueChanged<int> onOpenBoard;
  final VoidCallback onOpenRound;
  final VoidCallback onOpenAdmit;

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  int _todoTab = 2; // Default to 'My unit' when actionable unit items exist

  void _showAddTaskSheet() {
    final ctrl = TextEditingController();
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
              'Add task',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w800,
                color: kNavy,
              ),
            ),
            SizedBox(height: 12),
            AppInputField(
              controller: ctrl,
              hint: 'e.g. Check repeat CBC at 06:00',
            ),
            SizedBox(height: 16),
            PrimaryGradientButton(
              label: 'Save task',
              icon: Icons.check_rounded,
              onPressed: () {
                final t = ctrl.text.trim();
                if (t.isEmpty) return;
                setState(() {
                  widget.data.tasks.insert(0, t);
                  _todoTab = 0;
                });
                widget.refresh();
                Navigator.pop(ctx);
              },
            ),
          ],
        ),
      ),
    );
  }

  void _showLast48Hours() {
    showModalBottomSheet(
      context: context,
      backgroundColor: kCardBg,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (_) => Padding(
        padding: EdgeInsets.fromLTRB(22, 22, 22, 36),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Last 48 hours',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w800,
                color: kNavy,
              ),
            ),
            SizedBox(height: 14),
            Text(
              'Nothing new on the ward in the last 48 hours.',
              style: TextStyle(fontSize: 15, color: kMuted),
            ),
          ],
        ),
      ),
    );
  }

  void _showSearchDialog() {
    String q = '';
    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDlg) {
          final matches = q.trim().isEmpty
              ? <Patient>[]
              : widget.data.activePatients.where((p) {
                  final lq = q.toLowerCase();
                  return p.name.toLowerCase().contains(lq) ||
                      p.diagnosis.toLowerCase().contains(lq) ||
                      p.icdCode.toLowerCase().contains(lq) ||
                      p.nationalId.contains(lq);
                }).toList();
          return Dialog(
            backgroundColor: kCardBg,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(24),
            ),
            insetPadding: EdgeInsets.symmetric(horizontal: 20),
            child: Padding(
              padding: EdgeInsets.all(16),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  TextField(
                    autofocus: true,
                    onChanged: (v) => setDlg(() => q = v),
                    decoration: InputDecoration(
                      prefixIcon: Icon(Icons.search_rounded, color: kMuted),
                      hintText: 'Search patients, ICD-10 codes...',
                      hintStyle: TextStyle(color: kMuted, fontSize: 15),
                      filled: true,
                      fillColor: Colors.white,
                      contentPadding: EdgeInsets.symmetric(vertical: 14),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(16),
                        borderSide: BorderSide(
                          color: kInputBorder,
                          width: 1.4,
                        ),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(16),
                        borderSide: BorderSide(color: kBlue, width: 1.6),
                      ),
                    ),
                  ),
                  SizedBox(height: 12),
                  if (q.trim().isEmpty)
                    Padding(
                      padding: EdgeInsets.symmetric(horizontal: 4, vertical: 6),
                      child: Text(
                        'Type a name, a national ID, an MRN or a code.',
                        style: TextStyle(fontSize: 14.5, color: kMuted),
                      ),
                    )
                  else if (matches.isEmpty)
                    Padding(
                      padding: EdgeInsets.symmetric(horizontal: 4, vertical: 6),
                      child: Text(
                        'No matching active patients found.',
                        style: TextStyle(fontSize: 14.5, color: kMuted),
                      ),
                    )
                  else
                    ...matches.map(
                      (p) => ListTile(
                        contentPadding: EdgeInsets.symmetric(horizontal: 6),
                        title: Text(
                          p.name,
                          style: TextStyle(
                            fontWeight: FontWeight.w700,
                            color: kNavy,
                          ),
                        ),
                        subtitle: Text(
                          '${p.icdCode} · ${p.diagnosis}',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        trailing: Icon(Icons.chevron_right_rounded),
                        onTap: () {
                          Navigator.pop(ctx);
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => PatientPage(
                                patient: p,
                                data: widget.data,
                                refresh: widget.refresh,
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final active = widget.data.activePatients;
    final deptACount = active.where((p) => p.unit == 'Department (A)').length;
    final deptBCount = active.where((p) => p.unit == 'Department (B)').length;
    final seenCount = active.where((p) => p.seenToday).length;
    final total = active.length;

    return ListView(
      padding: EdgeInsets.fromLTRB(16, 10, 16, 110),
      children: [
        // Top header bar
        Row(
          children: [
            Container(
              width: 34,
              height: 34,
              padding: EdgeInsets.all(5),
              decoration: BoxDecoration(
                color: kCardBg,
                borderRadius: BorderRadius.circular(10),
                boxShadow: kSmallShadow,
              ),
              child: const WardMark(width: 24, height: 24),
            ),
            SizedBox(width: 10),
            Expanded(
              child: Text(
                'General Surgery',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w800,
                  color: kNavy,
                ),
              ),
            ),
            BackSquareButton(
              icon: Icons.search_rounded,
              onTap: _showSearchDialog,
            ),
            SizedBox(width: 10),
            BackSquareButton(
              icon: Icons.notifications_none_rounded,
              onTap: _showLast48Hours,
            ),
          ],
        ),
        SizedBox(height: 14),

        // Dark Navy Hero Card
        Container(
          padding: EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: const Color(0xFF061B4E),
            borderRadius: BorderRadius.circular(24),
            boxShadow: [
              BoxShadow(
                color: const Color(0xFF020814).withValues(alpha: 0.32),
                blurRadius: 12,
                offset: const Offset(0, 5),
              ),
            ],
          ),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Good evening · Sat 5 Dec',
                      style: TextStyle(
                        color: Colors.white.withValues(alpha: 0.72),
                        fontSize: 13.5,
                      ),
                    ),
                    SizedBox(height: 6),
                    Text(
                      widget.data.staff,
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 25,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    SizedBox(height: 6),
                    Text(
                      '${widget.data.role} · ${widget.data.unit} · ${widget.data.shift}',
                      style: TextStyle(
                        color: Colors.white.withValues(alpha: 0.72),
                        fontSize: 13,
                      ),
                    ),
                    SizedBox(height: 12),
                    InkWell(
                      onTap: () => Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => HandoverPage(data: widget.data),
                        ),
                      ),
                      borderRadius: BorderRadius.circular(18),
                      child: Container(
                        padding: EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.14),
                          borderRadius: BorderRadius.circular(18),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              Icons.assignment_turned_in_outlined,
                              color: Colors.white,
                              size: 15,
                            ),
                            SizedBox(width: 6),
                            Text(
                              'Shift handover (SBAR)',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 12.5,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              Stack(
                clipBehavior: Clip.none,
                children: [
                  Container(
                    width: 60,
                    height: 60,
                    decoration: BoxDecoration(
                      color: const Color(0xFFD9EDF6),
                      shape: BoxShape.circle,
                      border: Border.all(color: Colors.white, width: 2.5),
                    ),
                    alignment: Alignment.center,
                    child: Text(
                      'AA',
                      style: TextStyle(
                        color: const Color(0xFF061B4E),
                        fontSize: 19,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                  Positioned(
                    right: -2,
                    bottom: -2,
                    child: Container(
                      width: 24,
                      height: 24,
                      decoration: BoxDecoration(
                        color: kBlue,
                        shape: BoxShape.circle,
                        border: Border.all(color: Colors.white, width: 2),
                      ),
                      child: Icon(
                        Icons.camera_alt_outlined,
                        color: Colors.white,
                        size: 13,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        SizedBox(height: 14),

        // 1. Quick Shift Actions (4 compact 1-tap tiles)
        Row(
          children: [
            _QuickShiftTile(
              icon: Icons.medical_services_outlined,
              label: 'Round',
              badge: '${total - seenCount}',
              onTap: widget.onOpenRound,
            ),
            SizedBox(width: 8),
            _QuickShiftTile(
              icon: Icons.person_add_alt_1_outlined,
              label: 'Admit',
              onTap: widget.onOpenAdmit,
            ),
            SizedBox(width: 8),
            _QuickShiftTile(
              icon: Icons.science_outlined,
              label: 'Results',
              badge: widget.data.results
                      .where((r) => r['status'] == 'Pending')
                      .isNotEmpty
                  ? '${widget.data.results.where((r) => r['status'] == 'Pending').length}'
                  : null,
              badgeColor: kRed,
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => ResultsPage(data: widget.data),
                ),
              ).then((_) => setState(() {})),
            ),
            SizedBox(width: 8),
            _QuickShiftTile(
              icon: Icons.content_cut_rounded,
              label: 'Theatre',
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => TheatrePage(data: widget.data),
                ),
              ).then((_) => setState(() {})),
            ),
          ],
        ),
        SizedBox(height: 12),

        // 2. Priority Action Strip (overdue results / unseen round)
        if (widget.data.results.any((r) => r['status'] == 'Pending') ||
            seenCount < total)
          CardBox(
            color: kSoftAmber,
            border: Border.all(color: kAmber.withValues(alpha: 0.35)),
            padding: EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            child: Row(
              children: [
                Container(
                  width: 36,
                  height: 36,
                  decoration: BoxDecoration(
                    color: kSoftRed,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(
                    Icons.priority_high_rounded,
                    color: kRed,
                    size: 20,
                  ),
                ),
                SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Needs attention now',
                        style: TextStyle(
                          fontSize: 14.5,
                          fontWeight: FontWeight.w800,
                          color: kNavy,
                        ),
                      ),
                      SizedBox(height: 2),
                      Text(
                        '${widget.data.results.where((r) => r['status'] == 'Pending').length} overdue result (>6h) · ${total - seenCount} patients unseen',
                        style: TextStyle(
                          fontSize: 12.5,
                          color: kAmberText,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
                InkWell(
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => ResultsPage(data: widget.data),
                    ),
                  ).then((_) => setState(() {})),
                  borderRadius: BorderRadius.circular(16),
                  child: Container(
                    padding: EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 7,
                    ),
                    decoration: BoxDecoration(
                      color: kCardBg,
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Text(
                      'Review',
                      style: TextStyle(
                        color: kBlue,
                        fontWeight: FontWeight.w700,
                        fontSize: 13,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),

        // 3. Compact Census + 3-Column KPI Grid
        CardBox(
          padding: EdgeInsets.fromLTRB(16, 14, 16, 14),
          radius: 22,
          child: Column(
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Text(
                    '$total',
                    style: TextStyle(
                      fontSize: 28,
                      fontWeight: FontWeight.w800,
                      color: kNavy,
                      height: 1,
                    ),
                  ),
                  SizedBox(width: 8),
                  Text(
                    'patients now',
                    style: TextStyle(fontSize: 14.5, color: kMuted),
                  ),
                  const Spacer(),
                  PillBadge(
                    label: '+0 today',
                    bg: kSoftGreen,
                    fg: kGreen,
                    padding: EdgeInsets.symmetric(horizontal: 9, vertical: 4),
                  ),
                  SizedBox(width: 6),
                  PillBadge(
                    label: '-0 today',
                    bg: kInputFill,
                    fg: kMuted,
                    padding: EdgeInsets.symmetric(horizontal: 9, vertical: 4),
                  ),
                ],
              ),
              SizedBox(height: 10),
              ClipRRect(
                borderRadius: BorderRadius.circular(4),
                child: const LinearProgressIndicator(
                  value: 1,
                  minHeight: 5,
                  color: Color(0xFF0091D5),
                  backgroundColor: Color(0xFFD5E6F2),
                ),
              ),
              SizedBox(height: 10),
              Row(
                children: [
                  _DotLegend(
                    color: kNavy,
                    label: 'Dept (A)',
                    count: '$deptACount',
                  ),
                  SizedBox(width: 14),
                  _DotLegend(
                    color: const Color(0xFF0091D5),
                    label: 'Dept (B)',
                    count: '$deptBCount',
                  ),
                ],
              ),
              SizedBox(height: 12),
              Row(
                children: [
                  _KpiMiniCard(
                    label: 'Operations',
                    count: '${widget.data.bookings.length}',
                    sub: '0 done',
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => TheatrePage(data: widget.data),
                      ),
                    ).then((_) => setState(() {})),
                  ),
                  SizedBox(width: 8),
                  _KpiMiniCard(
                    label: 'Open tasks',
                    count: '${widget.data.tasks.length}',
                    sub: 'My list',
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => TasksPage(
                          data: widget.data,
                          refresh: widget.refresh,
                        ),
                      ),
                    ).then((_) => setState(() {})),
                  ),
                  SizedBox(width: 8),
                  _KpiMiniCard(
                    label: 'Results',
                    count:
                        '${widget.data.results.where((r) => r['status'] == 'Pending').length}',
                    sub: widget.data.results
                            .any((r) => r['status'] == 'Pending')
                        ? '1 over 6 h'
                        : 'All clear',
                    alert: widget.data.results
                        .any((r) => r['status'] == 'Pending'),
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => ResultsPage(data: widget.data),
                      ),
                    ).then((_) => setState(() {})),
                  ),
                ],
              ),
            ],
          ),
        ),

        // 4. My Unit Patients — Direct 1-tap access
        Row(
          children: [
            Text(
              'My unit patients',
              style: TextStyle(
                fontSize: 17.5,
                fontWeight: FontWeight.w800,
                color: kNavy,
              ),
            ),
            const Spacer(),
            TextButton(
              onPressed: () => widget.onOpenBoard(0),
              child: Text(
                'View board',
                style: TextStyle(
                  color: kBlue,
                  fontWeight: FontWeight.w700,
                  fontSize: 14,
                ),
              ),
            ),
          ],
        ),
        CardBox(
          padding: EdgeInsets.zero,
          child: Column(
            children: [
              for (int i = 0; i < active.length; i++) ...[
                if (i > 0) Divider(height: 1, color: kLine),
                InkWell(
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => PatientPage(
                        patient: active[i],
                        data: widget.data,
                        refresh: widget.refresh,
                      ),
                    ),
                  ).then((_) => setState(() {})),
                  child: Padding(
                    padding: EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 12,
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Text(
                                    active[i].name,
                                    style: TextStyle(
                                      fontSize: 15.5,
                                      fontWeight: FontWeight.w800,
                                      color: kNavy,
                                    ),
                                  ),
                                  SizedBox(width: 6),
                                  Text(
                                    '${active[i].age} ${active[i].shortSex} · Day ${active[i].dayCount}',
                                    style: TextStyle(
                                      fontSize: 12.5,
                                      color: kMuted,
                                    ),
                                  ),
                                ],
                              ),
                              SizedBox(height: 3),
                              Text(
                                '${active[i].icdCode} · ${active[i].diagnosis}',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontSize: 13,
                                  color: kMuted,
                                ),
                              ),
                            ],
                          ),
                        ),
                        SizedBox(width: 8),
                        InkWell(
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
                          borderRadius: BorderRadius.circular(18),
                          child: Container(
                            padding: EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 7,
                            ),
                            decoration: BoxDecoration(
                              color: active[i].seenToday
                                  ? kSoftGreen
                                  : kSoftBlue,
                              borderRadius: BorderRadius.circular(18),
                            ),
                            child: Text(
                              active[i].seenToday ? 'Seen' : 'Round',
                              style: TextStyle(
                                color: active[i].seenToday ? kGreen : kBlue,
                                fontWeight: FontWeight.w700,
                                fontSize: 13,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),

        // Ward round progress card
        CardBox(
          padding: EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          radius: 20,
          child: Row(
            children: [
              Icon(Icons.medical_services_outlined, color: kBlue, size: 22),
              SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Ward round · $seenCount of $total seen',
                      style: TextStyle(
                        fontSize: 15.5,
                        fontWeight: FontWeight.w600,
                        color: kNavy,
                      ),
                    ),
                    SizedBox(height: 8),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(4),
                      child: LinearProgressIndicator(
                        value: total == 0 ? 0 : seenCount / total,
                        minHeight: 4,
                        color: kBlue,
                        backgroundColor: const Color(0xFFDDECF5),
                      ),
                    ),
                  ],
                ),
              ),
              SizedBox(width: 14),
              InkWell(
                onTap: widget.onOpenRound,
                borderRadius: BorderRadius.circular(20),
                child: Container(
                  padding: EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 9,
                  ),
                  decoration: BoxDecoration(
                    color: kSoftBlue,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    'Continue',
                    style: TextStyle(
                      color: kBlue,
                      fontWeight: FontWeight.w700,
                      fontSize: 14,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
        SizedBox(height: 6),

        // To do section
        Row(
          children: [
            Text(
              'To do',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w800,
                color: kNavy,
              ),
            ),
            const Spacer(),
            TextButton.icon(
              onPressed: _showAddTaskSheet,
              icon: Icon(Icons.add_rounded, size: 18, color: kBlue),
              label: Text(
                'Add',
                style: TextStyle(
                  color: kBlue,
                  fontWeight: FontWeight.w700,
                  fontSize: 15,
                ),
              ),
            ),
          ],
        ),
        SizedBox(height: 6),
        Row(
          children: [
            _TodoSegment(
              label: 'Mine ${widget.data.tasks.length}',
              active: _todoTab == 0,
              onTap: () => setState(() => _todoTab = 0),
            ),
            SizedBox(width: 8),
            _TodoSegment(
              label: 'Assigned by me\n0',
              active: _todoTab == 1,
              onTap: () => setState(() => _todoTab = 1),
            ),
            SizedBox(width: 8),
            _TodoSegment(
              label: 'My unit 2',
              active: _todoTab == 2,
              onTap: () => setState(() => _todoTab = 2),
            ),
          ],
        ),
        SizedBox(height: 12),
        if (_todoTab == 0)
          widget.data.tasks.isEmpty
              ? CardBox(
                  child: Row(
                    children: [
                      Icon(
                        Icons.check_circle_outline_rounded,
                        color: kMuted,
                        size: 20,
                      ),
                      SizedBox(width: 10),
                      Text(
                        'Nothing for you right now.',
                        style: TextStyle(color: kMuted, fontSize: 14.5),
                      ),
                    ],
                  ),
                )
              : CardBox(
                  padding: EdgeInsets.zero,
                  child: Column(
                    children: [
                      for (int i = 0; i < widget.data.tasks.length; i++) ...[
                        if (i > 0) Divider(height: 1, color: kLine),
                        ListTile(
                          leading: Icon(
                            Icons.radio_button_unchecked_rounded,
                            color: kBlue,
                          ),
                          title: Text(
                            widget.data.tasks[i],
                            style: TextStyle(
                              fontWeight: FontWeight.w600,
                              color: kNavy,
                            ),
                          ),
                          trailing: TextButton(
                            onPressed: () {
                              setState(() => widget.data.tasks.removeAt(i));
                              widget.refresh();
                            },
                            child: Text('Done'),
                          ),
                        ),
                      ],
                    ],
                  ),
                )
        else if (_todoTab == 1)
          CardBox(
            child: Row(
              children: [
                Icon(Icons.check_circle_outline_rounded, color: kMuted, size: 20),
                SizedBox(width: 10),
                Text(
                  'No open tasks you gave others.',
                  style: TextStyle(color: kMuted, fontSize: 14.5),
                ),
              ],
            ),
          )
        else
          CardBox(
            padding: EdgeInsets.zero,
            child: ClipRRect(
              borderRadius: BorderRadius.circular(20),
              child: Column(
                children: [
                  _UnitTodoItem(
                    title: 'X-ray abdomen report due',
                    subtitle: 'نورا المجدلاوي · General Surgery -female...',
                    actionLabel: 'Add report',
                    accentColor: kAmber,
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => ResultsPage(data: widget.data),
                      ),
                    ),
                  ),
                  Divider(height: 1, color: kLine),
                  _UnitTodoItem(
                    title: 'Complete file · 2 fields',
                    subtitle: 'نعيمة فرحات · General Surgery -females',
                    actionLabel: 'Complete',
                    accentColor: Colors.transparent,
                    onTap: () {
                      if (active.isNotEmpty) {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => PatientPage(
                              patient: active.first,
                              data: widget.data,
                              refresh: widget.refresh,
                            ),
                          ),
                        );
                      }
                    },
                  ),
                ],
              ),
            ),
          ),

        SizedBox(height: 6),
        // Compact Theatre Today strip
        CardBox(
          padding: EdgeInsets.symmetric(horizontal: 16, vertical: 13),
          child: Row(
            children: [
              Icon(Icons.content_cut_rounded, color: kBlue, size: 19),
              SizedBox(width: 10),
              Expanded(
                child: Text(
                  widget.data.bookings.isEmpty
                      ? 'Theatre today · Nothing booked'
                      : 'Theatre today · ${widget.data.bookings.length} booked',
                  style: TextStyle(
                    fontSize: 14.5,
                    fontWeight: FontWeight.w600,
                    color: kNavy,
                  ),
                ),
              ),
              InkWell(
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => TheatrePage(data: widget.data),
                  ),
                ).then((_) => setState(() {})),
                borderRadius: BorderRadius.circular(16),
                child: Container(
                  padding: EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: kSoftBlue,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Text(
                    '+ Book',
                    style: TextStyle(
                      color: kBlue,
                      fontWeight: FontWeight.w700,
                      fontSize: 13,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),

        SizedBox(height: 8),
        Text(
          'Units',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w800,
            color: kNavy,
          ),
        ),
        SizedBox(height: 10),
        CardBox(
          padding: EdgeInsets.zero,
          child: ClipRRect(
            borderRadius: BorderRadius.circular(20),
            child: Column(
              children: [
                _UnitRow(
                  accentColor: kGreen,
                  title: 'Department (A)',
                  count: '$deptACount',
                  onTap: () => widget.onOpenBoard(1),
                ),
                Divider(height: 1, color: kLine),
                _UnitRow(
                  accentColor: kAmber,
                  title: 'Department (B)',
                  subtitle: '$deptBCount not seen',
                  count: '$deptBCount',
                  onTap: () => widget.onOpenBoard(0),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _QuickShiftTile extends StatelessWidget {
  const _QuickShiftTile({
    required this.icon,
    required this.label,
    required this.onTap,
    this.badge,
    this.badgeColor = kBlue,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final String? badge;
  final Color badgeColor;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Container(
          padding: EdgeInsets.symmetric(vertical: 12, horizontal: 6),
          decoration: BoxDecoration(
            color: kCardBg,
            borderRadius: BorderRadius.circular(16),
            boxShadow: kSmallShadow,
          ),
          child: Column(
            children: [
              Stack(
                clipBehavior: Clip.none,
                children: [
                  Icon(icon, color: kBlue, size: 22),
                  if (badge != null)
                    Positioned(
                      right: -10,
                      top: -6,
                      child: Container(
                        padding: EdgeInsets.symmetric(
                          horizontal: 5,
                          vertical: 1,
                        ),
                        decoration: BoxDecoration(
                          color: badgeColor,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Text(
                          badge!,
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 10,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                    ),
                ],
              ),
              SizedBox(height: 6),
              Text(
                label,
                style: TextStyle(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w700,
                  color: kNavy,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _KpiMiniCard extends StatelessWidget {
  const _KpiMiniCard({
    required this.label,
    required this.count,
    required this.sub,
    required this.onTap,
    this.alert = false,
  });

  final String label;
  final String count;
  final String sub;
  final VoidCallback onTap;
  final bool alert;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14),
        child: Container(
          padding: EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: alert ? kSoftRed : kInputFill,
            borderRadius: BorderRadius.circular(14),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: kMuted,
                ),
              ),
              SizedBox(height: 4),
              Text(
                count,
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.w800,
                  color: alert ? kRed : kNavy,
                ),
              ),
              SizedBox(height: 2),
              Text(
                sub,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 11.5,
                  fontWeight: FontWeight.w600,
                  color: alert ? kRed : kMuted,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _DotLegend extends StatelessWidget {
  const _DotLegend({
    required this.color,
    required this.label,
    required this.count,
  });

  final Color color;
  final String label;
  final String count;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 8,
          height: 8,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        SizedBox(width: 6),
        Text(label, style: TextStyle(fontSize: 13.5, color: kText)),
        SizedBox(width: 5),
        Text(
          count,
          style: TextStyle(
            fontSize: 13.5,
            fontWeight: FontWeight.w800,
            color: kNavy,
          ),
        ),
      ],
    );
  }
}

class _MetricRow extends StatelessWidget {
  const _MetricRow({
    required this.icon,
    required this.title,
    this.tag,
    this.tagColor,
    required this.count,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String? tag;
  final Color? tagColor;
  final String count;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: 18, vertical: 15),
        child: Row(
          children: [
            Icon(icon, color: kBlue, size: 22),
            SizedBox(width: 14),
            Text(
              title,
              style: TextStyle(
                fontSize: 15.5,
                fontWeight: FontWeight.w700,
                color: kNavy,
              ),
            ),
            if (tag != null) ...[
              SizedBox(width: 8),
              Text(
                tag!,
                style: TextStyle(
                  fontSize: 13.5,
                  color: tagColor ?? kMuted,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
            const Spacer(),
            Text(
              count,
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w800,
                color: kNavy,
              ),
            ),
            SizedBox(width: 6),
            Icon(Icons.chevron_right_rounded, color: kMuted, size: 20),
          ],
        ),
      ),
    );
  }
}

class _TodoSegment extends StatelessWidget {
  const _TodoSegment({
    required this.label,
    required this.active,
    required this.onTap,
  });

  final String label;
  final bool active;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14),
        child: Container(
          height: 54,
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
            label,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 13.5,
              fontWeight: active ? FontWeight.w700 : FontWeight.w500,
              color: active ? Colors.white : kText,
              height: 1.2,
            ),
          ),
        ),
      ),
    );
  }
}

class _UnitTodoItem extends StatelessWidget {
  const _UnitTodoItem({
    required this.title,
    required this.subtitle,
    required this.actionLabel,
    required this.accentColor,
    required this.onTap,
  });

  final String title;
  final String subtitle;
  final String actionLabel;
  final Color accentColor;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        border: Border(left: BorderSide(color: accentColor, width: 4)),
      ),
      padding: EdgeInsets.fromLTRB(14, 14, 14, 14),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    fontSize: 15.5,
                    fontWeight: FontWeight.w700,
                    color: kNavy,
                  ),
                ),
                SizedBox(height: 4),
                Text(
                  subtitle,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(fontSize: 13.5, color: kMuted),
                ),
              ],
            ),
          ),
          SizedBox(width: 10),
          InkWell(
            onTap: onTap,
            borderRadius: BorderRadius.circular(20),
            child: Container(
              padding: EdgeInsets.symmetric(horizontal: 14, vertical: 9),
              decoration: BoxDecoration(
                color: kSoftBlue,
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(
                actionLabel,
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
    );
  }
}

class _UnitRow extends StatelessWidget {
  const _UnitRow({
    required this.accentColor,
    required this.title,
    this.subtitle,
    required this.count,
    required this.onTap,
  });

  final Color accentColor;
  final String title;
  final String? subtitle;
  final String count;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          border: Border(left: BorderSide(color: accentColor, width: 4)),
        ),
        padding: EdgeInsets.fromLTRB(16, 16, 18, 16),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      color: kNavy,
                    ),
                  ),
                  if (subtitle != null) ...[
                    SizedBox(height: 3),
                    Text(
                      subtitle!,
                      style: TextStyle(fontSize: 13.5, color: kMuted),
                    ),
                  ],
                ],
              ),
            ),
            Text(
              count,
              style: TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.w800,
                color: kNavy,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ============================================================================
// BOARD (WARD) SCREEN — Screenshots 20 to 30 & 53
// ============================================================================

class WardPage extends StatefulWidget {
  const WardPage({
    super.key,
    required this.data,
    required this.refresh,
    this.initialUnitTab = 0,
  });
  final WardData data;
  final VoidCallback refresh;
  final int initialUnitTab;

  @override
  State<WardPage> createState() => _WardPageState();
}

class _WardPageState extends State<WardPage> {
  late int _unitTab; // 0: Dept B, 1: Dept A, 2: No unit, 3: All
  int _filter = 0; // 0: All, 1: Critical, 2: Theatre, 3: Results, 4: Incomplete
  String _query = '';

  @override
  void initState() {
    super.initState();
    _unitTab = widget.initialUnitTab;
  }

  String get _subtitle {
    final active = widget.data.activePatients;
    switch (_unitTab) {
      case 0:
        return 'Department (B) · Head: Dr. Amjad · ${active.where((p) => p.unit == 'Department (B)').length} patients · 0 critical';
      case 1:
        return 'Department (A) · Head: Dr. Hamza · 0 patients · 0 critical';
      case 2:
        return 'No unit · 0 patients · 0 critical';
      default:
        return 'All units · ${active.length} patients · 0 critical';
    }
  }

  @override
  Widget build(BuildContext context) {
    final allActive = widget.data.activePatients;
    List<Patient> unitList;
    if (_unitTab == 0) {
      unitList = allActive.where((p) => p.unit == 'Department (B)').toList();
    } else if (_unitTab == 1) {
      unitList = allActive.where((p) => p.unit == 'Department (A)').toList();
    } else if (_unitTab == 2) {
      unitList = allActive.where((p) => p.unit.isEmpty).toList();
    } else {
      unitList = allActive;
    }

    final resultsCount =
        unitList.where((p) => p.pendingResultName.isNotEmpty).length;
    final incompleteCount = unitList.where((p) => p.incomplete).length;

    final filtered = unitList.where((p) {
      if (_query.isNotEmpty) {
        final q = _query.toLowerCase();
        if (!p.name.toLowerCase().contains(q) &&
            !p.diagnosis.toLowerCase().contains(q) &&
            !p.icdCode.toLowerCase().contains(q)) {
          return false;
        }
      }
      if (_filter == 1) return p.status == 'Critical';
      if (_filter == 2) return false;
      if (_filter == 3) return p.pendingResultName.isNotEmpty;
      if (_filter == 4) return p.incomplete;
      return true;
    }).toList();

    return ListView(
      padding: EdgeInsets.fromLTRB(16, 12, 16, 110),
      children: [
        Text(
          'Ward',
          style: TextStyle(
            fontSize: 26,
            fontWeight: FontWeight.w800,
            color: kNavy,
          ),
        ),
        SizedBox(height: 4),
        Text(
          _subtitle,
          style: TextStyle(fontSize: 13.5, color: kMuted),
        ),
        SizedBox(height: 14),
        // Search bar
        Container(
          decoration: BoxDecoration(
            color: kCardBg,
            borderRadius: BorderRadius.circular(18),
            boxShadow: kSmallShadow,
          ),
          child: TextField(
            onChanged: (v) => setState(() => _query = v),
            decoration: InputDecoration(
              prefixIcon: Icon(Icons.search_rounded, color: kMuted),
              hintText: 'Name, room or ID',
              hintStyle: TextStyle(color: kMuted, fontSize: 15),
              border: InputBorder.none,
              contentPadding: EdgeInsets.symmetric(vertical: 14),
            ),
          ),
        ),
        SizedBox(height: 16),

        // Unit underline tabs
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: [
              _UnitUnderlineTab(
                label: 'Department (B)',
                count: '${allActive.where((p) => p.unit == 'Department (B)').length}',
                active: _unitTab == 0,
                onTap: () => setState(() => _unitTab = 0),
              ),
              _UnitUnderlineTab(
                label: 'Department (A)',
                count: '0',
                active: _unitTab == 1,
                onTap: () => setState(() => _unitTab = 1),
              ),
              _UnitUnderlineTab(
                label: 'No unit',
                count: '0',
                active: _unitTab == 2,
                onTap: () => setState(() => _unitTab = 2),
              ),
              _UnitUnderlineTab(
                label: 'All',
                count: '${allActive.length}',
                active: _unitTab == 3,
                onTap: () => setState(() => _unitTab = 3),
              ),
            ],
          ),
        ),
        Divider(height: 1, color: kLine),
        SizedBox(height: 14),

        // Filter pills
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: [
              _FilterPill(
                label: 'All',
                active: _filter == 0,
                onTap: () => setState(() => _filter = 0),
              ),
              _FilterPill(
                label: 'Critical 0',
                active: _filter == 1,
                onTap: () => setState(() => _filter = 1),
              ),
              _FilterPill(
                label: 'Theatre 0',
                active: _filter == 2,
                onTap: () => setState(() => _filter = 2),
              ),
              _FilterPill(
                label: 'Results $resultsCount',
                active: _filter == 3,
                onTap: () => setState(() => _filter = 3),
              ),
              _FilterPill(
                label: 'Incomplete $incompleteCount',
                active: _filter == 4,
                onTap: () => setState(() => _filter = 4),
              ),
            ],
          ),
        ),
        SizedBox(height: 16),

        if (filtered.isEmpty)
          CardBox(
            padding: EdgeInsets.symmetric(vertical: 34, horizontal: 20),
            child: Column(
              children: [
                Container(
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(
                    color: kSoftBlue,
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    Icons.check_circle_outline_rounded,
                    color: kBlue,
                    size: 26,
                  ),
                ),
                SizedBox(height: 14),
                Text(
                  unitList.isEmpty && _unitTab == 1
                      ? 'No patients in Department (A)'
                      : unitList.isEmpty && _unitTab == 2
                          ? 'No patients in No unit'
                          : 'No patients match',
                  style: TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.w800,
                    color: kNavy,
                  ),
                ),
                SizedBox(height: 6),
                Text(
                  unitList.isEmpty
                      ? '${allActive.length} in the department now.'
                      : 'Nobody fits the filter or search.',
                  style: TextStyle(fontSize: 14.5, color: kMuted),
                ),
                SizedBox(height: 14),
                TextButton(
                  onPressed: () => setState(() {
                    _unitTab = 0;
                    _filter = 0;
                    _query = '';
                  }),
                  child: Text(
                    'Show all',
                    style: TextStyle(
                      color: kBlue,
                      fontWeight: FontWeight.w700,
                      fontSize: 15,
                    ),
                  ),
                ),
              ],
            ),
          )
        else
          CardBox(
            padding: EdgeInsets.zero,
            radius: 22,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: EdgeInsets.fromLTRB(18, 16, 18, 8),
                  child: Text(
                    'GENERAL SURGERY -FEMALES',
                    style: TextStyle(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w700,
                      color: kMuted,
                      letterSpacing: 0.6,
                    ),
                  ),
                ),
                for (int i = 0; i < filtered.length; i++) ...[
                  if (i > 0) Divider(height: 1, color: kLine),
                  _BoardPatientRow(
                    patient: filtered[i],
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => PatientPage(
                          patient: filtered[i],
                          data: widget.data,
                          refresh: widget.refresh,
                        ),
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
      ],
    );
  }
}

class _UnitUnderlineTab extends StatelessWidget {
  const _UnitUnderlineTab({
    required this.label,
    required this.count,
    required this.active,
    required this.onTap,
  });

  final String label;
  final String count;
  final bool active;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: EdgeInsets.only(right: 18),
        padding: EdgeInsets.only(bottom: 10),
        decoration: BoxDecoration(
          border: Border(
            bottom: BorderSide(
              color: active ? kNavy : Colors.transparent,
              width: 2.5,
            ),
          ),
        ),
        child: Row(
          children: [
            Text(
              label,
              style: TextStyle(
                fontSize: 14.5,
                fontWeight: active ? FontWeight.w800 : FontWeight.w500,
                color: active ? kNavy : kMuted,
              ),
            ),
            SizedBox(width: 5),
            Text(
              count,
              style: TextStyle(
                fontSize: 13.5,
                fontWeight: active ? FontWeight.w700 : FontWeight.w400,
                color: active ? kNavy : kMuted,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _FilterPill extends StatelessWidget {
  const _FilterPill({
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
        margin: EdgeInsets.only(right: 8),
        padding: EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        decoration: BoxDecoration(
          color: active ? kBlue : kCardBg,
          borderRadius: BorderRadius.circular(22),
          boxShadow: active ? null : kSmallShadow,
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

class _BoardPatientRow extends StatelessWidget {
  const _BoardPatientRow({required this.patient, required this.onTap});

  final Patient patient;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: EdgeInsets.fromLTRB(18, 12, 18, 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Text(
                  patient.name,
                  style: TextStyle(
                    fontSize: 17.5,
                    fontWeight: FontWeight.w800,
                    color: kNavy,
                  ),
                ),
                SizedBox(width: 8),
                Text(
                  '${patient.age} ${patient.shortSex}',
                  style: TextStyle(fontSize: 14, color: kMuted),
                ),
                const Spacer(),
                Text(
                  'Day ${patient.dayCount}',
                  style: TextStyle(fontSize: 14, color: kMuted),
                ),
              ],
            ),
            SizedBox(height: 5),
            Text.rich(
              TextSpan(
                children: [
                  TextSpan(
                    text: patient.diagnosis,
                    style: TextStyle(fontSize: 14.5, color: kText),
                  ),
                  if (patient.icdCode.isNotEmpty)
                    TextSpan(
                      text: ' ${patient.icdCode}',
                      style: TextStyle(fontSize: 13.5, color: kMuted),
                    ),
                ],
              ),
            ),
            if (patient.incomplete) ...[
              SizedBox(height: 8),
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  Container(
                    width: 8,
                    height: 8,
                    decoration: BoxDecoration(
                      color: kAmber,
                      shape: BoxShape.circle,
                    ),
                  ),
                  SizedBox(width: 6),
                  Text(
                    '${patient.missingFields.length} missing',
                    style: TextStyle(fontSize: 13.5, color: kMuted),
                  ),
                ],
              ),
            ],
            if (patient.pendingResultName.isNotEmpty) ...[
              SizedBox(height: 8),
              Row(
                children: [
                  Icon(Icons.science_outlined, size: 16, color: kMuted),
                  SizedBox(width: 6),
                  Text(
                    '1 result pending',
                    style: TextStyle(fontSize: 13.5, color: kMuted),
                  ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }
}

// ============================================================================
// OPEN TASKS SCREEN — Screenshot 13
// ============================================================================

class TasksPage extends StatelessWidget {
  const TasksPage({super.key, required this.data, required this.refresh});
  final WardData data;
  final VoidCallback refresh;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: kBg,
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            PageHeader(
              title: 'Open tasks',
              subtitle: '${data.tasks.length} open',
            ),
            Expanded(
              child: ListView(
                padding: EdgeInsets.symmetric(horizontal: 16),
                children: [
                  SizedBox(height: 6),
                  Text(
                    'Mine · 0',
                    style: TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.w800,
                      color: kNavy,
                    ),
                  ),
                  SizedBox(height: 10),
                  CardBox(
                    child: Row(
                      children: [
                        Icon(
                          Icons.check_circle_outline_rounded,
                          color: kMuted,
                          size: 20,
                        ),
                        SizedBox(width: 10),
                        Text(
                          'Nothing for you right now.',
                          style: TextStyle(color: kMuted, fontSize: 15),
                        ),
                      ],
                    ),
                  ),
                  SizedBox(height: 12),
                  Text(
                    'My unit · 0',
                    style: TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.w800,
                      color: kNavy,
                    ),
                  ),
                  SizedBox(height: 10),
                  CardBox(
                    child: Row(
                      children: [
                        Icon(
                          Icons.check_circle_outline_rounded,
                          color: kMuted,
                          size: 20,
                        ),
                        SizedBox(width: 10),
                        Text(
                          'Nothing else open for your unit.',
                          style: TextStyle(color: kMuted, fontSize: 15),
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
// RESULTS SCREEN — Screenshots 14 & 15
// ============================================================================

class ResultsPage extends StatefulWidget {
  const ResultsPage({super.key, required this.data});
  final WardData data;

  @override
  State<ResultsPage> createState() => _ResultsPageState();
}

class _ResultsPageState extends State<ResultsPage> {
  int _tab = 0; // 0: Pending, 1: Today

  void _enterResult(Map<String, String> item) {
    final ctrl = TextEditingController();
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
              'Enter report · ${item['test']}',
              style: TextStyle(
                fontSize: 19,
                fontWeight: FontWeight.w800,
                color: kNavy,
              ),
            ),
            SizedBox(height: 4),
            Text(
              '${item['patient']} · ${item['meta']}',
              style: TextStyle(fontSize: 13.5, color: kMuted),
            ),
            SizedBox(height: 14),
            AppInputField(
              controller: ctrl,
              hint: 'Report findings (e.g. No free air or air-fluid levels)',
              maxLines: 3,
            ),
            SizedBox(height: 16),
            PrimaryGradientButton(
              label: 'Save report',
              icon: Icons.check_rounded,
              onPressed: () {
                setState(() {
                  item['status'] = 'Entered';
                  item['report'] = ctrl.text.trim().isEmpty
                      ? 'Report recorded'
                      : ctrl.text.trim();
                });
                Navigator.pop(ctx);
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Result saved to Today tab')),
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final pending =
        widget.data.results.where((r) => r['status'] == 'Pending').toList();
    final today =
        widget.data.results.where((r) => r['status'] != 'Pending').toList();

    return Scaffold(
      backgroundColor: kBg,
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            PageHeader(
              title: 'Results',
              subtitle:
                  '${pending.length} pending · ${pending.length} over 6 h',
            ),
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 16),
              child: Row(
                children: [
                  _FilterPill(
                    label: 'Pending ${pending.length}',
                    active: _tab == 0,
                    onTap: () => setState(() => _tab = 0),
                  ),
                  _FilterPill(
                    label: 'Today ${today.isEmpty ? '' : today.length}'.trim(),
                    active: _tab == 1,
                    onTap: () => setState(() => _tab = 1),
                  ),
                ],
              ),
            ),
            SizedBox(height: 18),
            if (_tab == 0)
              pending.isEmpty
                  ? Expanded(
                      child: Center(
                        child: Text(
                          'All pending results have been entered.',
                          style: TextStyle(color: kMuted, fontSize: 15),
                        ),
                      ),
                    )
                  : Expanded(
                      child: ListView(
                        padding: EdgeInsets.symmetric(horizontal: 16),
                        children: pending
                            .map(
                              (item) => CardBox(
                                padding: EdgeInsets.zero,
                                child: ClipRRect(
                                  borderRadius: BorderRadius.circular(20),
                                  child: Container(
                                    decoration: BoxDecoration(
                                      border: Border(
                                        left: BorderSide(color: kRed, width: 4),
                                      ),
                                    ),
                                    padding: EdgeInsets.all(16),
                                    child: Row(
                                      children: [
                                        Expanded(
                                          child: Column(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.start,
                                            children: [
                                              Text(
                                                item['test'] ?? '',
                                                style: TextStyle(
                                                  fontSize: 16,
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
                                                          '${item['patient']} · ${item['meta']} · ',
                                                      style: TextStyle(
                                                        fontSize: 14,
                                                        color: kMuted,
                                                      ),
                                                    ),
                                                    TextSpan(
                                                      text: item['ageText'] ?? '',
                                                      style: TextStyle(
                                                        fontSize: 14,
                                                        color: kRed,
                                                        fontWeight:
                                                            FontWeight.w700,
                                                      ),
                                                    ),
                                                  ],
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                        InkWell(
                                          onTap: () => _enterResult(item),
                                          borderRadius: BorderRadius.circular(20),
                                          child: Container(
                                            padding: EdgeInsets.symmetric(
                                              horizontal: 18,
                                              vertical: 10,
                                            ),
                                            decoration: BoxDecoration(
                                              color: kSoftRed,
                                              borderRadius:
                                                  BorderRadius.circular(20),
                                            ),
                                            child: Text(
                                              'Enter',
                                              style: TextStyle(
                                                color: kRed,
                                                fontWeight: FontWeight.w700,
                                                fontSize: 14,
                                              ),
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ),
                            )
                            .toList(),
                      ),
                    )
            else if (today.isEmpty)
              Expanded(
                child: Center(
                  child: Text(
                    'No results entered today yet.',
                    style: TextStyle(color: kMuted, fontSize: 15),
                  ),
                ),
              )
            else
              Expanded(
                child: ListView(
                  padding: EdgeInsets.symmetric(horizontal: 16),
                  children: today
                      .map(
                        (item) => CardBox(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                item['test'] ?? '',
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w800,
                                  color: kNavy,
                                ),
                              ),
                              SizedBox(height: 4),
                              Text(
                                '${item['patient']} · ${item['report'] ?? ''}',
                                style: TextStyle(
                                  fontSize: 14,
                                  color: kMuted,
                                ),
                              ),
                            ],
                          ),
                        ),
                      )
                      .toList(),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
