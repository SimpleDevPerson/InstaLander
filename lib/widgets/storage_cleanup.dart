import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../l10n/app_strings.dart';
import '../providers/app_provider.dart';
import '../services/storage_cleanup_service.dart';

Future<void> showStorageCleanupDialog(
  BuildContext context,
  StorageAssessment assessment, {
  bool warning = true,
}) => showDialog<void>(
  context: context,
  barrierDismissible: false,
  builder: (_) => _CleanupDialog(assessment: assessment, warning: warning),
);

class _CleanupDialog extends StatefulWidget {
  const _CleanupDialog({required this.assessment, required this.warning});
  final StorageAssessment assessment;
  final bool warning;
  @override
  State<_CleanupDialog> createState() => _CleanupDialogState();
}

class _CleanupDialogState extends State<_CleanupDialog> {
  bool _automatic = false;
  bool _busy = false;
  bool _ready = false;
  String? _error;
  @override
  void initState() {
    super.initState();
    StorageCleanupService.instance.automaticEnabled().then((enabled) {
      if (mounted) {
        setState(() {
          _automatic = enabled;
          _ready = true;
        });
      }
    });
  }

  Future<void> _clean() async {
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      StorageCleanupResult? result;
      if (widget.assessment.oldImports > 0) {
        result = await context.read<AppProvider>().cleanOldData();
      }
      await StorageCleanupService.instance.setAutomatic(_automatic);
      if (!mounted) return;
      final messenger = ScaffoldMessenger.of(context);
      final message = result == null
          ? null
          : context.l10n.storageCleaned(result.removedImports);
      Navigator.of(context).pop();
      if (message != null) {
        messenger.showSnackBar(SnackBar(content: Text(message)));
      }
    } on Exception {
      if (mounted) setState(() => _error = context.l10n.storageCleanupError);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final strings = context.l10n;
    final mb = NumberFormat(
      '#,##0.0',
      strings.localeName,
    ).format(widget.assessment.megabytes);
    return PopScope(
      canPop: !_busy,
      child: AlertDialog(
        title: Text(
          widget.warning ? strings.storageHighTitle : strings.storageTitle,
        ),
        scrollable: true,
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(strings.storageUsage(mb)),
            const SizedBox(height: 12),
            Text(
              widget.assessment.oldImports == 0
                  ? strings.storageNothingOld
                  : strings.storageCleanupDescription(
                      widget.assessment.oldImports,
                    ),
            ),
            const SizedBox(height: 12),
            CheckboxListTile(
              contentPadding: EdgeInsets.zero,
              title: Text(strings.storageAutomatic),
              subtitle: Text(strings.storageAutomaticDescription),
              value: _automatic,
              onChanged: _busy || !_ready
                  ? null
                  : (value) => setState(() => _automatic = value ?? false),
            ),
            if (_error != null)
              Text(
                _error!,
                style: TextStyle(color: Theme.of(context).colorScheme.error),
              ),
            if (_busy) const LinearProgressIndicator(),
          ],
        ),
        actions: [
          TextButton(
            onPressed: _busy ? null : () => Navigator.pop(context),
            child: Text(strings.cancel),
          ),
          FilledButton(
            onPressed: _busy || !_ready ? null : _clean,
            child: Text(
              widget.assessment.oldImports > 0
                  ? strings.storageCleanAction
                  : strings.storageSave,
            ),
          ),
        ],
      ),
    );
  }
}
