import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../data/ward_data.dart';
import 'ward_theme.dart';

class HandoverPage extends StatelessWidget {
  const HandoverPage({super.key, required this.data});
  final WardData data;

  String _buildSbarText() {
    final active = data.activePatients;
    final pending = data.results.where((r) => r['status'] == 'Pending').toList();
    final buf = StringBuffer()
      ..writeln('GENERAL SURGERY WARD — SHIFT HANDOVER (SBAR)')
      ..writeln('Unit: ${data.unit} · Prepared by: ${data.staff}')
      ..writeln('Active patients: ${active.length}')
      ..writeln('');
    for (final p in active) {
      final pod = p.postOpDay != null ? ' · POD ${p.postOpDay}' : '';
      buf.writeln(
        '- ${p.name} (${p.age} ${p.shortSex}) | Day ${p.dayCount}$pod | ${p.icdCode} ${p.diagnosis} | Status: ${p.status}',
      );
      if (p.pendingResultName.isNotEmpty) {
        buf.writeln('  Pending: ${p.pendingResultName}');
      }
      if (p.incomplete) {
        buf.writeln('  Missing file fields: ${p.missingFields.join(', ')}');
      }
    }
    if (pending.isNotEmpty) {
      buf.writeln('\nOverdue / Pending Results: ${pending.length}');
    }
    if (data.tasks.isNotEmpty) {
      buf.writeln('\nOpen Tasks (${data.tasks.length}):');
      for (final t in data.tasks) {
        buf.writeln('  • $t');
      }
    }
    if (data.bookings.isNotEmpty) {
      buf.writeln('\nTheatre Bookings (${data.bookings.length}):');
      for (final b in data.bookings) {
        buf.writeln('  • ${b['day']}: ${b['patient']} (${b['procedure']})');
      }
    }
    return buf.toString().trim();
  }

  @override
  Widget build(BuildContext context) {
    final active = data.activePatients;
    final pending = data.results.where((r) => r['status'] == 'Pending').toList();

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            PageHeader(
              title: 'Shift handover',
              subtitle: '${data.unit} · SBAR summary',
            ),
            Expanded(
              child: ListView(
                padding: EdgeInsets.fromLTRB(16, 4, 16, 20),
                children: [
                  CardBox(
                    color: const Color(0xFF061B4E),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Handover snapshot',
                          style: TextStyle(
                            color: Colors.white70,
                            fontSize: 13,
                          ),
                        ),
                        SizedBox(height: 6),
                        Text(
                          '${active.length} active · ${pending.length} pending results · ${data.tasks.length} tasks',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 16.5,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Padding(
                    padding: EdgeInsets.only(top: 6, bottom: 8),
                    child: Text(
                      'Active patients',
                      style: TextStyle(
                        fontSize: 16.5,
                        fontWeight: FontWeight.w800,
                        color: kNavy,
                      ),
                    ),
                  ),
                  ...active.map(
                    (p) => CardBox(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Text(
                                p.name,
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w800,
                                  color: kNavy,
                                ),
                              ),
                              SizedBox(width: 8),
                              Text(
                                '${p.age} ${p.shortSex}',
                                style: TextStyle(
                                  fontSize: 13.5,
                                  color: kMuted,
                                ),
                              ),
                              const Spacer(),
                              if (p.postOpDay != null) ...[
                                PillBadge(
                                  label: 'POD ${p.postOpDay}',
                                  bg: kSoftAmber,
                                  fg: kAmberText,
                                ),
                                SizedBox(width: 6),
                              ],
                              PillBadge(
                                label: p.status,
                                bg: p.status == 'Stable'
                                    ? kSoftGreen
                                    : kInputFill,
                                fg: p.status == 'Stable' ? kGreen : kText,
                              ),
                            ],
                          ),
                          SizedBox(height: 6),
                          Text(
                            '${p.icdCode} · ${p.diagnosis}',
                            style: TextStyle(fontSize: 14, color: kText),
                          ),
                          if (p.pendingResultName.isNotEmpty) ...[
                            SizedBox(height: 6),
                            Text(
                              'Pending: ${p.pendingResultName}',
                              style: TextStyle(
                                fontSize: 13,
                                color: kRed,
                                fontWeight: FontWeight.w600,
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
            Padding(
              padding: EdgeInsets.fromLTRB(16, 8, 16, 16),
              child: PrimaryGradientButton(
                label: 'Copy SBAR handover',
                icon: Icons.copy_rounded,
                onPressed: () {
                  Clipboard.setData(ClipboardData(text: _buildSbarText()));
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Shift handover copied to clipboard.'),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
