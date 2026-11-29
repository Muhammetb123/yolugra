import 'package:flutter/material.dart';

import '../../../../app/localization/l10n.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../core/widgets/section_card.dart';

/// The departure of a published trip: a tap picks a new one, unless bookings lock it.
class EditScheduleSection extends StatelessWidget {
  const EditScheduleSection({super.key, required this.departs, required this.locked, required this.onPick});

  final DateTime departs;

  /// Whether pending or approved bookings keep the schedule fixed.
  final bool locked;
  final VoidCallback onPick;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final fmt = Formatters.of(context);
    return SectionCard(
      title: l.publishStepSchedule,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ListTile(
            contentPadding: EdgeInsets.zero,
            enabled: !locked,
            leading: const Icon(Icons.event_rounded),
            title: Text('${fmt.fullDate(departs)}, ${fmt.time(departs)}'),
            trailing: const Icon(Icons.edit_calendar_rounded),
            onTap: onPick,
          ),
          if (locked) InfoRow(icon: Icons.lock_outline_rounded, text: l.editTripScheduleLocked, muted: true),
        ],
      ),
    );
  }
}
