import 'package:flutter/material.dart';

import '../l10n/app_strings.dart';
import '../models/import_snapshot.dart';

Future<ArchiveImportMode?> showArchiveImportModeDialog(
  BuildContext context, {
  String? title,
}) => showDialog<ArchiveImportMode>(
  context: context,
  builder: (context) => AlertDialog(
    title: Text(title ?? context.l10n.archiveImportTitle),
    scrollable: true,
    content: SizedBox(
      width: double.maxFinite,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          ListTile(
            contentPadding: EdgeInsets.zero,
            leading: const Icon(Icons.people_outline),
            title: Text(context.l10n.archiveFollowersOnly),
            subtitle: Text(context.l10n.archiveFollowersOnlyDescription),
            onTap: () =>
                Navigator.pop(context, ArchiveImportMode.followersOnly),
          ),
          const SizedBox(height: 12),
          ListTile(
            contentPadding: EdgeInsets.zero,
            leading: const Icon(Icons.restart_alt),
            title: Text(context.l10n.archiveRestart),
            subtitle: Text(context.l10n.archiveRestartDescription),
            onTap: () => Navigator.pop(context, ArchiveImportMode.restart),
          ),
        ],
      ),
    ),
    actions: [
      TextButton(
        onPressed: () => Navigator.pop(context),
        child: Text(context.l10n.cancel),
      ),
    ],
  ),
);
