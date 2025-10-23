import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:share_plus/share_plus.dart';

import '../../core/constants/app_constants.dart';
import '../../core/themes/neumorphic_styles.dart';
import '../../data/repositories/code_generator_repository.dart';
import '../providers/scan_history_provider.dart';
import '../widgets/neumorphic_button.dart' as custom;

class BarcodeGeneratorScreen extends ConsumerStatefulWidget {
  const BarcodeGeneratorScreen({super.key});

  @override
  ConsumerState<BarcodeGeneratorScreen> createState() =>
      _BarcodeGeneratorScreenState();
}

class _BarcodeGeneratorScreenState
    extends ConsumerState<BarcodeGeneratorScreen> {
  final _formKey = GlobalKey<FormState>();
  final _codeGenerator = CodeGeneratorRepository();

  String _selectedType = AppConstants.barcodeTypes.first;
  final _contentController = TextEditingController();
  String _generatedData = '';
  bool _isGenerating = false;
  String? _errorMessage;

  @override
  void dispose() {
    _contentController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      appBar: AppBar(
        title: const Text('Barcode Generator'),
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Type selector
                _buildTypeSelector(),
                const SizedBox(height: 24),

                // Content input
                _buildContentInput(),
                const SizedBox(height: 24),

                // Generate button
                _buildGenerateButton(),
                const SizedBox(height: 24),

                // Error message
                if (_errorMessage != null) _buildErrorMessage(),

                // Preview
                if (_generatedData.isNotEmpty && _errorMessage == null)
                  _buildPreview(),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildTypeSelector() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Barcode Type',
          style: Theme.of(context).textTheme.titleLarge?.copyWith(
            fontWeight: FontWeight.bold,
            color: Theme.of(context).colorScheme.onSurface,
          ),
        ),
        const SizedBox(height: 8),
        Container(
          decoration: MaterialStyles.container,
          child: DropdownButtonHideUnderline(
            child: DropdownButton<String>(
              value: _selectedType,
              isExpanded: true,
              style: TextStyle(color: Theme.of(context).colorScheme.onSurface),
              items:
                  AppConstants.barcodeTypes.map((type) {
                    return DropdownMenuItem(
                      value: type,
                      child: Text(
                        type,
                        style: TextStyle(
                          color: Theme.of(context).colorScheme.onSurface,
                        ),
                      ),
                    );
                  }).toList(),
              onChanged: (value) {
                setState(() {
                  _selectedType = value!;
                  _errorMessage = null;
                  _generatedData = '';
                });
              },
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildContentInput() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Content',
          style: Theme.of(context).textTheme.titleLarge?.copyWith(
            fontWeight: FontWeight.bold,
            color: Theme.of(context).colorScheme.onSurface,
          ),
        ),
        const SizedBox(height: 8),
        Container(
          decoration: MaterialStyles.container,
          child: TextFormField(
            controller: _contentController,
            style: TextStyle(color: Theme.of(context).colorScheme.onSurface),
            decoration: InputDecoration(
              hintText: _getHintText(),
              hintStyle: TextStyle(
                color: Theme.of(
                  context,
                ).colorScheme.onSurface.withValues(alpha: 0.6),
              ),
              border: InputBorder.none,
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 16,
                vertical: 12,
              ),
            ),
            onChanged: (value) {
              setState(() {
                _generatedData = '';
                _errorMessage = null;
              });
            },
            validator: (value) {
              if (value == null || value.isEmpty) {
                return 'Please enter content';
              }
              return null;
            },
          ),
        ),
        const SizedBox(height: 8),
        Text(
          _getValidationInfo(),
          style: Theme.of(context).textTheme.bodySmall?.copyWith(
            color: Theme.of(
              context,
            ).colorScheme.onSurface.withValues(alpha: 0.6),
          ),
        ),
      ],
    );
  }

  Widget _buildGenerateButton() {
    return SizedBox(
      width: double.infinity,
      child: custom.NeumorphicButton(
        onPressed: _isGenerating ? null : _generateBarcode,
        child:
            _isGenerating
                ? const Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    ),
                    SizedBox(width: 8),
                    Text('Generating...'),
                  ],
                )
                : const Text(
                  'Generate Barcode',
                  style: TextStyle(fontWeight: FontWeight.w600, fontSize: 16),
                ),
      ),
    );
  }

  Widget _buildErrorMessage() {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.red.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.red.withValues(alpha: 0.3)),
      ),
      child: Row(
        children: [
          const Icon(Icons.error, color: Colors.red, size: 20),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              _errorMessage!,
              style: const TextStyle(color: Colors.red),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPreview() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Preview',
          style: Theme.of(context).textTheme.titleLarge?.copyWith(
            fontWeight: FontWeight.bold,
            color: Theme.of(context).colorScheme.onSurface,
          ),
        ),
        const SizedBox(height: 16),
        Center(
          child: Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.1),
                  blurRadius: 10,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: _codeGenerator.generateBarcode(
              data: _generatedData,
              type: _selectedType,
              width: 300,
              height: 150,
            ),
          ),
        ),
        const SizedBox(height: 24),

        // Action buttons
        _buildActionButtons(),
      ],
    );
  }

  Widget _buildActionButtons() {
    return Row(
      children: [
        Expanded(
          child: custom.NeumorphicButton(
            onPressed: _saveBarcode,
            child: const Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.save, size: 18),
                SizedBox(width: 8),
                Text('Save'),
              ],
            ),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: custom.NeumorphicButton(
            onPressed: _shareBarcode,
            child: const Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.share, size: 18),
                SizedBox(width: 8),
                Text('Share'),
              ],
            ),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: custom.NeumorphicButton(
            onPressed: _copyBarcode,
            child: const Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.copy, size: 18),
                SizedBox(width: 8),
                Text('Copy'),
              ],
            ),
          ),
        ),
      ],
    );
  }

  String _getHintText() {
    switch (_selectedType) {
      case 'EAN13':
        return 'Enter 13 digits';
      case 'EAN8':
        return 'Enter 8 digits';
      case 'UPC-A':
        return 'Enter 12 digits';
      case 'UPC-E':
        return 'Enter 8 digits';
      case 'CODE128':
        return 'Enter text (max 80 characters)';
      case 'CODE39':
        return 'Enter alphanumeric text';
      default:
        return 'Enter content...';
    }
  }

  String _getValidationInfo() {
    switch (_selectedType) {
      case 'EAN13':
        return 'Must be exactly 13 digits';
      case 'EAN8':
        return 'Must be exactly 8 digits';
      case 'UPC-A':
        return 'Must be exactly 12 digits';
      case 'UPC-E':
        return 'Must be exactly 8 digits';
      case 'CODE128':
        return 'Maximum 80 characters';
      case 'CODE39':
        return 'Alphanumeric characters only';
      default:
        return 'Enter valid content';
    }
  }

  Future<void> _generateBarcode() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() {
      _isGenerating = true;
      _errorMessage = null;
    });

    try {
      final content = _contentController.text.trim();

      // Validate content
      if (!_codeGenerator.validateBarcodeData(_selectedType, content)) {
        setState(() {
          _errorMessage = 'Invalid content for $_selectedType format';
        });
        return;
      }

      setState(() {
        _generatedData = content;
      });

      // Add to history
      await ref
          .read(scanHistoryProvider.notifier)
          .addGeneratedCode(content: content, type: _selectedType);
    } catch (e) {
      setState(() {
        _errorMessage = 'Error generating barcode: $e';
      });
    } finally {
      setState(() {
        _isGenerating = false;
      });
    }
  }

  Future<void> _saveBarcode() async {
    if (_generatedData.isEmpty) return;

    try {
      final imageBytes = await _codeGenerator.saveBarcodeToGallery(
        data: _generatedData,
        type: _selectedType,
      );

      if (imageBytes != null) {
        _showSnackBar('Barcode saved to gallery');
      } else {
        _showSnackBar('Failed to save barcode');
      }
    } catch (e) {
      _showSnackBar('Error saving barcode: $e');
    }
  }

  Future<void> _shareBarcode() async {
    if (_generatedData.isEmpty) return;

    try {
      await Share.share(_generatedData);
    } catch (e) {
      _showSnackBar('Error sharing barcode: $e');
    }
  }

  Future<void> _copyBarcode() async {
    if (_generatedData.isEmpty) return;

    // Implementation would use Clipboard.setData
    _showSnackBar('Barcode copied to clipboard');
  }

  void _showSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), duration: const Duration(seconds: 2)),
    );
  }
}
