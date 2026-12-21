// Copyright (C) 2026 Demizo and contributors
// SPDX-License-Identifier: GPL-3.0-only
// Additional terms under GPLv3 section 7 apply; see ADDITIONAL_TERMS.md.

import 'dart:io';
import 'dart:convert';
import 'package:daily_you/storage/storage_picker.dart';
import 'package:daily_you/utils/settings_transfer.dart';
import 'package:daily_you/theme_mode_provider.dart';

import 'package:daily_you/config_provider.dart';
import 'package:daily_you/database/entry_dao.dart';
import 'package:daily_you/database/entry_store.dart';
import 'package:daily_you/widgets/delete_confirm_dialog.dart';
import 'package:daily_you/time_manager.dart';
import 'package:daily_you/utils/backup_restore_utils.dart';
import 'package:daily_you/utils/restore_flow.dart';
import 'package:daily_you/widgets/backup_rows.dart';
import 'package:daily_you/utils/import_flow.dart';
import 'package:daily_you/utils/exports/export_runner.dart';
import 'package:daily_you/widgets/export_format_dialog.dart';
import 'package:daily_you/widgets/app_dialog.dart';
import 'package:daily_you/widgets/settings_dialog.dart';
import 'package:daily_you/widgets/failure_dialog.dart';
import 'package:daily_you/widgets/segmented_group.dart';
import 'package:daily_you/widgets/settings_rows.dart';
import 'package:daily_you/widgets/settings_page_scaffold.dart';
import 'package:material_ui/material_ui.dart';
import 'package:daily_you/l10n/generated/app_localizations.dart';
import 'package:provider/provider.dart';

class BackupRestoreSettings extends StatefulWidget {
  const BackupRestoreSettings({super.key});

  @override
  State<BackupRestoreSettings> createState() => _BackupRestoreSettingsState();
}

class _BackupRestoreSettingsState extends State<BackupRestoreSettings> {
  Future<void> _transferSettings(bool restore) async {
    try {
      if (restore) {
        final file = await StoragePicker.pickFile(
            allowedExtensions: ['json'], mimeTypes: ['application/json']);
        if (file == null) return;
        final bytes = await file.readBytes();
        if (bytes == null) {
          throw const FormatException('Could not read settings');
        }
        if (!mounted) return;
        final accepted = await showSettingsDialog<bool>(
            context: context,
            title: AppLocalizations.of(context)!.settingsRestorePreferences,
            builder: (context) => [
                  SettingsActionRow(
                    title: AppLocalizations.of(context)!
                        .settingsRestorePreferencesConfirm,
                    onTap: () => Navigator.pop(context, true),
                  )
                ]);
        if (accepted != true) return;
        await SettingsTransfer.restore(utf8.decode(bytes));
        if (mounted) {
          await context.read<ThemeModeProvider>().initializeThemeFromConfig();
        }
      } else {
        final folder = await StoragePicker.pickDirectory();
        if (folder == null) return;
        if (!await folder.store.write('daily_you_settings.json',
            utf8.encode(SettingsTransfer.encode()))) {
          throw const FileSystemException('Could not save settings');
        }
      }
    } catch (error) {
      if (mounted) {
        await showAppDialog(
            context: context,
            builder: (context) => AlertDialog(
                title: Text(AppLocalizations.of(context)!.warningTitle),
                content: Text('$error')));
      }
    }
  }

  Future<void> _showExportSelectionPopup() async {
    final option = await showExportFormatDialog(context);
    if (option == null) return;
    if (!mounted) return;

    final outcome = await BackupRestoreUtils.runWithLoadingStatus(context,
        (updateStatus) => runExport(context, updateStatus, option: option));

    if (!mounted) return;

    if (outcome.failed) {
      await showFailureDialog(context,
          description: AppLocalizations.of(context)!.exportErrorDescription,
          error: outcome.error);
    }
  }

  Future<void> _backupData(BuildContext context) async {
    final outcome = await BackupRestoreUtils.runWithLoadingStatus(
        context,
        (updateStatus) =>
            BackupRestoreUtils.backupToZip(context, updateStatus));

    if (!context.mounted) return;

    if (outcome.failed) {
      await showFailureDialog(context,
          description: AppLocalizations.of(context)!.backupErrorDescription,
          error: outcome.error);
    }
  }

  String _lastBackupText(String lastBackup) {
    final time = DateTime.tryParse(lastBackup);
    if (time == null) {
      return AppLocalizations.of(context)!.settingsBackupNever;
    }
    return AppLocalizations.of(context)!
        .settingsBackupLast(_dateTimeText(time));
  }

