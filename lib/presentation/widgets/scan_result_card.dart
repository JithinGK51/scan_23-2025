import 'package:flutter/material.dart';
import 'package:animations/animations.dart';
import '../../core/themes/colors.dart';
import '../../core/themes/neumorphic_styles.dart';
import '../../core/utils/code_parser.dart';
import 'neumorphic_button.dart' as custom;

class ScanResultCard extends StatelessWidget {
  final ParsedCode parsedCode;
  final Function(String, ParsedCode) onAction;
  final VoidCallback onClose;
  final VoidCallback onResumeScan;

  const ScanResultCard({
    super.key,
    required this.parsedCode,
    required this.onAction,
    required this.onClose,
    required this.onResumeScan,
  });

  @override
  Widget build(BuildContext context) {
    return OpenContainer(
      transitionDuration: const Duration(milliseconds: 300),
      closedElevation: 8,
      openElevation: 16,
      closedBuilder: (context, action) => _buildCard(context),
      openBuilder: (context, action) => _buildDetailView(context),
    );
  }

  Widget _buildCard(BuildContext context) {
    final theme = Theme.of(context);

    return Container(
      decoration: MaterialStyles.card,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16),
          gradient: _getCardGradient(theme),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Header
            _buildHeader(context),
            const SizedBox(height: 12),

            // Content preview
            _buildContentPreview(context),
            const SizedBox(height: 16),

            // Action buttons
            _buildActionButtons(context),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    return Row(
      children: [
        // Type icon
        Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: _getTypeColor().withValues(alpha: 0.2),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Text(
            CodeParser.getCodeTypeIcon(parsedCode.type),
            style: const TextStyle(fontSize: 20),
          ),
        ),
        const SizedBox(width: 12),

        // Type and content
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                CodeParser.getCodeTypeDisplayName(parsedCode.type),
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                  color: _getTypeColor(),
                ),
              ),
              const SizedBox(height: 4),
              Text(
                _getContentPreview(),
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: Theme.of(
                    context,
                  ).colorScheme.onSurface.withValues(alpha: 0.7),
                ),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ),

        // Close button
        IconButton(
          onPressed: onClose,
          icon: const Icon(Icons.close),
          style: IconButton.styleFrom(
            backgroundColor: Colors.red.withValues(alpha: 0.1),
          ),
        ),
      ],
    );
  }

  Widget _buildContentPreview(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface.withValues(alpha: 0.5),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: Theme.of(context).colorScheme.outline.withValues(alpha: 0.3),
        ),
      ),
      child: Text(
        parsedCode.content,
        style: Theme.of(
          context,
        ).textTheme.bodySmall?.copyWith(fontFamily: 'monospace'),
        maxLines: 3,
        overflow: TextOverflow.ellipsis,
      ),
    );
  }

  Widget _buildActionButtons(BuildContext context) {
    final isUrl = parsedCode.type == CodeType.url;
    final primaryAction = parsedCode.actions.first;

    return Column(
      children: [
        // Primary action - enhanced for URLs
        if (isUrl)
          Container(
            width: double.infinity,
            margin: const EdgeInsets.only(bottom: 8),
            child: ElevatedButton.icon(
              onPressed: () => onAction(primaryAction, parsedCode),
              icon: const Icon(Icons.open_in_browser, size: 20),
              label: Text(
                primaryAction,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                ),
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: Theme.of(context).colorScheme.primary,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(
                  vertical: 12,
                  horizontal: 16,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                elevation: 4,
              ),
            ),
          )
        else
          Container(
            width: double.infinity,
            margin: const EdgeInsets.only(bottom: 8),
            child: custom.NeumorphicButton(
              onPressed: () => onAction(primaryAction, parsedCode),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(_getActionIcon(primaryAction), size: 18),
                  const SizedBox(width: 8),
                  Text(
                    primaryAction,
                    style: const TextStyle(fontWeight: FontWeight.w600),
                  ),
                ],
              ),
            ),
          ),

        // Secondary actions row
        Row(
          children: [
            // Secondary actions
            if (parsedCode.actions.length > 1)
              Expanded(
                child: custom.NeumorphicButton(
                  onPressed: () => _showMoreActions(context),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(Icons.more_horiz, size: 18),
                      const SizedBox(width: 4),
                      const Text('More'),
                    ],
                  ),
                ),
              ),

            if (parsedCode.actions.length > 1) const SizedBox(width: 8),

            // Resume scan
            custom.NeumorphicButton(
              onPressed: onResumeScan,
              child: const Icon(Icons.qr_code_scanner),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildDetailView(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(CodeParser.getCodeTypeDisplayName(parsedCode.type)),
        actions: [
          IconButton(
            onPressed: () => onAction('Share', parsedCode),
            icon: const Icon(Icons.share),
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Type info
            _buildTypeInfo(context),
            const SizedBox(height: 24),

            // Content
            _buildContentSection(context),
            const SizedBox(height: 24),

            // Metadata
            if (parsedCode.metadata != null && parsedCode.metadata!.isNotEmpty)
              _buildMetadataSection(context),

            const Spacer(),

            // Action buttons
            _buildDetailActions(context),
          ],
        ),
      ),
    );
  }

  Widget _buildTypeInfo(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: _getTypeColor().withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: _getTypeColor().withValues(alpha: 0.3)),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: _getTypeColor().withValues(alpha: 0.2),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Text(
              CodeParser.getCodeTypeIcon(parsedCode.type),
              style: const TextStyle(fontSize: 24),
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  CodeParser.getCodeTypeDisplayName(parsedCode.type),
                  style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: _getTypeColor(),
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Detected at ${DateTime.now().toString().substring(11, 19)}',
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: Theme.of(
                      context,
                    ).colorScheme.onSurface.withValues(alpha: 0.6),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildContentSection(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Content',
          style: Theme.of(
            context,
          ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 8),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Theme.of(context).colorScheme.surface,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: Theme.of(
                context,
              ).colorScheme.outline.withValues(alpha: 0.3),
            ),
          ),
          child: SelectableText(
            parsedCode.content,
            style: Theme.of(
              context,
            ).textTheme.bodyMedium?.copyWith(fontFamily: 'monospace'),
          ),
        ),
      ],
    );
  }

  Widget _buildMetadataSection(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Details',
          style: Theme.of(
            context,
          ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 8),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Theme.of(context).colorScheme.surface,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: Theme.of(
                context,
              ).colorScheme.outline.withValues(alpha: 0.3),
            ),
          ),
          child: Column(
            children:
                parsedCode.metadata!.entries.map((entry) {
                  return Padding(
                    padding: const EdgeInsets.symmetric(vertical: 4),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        SizedBox(
                          width: 100,
                          child: Text(
                            entry.key,
                            style: Theme.of(
                              context,
                            ).textTheme.bodyMedium?.copyWith(
                              fontWeight: FontWeight.w600,
                              color: Theme.of(context).colorScheme.primary,
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            entry.value,
                            style: Theme.of(context).textTheme.bodyMedium,
                          ),
                        ),
                      ],
                    ),
                  );
                }).toList(),
          ),
        ),
      ],
    );
  }

  Widget _buildDetailActions(BuildContext context) {
    return Column(
      children: [
        // Primary action
        SizedBox(
          width: double.infinity,
          child: custom.NeumorphicButton(
            onPressed: () => onAction(parsedCode.actions.first, parsedCode),
            child: Text(
              parsedCode.actions.first,
              style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 16),
            ),
          ),
        ),
        const SizedBox(height: 12),

        // Secondary actions
        if (parsedCode.actions.length > 1)
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children:
                parsedCode.actions.skip(1).map((action) {
                  return custom.NeumorphicButton(
                    onPressed: () => onAction(action, parsedCode),
                    child: Text(action),
                  );
                }).toList(),
          ),
      ],
    );
  }

  IconData _getActionIcon(String action) {
    switch (action) {
      case 'Open in Browser':
        return Icons.open_in_browser;
      case 'Copy':
        return Icons.copy;
      case 'Share':
        return Icons.share;
      case 'Send Email':
        return Icons.email;
      case 'Call':
        return Icons.phone;
      case 'Connect to WiFi':
        return Icons.wifi;
      case 'Add Contact':
        return Icons.person_add;
      case 'Send SMS':
        return Icons.sms;
      case 'Add to Calendar':
        return Icons.calendar_today;
      case 'Search':
        return Icons.search;
      default:
        return Icons.touch_app;
    }
  }

  void _showMoreActions(BuildContext context) {
    showModalBottomSheet(
      context: context,
      builder:
          (context) => Container(
            padding: const EdgeInsets.all(16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  'Actions',
                  style: Theme.of(
                    context,
                  ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 16),
                ...parsedCode.actions.map((action) {
                  return ListTile(
                    leading: Icon(_getActionIcon(action)),
                    title: Text(action),
                    onTap: () {
                      Navigator.pop(context);
                      onAction(action, parsedCode);
                    },
                  );
                }),
              ],
            ),
          ),
    );
  }

  Color _getTypeColor() {
    switch (parsedCode.type) {
      case CodeType.url:
        return AppColors.info;
      case CodeType.email:
        return AppColors.warning;
      case CodeType.phone:
        return AppColors.success;
      case CodeType.wifi:
        return AppColors.hackerAccent;
      case CodeType.contact:
        return AppColors.darkAccent;
      case CodeType.sms:
        return AppColors.lightAccent;
      case CodeType.calendar:
        return AppColors.error;
      default:
        return AppColors.darkTextSecondary;
    }
  }

  Gradient _getCardGradient(ThemeData theme) {
    final color = _getTypeColor();
    return LinearGradient(
      colors: [color.withValues(alpha: 0.1), color.withValues(alpha: 0.05)],
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
    );
  }

  String _getContentPreview() {
    if (parsedCode.content.length > 50) {
      return '${parsedCode.content.substring(0, 50)}...';
    }
    return parsedCode.content;
  }
}
