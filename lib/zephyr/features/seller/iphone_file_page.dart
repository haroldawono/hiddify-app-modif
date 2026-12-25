import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/services.dart';
import 'package:hiddify/core/localization/translations.dart';
import 'package:hiddify/utils/uri_utils.dart';
import 'package:hiddify/zephyr/core/zephyr_config.dart';
import 'package:hiddify/zephyr/core/zephyr_responsive.dart';
import 'package:hiddify/zephyr/core/zephyr_theme.dart';
import 'package:hiddify/zephyr/data/activation_service_providers.dart';
import 'package:hiddify/zephyr/data/iphone_file_service.dart';
import 'package:hiddify/zephyr/data/zephyr_api_client.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:path_provider/path_provider.dart';
import 'package:url_launcher/url_launcher.dart';

/// Génération d'un NPVS v6 à clé destinataire par l'API Zéphyr.
/// La clé NPV Tunnel Creator reste exclusivement sur le serveur.
class IphoneFilePage extends ConsumerStatefulWidget {
  const IphoneFilePage({super.key, required this.token, this.creatorName = '', this.clientName = ''});

  final String token;
  final String creatorName;
  final String clientName;

  @override
  ConsumerState<IphoneFilePage> createState() => _IphoneFilePageState();
}

class _IphoneFilePageState extends ConsumerState<IphoneFilePage> {
  final _clientName = TextEditingController();
  final _rewardName = TextEditingController();
  final _creatorMessage = TextEditingController();
  final _quota = TextEditingController();
  final _duration = TextEditingController(text: '30');
  final _publicKey = TextEditingController();

  Uint8List? _generated;
  String? _generatedName;
  String? _activationKey;
  String? _deviceCode;
  String? _activationUrl;
  String? _generatedClient;
  double? _generatedQuota;
  int? _generatedDays;
  bool _busy = false;

  bool get _hasWhatsApp => ZephyrConfig.supportWhatsApp.isNotEmpty;

  @override
  void initState() {
    super.initState();
    if (widget.clientName.isNotEmpty) {
      _clientName.text = widget.clientName;
      _rewardName.text = widget.clientName;
    }
    if (widget.creatorName.isNotEmpty) _creatorMessage.text = widget.creatorName;
  }

  @override
  void dispose() {
    _clientName.dispose();
    _rewardName.dispose();
    _creatorMessage.dispose();
    _quota.dispose();
    _duration.dispose();
    _publicKey.dispose();
    super.dispose();
  }

