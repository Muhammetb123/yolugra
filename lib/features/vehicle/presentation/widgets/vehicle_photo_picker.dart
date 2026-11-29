import 'dart:io';

import 'package:flutter/material.dart';

import '../../../../app/localization/l10n.dart';
import '../../../../core/config/app_config.dart';
import '../../../../core/widgets/photo_source.dart';

/// The car photo: the one just picked, the stored one, or an invitation to add one.
class VehiclePhotoPicker extends StatelessWidget {
  const VehiclePhotoPicker({super.key, required this.path, required this.existingUrl, required this.onPicked});

  final String? path;
  final String? existingUrl;
  final ValueChanged<String> onPicked;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final picked = path, existing = existingUrl;
    return GestureDetector(
      onTap: () async {
        final p = await pickPhoto(context);
        if (p != null) onPicked(p);
      },
      child: Container(
        height: 160,
        clipBehavior: Clip.antiAlias,
        decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.primaryContainer,
          borderRadius: BorderRadius.circular(16),
        ),
        child: picked != null
            ? Image.file(File(picked), fit: BoxFit.cover)
            : existing != null
            ? Image.network(AppConfig.mediaUrl(existing), fit: BoxFit.cover)
            : Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.add_a_photo_outlined, size: 36),
                  const SizedBox(height: 8),
                  Text('${l.vehiclePhoto} (${l.commonOptional.toLowerCase()})'),
                ],
              ),
      ),
    );
  }
}