  String _dateTimeText(DateTime time) =>
      "${TimeManager.formatDate(time, context)} "
      "${TimeManager.timeOfDayString(context, TimeOfDay.fromDateTime(time))}";

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final configProvider = Provider.of<ConfigProvider>(context);

    return SettingsPageScaffold(
      title: l10n.settingsBackupRestoreTitle,
      children: [
        SegmentedGroup(children: [
          SettingsActionRow(
            icon: Icons.backup_rounded,
            title: l10n.settingsBackup,
            subtitle: _lastBackupText(configProvider.get(Settings.lastBackup)),
            onTap: () => _backupData(context),
          ),
          if (Platform.isAndroid) BackupRows.autoBackup(context),
          BackupRows.passwordProtect(context),
          SettingsActionRow(
            icon: Icons.restore_rounded,
            title: l10n.settingsRestore,
            onTap: () => RestoreFlow.run(context),
          ),
        ]),
        SegmentedGroup(children: [
          SettingsChoiceRow<int>(
            title: l10n.binRetention,
            value: configProvider.get(Settings.binDays),
            options: {
              0: l10n.binOff,
              for (final n in [7, 30, 90]) n: l10n.binDaysLabel(n)
            },
            onChanged: (days) => configProvider.set(Settings.binDays, days),
          ),
          SettingsActionRow(
              icon: Icons.delete_outline,
              title: l10n.binTitle,
              onTap: () => Navigator.of(context)
                  .push(MaterialPageRoute(builder: (_) => const _BinPage()))),
        ]),
        SegmentedGroup(children: [
          SettingsActionRow(
            icon: Icons.download_rounded,
            title: l10n.settingsImportFromAnotherApp,
            onTap: () => ImportFlow.run(context),
          ),
          SettingsActionRow(
            icon: Icons.upload_rounded,
            title: l10n.settingsExportToAnotherFormat,
            onTap: _showExportSelectionPopup,
          ),
          SettingsActionRow(
              icon: Icons.tune_rounded,
              title: l10n.settingsExportPreferences,
              onTap: () => _transferSettings(false)),
          SettingsActionRow(
              icon: Icons.settings_backup_restore_rounded,
              title: l10n.settingsRestorePreferences,
              onTap: () => _transferSettings(true)),
        ]),
      ],
    );
  }
}

class _BinPage extends StatefulWidget {
  const _BinPage();
  @override
  State<_BinPage> createState() => _BinPageState();
}

class _BinPageState extends State<_BinPage> {
  var items = EntryDao.getAll(inBin: true);
  bool busy = false;

  Future<void> run(Future<void> Function() action) async {
    if (busy) return;
    setState(() => busy = true);
    try {
      await action();
    } catch (error) {
      if (mounted) {
        await showFailureDialog(context,
            description: AppLocalizations.of(context)!.warningTitle,
            error: error);
      }
    } finally {
      if (mounted) {
        setState(() {
          items = EntryDao.getAll(inBin: true);
          busy = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Scaffold(
        appBar: AppBar(title: Text(l10n.binTitle)),
        body: FutureBuilder(
            future: items,
            builder: (context, snapshot) {
              if (snapshot.hasError) {
                return Center(child: Text(l10n.warningTitle));
              }
              final rows = snapshot.data;
              if (rows == null) {
                return const Center(child: CircularProgressIndicator());
              }
              if (rows.isEmpty) return Center(child: Text(l10n.noResults));
              return ListView.builder(
                  itemCount: rows.length,
                  itemBuilder: (context, i) {
                    final entry = rows[i];
                    return ListTile(
                        title: Text(
                            TimeManager.formatDate(entry.timeCreate, context)),
                        subtitle: Text(entry.text,
                            maxLines: 2, overflow: TextOverflow.ellipsis),
                        trailing:
                            Row(mainAxisSize: MainAxisSize.min, children: [
                          IconButton(
                              tooltip: l10n.settingsRestore,
                              icon: const Icon(Icons.restore),
                              onPressed: busy
                                  ? null
                                  : () => run(() => EntryStore.instance
                                      .restoreFromBin(entry.id!))),
                          IconButton(
                              tooltip: l10n.deleteTitle,
                              icon: const Icon(Icons.delete_forever),
                              onPressed: busy
                                  ? null
                                  : () async {
                                      if (await showDeleteConfirmDialog(context,
                                              message:
                                                  l10n.deleteForeverPrompt) &&
                                          mounted) {
                                        await run(() => EntryStore.instance
                                            .deleteMany([entry],
                                                onlyBinned: true));
                                      }
                                    }),
                        ]));
                  });
            }));
  }
}
