
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:app_icons/app_icons.dart';
import 'package:image_picker/image_picker.dart';

import '../l10n/s.dart';
import '../services/qr_login_service.dart';
import '../services/toast_service.dart';
import 'package:m3e_ui/m3e_ui.dart';

/// 待登录设备:扫描另一台已登录设备展示的登录二维码。
///
/// 从相册或截图选取二维码，在本机解码。
class QrLoginScanPage extends StatefulWidget {
  const QrLoginScanPage({super.key});

  @override
  State<QrLoginScanPage> createState() => _QrLoginScanPageState();
}

class _QrLoginScanPageState extends State<QrLoginScanPage> {
  bool _handling = false;
  String? _statusMessage;

  Future<void> _pickFromGallery() async {
    if (_handling) return;
    try {
      final file = await ImagePicker().pickImage(source: ImageSource.gallery);
      if (!mounted || file == null) return;
      setState(() => _statusMessage = S.current.login_qrDecodingImage);
      final bytes = await file.readAsBytes();
      final raw = await QrLoginService.instance.decodeQrFromImageBytes(bytes);
      if (!mounted) return;
      if (raw == null || raw.isEmpty) {
        ToastService.showError(S.current.login_qrNoCodeInImage);
        setState(() => _statusMessage = null);
        return;
      }
      await _completeWithRaw(raw);
    } catch (e) {
      debugPrint('[QrLoginScan] 相册选图失败: $e');
      if (mounted) {
        ToastService.showError(S.current.login_qrScanFailed);
        setState(() => _statusMessage = null);
      }
    }
  }

  Future<void> _completeWithRaw(String raw) async {
    if (_handling) return;
    setState(() {
      _handling = true;
      _statusMessage = S.current.login_qrLoggingIn;
    });

    try {
      await QrLoginService.instance.loginWithScannedContent(raw);
      if (!mounted) return;
      ToastService.showSuccess(S.current.login_qrSuccess);
      Navigator.of(context).pop(true);
    } on QrLoginException catch (e) {
      if (!mounted) return;
      ToastService.showError(e.message);
      setState(() {
        _handling = false;
        _statusMessage = null;
      });
    } catch (e) {
      debugPrint('[QrLoginScan] 登录失败: $e');
      if (!mounted) return;
      ToastService.showError(S.current.login_qrScanFailed);
      setState(() {
        _handling = false;
        _statusMessage = null;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: Text(context.l10n.login_qrScanTitle),
      ),
      body: Stack(
        fit: StackFit.expand,
        children: [
          _buildGalleryOnlyBody(theme, scheme),
          if (_handling || _statusMessage != null)
            ColoredBox(
              color: Colors.black.withValues(alpha: 0.45),
              child: Center(
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 28,
                    vertical: 24,
                  ),
                  decoration: BoxDecoration(
                    color: scheme.surface,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const LoadingSpinner(),
                      if (_statusMessage != null) ...[
                        const SizedBox(height: 16),
                        Text(_statusMessage!, style: theme.textTheme.bodyMedium),
                      ],
                    ],
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildGalleryOnlyBody(ThemeData theme, ColorScheme scheme) {
    return SafeArea(
      child: Center(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 28),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Symbols.qr_code_scanner_rounded,
                size: 72,
                color: scheme.primary,
              ),
              const SizedBox(height: 20),
              Text(
                context.l10n.login_qrGalleryOnlyHint,
                textAlign: TextAlign.center,
                style: theme.textTheme.bodyLarge,
              ),
              const SizedBox(height: 28),
              FilledButton.icon(
                onPressed: _handling ? null : _pickFromGallery,
                icon: const Icon(Symbols.photo_library_rounded),
                label: Text(context.l10n.login_qrPickImage),
                style: FilledButton.styleFrom(
                  minimumSize: const Size(220, 52),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
