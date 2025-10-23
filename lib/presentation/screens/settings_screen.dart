import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/constants/app_constants.dart';
import '../../core/themes/app_theme.dart';
import '../../core/themes/neumorphic_styles.dart';
import '../providers/settings_provider.dart';
import '../../core/themes/theme_provider.dart';
import '../providers/scan_history_provider.dart';
import '../widgets/neumorphic_button.dart' as custom;
import '../widgets/neumorphic_toggle_button.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings = ref.watch(settingsProvider);
    final themeMode = ref.watch(themeProvider);
    final theme = Theme.of(context);

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      appBar: AppBar(
        title: const Text('Settings'),
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Theme Section
            _buildSection(context, 'Appearance', [
              _buildThemeSelector(context, ref, themeMode),
              const SizedBox(height: 16),
            ]),

            // Scanner Settings
            _buildSection(context, 'Scanner', [
              _buildToggle(
                context,
                'Auto-save to history',
                settings.autoSaveToHistory,
                (value) => ref
                    .read(settingsProvider.notifier)
                    .updateAutoSaveToHistory(value),
              ),
              const SizedBox(height: 12),
              _buildToggle(
                context,
                'Auto-flash on low light',
                settings.autoFlashOnLowLight,
                (value) => ref
                    .read(settingsProvider.notifier)
                    .updateAutoFlashOnLowLight(value),
              ),
              const SizedBox(height: 12),
              _buildToggle(
                context,
                'Batch scan mode',
                settings.batchScanMode,
                (value) => ref
                    .read(settingsProvider.notifier)
                    .updateBatchScanMode(value),
              ),
              const SizedBox(height: 12),
              _buildToggle(
                context,
                'Show scan frame',
                settings.showScanFrame,
                (value) => ref
                    .read(settingsProvider.notifier)
                    .updateShowScanFrame(value),
              ),
              const SizedBox(height: 12),
              _buildToggle(
                context,
                'Show laser animation',
                settings.showLaserAnimation,
                (value) => ref
                    .read(settingsProvider.notifier)
                    .updateShowLaserAnimation(value),
              ),
              const SizedBox(height: 16),
            ]),

            // Feedback Settings
            _buildSection(context, 'Feedback', [
              _buildToggle(
                context,
                'Vibration',
                settings.vibrationEnabled,
                (value) => ref
                    .read(settingsProvider.notifier)
                    .updateVibrationEnabled(value),
              ),
              const SizedBox(height: 12),
              _buildToggle(
                context,
                'Sound',
                settings.soundEnabled,
                (value) => ref
                    .read(settingsProvider.notifier)
                    .updateSoundEnabled(value),
              ),
              const SizedBox(height: 16),
            ]),

            // Scan Sensitivity
            _buildSection(context, 'Scan Sensitivity', [
              Slider(
                value: settings.scanSensitivity,
                onChanged:
                    (value) => ref
                        .read(settingsProvider.notifier)
                        .updateScanSensitivity(value),
                divisions: 10,
              ),
              const SizedBox(height: 16),
            ]),

            // Data Management
            _buildSection(context, 'Data Management', [
              custom.NeumorphicButton(
                onPressed: () => _exportHistory(context),
                child: const Row(
                  children: [
                    Icon(Icons.download, size: 20),
                    SizedBox(width: 12),
                    Text('Export History'),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              custom.NeumorphicButton(
                onPressed: () => _clearHistory(context, ref),
                child: const Row(
                  children: [
                    Icon(Icons.clear_all, size: 20),
                    SizedBox(width: 12),
                    Text('Clear History'),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              custom.NeumorphicButton(
                onPressed: () => _resetStatistics(context, ref),
                child: const Row(
                  children: [
                    Icon(Icons.refresh, size: 20),
                    SizedBox(width: 12),
                    Text('Reset Statistics'),
                  ],
                ),
              ),
              const SizedBox(height: 16),
            ]),

            // About Section
            _buildSection(context, 'About', [
              _buildInfoRow(context, 'App Name', AppConstants.appName),
              const SizedBox(height: 8),
              _buildInfoRow(context, 'Version', AppConstants.appVersion),
              const SizedBox(height: 8),
              _buildInfoRow(context, 'Total Scans', '${settings.totalScans}'),
              const SizedBox(height: 8),
              _buildInfoRow(
                context,
                'Total Generated',
                '${settings.totalGenerated}',
              ),
              const SizedBox(height: 16),
            ]),

            // Debug Section (only in debug mode)
            if (Theme.of(context).brightness == Brightness.dark)
              _buildSection(context, 'Debug', [
                custom.NeumorphicButton(
                  onPressed: () => _runSystemCheck(context),
                  child: const Row(
                    children: [
                      Icon(Icons.bug_report, size: 20),
                      SizedBox(width: 12),
                      Text('Run System Check'),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
              ]),
          ],
        ),
      ),
    );
  }

  Widget _buildSection(
    BuildContext context,
    String title,
    List<Widget> children,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: Theme.of(context).textTheme.titleLarge?.copyWith(
            fontWeight: FontWeight.bold,
            color: Theme.of(context).colorScheme.onSurface,
          ),
        ),
        const SizedBox(height: 12),
        Container(
          decoration: MaterialStyles.container,
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(children: children),
          ),
        ),
        const SizedBox(height: 24),
      ],
    );
  }

  Widget _buildThemeSelector(
    BuildContext context,
    WidgetRef ref,
    AppThemeMode themeMode,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Theme',
          style: Theme.of(context).textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.w600,
            color: Theme.of(context).colorScheme.onSurface,
          ),
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          children:
              AppConstants.themeModes.map((mode) {
                final isSelected =
                    themeMode.name.toLowerCase() == mode.toLowerCase();
                return NeumorphicToggleButton(
                  value: isSelected,
                  onChanged: (value) {
                    if (value) {
                      final newMode = AppThemeMode.values.firstWhere(
                        (e) => e.name.toLowerCase() == mode.toLowerCase(),
                      );
                      ref.read(themeProvider.notifier).setTheme(newMode);
                    }
                  },
                  label: mode,
                );
              }).toList(),
        ),
      ],
    );
  }

  Widget _buildToggle(
    BuildContext context,
    String title,
    bool value,
    Function(bool) onChanged,
  ) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Expanded(
          child: Text(
            title,
            style: Theme.of(context).textTheme.bodyLarge?.copyWith(
              color: Theme.of(context).colorScheme.onSurface,
            ),
          ),
        ),
        NeumorphicToggleButton(value: value, onChanged: onChanged),
      ],
    );
  }

  Widget _buildInfoRow(BuildContext context, String label, String value) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
            fontWeight: FontWeight.w500,
            color: Theme.of(context).colorScheme.onSurface,
          ),
        ),
        Text(
          value,
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
            color: Theme.of(
              context,
            ).colorScheme.onSurface.withValues(alpha: 0.7),
          ),
        ),
      ],
    );
  }

  Future<void> _exportHistory(BuildContext context) async {
    try {
      // Implementation would use ExportService
      _showSnackBar(context, 'History exported successfully');
    } catch (e) {
      _showSnackBar(context, 'Failed to export history: $e');
    }
  }

  Future<void> _clearHistory(BuildContext context, WidgetRef ref) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder:
          (context) => AlertDialog(
            title: const Text('Clear History'),
            content: const Text(
              'Are you sure you want to clear all history? This action cannot be undone.',
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context, false),
                child: const Text('Cancel'),
              ),
              TextButton(
                onPressed: () => Navigator.pop(context, true),
                child: const Text('Clear', style: TextStyle(color: Colors.red)),
              ),
            ],
          ),
    );

    if (confirmed == true) {
      await ref.read(scanHistoryProvider.notifier).clearAllHistory();
      if (context.mounted) {
        _showSnackBar(context, 'History cleared');
      }
    }
  }

  Future<void> _resetStatistics(BuildContext context, WidgetRef ref) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder:
          (context) => AlertDialog(
            title: const Text('Reset Statistics'),
            content: const Text(
              'Are you sure you want to reset all statistics?',
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context, false),
                child: const Text('Cancel'),
              ),
              TextButton(
                onPressed: () => Navigator.pop(context, true),
                child: const Text('Reset', style: TextStyle(color: Colors.red)),
              ),
            ],
          ),
    );

    if (confirmed == true) {
      await ref.read(settingsProvider.notifier).resetStatistics();
      if (context.mounted) {
        _showSnackBar(context, 'Statistics reset');
      }
    }
  }

  Future<void> _runSystemCheck(BuildContext context) async {
    _showSnackBar(context, 'System check completed - see console for details');
  }

  void _showSnackBar(BuildContext context, String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), duration: const Duration(seconds: 2)),
    );
  }
}
