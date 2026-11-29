import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../../app/localization/l10n.dart';
import '../../../../core/widgets/section_card.dart';

// Limits the backend enforces for a trip.
const _descriptionMax = 1000;
const _conditionsMax = 500;

/// Price, negotiable switch, description and conditions of a published trip. The page owns
/// the controllers and reads them on save.
class EditPriceSection extends StatelessWidget {
  const EditPriceSection({
    super.key,
    required this.price,
    required this.negotiable,
    required this.onNegotiableChanged,
    required this.description,
    required this.conditions,
  });

  final TextEditingController price;
  final bool negotiable;
  final ValueChanged<bool> onNegotiableChanged;
  final TextEditingController description;
  final TextEditingController conditions;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return SectionCard(
      title: l.publishStepPrice,
      child: Column(
        children: [
          TextField(
            controller: price,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            inputFormatters: [FilteringTextInputFormatter.allow(RegExp(r'[0-9.]'))],
            decoration: InputDecoration(labelText: l.publishPrice, helperText: l.publishPriceHint, suffixText: 'TMT'),
          ),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: Text(l.publishNegotiable),
            value: negotiable,
            onChanged: onNegotiableChanged,
          ),
          TextField(
            controller: description,
            maxLength: _descriptionMax,
            maxLines: 4,
            minLines: 2,
            decoration: InputDecoration(labelText: l.publishDescription),
          ),
          TextField(
            controller: conditions,
            maxLength: _conditionsMax,
            maxLines: 3,
            minLines: 1,
            decoration: InputDecoration(labelText: l.publishConditions),
          ),
        ],
      ),
    );
  }
}
