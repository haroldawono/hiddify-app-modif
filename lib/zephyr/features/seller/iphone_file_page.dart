import 'dart:convert';
import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/services.dart';
import 'package:hiddify/utils/uri_utils.dart';
import 'package:hiddify/zephyr/core/zephyr_config.dart';
import 'package:hiddify/zephyr/core/zephyr_theme.dart';
import 'package:hiddify/zephyr/data/npvs_recipient_writer.dart';
import 'package:material_ui/material_ui.dart';
import 'package:path_provider/path_provider.dart';
import 'package:url_launcher/url_launcher.dart';

/// Génération, sur l'appareil du revendeur, d'un fichier NPVS v5 verrouillé
/// par la clé publique P-256 du client iPhone.
///
/// Le document de configuration est importé depuis un fichier JSON choisi par
/// le revendeur : aucun schéma de configuration n'est inventé ici. Les noms du
/// client et du créateur ainsi que le quota sont affichés dans le fichier via
/// `displayMessage` ; le format NPVS n'impose pas ce quota.
class IphoneFilePage extends StatefulWidget {
  const IphoneFilePage({super.key, this.creatorName = '', this.clientName = ''});

  /// Nom du revendeur connecté, affiché comme créateur dans le fichier.
  final String creatorName;

  /// Nom du client sélectionné, le cas échéant.
  final String clientName;

  @override
  State<IphoneFilePage> createState() => _IphoneFilePageState();
}

class _IphoneFilePageState extends State<IphoneFilePage> {
  final _clientName = TextEditingController();
  final _creatorMessage = TextEditingController();
  final _quota = TextEditingController();
  final _publicKey = TextEditingController();

  Map<String, Object?>? _document;
  String? _documentName;
  Uint8List? _generated;
  String? _generatedName;
  bool _busy = false;

  bool get _hasWhatsApp => ZephyrConfig.supportWhatsApp.isNotEmpty;

  @override
  void initState() {
    super.initState();
    if (widget.clientName.isNotEmpty) {
      _clientName.text = widget.clientName;
    }
    if (widget.creatorName.isNotEmpty) {
      _creatorMessage.text = widget.creatorName;
    }
  }

  @override
  void dispose() {
    _clientName.dispose();
    _creatorMessage.dispose();
    _quota.dispose();
    _publicKey.dispose();
    super.dispose();
  }

