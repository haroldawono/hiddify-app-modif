import 'dart:convert';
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
import 'package:hiddify/zephyr/data/npvs_recipient_writer.dart';
import 'package:hiddify/zephyr/data/zephyr_api_client.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:path_provider/path_provider.dart';
import 'package:url_launcher/url_launcher.dart';

/// Chemin de génération choisi par le vendeur.
enum _GenerationMode {
  /// Serveur Zéphyr : crée le forfait réel et demande le scellage NPVS v6
  /// au service Creator NPV Tunnel (clé détenue uniquement par le serveur).
  server,

  /// Téléphone : writer NPVS v5 local. Aucun forfait n'est créé côté serveur ;
  /// l'import dans NPV Tunnel sur iPhone reste à valider sur un appareil réel.
  local,
}

/// Génération d'un fichier iPhone verrouillé pour un client.
///
/// Deux chemins explicites :
/// - « Via le serveur Zéphyr » (v6) : crée le forfait iPhone réel et
///   renvoie clé d'activation + code appareil. Indisponible tant que la clé
///   Creator NPVS n'est pas configurée sur le VPS (erreur 503 expliquée).
/// - « Sur ce téléphone » (v5 local) : produit un fichier verrouillé par la clé
///   publique du client à partir du JSON de configuration importé. Aucun
///   forfait n'est débité ; le vendeur doit créer le forfait Android du client
///   séparément. L'import iOS n'a pas encore été confirmé sur un iPhone réel.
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
  final _quota = TextEditingController();
  final _duration = TextEditingController(text: '30');
  final _publicKey = TextEditingController();

  _GenerationMode _mode = _GenerationMode.server;
  Map<String, Object?>? _document;
  String? _documentName;

  Uint8List? _generated;
  String? _generatedName;
  String? _activationKey;
  String? _deviceCode;
  String? _activationUrl;
  String? _generatedClient;
  double? _generatedQuota;
  int? _generatedDays;
  String? _generatedMessage;
  bool _generatedIsLocal = false;
  bool _busy = false;

  bool get _hasWhatsApp => ZephyrConfig.supportWhatsApp.isNotEmpty;

  @override
  void initState() {
    super.initState();
    if (widget.clientName.isNotEmpty) {
      _clientName.text = widget.clientName;
    }
  }

  @override
  void dispose() {
    _clientName.dispose();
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
      _generatedMessage = null;
      _generatedIsLocal = false;
    });
  }

  Future<void> _openWhatsAppKeyHelp() async {
    final uri = Uri.tryParse(ZephyrConfig.supportWhatsApp);
    if (uri == null) return;
    try {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    } catch (_) {
      _say('Impossible d’ouvrir WhatsApp sur ce téléphone.');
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

  Future<void> _importDocument() async {
    if (_busy) return;
    setState(() => _busy = true);
    try {
      final picked = await FilePicker.pickFiles(type: FileType.custom, allowedExtensions: ['json']);
      final file = picked.firstOrNull;
      if (file == null) return;
      final bytes = await file.readAsBytes();
      final decoded = jsonDecode(utf8.decode(bytes));
      if (decoded is! Map<String, dynamic>) {
        throw const FormatException('bad shape');
      }
      final configs = decoded['configs'];
      if (configs is! List || configs.isEmpty || configs.any((c) => c is! Map)) {
        throw const FormatException('bad configs');
      }
      if (!mounted) return;
      setState(() {
        _document = decoded.cast<String, Object?>();
        _documentName = file.name;
      });
      _say('Configuration importée : ${file.name}');
    } on FormatException {
      _say('Fichier illisible : importez un JSON de configuration valide (avec une liste « configs »).');
    } catch (_) {
      _say('Import impossible pour le moment. Vérifiez le fichier puis réessayez.');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  String _serverErrorText(ZephyrApiException e) {
    switch (e.code) {
      case 'creator_unavailable':
        return 'La génération via le serveur n’est pas encore active : la clé du service de création iPhone '
            'n’est pas configurée sur le VPS. Aucun forfait n’a été créé ni débité. '
            'Vous pouvez utiliser « Sur ce téléphone », ou prévenir l’administrateur.';
      case 'creator_quota':
        return 'Le service de création iPhone a atteint sa limite pour le moment. Réessayez plus tard ou utilisez « Sur ce téléphone ».';
      case 'creator_auth':
        return 'Le service de création iPhone doit être vérifié par l’administrateur. Aucun forfait n’a été débité.';
      case 'insufficient_stock':
        return 'Stock de Go insuffisant pour ce forfait. Réduisez le quota ou demandez du stock à l’administrateur.';
      case 'request_in_progress':
        return 'Une génération identique est déjà en cours ou à vérifier. Consultez l’audit avant de réessayer.';
      case 'idempotency_conflict':
        return 'Cette demande a déjà été envoyée avec des informations différentes. Modifiez un champ puis réessayez.';
      default:
        return e.message;
    }
  }

  Future<void> _generateServer() async {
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
    if (!RegExp(r'^[A-Za-z0-9_-]{44}$').hasMatch(publicKey)) {
      _say(
        'Clé publique invalide : elle doit venir de l’application iPhone du client (44 caractères). '
        'Demandez-la au client ou via WhatsApp.',
      );
      return;
    }
    final quota = double.tryParse(_quota.text.trim().replaceAll(',', '.'));
    // 0 signifie illimité, comme côté serveur.
    if (quota == null || !quota.isFinite || quota < 0 || quota > 1000) {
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
        _generatedMessage = artifact.displayMessage ?? _automaticMessage(client, quota, days);
        _generatedIsLocal = false;
      });
      _say(texts.generatedFor(client: client));
    } on ZephyrApiException catch (e) {
      _say(_serverErrorText(e));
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

  Future<void> _generateLocal() async {
    final document = _document;
    if (document == null) {
      _say('Importez d’abord le fichier JSON de configuration du client (bouton ci-dessus).');
      return;
    }
    final key = _publicKey.text.trim();
    if (key.isEmpty) {
      _say('Collez la clé publique fournie par le client iPhone.');
      return;
    }
    final quotaText = _quota.text.trim().replaceAll(',', '.');
    num? quotaGb;
    if (quotaText.isNotEmpty) {
      quotaGb = num.tryParse(quotaText);
      if (quotaGb == null || !quotaGb.isFinite || quotaGb < 0) {
        _say('Quota invalide : indiquez un nombre de Go positif, ou laissez le champ vide.');
        return;
      }
    }
    final client = _clientName.text.trim();
    setState(() => _busy = true);
    try {
      final message = _automaticMessage(client.isEmpty ? 'Client' : client, quotaGb?.toDouble() ?? 0, null);
      final bytes = NpvsRecipientWriter().write(
        document: document,
        recipientPublicKey: key,
        issuedAt: DateTime.now().toUtc(),
        displayMessage: message,
      );
      if (!mounted) return;
      setState(() {
        _generated = bytes;
        _generatedName = _fileName(client.isEmpty ? 'client-iphone' : client);
        _activationKey = null;
        _deviceCode = null;
        _activationUrl = null;
        _generatedClient = client;
        _generatedQuota = quotaGb?.toDouble();
        _generatedDays = null;
        _generatedMessage = message;
        _generatedIsLocal = true;
      });
      _say(client.isEmpty ? 'Fichier généré sur ce téléphone.' : 'Fichier généré pour $client.');
    } on Object catch (e) {
      final detail = e is ArgumentError ? '${e.message ?? ''}'.trim() : '';
      _say(
        detail.isEmpty
            ? 'La génération a échoué. Vérifiez la clé publique et le fichier importé.'
            : 'Génération refusée : $detail',
      );
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _generate() => _mode == _GenerationMode.server ? _generateServer() : _generateLocal();

  /// Message intégré automatiquement au fichier, ligne par ligne, dans le
  /// même format que le serveur. Le revendeur ne le personnalise pas.
  String _automaticMessage(String client, double quotaGb, int? days) {
    final solde = quotaGb == 0
        ? 'Illimité'
        : '${quotaGb.toStringAsFixed(quotaGb.truncateToDouble() == quotaGb ? 0 : 2)} Go';
    return <String>[
      '➡️ RÉSEAU : Orange 🍊',
      '➡️ USER: $client',
      '➡️ SOLDE: $solde',
      '➡️ EXP: ${days == null ? 'à définir' : '$days jours après activation'}',
    ].join('\n');
  }

  String _activationMessage() {
    final lines = <String>[];
    final message = _generatedMessage;
    if (message != null && message.isNotEmpty) lines.add(message);
    if (!_generatedIsLocal) {
      if (_activationUrl != null) lines.add('Activation : $_activationUrl');
      lines.add('Clé : ${_activationKey ?? ''}');
      lines.add('Code appareil : ${_deviceCode ?? ''}');
      lines.add(
        'Important : importer le fichier ne suffit pas. Le client doit d’abord activer cette clé '
        'avec le code appareil exact ci-dessus, puis importer le fichier dans NPV Tunnel et se connecter. '
        'Sans cette activation, la connexion est refusée.',
      );
    } else {
      lines.add('Zéphyr — accès iPhone');
      lines.add('Fichier NPVS joint, verrouillé pour votre iPhone.');
      lines.add('Créez d’abord votre forfait Zéphyr avec votre vendeur, puis importez ce fichier dans NPV Tunnel.');
    }
    return lines.join('\n');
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
      if (!shared && mounted) {
        _say(ref.read(translationsProvider).requireValue.pages.zephyrIphoneFile.shareFailure);
      }
    } catch (_) {
      if (mounted) _say(ref.read(translationsProvider).requireValue.pages.zephyrIphoneFile.shareUnavailable);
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
      if (mounted) _say(ref.read(translationsProvider).requireValue.pages.zephyrIphoneFile.saveFailure);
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

  Widget _infoBox(String text, {IconData icon = Icons.info_outline}) => Container(
    padding: const EdgeInsets.all(16),
    decoration: BoxDecoration(
      color: ZColors.bg1,
      borderRadius: BorderRadius.circular(16),
      border: Border.all(color: ZColors.accent.withValues(alpha: 0.25)),
    ),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, color: ZColors.accent2),
        const SizedBox(width: 12),
        Expanded(
          child: Text(text, style: const TextStyle(color: ZColors.textSecondary)),
        ),
      ],
    ),
  );

  @override
  Widget build(BuildContext context) {
    final texts = ref.watch(translationsProvider).requireValue.pages.zephyrIphoneFile;
    final isServer = _mode == _GenerationMode.server;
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
              _infoBox(
                isServer
                    ? 'Le serveur Zéphyr crée le forfait iPhone du client (quota Orange, durée différée) et un fichier '
                          'NPVS v6 verrouillé pour sa clé publique. Donnez ensuite la clé d’activation et le code appareil au client.'
                    : 'Ce téléphone crée un fichier NPVS verrouillé pour la clé du client, à partir de son JSON de configuration. '
                          'Aucun forfait n’est créé ni débité ici : créez le forfait du client dans l’espace vendeur, puis partagez le fichier.',
              ),
              const SizedBox(height: 16),
              SegmentedButton<_GenerationMode>(
                segments: const [
                  ButtonSegment(
                    value: _GenerationMode.server,
                    label: Text('Via le serveur Zéphyr'),
                    icon: Icon(Icons.cloud_outlined),
                  ),
                  ButtonSegment(
                    value: _GenerationMode.local,
                    label: Text('Sur ce téléphone'),
                    icon: Icon(Icons.phone_android),
                  ),
                ],
                selected: {_mode},
                onSelectionChanged: _busy
                    ? null
                    : (selection) {
                        setState(() {
                          _mode = selection.first;
                          _discardGenerated();
                        });
                      },
              ),
              const SizedBox(height: 16),
              _field(_clientName, texts.clientName),
              if (isServer) ...[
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
              ] else ...[
                _field(
                  _quota,
                  'Quota affiché dans le fichier (Go, optionnel)',
                  keyboardType: const TextInputType.numberWithOptions(decimal: true),
                ),
                OutlinedButton.icon(
                  onPressed: _busy ? null : _importDocument,
                  icon: const Icon(Icons.upload_file_outlined),
                  label: Text(
                    _documentName == null
                        ? 'Importer le JSON de configuration du client'
                        : 'Configuration : $_documentName — changer',
                  ),
                ),
                const SizedBox(height: 12),
              ],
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
                    border: Border.all(
                      color: _generatedIsLocal
                          ? ZColors.warning.withValues(alpha: 0.5)
                          : ZColors.accent.withValues(alpha: 0.4),
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Icon(
                            _generatedIsLocal ? Icons.warning_amber_outlined : Icons.verified_outlined,
                            color: _generatedIsLocal ? ZColors.warning : ZColors.accent2,
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              _generatedIsLocal
                                  ? 'Fichier local prêt : ${_generatedName ?? ''}'
                                  : texts.fileReady(name: _generatedName ?? ''),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Text(
                        _generatedIsLocal
                            ? 'Fichier NPVS v5 créé sur ce téléphone, verrouillé pour la clé du client. '
                                  'Son import dans NPV Tunnel sur iPhone n’a pas encore été confirmé sur un appareil réel : '
                                  'testez-le avec le client avant de le présenter comme prêt. Créez aussi le forfait Zéphyr du client.'
                            : texts.quotaNote,
                        style: const TextStyle(color: ZColors.textSecondary),
                      ),
                      if (_generatedIsLocal && _generatedMessage != null) ...[
                        const SizedBox(height: 12),
                        _previewLine('Message du fichier', _generatedMessage!),
                      ],
                      if (!_generatedIsLocal) ...[
                        const SizedBox(height: 12),
                        _previewLine(
                          'Message du fichier',
                          _generatedMessage ??
                              _automaticMessage(
                                _generatedClient ?? _clientName.text.trim(),
                                _generatedQuota ?? 0,
                                _generatedDays,
                              ),
                        ),
                        _previewLine(texts.activationKey, _activationKey ?? '', bold: true),
                        _previewLine(texts.deviceCode, _deviceCode ?? ''),
                        _previewLine('Fichier', _generatedName ?? ''),
                        const Text(
                          'Le client doit activer sa clé avec le code appareil exact avant de se connecter. '
                          'Importer le fichier seul ne suffit pas.',
                          style: TextStyle(color: ZColors.textSecondary),
                        ),
                        const SizedBox(height: 4),
                        Align(
                          alignment: Alignment.centerLeft,
                          child: TextButton.icon(
                            onPressed: _busy ? null : _copyActivationKeyOnly,
                            icon: const Icon(Icons.copy),
                            label: const Text('Copier la clé'),
                          ),
                        ),
                      ],
                      const SizedBox(height: 12),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          FilledButton.icon(
                            onPressed: _busy ? null : _saveGenerated,
                            icon: const Icon(Icons.download_outlined),
                            label: const Text('Télécharger'),
                          ),
                          OutlinedButton.icon(
                            onPressed: _busy ? null : _shareGenerated,
                            icon: const Icon(Icons.share),
                            label: Text(texts.share),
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

  Widget _previewLine(String label, String value, {bool bold = false}) => Padding(
    padding: const EdgeInsets.only(bottom: 8),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(color: ZColors.textSecondary, fontSize: 12)),
        SelectableText(
          value,
          style: TextStyle(fontWeight: bold ? FontWeight.w700 : FontWeight.w400),
          textScaler: const TextScaler.linear(0.9),
        ),
      ],
    ),
  );

  Future<void> _copyActivationKeyOnly() async {
    final key = _activationKey ?? '';
    if (key.isEmpty) return;
    await Clipboard.setData(ClipboardData(text: key));
    if (mounted) _say('Clé copiée.');
  }
}