  void _say(String text) {
    if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));
  }

  void _discardGenerated() {
    if (_generated == null || !mounted) return;
    setState(() {
      _generated = null;
      _generatedName = null;
      _activationKey = null;
      _deviceCode = null;
      _activationUrl = null;
      _generatedClient = null;
      _generatedQuota = null;
      _generatedDays = null;
    });
  }

  Future<void> _openWhatsAppKeyHelp() async {
    final uri = Uri.tryParse(ZephyrConfig.supportWhatsApp);
    if (uri == null) return;
    try {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    } catch (_) {
      // Le lien d'assistance est facultatif; son indisponibilité ne bloque pas la vente.
    }
  }

  String _fileName(String client) {
    var cleaned = client.trim().replaceAll(RegExp('[^A-Za-z0-9À-ÿ-]+'), '-').replaceAll(RegExp('-+'), '-');
    while (cleaned.startsWith('-')) {
      cleaned = cleaned.substring(1);
    }
    while (cleaned.endsWith('-')) {
      cleaned = cleaned.substring(0, cleaned.length - 1);
    }
    return 'zephyr-${cleaned.isEmpty ? 'client-iphone' : cleaned}.npvs';
  }

  Future<void> _generate() async {
    if (_busy) return;
    final texts = ref.read(translationsProvider).requireValue.pages.zephyrIphoneFile;
    final client = _clientName.text.trim();
    if (client.isEmpty) {
      _say(texts.missingClientName);
      return;
    }
    final publicKey = _publicKey.text.trim();
    if (publicKey.isEmpty) {
      _say(texts.missingPublicKey);
      return;
    }
    final quotaText = _quota.text.trim().replaceAll(',', '.');
    final quota = double.tryParse(quotaText);
    if (quota == null || !quota.isFinite || quota <= 0 || quota > 1000) {
      _say(texts.invalidQuota);
      return;
    }
    final days = int.tryParse(_duration.text.trim());
    if (days == null || days < 1 || days > 3650) {
      _say(texts.invalidDuration);
      return;
    }
    if (widget.token.trim().isEmpty) {
      _say(texts.missingToken);
      return;
    }

    setState(() => _busy = true);
    try {
      final service = IphoneFileService(api: ref.read(zephyrApiClientProvider));
      final artifact = await service.create(
        token: widget.token,
        clientName: client,
        rewardName: _rewardName.text.trim().isEmpty ? client : _rewardName.text.trim(),
        creatorMessage: _creatorMessage.text.trim(),
        recipientPublicKey: publicKey,
        quotaGb: quota,
        durationDays: days,
      );
      if (!mounted) return;
      setState(() {
        _generated = artifact.bytes;
        _generatedName = _fileName(client);
        _activationKey = artifact.activationKey;
        _deviceCode = artifact.deviceCode;
        _activationUrl = artifact.activationUrl;
        _generatedClient = client;
        _generatedQuota = quota;
        _generatedDays = days;
      });
      _say(texts.generatedFor(client: client));
    } on ZephyrApiException catch (e) {
      _say(e.message);
    } on ZephyrNetworkException catch (e) {
      _say(e.message);
    } on FormatException {
      _say(texts.generationFailed);
    } catch (_) {
      _say(texts.generationFailed);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  String _activationMessage() {
    final key = _activationKey ?? '';
    final code = _deviceCode ?? '';
    final name = _generatedClient ?? _clientName.text.trim();
    final quota = _generatedQuota;
    final days = _generatedDays;
    return <String>[
      'Zéphyr — accès iPhone pour $name',
      if (_activationUrl != null) 'Activation : $_activationUrl',
      'Clé : $key',
      'Code appareil : $code',
      if (quota != null && days != null) 'Forfait : $quota Go · $days jours',
      'L’accès démarre lorsque le client active sa clé.',
    ].join('\n');
  }

  Future<void> _shareGenerated() async {
    final bytes = _generated;
    final name = _generatedName;
    if (bytes == null || name == null || _busy) return;
    setState(() => _busy = true);
    try {
      final dir = await getTemporaryDirectory();
      final file = File('${dir.path}/$name');
      await file.writeAsBytes(bytes, flush: true);
      final shared = await UriUtils.tryShareFile(
        file.uri,
        mimeType: 'application/octet-stream',
        subject: name,
        text: _activationMessage(),
      );
      if (!shared) _say(ref.read(translationsProvider).requireValue.pages.zephyrIphoneFile.shareFailure);
    } catch (_) {
      _say(ref.read(translationsProvider).requireValue.pages.zephyrIphoneFile.shareUnavailable);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _saveGenerated() async {
    final bytes = _generated;
    final name = _generatedName;
    if (bytes == null || name == null || _busy) return;
    setState(() => _busy = true);
    try {
      final saved = await FilePicker.saveFile(fileName: name, bytes: bytes);
      if (saved != null && mounted) {
        _say(ref.read(translationsProvider).requireValue.pages.zephyrIphoneFile.saved);
      }
    } catch (_) {
      _say(ref.read(translationsProvider).requireValue.pages.zephyrIphoneFile.saveFailure);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _copyActivation() async {
    await Clipboard.setData(ClipboardData(text: _activationMessage()));
    if (mounted) _say(ref.read(translationsProvider).requireValue.pages.zephyrIphoneFile.copied);
  }

  Widget _field(
    TextEditingController controller,
    String label, {
    String? hint,
    int maxLines = 1,
    TextInputType? keyboardType,
  }) => Padding(
    padding: const EdgeInsets.only(bottom: 12),
    child: TextField(
      controller: controller,
      maxLines: maxLines,
      minLines: 1,
      autocorrect: false,
      keyboardType: keyboardType,
      onChanged: (_) => _discardGenerated(),
      decoration: InputDecoration(labelText: label, hintText: hint, border: const OutlineInputBorder()),
    ),
  );

  @override
  Widget build(BuildContext context) {
    final texts = ref.watch(translationsProvider).requireValue.pages.zephyrIphoneFile;
    return Scaffold(
      appBar: AppBar(title: Text(texts.title)),
      body: Align(
        alignment: Alignment.topCenter,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: ZephyrResponsive.maxContentWidth),
          child: ListView(
            padding: EdgeInsets.fromLTRB(
              ZephyrResponsive.horizontalPadding(context),
              16,
              ZephyrResponsive.horizontalPadding(context),
              32,
            ),
            children: [
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: ZColors.bg1,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: ZColors.accent.withValues(alpha: 0.25)),
                ),
                child: Text(texts.intro, style: const TextStyle(color: ZColors.textSecondary)),
              ),
              const SizedBox(height: 16),
              _field(_clientName, texts.clientName),
              _field(_rewardName, texts.rewardName, hint: texts.rewardNameHint),
              _field(_creatorMessage, texts.creatorMessage, hint: texts.creatorMessageHint),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: _field(
                      _quota,
                      texts.quota,
                      keyboardType: const TextInputType.numberWithOptions(decimal: true),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(child: _field(_duration, texts.duration, keyboardType: TextInputType.number)),
                ],
              ),
              _field(_publicKey, texts.publicKey, hint: texts.publicKeyHint, maxLines: 3),
              if (_hasWhatsApp)
                Align(
                  alignment: Alignment.centerLeft,
                  child: TextButton.icon(
                    onPressed: _busy ? null : _openWhatsAppKeyHelp,
                    icon: const Icon(Icons.chat_outlined),
                    label: Text(texts.whatsappKeyHelp),
                  ),
                )
              else
                Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: Text(texts.noWhatsAppKey, style: const TextStyle(color: ZColors.textSecondary)),
                ),
              const SizedBox(height: 8),
              FilledButton.icon(
                onPressed: _busy ? null : _generate,
                icon: _busy
                    ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2))
                    : const Icon(Icons.lock_outline),
                label: Text(_busy ? texts.generating : texts.generate),
              ),
              if (_generated != null) ...[
                const SizedBox(height: 16),
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: ZColors.bg1,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: ZColors.accent.withValues(alpha: 0.4)),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          const Icon(Icons.verified_outlined, color: ZColors.accent2),
                          const SizedBox(width: 8),
                          Expanded(child: Text(texts.fileReady(name: _generatedName ?? ''))),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Text(texts.quotaNote, style: const TextStyle(color: ZColors.textSecondary)),
                      const SizedBox(height: 12),
                      Text(texts.activationKey),
                      SelectableText(
                        _activationKey ?? '',
                        style: const TextStyle(fontWeight: FontWeight.w700),
                        textScaler: TextScaler.linear(0.85),
                      ),
                      const SizedBox(height: 8),
                      Text(texts.deviceCode),
                      SelectableText(_deviceCode ?? '', textScaler: TextScaler.linear(0.85)),
                      const SizedBox(height: 12),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          FilledButton.icon(
                            onPressed: _busy ? null : _shareGenerated,
                            icon: const Icon(Icons.share),
                            label: Text(texts.share),
                          ),
                          OutlinedButton.icon(
                            onPressed: _busy ? null : _saveGenerated,
                            icon: const Icon(Icons.save_alt),
                            label: Text(texts.save),
                          ),
                          OutlinedButton.icon(
                            onPressed: _busy ? null : _copyActivation,
                            icon: const Icon(Icons.copy),
                            label: Text(texts.copyActivation),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
