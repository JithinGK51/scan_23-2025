import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:share_plus/share_plus.dart';

import '../../core/constants/app_constants.dart';
import '../../core/themes/neumorphic_styles.dart';
import '../../data/repositories/code_generator_repository.dart';
import '../providers/scan_history_provider.dart';
import '../widgets/neumorphic_button.dart' as custom;

class QRGeneratorScreen extends ConsumerStatefulWidget {
  const QRGeneratorScreen({super.key});

  @override
  ConsumerState<QRGeneratorScreen> createState() => _QRGeneratorScreenState();
}

class _QRGeneratorScreenState extends ConsumerState<QRGeneratorScreen>
    with TickerProviderStateMixin {
  final _formKey = GlobalKey<FormState>();
  final _codeGenerator = CodeGeneratorRepository();

  String _selectedType = AppConstants.qrTypes.first;
  final Map<String, TextEditingController> _controllers = {};
  String _generatedData = '';
  bool _isGenerating = false;
  late AnimationController _animationController;
  late Animation<double> _scaleAnimation;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 500),
      vsync: this,
    );
    _scaleAnimation = Tween<double>(begin: 0.8, end: 1.0).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.elasticOut),
    );
    _initializeControllers();
  }

  @override
  void dispose() {
    _animationController.dispose();
    for (final controller in _controllers.values) {
      controller.dispose();
    }
    super.dispose();
  }

  void _initializeControllers() {
    for (final type in AppConstants.qrTypes) {
      _controllers[type] = TextEditingController();
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      appBar: AppBar(
        title: const Text('QR Generator'),
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Type selector
              _buildTypeSelector(),
              const SizedBox(height: 24),

              // Form fields
              _buildFormFields(),
              const SizedBox(height: 24),

              // Generate button
              _buildGenerateButton(),
              const SizedBox(height: 24),

              // Preview
              if (_generatedData.isNotEmpty) _buildPreview(),
            ],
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
          'QR Code Type',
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
                  AppConstants.qrTypes.map((type) {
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
                });
              },
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildFormFields() {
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
        _buildInputField(),
        if (_selectedType == 'Contact') _buildContactFields(),
        if (_selectedType == 'WiFi') _buildWiFiFields(),
        if (_selectedType == 'Location') _buildLocationFields(),
        if (_selectedType == 'Calendar') _buildCalendarFields(),
        if (_selectedType == 'SMS') _buildSMSFields(),
      ],
    );
  }

  Widget _buildInputField() {
    return Container(
      decoration: MaterialStyles.container,
      child: TextFormField(
        controller: _controllers[_selectedType],
        decoration: InputDecoration(
          hintText: _getHintText(),
          border: InputBorder.none,
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 16,
            vertical: 12,
          ),
        ),
        maxLines: _selectedType == 'Text' ? 3 : 1,
        onChanged: (value) {
          setState(() {
            _generatedData = '';
          });
        },
      ),
    );
  }

  Widget _buildContactFields() {
    return Column(
      children: [
        const SizedBox(height: 16),
        _buildFieldRow('Name', 'contact_name'),
        const SizedBox(height: 12),
        _buildFieldRow('Phone', 'contact_phone'),
        const SizedBox(height: 12),
        _buildFieldRow('Email', 'contact_email'),
        const SizedBox(height: 12),
        _buildFieldRow('Organization', 'contact_org'),
      ],
    );
  }

  Widget _buildWiFiFields() {
    return Column(
      children: [
        const SizedBox(height: 16),
        _buildFieldRow('SSID', 'wifi_ssid'),
        const SizedBox(height: 12),
        _buildFieldRow('Password', 'wifi_password'),
        const SizedBox(height: 12),
        _buildFieldRow('Security', 'wifi_security'),
        const SizedBox(height: 12),
        _buildFieldRow('Hidden', 'wifi_hidden'),
      ],
    );
  }

  Widget _buildLocationFields() {
    return Column(
      children: [
        const SizedBox(height: 16),
        _buildFieldRow('Latitude', 'location_lat'),
        const SizedBox(height: 12),
        _buildFieldRow('Longitude', 'location_lng'),
        const SizedBox(height: 12),
        _buildFieldRow('Label', 'location_label'),
      ],
    );
  }

  Widget _buildCalendarFields() {
    return Column(
      children: [
        const SizedBox(height: 16),
        _buildFieldRow('Title', 'calendar_title'),
        const SizedBox(height: 12),
        _buildFieldRow('Start Date', 'calendar_start'),
        const SizedBox(height: 12),
        _buildFieldRow('End Date', 'calendar_end'),
        const SizedBox(height: 12),
        _buildFieldRow('Location', 'calendar_location'),
        const SizedBox(height: 12),
        _buildFieldRow('Description', 'calendar_description'),
      ],
    );
  }

  Widget _buildSMSFields() {
    return Column(
      children: [
        const SizedBox(height: 16),
        _buildFieldRow('Phone Number', 'sms_phone'),
        const SizedBox(height: 12),
        _buildFieldRow('Message', 'sms_message'),
      ],
    );
  }

  Widget _buildFieldRow(String label, String key) {
    if (!_controllers.containsKey(key)) {
      _controllers[key] = TextEditingController();
    }

    return Row(
      children: [
        SizedBox(
          width: 100,
          child: Text(
            label,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              fontWeight: FontWeight.w500,
              color: Theme.of(context).colorScheme.onSurface,
            ),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Container(
            decoration: MaterialStyles.container,
            child: TextFormField(
              controller: _controllers[key],
              style: TextStyle(color: Theme.of(context).colorScheme.onSurface),
              decoration: InputDecoration(
                border: InputBorder.none,
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 8,
                ),
                hintStyle: TextStyle(
                  color: Theme.of(
                    context,
                  ).colorScheme.onSurface.withValues(alpha: 0.6),
                ),
              ),
              onChanged: (value) {
                setState(() {
                  _generatedData = '';
                });
              },
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildGenerateButton() {
    return SizedBox(
      width: double.infinity,
      child: custom.NeumorphicButton(
        onPressed: _isGenerating ? null : _generateQRCode,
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
                  'Generate QR Code',
                  style: TextStyle(fontWeight: FontWeight.w600, fontSize: 16),
                ),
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
          child: AnimatedBuilder(
            animation: _scaleAnimation,
            builder: (context, child) {
              return Transform.scale(
                scale: _scaleAnimation.value,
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
                  child: _codeGenerator.generateQRCode(
                    data: _generatedData,
                    type: _selectedType,
                    size: 200,
                  ),
                ),
              );
            },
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
            onPressed: _saveQRCode,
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
            onPressed: _shareQRCode,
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
            onPressed: _copyQRCode,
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
      case 'URL':
        return 'https://example.com';
      case 'Text':
        return 'Enter your text here...';
      case 'Phone':
        return '+1234567890';
      case 'Email':
        return 'example@email.com';
      default:
        return 'Enter content...';
    }
  }

  Future<void> _generateQRCode() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() {
      _isGenerating = true;
    });

    try {
      final parameters = _getParameters();
      final data = _codeGenerator.generateQRData(
        type: _selectedType,
        parameters: parameters,
      );

      if (data.isEmpty) {
        _showSnackBar('Please enter valid content');
        return;
      }

      setState(() {
        _generatedData = data;
      });

      await _animationController.forward();

      // Add to history
      await ref
          .read(scanHistoryProvider.notifier)
          .addGeneratedCode(content: data, type: _selectedType);
    } catch (e) {
      _showSnackBar('Error generating QR code: $e');
    } finally {
      setState(() {
        _isGenerating = false;
      });
    }
  }

  Map<String, String> _getParameters() {
    final parameters = <String, String>{};

    switch (_selectedType) {
      case 'URL':
        parameters['url'] = _controllers[_selectedType]!.text;
        break;
      case 'Text':
        parameters['text'] = _controllers[_selectedType]!.text;
        break;
      case 'Phone':
        parameters['phone'] = _controllers[_selectedType]!.text;
        break;
      case 'Email':
        parameters['email'] = _controllers[_selectedType]!.text;
        break;
      case 'Contact':
        parameters['name'] = _controllers['contact_name']?.text ?? '';
        parameters['phone'] = _controllers['contact_phone']?.text ?? '';
        parameters['email'] = _controllers['contact_email']?.text ?? '';
        parameters['organization'] = _controllers['contact_org']?.text ?? '';
        break;
      case 'WiFi':
        parameters['ssid'] = _controllers['wifi_ssid']?.text ?? '';
        parameters['password'] = _controllers['wifi_password']?.text ?? '';
        parameters['security'] = _controllers['wifi_security']?.text ?? 'WPA';
        parameters['hidden'] = _controllers['wifi_hidden']?.text ?? 'false';
        break;
      case 'Location':
        parameters['latitude'] = _controllers['location_lat']?.text ?? '';
        parameters['longitude'] = _controllers['location_lng']?.text ?? '';
        parameters['label'] = _controllers['location_label']?.text ?? '';
        break;
      case 'Calendar':
        parameters['title'] = _controllers['calendar_title']?.text ?? '';
        parameters['start'] = _controllers['calendar_start']?.text ?? '';
        parameters['end'] = _controllers['calendar_end']?.text ?? '';
        parameters['location'] = _controllers['calendar_location']?.text ?? '';
        parameters['description'] =
            _controllers['calendar_description']?.text ?? '';
        break;
      case 'SMS':
        parameters['phone'] = _controllers['sms_phone']?.text ?? '';
        parameters['message'] = _controllers['sms_message']?.text ?? '';
        break;
    }

    return parameters;
  }

  Future<void> _saveQRCode() async {
    if (_generatedData.isEmpty) return;

    try {
      final imageBytes = await _codeGenerator.saveQRCodeToGallery(
        data: _generatedData,
        type: _selectedType,
      );

      if (imageBytes != null) {
        _showSnackBar('QR code saved to gallery');
      } else {
        _showSnackBar('Failed to save QR code');
      }
    } catch (e) {
      _showSnackBar('Error saving QR code: $e');
    }
  }

  Future<void> _shareQRCode() async {
    if (_generatedData.isEmpty) return;

    try {
      await Share.share(_generatedData);
    } catch (e) {
      _showSnackBar('Error sharing QR code: $e');
    }
  }

  Future<void> _copyQRCode() async {
    if (_generatedData.isEmpty) return;

    await Clipboard.setData(ClipboardData(text: _generatedData));
    _showSnackBar('QR code data copied to clipboard');
  }

  void _showSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), duration: const Duration(seconds: 2)),
    );
  }
}