  void _say(String text) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));
  }

  Future<void> _openWhatsAppKeyHelp() async {
    final uri = Uri.tryParse(ZephyrConfig.supportWhatsApp);
    if (uri == null) return;
    await launchUrl(uri, mode: LaunchMode.externalApplication);
  }

  Future<void> _pickDocument() async {
    if (_busy) return;
    setState(() => _busy = true);
    try {
      final picked = await FilePicker.pickFile(type: FileType.custom, allowedExtensions: ['json']);
      if (picked == null) return;
      final bytes = await picked.readAsBytes();
      final decoded = jsonDecode(utf8.decode(bytes));
      if (decoded is! Map) {
        _say('Ce fichier JSON doit contenir un objet avec une liste « configs ».');
        return;
      }
      final document = <String, Object?>{};
      for (final entry in decoded.entries) {
        document['${entry.key}'] = entry.value;
      }
      final configs = document['configs'];
      if (configs is! List || configs.isEmpty || configs.any((c) => c is! Map)) {
        _say('Ce document ne contient pas de configurations valides (« configs »).');
        return;
      }
      setState(() {
        _document = document;
        _documentName = picked.name;
        _generated = null;
        _generatedName = null;
      });
      _say('Configuration importée : ${picked.name}');
    } on FormatException {
      _say('Fichier illisible : JSON invalide.');
    } catch (_) {
      _say('Import impossible pour le moment.');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  String _fileBaseName() {
    final raw = _clientName.text.trim().isEmpty ? 'client-iphone' : _clientName.text.trim();
    final cleaned = raw
        .replaceAll(RegExp(r'[^A-Za-z0-9À-ÿ-]+'), '-')
        .replaceAll(RegExp('-+'), '-')
        .replaceAll(RegExp(r'^-+|-+$'), '');
    return cleaned.isEmpty ? 'client-iphone' : 'zephyr-$cleaned';
  }

  Future<void> _generate() async {
    if (_busy) return;
    final document = _document;
    if (document == null) {
      _say('Importez d’abord le fichier JSON de configuration du client.');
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
      if (quotaGb == null || quotaGb < 0) {
        _say('Quota invalide : indiquez un nombre de Go positif, ou laissez le champ vide.');
        return;
      }
    }
    setState(() => _busy = true);
    try {
      final bytes = NpvsRecipientWriter().write(
        document: document,
        recipientPublicKey: key,
        issuedAt: DateTime.now().toUtc(),
        clientName: _clientName.text.trim().isEmpty ? null : _clientName.text.trim(),
        creatorName: _creatorMessage.text.trim().isEmpty ? null : _creatorMessage.text.trim(),
        quotaGb: quotaGb,
      );
      if (!mounted) return;
      setState(() {
        _generated = bytes;
        _generatedName = '${_fileBaseName()}.npvs';
      });
      _say('Fichier généré pour ${_clientName.text.trim().isEmpty ? 'ce client' : _clientName.text.trim()}.');
    } on Object catch (e) {
      // ArgumentError est une Error : on la traite ici sans la masquer,
      // avec le message précis quand le writer l'a fourni.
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

  Future<void> _shareGenerated() async {
    final bytes = _generated;
    final name = _generatedName;
    if (bytes == null || name == null || _busy) return;
    setState(() => _busy = true);
    try {
      final dir = await getTemporaryDirectory();
      final file = File('${dir.path}/$name');
      await file.writeAsBytes(bytes, flush: true);
      final shared = await UriUtils.tryShareFile(file.uri, mimeType: 'application/octet-stream', subject: name);
      if (!shared) _say('Partage impossible : aucun message ne confirme l’envoi.');
    } catch (_) {
      _say('Partage impossible pour le moment.');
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
      if (saved == null) return;
      _say('Fichier enregistré.');
    } catch (_) {
      _say('Enregistrement impossible pour le moment.');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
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
      decoration: InputDecoration(labelText: label, hintText: hint, border: const OutlineInputBorder()),
    ),
  );

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Fichier iPhone')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const Text(
            'Créez un fichier verrouillé par la clé publique du client iPhone. '
            'Seul son téléphone pourra l’ouvrir ; la clé privée reste sur son appareil.',
            style: TextStyle(color: ZColors.textSecondary),
          ),
          const SizedBox(height: 16),
          FilledButton.icon(
            onPressed: _busy ? null : _pickDocument,
            icon: const Icon(Icons.upload_file),
            label: Text(_document == null ? 'Importer la configuration (JSON)' : 'Configuration : $_documentName'),
          ),
          if (_document != null)
            const Padding(
              padding: EdgeInsets.only(top: 8),
              child: Text(
                'Configuration prête à être chiffrée pour ce client.',
                style: TextStyle(color: ZColors.accent2),
              ),
            ),
          const SizedBox(height: 16),
          _field(_clientName, 'Nom du client'),
          _field(_creatorMessage, 'Message du créateur', hint: 'Nom ou message affiché dans le fichier'),
          _field(_quota, 'Quota affiché (Go, facultatif)', keyboardType: TextInputType.number),
          _field(_publicKey, 'Clé publique du client iPhone', hint: 'Clé P-256 fournie par le client', maxLines: 3),
          if (_hasWhatsApp)
            Align(
              alignment: Alignment.centerLeft,
              child: TextButton.icon(
                onPressed: _busy ? null : _openWhatsAppKeyHelp,
                icon: const Icon(Icons.chat_outlined),
                label: const Text('Le client n’a pas sa clé ? Obtenir ma clé sur WhatsApp'),
              ),
            )
          else
            const Padding(
              padding: EdgeInsets.only(bottom: 12),
              child: Text(
                'Demandez la clé publique au client iPhone. Elle commence par un caractère « A » '
                'et se copie depuis son application.',
                style: TextStyle(color: ZColors.textSecondary),
              ),
            ),
          const SizedBox(height: 8),
          FilledButton.icon(
            onPressed: _busy ? null : _generate,
            icon: const Icon(Icons.lock),
            label: Text(_busy ? 'Génération…' : 'Générer le fichier verrouillé'),
          ),
          if (_generated != null) ...[
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: ZColors.bg1,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: ZColors.accent.withValues(alpha: 0.35)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Icon(Icons.verified_outlined, color: ZColors.accent2),
                      const SizedBox(width: 8),
                      Expanded(child: Text('Fichier prêt : $_generatedName')),
                    ],
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'Le quota et les noms sont affichés dans le fichier ; ils ne sont pas imposés '
                    'par le format NPVS lui-même.',
                    style: TextStyle(color: ZColors.textSecondary),
                  ),
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      FilledButton.icon(
                        onPressed: _busy ? null : _shareGenerated,
                        icon: const Icon(Icons.share),
                        label: const Text('Partager au client'),
                      ),
                      OutlinedButton.icon(
                        onPressed: _busy ? null : _saveGenerated,
                        icon: const Icon(Icons.save_alt),
                        label: const Text('Enregistrer'),
                      ),
                      OutlinedButton.icon(
                        onPressed: _busy ? null : () => Clipboard.setData(ClipboardData(text: _publicKey.text.trim())),
                        icon: const Icon(Icons.copy),
                        label: const Text('Copier la clé'),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}
