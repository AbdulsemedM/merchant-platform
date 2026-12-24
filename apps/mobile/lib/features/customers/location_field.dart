import 'package:flutter/material.dart';

import '../../core/api/models.dart';
import '../../l10n/app_localizations.dart';

/// Where money was received or a debt changed; nothing when there is only one place.
class LocationField extends StatelessWidget {
  const LocationField({super.key, required this.fieldKey, required this.locations, required this.location, required this.onChanged});

  final Key fieldKey;
  final List<Location> locations;
  final Location location;

  /// Null while it can't be changed.
  final ValueChanged<String>? onChanged;

  @override
  Widget build(BuildContext context) => locations.length < 2
      ? const SizedBox.shrink()
      : Padding(
          padding: const EdgeInsets.only(bottom: 16),
          child: DropdownButtonFormField<String>(
            key: fieldKey,
            initialValue: location.id,
            isExpanded: true,
            decoration: InputDecoration(labelText: AppLocalizations.of(context).stockLocationLabel),
            items: [for (final l in locations) DropdownMenuItem(value: l.id, child: Text(l.name, overflow: TextOverflow.ellipsis))],
            onChanged: onChanged == null ? null : (v) => v == null ? null : onChanged!(v),
          ),
        );
}
