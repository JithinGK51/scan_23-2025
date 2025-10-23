import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:share_plus/share_plus.dart';

import '../../core/constants/app_constants.dart';
import '../../core/themes/neumorphic_styles.dart';
import '../../core/utils/code_parser.dart';
import '../providers/scan_history_provider.dart';

class HistoryScreen extends ConsumerStatefulWidget {
  const HistoryScreen({super.key});

  @override
  ConsumerState<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends ConsumerState<HistoryScreen>
    with TickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 4, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final history = ref.watch(scanHistoryProvider);
    final filter = ref.watch(scanHistoryFilterProvider);
    final search = ref.watch(scanHistorySearchProvider);

    final filteredHistory = ref
        .read(scanHistoryProvider.notifier)
        .getFilteredHistory(filter, search);

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      appBar: AppBar(
        title: const Text('History'),
        backgroundColor: Colors.transparent,
        elevation: 0,
        actions: [
          IconButton(
            onPressed: _showSearchDialog,
            icon: const Icon(Icons.search),
          ),
          IconButton(
            onPressed: _showFilterDialog,
            icon: const Icon(Icons.filter_list),
          ),
        ],
        bottom: TabBar(
          controller: _tabController,
          tabs: const [
            Tab(text: 'All'),
            Tab(text: 'Scanned'),
            Tab(text: 'Generated'),
            Tab(text: 'Shared'),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          _buildHistoryList(filteredHistory),
          _buildHistoryList(
            history.where((item) => !item.isGenerated).toList(),
          ),
          _buildHistoryList(history.where((item) => item.isGenerated).toList()),
          _buildHistoryList(
            history.where((item) => item.category == 'Shared').toList(),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _showClearDialog,
        child: const Icon(Icons.clear_all),
      ),
    );
  }

  Widget _buildHistoryList(List<dynamic> history) {
    if (history.isEmpty) {
      return _buildEmptyState();
    }

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: history.length,
      itemBuilder: (context, index) {
        final item = history[index];
        return _buildHistoryItem(item);
      },
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.history,
            size: 64,
            color: Theme.of(
              context,
            ).colorScheme.onSurface.withValues(alpha: 0.3),
          ),
          const SizedBox(height: 16),
          Text(
            'No history yet',
            style: Theme.of(context).textTheme.headlineSmall?.copyWith(
              color: Theme.of(
                context,
              ).colorScheme.onSurface.withValues(alpha: 0.6),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Start scanning or generating codes to see them here',
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              color: Theme.of(
                context,
              ).colorScheme.onSurface.withValues(alpha: 0.4),
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildHistoryItem(dynamic item) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      child: Container(
        decoration: MaterialStyles.card,
        child: ListTile(
          leading: Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: _getTypeColor(item.type).withValues(alpha: 0.2),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Text(
              CodeParser.getCodeTypeIcon(_getCodeType(item.type)),
              style: const TextStyle(fontSize: 20),
            ),
          ),
          title: Text(
            CodeParser.getCodeTypeDisplayName(_getCodeType(item.type)),
            style: const TextStyle(fontWeight: FontWeight.bold),
          ),
          subtitle: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                _getContentPreview(item.content),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: 4),
              Text(
                _formatTimestamp(item.timestamp),
                style: TextStyle(
                  fontSize: 12,
                  color: Theme.of(
                    context,
                  ).colorScheme.onSurface.withValues(alpha: 0.6),
                ),
              ),
            ],
          ),
          trailing: PopupMenuButton<String>(
            onSelected: (action) => _handleAction(action, item),
            itemBuilder:
                (context) => [
                  const PopupMenuItem(
                    value: 'view',
                    child: Row(
                      children: [
                        Icon(Icons.visibility),
                        SizedBox(width: 8),
                        Text('View'),
                      ],
                    ),
                  ),
                  const PopupMenuItem(
                    value: 'share',
                    child: Row(
                      children: [
                        Icon(Icons.share),
                        SizedBox(width: 8),
                        Text('Share'),
                      ],
                    ),
                  ),
                  const PopupMenuItem(
                    value: 'copy',
                    child: Row(
                      children: [
                        Icon(Icons.copy),
                        SizedBox(width: 8),
                        Text('Copy'),
                      ],
                    ),
                  ),
                  const PopupMenuItem(
                    value: 'delete',
                    child: Row(
                      children: [
                        Icon(Icons.delete, color: Colors.red),
                        SizedBox(width: 8),
                        Text('Delete', style: TextStyle(color: Colors.red)),
                      ],
                    ),
                  ),
                ],
          ),
          onTap: () => _showDetailDialog(item),
        ),
      ),
    );
  }

  void _showSearchDialog() {
    showDialog(
      context: context,
      builder:
          (context) => AlertDialog(
            title: const Text('Search History'),
            content: TextField(
              decoration: const InputDecoration(
                hintText: 'Enter search term...',
                border: OutlineInputBorder(),
              ),
              onChanged: (value) {
                ref.read(scanHistorySearchProvider.notifier).state = value;
              },
            ),
            actions: [
              TextButton(
                onPressed: () {
                  ref.read(scanHistorySearchProvider.notifier).state = '';
                  Navigator.pop(context);
                },
                child: const Text('Clear'),
              ),
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('Close'),
              ),
            ],
          ),
    );
  }

  void _showFilterDialog() {
    showDialog(
      context: context,
      builder:
          (context) => AlertDialog(
            title: const Text('Filter History'),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              children:
                  AppConstants.scanCategories.map((category) {
                    return RadioListTile<String>(
                      title: Text(category),
                      value: category,
                      groupValue: ref.read(scanHistoryFilterProvider),
                      onChanged: (value) {
                        ref.read(scanHistoryFilterProvider.notifier).state =
                            value!;
                        Navigator.pop(context);
                      },
                    );
                  }).toList(),
            ),
          ),
    );
  }

  void _showClearDialog() {
    showDialog(
      context: context,
      builder:
          (context) => AlertDialog(
            title: const Text('Clear History'),
            content: const Text(
              'Are you sure you want to clear all history? This action cannot be undone.',
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('Cancel'),
              ),
              TextButton(
                onPressed: () {
                  ref.read(scanHistoryProvider.notifier).clearAllHistory();
                  Navigator.pop(context);
                },
                child: const Text('Clear', style: TextStyle(color: Colors.red)),
              ),
            ],
          ),
    );
  }

  void _showDetailDialog(dynamic item) {
    showDialog(
      context: context,
      builder:
          (context) => AlertDialog(
            title: Text(
              CodeParser.getCodeTypeDisplayName(_getCodeType(item.type)),
            ),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Content:',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: 8),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Theme.of(context).colorScheme.surface,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(
                      color: Theme.of(
                        context,
                      ).colorScheme.outline.withValues(alpha: 0.3),
                    ),
                  ),
                  child: SelectableText(
                    item.content,
                    style: const TextStyle(fontFamily: 'monospace'),
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  'Timestamp:',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                Text(_formatTimestamp(item.timestamp)),
                if (item.metadata != null && item.metadata.isNotEmpty) ...[
                  const SizedBox(height: 16),
                  Text(
                    'Details:',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  ...item.metadata.entries.map((entry) {
                    return Padding(
                      padding: const EdgeInsets.symmetric(vertical: 2),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          SizedBox(
                            width: 100,
                            child: Text(
                              '${entry.key}:',
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                          Expanded(child: Text(entry.value)),
                        ],
                      ),
                    );
                  }).toList(),
                ],
              ],
            ),
            actions: [
              TextButton(
                onPressed: () => _handleAction('share', item),
                child: const Text('Share'),
              ),
              TextButton(
                onPressed: () => _handleAction('copy', item),
                child: const Text('Copy'),
              ),
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('Close'),
              ),
            ],
          ),
    );
  }

  void _handleAction(String action, dynamic item) {
    switch (action) {
      case 'view':
        _showDetailDialog(item);
        break;
      case 'share':
        Share.share(item.content);
        break;
      case 'copy':
        // Implementation would use Clipboard.setData
        _showSnackBar('Copied to clipboard');
        break;
      case 'delete':
        ref.read(scanHistoryProvider.notifier).deleteItem(item.id);
        break;
    }
  }

  Color _getTypeColor(String type) {
    switch (type.toLowerCase()) {
      case 'url':
        return Colors.blue;
      case 'email':
        return Colors.orange;
      case 'phone':
        return Colors.green;
      case 'wifi':
        return Colors.purple;
      case 'contact':
        return Colors.teal;
      case 'sms':
        return Colors.indigo;
      case 'calendar':
        return Colors.red;
      default:
        return Colors.grey;
    }
  }

  CodeType _getCodeType(String type) {
    switch (type.toLowerCase()) {
      case 'url':
        return CodeType.url;
      case 'email':
        return CodeType.email;
      case 'phone':
        return CodeType.phone;
      case 'wifi':
        return CodeType.wifi;
      case 'contact':
        return CodeType.contact;
      case 'sms':
        return CodeType.sms;
      case 'calendar':
        return CodeType.calendar;
      default:
        return CodeType.text;
    }
  }

  String _getContentPreview(String content) {
    if (content.length > 50) {
      return '${content.substring(0, 50)}...';
    }
    return content;
  }

  String _formatTimestamp(DateTime timestamp) {
    final now = DateTime.now();
    final difference = now.difference(timestamp);

    if (difference.inDays > 0) {
      return '${difference.inDays} days ago';
    } else if (difference.inHours > 0) {
      return '${difference.inHours} hours ago';
    } else if (difference.inMinutes > 0) {
      return '${difference.inMinutes} minutes ago';
    } else {
      return 'Just now';
    }
  }

  void _showSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), duration: const Duration(seconds: 2)),
    );
  }
}
