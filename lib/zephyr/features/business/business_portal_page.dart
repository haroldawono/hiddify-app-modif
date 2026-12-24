import 'package:dio/dio.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:hiddify/zephyr/core/zephyr_config.dart';
import 'package:material_ui/material_ui.dart';

/// Espace professionnel intégré à l'application : authentification Zéphyr,
/// séparation stricte des rôles et appels au backend (jamais au panel X-Net).
class BusinessPortalPage extends StatefulWidget {
  const BusinessPortalPage({super.key});
  @override
  State<BusinessPortalPage> createState() => _BusinessPortalPageState();
}

class _BusinessPortalPageState extends State<BusinessPortalPage> {
  static const _storage = FlutterSecureStorage();
  late final Dio _dio = Dio(BaseOptions(
    baseUrl: ZephyrConfig.apiBaseUrl,
    connectTimeout: const Duration(seconds: 12),
    receiveTimeout: const Duration(seconds: 20),
    sendTimeout: const Duration(seconds: 15),
    headers: const {'Accept': 'application/json', 'Content-Type': 'application/json'},
  ));
  final _username = TextEditingController();
  final _password = TextEditingController();
  String? _token;
  Map<String, dynamic>? _me;
  Map<String, dynamic>? _profile;
  bool _busy = false;
  String? _error;
  int _tab = 0;
  dynamic _data;
  String _customerFilter = 'all';
  String? _pinCode;
  bool _pinLocked = false;
  String _pinInput = '';

  bool get _admin => _me?['role'] == 'admin';
  String get _roleLabel => _admin ? 'Administrateur' : 'Revendeur';
  List<String> get _tabs => _admin
      ? ['Vue générale', 'Revendeurs', 'Clients', 'Connexions', 'Journal', 'Mon profil', 'Administrateurs']
      : ['Tableau de bord', 'Mes clients', 'Journal', 'Mon profil'];

  @override
  void initState() {
    super.initState();
    _restore();
  }

  @override
  void dispose() {
    _username.dispose();
    _password.dispose();
    _dio.close();
    super.dispose();
  }

  Future<void> _restore() async {
    final saved = await _storage.read(key: 'zephyr_business_token');
    if (saved == null || saved.isEmpty) return;
    _token = saved;
    _pinCode = await _storage.read(key: 'zephyr_admin_pin');
    try {
      final me = Map<String, dynamic>.from(await _request('v1/me') as Map);
      if (!mounted) return;
      setState(() => _me = me);
      await _loadTab(0);
    } catch (_) {
      await _logout(localOnly: true);
    }
  }

  Future<dynamic> _request(String path, {String method = 'GET', Map<String, dynamic>? body, bool auth = true}) async {
    final response = await _dio.request<dynamic>(
      path,
      data: body,
      options: Options(method: method, headers: auth && _token != null ? {'Authorization': 'Bearer $_token'} : null),
    );
    return response.data;
  }

  String _errorText(Object error) {
    if (error is DioException) {
      final data = error.response?.data;
      if (data is Map && data['message'] is String) return data['message'] as String;
      if (error.response == null) return 'Le serveur Zéphyr est momentanément inaccessible.';
    }
    return 'Une erreur est survenue. Réessaie.';
  }

  Future<void> _login() async {
    if (_busy) return;
    setState(() { _busy = true; _error = null; });
    try {
      final result = Map<String, dynamic>.from(await _request(
        'v1/reseller/login', method: 'POST', auth: false,
        body: {'username': _username.text.trim(), 'password': _password.text},
      ) as Map);
      final token = result['token'] as String?;
      if (token == null || token.isEmpty) throw StateError('Session non fournie.');
      _token = token;
      await _storage.write(key: 'zephyr_business_token', value: token);
      final me = Map<String, dynamic>.from(await _request('v1/me') as Map);
      if (!mounted) return;
      setState(() { _me = me; _password.clear(); _tab = 0; });
      await _loadTab(0);
    } catch (e) {
      if (mounted) setState(() => _error = _errorText(e));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _logout({bool localOnly = false}) async {
    try { if (!localOnly && _token != null) await _request('v1/logout', method: 'POST'); } catch (_) {}
    await _storage.delete(key: 'zephyr_business_token');
    await _storage.delete(key: 'zephyr_admin_pin');
    if (!mounted) return;
    setState(() { _token = null; _me = null; _profile = null; _data = null; _error = null; _tab = 0; _pinCode = null; _pinInput = ''; _pinLocked = false; });
  }

  String _pathForTab(int index) {
    if (_admin) {
      return ['v1/admin/overview', 'v1/admin/resellers', 'v1/admin/customers', 'v1/admin/sessions', 'v1/admin/audit'][index];
    }
    return ['v1/reseller/dashboard', 'v1/reseller/customers', 'v1/reseller/audit'][index];
  }

  Future<void> _loadTab(int index) async {
    if (_me == null) return;
    final isProfile = tabs[index] == 'Mon profil';
    if (isProfile) {
      await _loadProfile();
      return;
    }
    setState(() { _busy = true; _error = null; });
    try {
      final path = _pathForTab(index);
      final data = await _request(path);
      if (mounted) setState(() => _data = data);
    } catch (e) {
      if (mounted) setState(() => _error = _errorText(e));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _loadProfile() async {
    setState(() { _busy = true; _error = null; });
    try {
      final p = Map<String, dynamic>.from(await _request('v1/reseller/profile') as Map);
      if (mounted) setState(() => _profile = p);
    } catch (e) {
      if (mounted) setState(() => _error = _errorText(e));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _loadAdmins() async {
    setState(() { _busy = true; _error = null; });
    try {
      final data = await _request('v1/admin/administrators');
      if (mounted) setState(() => _data = data);
    } catch (e) {
      if (mounted) setState(() => _error = _errorText(e));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }


  Future<void> _selectTab(int index) async {
    setState(() { _tab = index; _data = null; });
    await _loadTab(index);
  }

  Future<void> _mutate(String path, {String method = 'POST', Map<String, dynamic>? body, String success = 'Opération enregistrée.'}) async {
    if (_busy) return;
    setState(() { _busy = true; _error = null; });
    try {
      await _request(path, method: method, body: body);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(success)));
      await _loadTab(_tab);
    } catch (e) {
      if (mounted) setState(() => _error = _errorText(e));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _createReseller() async {
    final user = TextEditingController(); final pass = TextEditingController(); final stock = TextEditingController(text: '0');
    final values = await showDialog<List<String>>(context: context, builder: (context) => AlertDialog(
      title: const Text('Créer un revendeur'),
      content: Column(mainAxisSize: MainAxisSize.min, children: [
        TextField(controller: user, decoration: const InputDecoration(labelText: 'Identifiant')),
        TextField(controller: pass, obscureText: true, decoration: const InputDecoration(labelText: 'Mot de passe (12 caractères minimum)')),
        TextField(controller: stock, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'Stock initial (Go)')),
      ]),
      actions: [TextButton(onPressed: () => Navigator.pop(context), child: const Text('Annuler')),
        FilledButton(onPressed: () => Navigator.pop(context, [user.text, pass.text, stock.text]), child: const Text('Créer'))],
    ));
    if (values == null) return;
    await _mutate('v1/admin/resellers', body: {'username': values[0].trim(), 'password': values[1], 'gigabytes': double.tryParse(values[2]) ?? -1}, success: 'Compte revendeur créé.');
  }

  Future<void> _allocateStock(String username) async {
    final amount = TextEditingController();
    final value = await showDialog<String>(context: context, builder: (context) => AlertDialog(
      title: Text('Attribuer du stock à $username'),
      content: TextField(controller: amount, autofocus: true, keyboardType: const TextInputType.numberWithOptions(decimal: true), decoration: const InputDecoration(labelText: 'Quantité en Go')),
      actions: [TextButton(onPressed: () => Navigator.pop(context), child: const Text('Annuler')), FilledButton(onPressed: () => Navigator.pop(context, amount.text), child: const Text('Attribuer') )],
    ));
    if (value == null) return;
    await _mutate('v1/admin/stock', body: {'username': username, 'gigabytes': double.tryParse(value) ?? -1}, success: 'Stock attribué et inscrit au journal.');
  }

  Future<void> _createCustomer() async {
    final device = TextEditingController(); final name = TextEditingController(); final plan = TextEditingController();
    final gb = TextEditingController(); final days = TextEditingController(text: '30');
    final values = await showDialog<List<String>>(context: context, builder: (context) => AlertDialog(
      title: const Text('Préparer un abonnement'),
      content: SingleChildScrollView(child: Column(mainAxisSize: MainAxisSize.min, children: [
        TextField(controller: device, decoration: const InputDecoration(labelText: 'Code appareil ZP-XXXXXX')),
        TextField(controller: name, decoration: const InputDecoration(labelText: 'Nom du client')),
        TextField(controller: plan, decoration: const InputDecoration(labelText: 'Nom du forfait')),
        TextField(controller: gb, keyboardType: const TextInputType.numberWithOptions(decimal: true), decoration: const InputDecoration(labelText: 'Quota (Go)')),
        TextField(controller: days, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'Durée (jours)')),
      ])),
      actions: [TextButton(onPressed: () => Navigator.pop(context), child: const Text('Annuler')),
        FilledButton(onPressed: () => Navigator.pop(context, [device.text, name.text, plan.text, gb.text, days.text]), child: const Text('Créer'))],
    ));
    if (values == null) return;
    if (_busy) return;
    setState(() { _busy = true; _error = null; });
    try {
      final result = Map<String, dynamic>.from(await _request('v1/reseller/customers', method: 'POST', body: {
        'deviceCode': values[0].trim().toUpperCase(), 'customerName': values[1].trim(), 'planName': values[2].trim(),
        'gigabytes': double.tryParse(values[3]) ?? -1, 'days': int.tryParse(values[4]) ?? -1, 'network': 'MTN',
      }) as Map);
      final key = result['activationKey']?.toString() ?? '';
      if (!mounted) return;
      await showDialog<void>(context: context, builder: (context) => AlertDialog(
        title: const Text('Abonnement préparé'),
        content: SelectableText(key.isEmpty ? 'Le serveur a confirmé la création, mais n’a pas renvoyé la clé. Vérifie le journal.' : 'Clé d’activation à transmettre au client :\n\n$key\n\nCette clé ne sera plus affichée après fermeture.'),
        actions: [TextButton(onPressed: () => Navigator.pop(context), child: const Text('Fermer'))],
      ));
      await _loadTab(_tab);
    } catch (e) {
      if (mounted) setState(() => _error = _errorText(e));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _recharge(Map<String, dynamic> row) async {
    final id = row['id']; if (id is! num) return;
    final gb = TextEditingController();
    final value = await showDialog<String>(context: context, builder: (context) => AlertDialog(
      title: const Text('Recharger le forfait'),
      content: TextField(controller: gb, autofocus: true, keyboardType: const TextInputType.numberWithOptions(decimal: true), decoration: const InputDecoration(labelText: 'Go a ajouter')),
      actions: [TextButton(onPressed: () => Navigator.pop(context), child: const Text('Annuler')), FilledButton(onPressed: () => Navigator.pop(context, gb.text), child: const Text('Recharger'))],
    ));
    if (value == null) return;
    await _mutate('v1/reseller/recharge', body: {'planId': id, 'gigabytes': double.tryParse(value) ?? -1}, success: 'Go ajoutes au forfait.');
  }

  Future<void> _extend(Map<String, dynamic> row) async {
    final id = row['id']; if (id is! num) return;
    final days = TextEditingController(text: '30');
    final value = await showDialog<String>(context: context, builder: (context) => AlertDialog(
      title: const Text('Prolonger le forfait'),
      content: TextField(controller: days, autofocus: true, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'Jours a ajouter')),
      actions: [TextButton(onPressed: () => Navigator.pop(context), child: const Text('Annuler')), FilledButton(onPressed: () => Navigator.pop(context, days.text), child: const Text('Prolonger'))],
    ));
    if (value == null) return;
    await _mutate('v1/reseller/extend', body: {'planId': id, 'days': int.tryParse(value) ?? -1}, success: 'Forfait prolonge.');
  }

  Future<void> _rename(Map<String, dynamic> row) async {
    final id = row['id']; if (id is! num) return;
    final name = TextEditingController(text: '${row['customerName'] ?? ''}');
    final value = await showDialog<String>(context: context, builder: (context) => AlertDialog(
      title: const Text('Renommer le client'),
      content: TextField(controller: name, autofocus: true, decoration: const InputDecoration(labelText: 'Nouveau nom')),
      actions: [TextButton(onPressed: () => Navigator.pop(context), child: const Text('Annuler')), FilledButton(onPressed: () => Navigator.pop(context, name.text), child: const Text('Renommer'))],
    ));
    if (value == null) return;
    await _mutate('v1/reseller/rename', body: {'planId': id, 'customerName': value}, success: 'Client renomme.');
  }

  Future<void> _updateProfile() async {
    final nameCtrl = TextEditingController(text: _profile?['displayName'] ?? '');
    final waCtrl = TextEditingController(text: _profile?['whatsapp'] ?? '');
    final ok = await showDialog<bool>(context: context, builder: (context) => AlertDialog(
      title: const Text('Mon profil revendeur'),
      content: Column(mainAxisSize: MainAxisSize.min, children: [
        TextField(controller: nameCtrl, decoration: const InputDecoration(labelText: 'Nom affiché')),
        const SizedBox(height: 10),
        TextField(controller: waCtrl, keyboardType: TextInputType.phone, decoration: const InputDecoration(labelText: 'WhatsApp (ex. +237 6xx xxx xxx)')),
      ])),
      actions: [TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Annuler')),
        FilledButton(onPressed: () => Navigator.pop(context, true), child: const Text('Enregistrer'))],
    ));
    if (ok != true) return;
    await _request('v1/reseller/profile', method: 'PATCH', body: {
      'displayName': nameCtrl.text.trim(),
      'whatsapp': waCtrl.text.trim(),
    });
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Profil mis à jour.')));
    await _loadProfile();
  }

  Future<void> _deliver({bool test = false}) async {
    final device = TextEditingController(); final name = TextEditingController(); final plan = TextEditingController();
    final gb = TextEditingController(text: test ? '0.25' : '3'); final days = TextEditingController(text: test ? '1' : '30');
    final values = await showDialog<List<String>>(context: context, builder: (context) => AlertDialog(
      title: Text(test ? 'Donner un test (24 h)' : 'Livrer directement'),
      content: SingleChildScrollView(child: Column(mainAxisSize: MainAxisSize.min, children: [
        TextField(controller: device, decoration: const InputDecoration(labelText: 'Code appareil ZP-XXXXXX')),
        TextField(controller: name, decoration: const InputDecoration(labelText: 'Nom du client')),
        if (!test) TextField(controller: plan, decoration: const InputDecoration(labelText: 'Nom du forfait')),
        TextField(controller: gb, keyboardType: const TextInputType.numberWithOptions(decimal: true), decoration: const InputDecoration(labelText: 'Go')),
        TextField(controller: days, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'Jours')),
      ])),
      actions: [TextButton(onPressed: () => Navigator.pop(context), child: const Text('Annuler')), FilledButton(onPressed: () => Navigator.pop(context, [device.text, name.text, plan.text, gb.text, days.text]), child: Text(test ? 'Tester' : 'Livrer'))],
    ));
    if (values == null) return;
    setState(() { _busy = true; _error = null; });
    try {
      final result = Map<String, dynamic>.from(await _request('v1/reseller/deliver', method: 'POST', body: {
        'deviceCode': values[0].trim().toUpperCase(), 'customerName': values[1].trim(), 'planName': values[2].trim(),
        'gigabytes': double.tryParse(values[3]) ?? -1, 'days': int.tryParse(values[4]) ?? -1, 'isTest': test,
      }) as Map);
      final key = result['activationKey']?.toString() ?? '';
      if (!mounted) return;
      await showDialog<void>(context: context, builder: (context) => AlertDialog(
        title: Text(test ? 'Test livre' : 'Forfait livré'),
        content: SelectableText(key.isEmpty ? 'Livree sans cle affichee.' : 'Cle a transmettre :\n\n$key\n\nElle ne sera plus affichee.'),
        actions: [TextButton(onPressed: () => Navigator.pop(context), child: const Text('Fermer'))],
      ));
      await _loadTab(_tab);
    } catch (e) {
      if (mounted) setState(() => _error = _errorText(e));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _planAction(Map<String, dynamic> row, String action) async {
    final id = row['id'];
    if (id is! num) return;
    final confirm = await showDialog<bool>(context: context, builder: (context) => AlertDialog(
      title: Text({'suspend':'Suspendre l’accès ?', 'resume':'Réactiver l’accès ?', 'delete':'Révoquer le forfait ?'}[action]!),
      content: const Text('Cette opération sera exécutée sur le serveur et inscrite au journal.'),
      actions: [TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Annuler')),
        FilledButton(onPressed: () => Navigator.pop(context, true), child: const Text('Confirmer'))],
    ));
    if (confirm != true) return;
    await _mutate('v1/reseller/action', body: {'id': id, 'action': action}, success: 'Action appliquée.');
  }

  Future<void> _resellerAction(Map<String, dynamic> row, String action) async {
    final id = row['id']; if (id is! num) return;
    final confirm = await showDialog<bool>(context: context, builder: (context) => AlertDialog(
      title: Text(action == 'suspend' ? 'Suspendre ce compte ?' : 'Réactiver ce compte ?'),
      content: Text('Le compte ${row['username']} ne pourra plus se connecter tant qu’il est suspendu.'),
      actions: [TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Annuler')),
        FilledButton(onPressed: () => Navigator.pop(context, true), child: const Text('Confirmer'))],
    ));
    if (confirm != true) return;
    await _mutate('v1/admin/resellers/action', body: {'id': id, 'action': action}, success: 'Compte revendeur mis à jour.');
  }

  String _bytes(dynamic value) {
    final n = value is num ? value.toDouble() : 0.0;
    if (n >= 1073741824) return '${(n / 1073741824).toStringAsFixed(2)} Go';
    if (n >= 1048576) return '${(n / 1048576).toStringAsFixed(0)} Mo';
    return '${n.toStringAsFixed(0)} octets';
  }

  Widget _card({required String title, required Widget child, Widget? trailing}) => Card(
    color: const Color(0xFF111A30), margin: const EdgeInsets.only(bottom: 12),
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18), side: const BorderSide(color: Color(0x223EA6FF))),
    child: Padding(padding: const EdgeInsets.all(16), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Row(children: [Expanded(child: Text(title, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: Colors.white))), if (trailing != null) trailing]),
      const SizedBox(height: 10), child,
    ])),
  );

  Widget _metric(String label, dynamic value) => _card(title: label, child: Text('$value', style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w700, color: Color(0xFF79D7FF))));

  Widget _dashboard() {
    final d = _data is Map ? Map<String, dynamic>.from(_data as Map) : <String, dynamic>{};
    if (_admin) {
      return Column(children: [
      _metric('Clients enregistrés', d['customers'] ?? '—'),
      _metric('Forfaits actifs', d['activePlans'] ?? '—'),
      _metric('Revendeurs actifs', d['resellers'] ?? '—'),
      _card(title: 'Connexion X-Net', child: Row(children: [Icon(d['vpnConfigured'] == true ? Icons.check_circle : Icons.warning_amber, color: d['vpnConfigured'] == true ? Colors.green : Colors.orange), const SizedBox(width: 8), Expanded(child: Text(d['vpnConfigured'] == true ? 'Liaison configurée. Les opérations réelles restent soumises aux réponses du panel.' : 'Liaison X-Net non configurée : les ventes sont bloquées côté serveur.'))])),
    ]);
    }
    return Column(children: [
      _metric('Stock disponible', _bytes(d['stockBytes'])),
      _metric('Stock reçu au total', _bytes(d['receivedBytes'])),
      _metric('Clients gérés', d['customers'] ?? '—'),
      _metric('Forfaits actifs', d['activePlans'] ?? '—'),
      if (d['spaceExpired'] == true) _card(title: 'Espace expire', child: const Text('Votre espace a expire. L’administrateur doit le prolonger avant toute nouvelle vente.')),
      if ((d['spaceDaysRemaining'] as int?) != null && (d['spaceDaysRemaining'] as int?)! <= 3 && d['spaceExpired'] != true) _card(title: 'Espace bientot expire', child: Text('Il reste ${(d['spaceDaysRemaining'] as int?)} jour(s) avant la fin de votre espace.')),
      _card(title: 'État des ventes', child: Text(d['vpnConfigured'] == true ? 'La liaison VPN est configurée.' : 'La liaison X-Net doit être configurée par l’administrateur avant toute vente.')),
    ]);
  }

  Widget _resellers() {
    final rows = _data is List ? List<Map<String, dynamic>>.from((_data as List).map((e) => Map<String, dynamic>.from(e as Map))) : <Map<String, dynamic>>[];
    return Column(children: [
      Align(alignment: Alignment.centerRight, child: FilledButton.icon(onPressed: _createReseller, icon: const Icon(Icons.person_add_alt_1), label: const Text('Créer un revendeur'))),
      const SizedBox(height: 10),
      if (rows.isEmpty) _card(title: 'Aucun revendeur', child: const Text('Les comptes créés apparaîtront ici.')),
      for (final r in rows) _card(title: '${r['username'] ?? 'Revendeur'}', trailing: Chip(label: Text(r['active'] == 1 || r['active'] == true ? 'Actif' : 'Suspendu')),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text('Stock : ${_bytes(r['stockBytes'])} · Reçu : ${_bytes(r['receivedBytes'])}'),
          Text('Créé le : ${r['createdAt'] ?? '—'}', style: const TextStyle(color: Colors.white70, fontSize: 12)),
          Wrap(spacing: 8, children: [OutlinedButton(onPressed: () => _allocateStock('${r['username']}'), child: const Text('Attribuer du stock')),
            OutlinedButton(onPressed: () => _resellerAction(r, r['active'] == 1 || r['active'] == true ? 'suspend' : 'activate'), child: Text(r['active'] == 1 || r['active'] == true ? 'Suspendre' : 'Réactiver'))]),
        ])),
    ]);
  }

  Widget _customers() {
    final allRows = _data is List ? List<Map<String, dynamic>>.from((_data as List).map((e) => Map<String, dynamic>.from(e as Map))) : <Map<String, dynamic>>[];
    final rows = _customerFilter == 'all'
        ? allRows
        : allRows.where((r) => (r['status'] ?? '').toString() == _customerFilter).toList();
    final labels = {'all': 'Tous', 'available': 'Non utilisée', 'active': 'Active', 'quotaExhausted': 'Épuisée', 'expired': 'Expirée', 'suspended': 'Suspendue'};
    return Column(children: [
      Wrap(spacing: 8, runSpacing: 8, children: [
        for (final key in ['all', 'available', 'active', 'quotaExhausted', 'expired', 'suspended'])
          ChoiceChip(
            label: Text(labels[key]!),
            selected: _customerFilter == key,
            onSelected: (_) => setState(() => _customerFilter = key),
          ),
      ]),
      const SizedBox(height: 10),
      Align(alignment: Alignment.centerRight, child: Wrap(spacing: 8, children: [
        FilledButton.icon(onPressed: _createCustomer, icon: const Icon(Icons.add), label: const Text('Nouveau client')),
        OutlinedButton.icon(onPressed: () => _deliver(test: false), icon: const Icon(Icons.send), label: const Text('Livrer directement')),
        OutlinedButton.icon(onPressed: () => _deliver(test: true), icon: const Icon(Icons.card_giftcard), label: const Text('Donner un test')),
      ])),
      const SizedBox(height: 10),
      if (rows.isEmpty) _card(title: 'Aucun forfait', child: const Text('Les abonnements créés apparaîtront ici.')),
      for (final r in rows) _card(title: '${r['customerName'] ?? 'Client'}', trailing: Chip(label: Text('${r['status'] ?? 'inconnu'}')),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text('${r['deviceCode'] ?? '—'} · ${r['planName'] ?? 'Forfait'}'),
          Text('${_bytes(r['remainingBytes'])} restants / ${_bytes(r['quotaBytes'])} · Échéance : ${r['expiresAt'] ?? 'à l’activation'}', style: const TextStyle(color: Colors.white70, fontSize: 12)),
          Text('Clé : …${r['keyTail'] ?? '—'}', style: const TextStyle(color: Colors.white70, fontSize: 12)),
          Wrap(spacing: 8, children: [
            if (r['status'] == 'suspended') OutlinedButton(onPressed: () => _planAction(r, 'resume'), child: const Text('Réactiver'))
            else OutlinedButton(onPressed: () => _planAction(r, 'suspend'), child: const Text('Suspendre')),
            OutlinedButton(onPressed: () => _planAction(r, 'delete'), child: const Text('Révoquer')),
            OutlinedButton(onPressed: () => _recharge(r), child: const Text('Recharger')),
            OutlinedButton(onPressed: () => _extend(r), child: const Text('Prolonger')),
            OutlinedButton(onPressed: () => _rename(r), child: const Text('Renommer')),
            OutlinedButton(onPressed: () => _planAction(r, 'unbind'), child: const Text('Liberer tel.')),
          ]),
        ])),
    ]);
  }

  Widget _sessions() {
    final rows = _data is List ? _data as List : const [];
    return Column(children: [for (final raw in rows) if (raw is Map) _card(title: '${raw['customerName'] ?? 'Client'} · ${raw['deviceCode'] ?? ''}', child: Text('${raw['planName'] ?? 'Forfait'} · ${raw['activeSessions'] ?? 0} session(s) active(s)')),
      if (rows.isEmpty) _card(title: 'Aucune session', child: const Text('Aucune session VPN sélectionnée ou remontée par X-Net.'))]);
  }

  Widget _journal() {
    final rows = _data is List ? _data as List : const [];
    return Column(children: [for (final raw in rows) if (raw is Map) _card(title: '${raw['action'] ?? 'Événement'} · ${raw['result'] ?? ''}', child: Text('${raw['created_at'] ?? ''} · ${raw['actor'] ?? ''} → ${raw['target'] ?? ''}\n${raw['detail'] ?? ''}')),
      if (rows.isEmpty) _card(title: 'Journal vide', child: const Text('Les opérations effectuées seront inscrites ici.'))]);
  }

  Widget _profileView() {
    final p = _profile is Map ? Map<String, dynamic>.from(_profile as Map) : <String, dynamic>{};
    final until = p['spaceUntil'] as String?;
    final days = p['spaceDaysRemaining'] as int?;
    return Column(children: [
      _card(title: 'Identité', child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text('Identifiant : ${p['username'] ?? '—'}', style: const TextStyle(color: Colors.white70)),
        const SizedBox(height: 8),
        Text('Rôle : ${p['role'] ?? '—'}', style: const TextStyle(color: Colors.white70)),
      ])),
      const SizedBox(height: 12),
      _card(title: 'Informations de contact', child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text('Nom affiché : ${p['displayName'] ?? '(non renseigné)'}', style: const TextStyle(color: Colors.white70)),
        const SizedBox(height: 8),
        Text('WhatsApp : ${p['whatsapp'] ?? '(non renseigné)'}', style: const TextStyle(color: Colors.white70)),
        const SizedBox(height: 12),
        Align(alignment: Alignment.centerRight, child: OutlinedButton(onPressed: _updateProfile, child: const Text('Modifier'))),
      ])),
      const SizedBox(height: 12),
      _card(title: 'Espace', child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text('Stock : ${_bytes(p['stockBytes'])} · Reçu : ${_bytes(p['receivedBytes'])}', style: const TextStyle(color: Colors.white70)),
        const SizedBox(height: 8),
        if (until != null) Text('Échéance : $until', style: const TextStyle(color: Colors.white70)),
        if (days != null && days <= 3 && !(p['spaceExpired'] == true)) Text('Il reste $days jour(s) avant la fin de votre espace.', style: const TextStyle(color: Colors.orangeAccent)),
        if (p['spaceExpired'] == true) const Text('Votre espace a expiré. L’administrateur doit le prolonger.', style: TextStyle(color: Colors.redAccent)),
      ])),
    ]);
  }

  Widget _pinView() => Scaffold(
    backgroundColor: const Color(0xFF070B16),
    appBar: AppBar(title: const Text('Code PIN'), backgroundColor: const Color(0xFF0D1426)),
    body: Center(child: ConstrainedBox(constraints: const BoxConstraints(maxWidth: 440), child: Column(mainAxisSize: MainAxisSize.min, children: [
      const Icon(Icons.lock_outline, size: 64, color: Color(0xFF79D7FF)),
      const SizedBox(height: 18),
      Text(_pinCode == null ? 'Créez votre code PIN admin' : 'Saisissez votre code PIN admin',
        textAlign: TextAlign.center, style: const TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.w700)),
      const SizedBox(height: 8),
      Text('4 à 6 chiffres. Protège l'accès aux fonctions d'administration.', textAlign: TextAlign.center, style: const TextStyle(color: Colors.white70)),
      const SizedBox(height: 24),
      TextField(controller: TextEditingController()..text = _pinInput, obscureText: true, maxLength: 6, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'PIN', border: OutlineInputBorder(), counterText: ''), onChanged: (v) => setState(() => _pinInput = v)),
      if (_error != null) Padding(padding: const EdgeInsets.only(top: 12), child: Text(_error!, style: const TextStyle(color: Colors.redAccent))),
      const SizedBox(height: 18),
      Row(mainAxisAlignment: MainAxisAlignment.center, children: [
        OutlinedButton(onPressed: _pinLocked ? null : () => setState(() { _error = null; Navigator.pop(context); }), child: const Text('Annuler')),
        const SizedBox(width: 12),
        FilledButton(onPressed: _pinLocked ? null : _verifyPin, child: const Text(_pinCode == null ? 'Valider' : 'Déverrouiller')),
      ]),
    ]))),
  );

  Future<void> _verifyPin() async {
    if (_pinInput.length < 4 || _pinInput.length > 6) { setState(() => _error = 'Le PIN doit contenir 4 à 6 chiffres.'); return; }
    if (_pinCode == null) {
      await _storage.write(key: 'zephyr_admin_pin', value: _pinInput);
      if (!mounted) return;
      setState(() { _pinCode = _pinInput; _pinInput = ''; _error = null; });
      await _loadTab(_tab);
    } else {
      if (_pinInput == _pinCode) {
        setState(() { _pinLocked = false; _error = null; });
      } else {
        setState(() { _pinLocked = true; _error = 'PIN incorrect.'; _pinInput = ''; });
        Future.delayed(const Duration(seconds: 10), () { if (mounted) setState(() { _pinLocked = false; _error = null; }); });
      }
    }
  }

  Widget _administratorsView() {
    final rows = _data is List ? List<Map<String, dynamic>>.from((_data as List).map((e) => Map<String, dynamic>.from(e as Map))) : <Map<String, dynamic>>[];
    return Column(children: [
      Align(alignment: Alignment.centerRight, child: FilledButton.icon(onPressed: _createAdmin, icon: const Icon(Icons.person_add), label: const Text('Créer un administrateur'))),
      const SizedBox(height: 10),
      if (rows.isEmpty) _card(title: 'Aucun administrateur', child: const Text('Les administrateurs apparaîtront ici.')),
      for (final r in rows) _card(title: '${r['username'] ?? 'Admin'}', trailing: Chip(label: Text(r['active'] == 1 || r['active'] == true ? 'Actif' : 'Désactivé')),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text('Rôle : Administrateur · Créé le : ${r['createdAt'] ?? '—'}', style: const TextStyle(color: Colors.white70, fontSize: 12)),
          if (r['active'] == 1 || r['active'] == true)
            OutlinedButton(onPressed: () => _toggleAdmin(int.parse('${r['id']}'), false), child: const Text('Désactiver')),
        ])),
    ]);
  }

  Future<void> _createAdmin() async {
    final user = TextEditingController(); final pass = TextEditingController();
    final values = await showDialog<List<String>>(context: context, builder: (context) => AlertDialog(
      title: const Text('Créer un administrateur'),
      content: Column(mainAxisSize: MainAxisSize.min, children: [
        TextField(controller: user, decoration: const InputDecoration(labelText: 'Identifiant')),
        TextField(controller: pass, obscureText: true, decoration: const InputDecoration(labelText: 'Mot de passe (12 caractères minimum)')),
      ])),
      actions: [TextButton(onPressed: () => Navigator.pop(context), child: const Text('Annuler')),
        FilledButton(onPressed: () => Navigator.pop(context, [user.text, pass.text]), child: const Text('Créer'))],
    ));
    if (values == null) return;
    await _request('v1/admin/administrators', method: 'POST', body: {'username': values[0].trim(), 'password': values[1]});
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Administrateur créé.')));
    await _loadTab(_tab);
  }

  Future<void> _toggleAdmin(int id, bool activate) async {
    await _request('v1/admin/administrators/$id', method: 'DELETE');
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(activate ? 'Administrateur réactivé.' : 'Administrateur désactivé.')));
    await _loadTab(_tab);
  }

  Widget _loginView() => Scaffold(
    backgroundColor: const Color(0xFF070B16),
    appBar: AppBar(title: const Text('Espace professionnel'), backgroundColor: const Color(0xFF0D1426)),
    body: Center(child: ConstrainedBox(constraints: const BoxConstraints(maxWidth: 440), child: ListView(padding: const EdgeInsets.all(24), shrinkWrap: true, children: [
      const Icon(Icons.admin_panel_settings_outlined, size: 64, color: Color(0xFF79D7FF)),
      const SizedBox(height: 18), const Text('Connexion administrateur / revendeur', textAlign: TextAlign.center, style: TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.w700)),
      const SizedBox(height: 8), const Text('Utilise ton compte Zéphyr professionnel. Les identifiants du panel VPN ne sont pas acceptés ici.', textAlign: TextAlign.center, style: TextStyle(color: Colors.white70)),
      const SizedBox(height: 24), TextField(controller: _username, textInputAction: TextInputAction.next, decoration: const InputDecoration(labelText: 'Identifiant Zéphyr', border: OutlineInputBorder())),
      const SizedBox(height: 14), TextField(controller: _password, obscureText: true, onSubmitted: (_) => _login(), decoration: const InputDecoration(labelText: 'Mot de passe', border: OutlineInputBorder())),
      if (_error != null) Padding(padding: const EdgeInsets.only(top: 12), child: Text(_error!, style: const TextStyle(color: Colors.redAccent))),
      const SizedBox(height: 18), FilledButton(onPressed: _busy ? null : _login, child: _busy ? const SizedBox(height: 20, width: 20, child: CircularProgressIndicator()) : const Text('Se connecter')),
    ]))),
  );

  @override
  Widget build(BuildContext context) {
    if (_me == null) return _loginView();
    // Code PIN obligatoire pour l'accès aux fonctions admin.
    if (_admin && _pinCode == null) return _pinView();
    if (_admin && _pinLocked) return _pinView();
    final tabs = _tabs;
    Widget content;
    if (_busy && _data == null) {
      content = const Center(child: CircularProgressIndicator());
    } else if (_error != null && _data == null) {
      content = Center(child: Padding(padding: const EdgeInsets.all(24), child: Column(mainAxisSize: MainAxisSize.min, children: [Text(_error!, textAlign: TextAlign.center), const SizedBox(height: 12), OutlinedButton(onPressed: () => _loadTab(_tab), child: const Text('Réessayer'))])));
    } else if (_tab == 0) {
      content = _dashboard();
    } else if (_admin && _tab == 1) {
      content = _resellers();
    } else if ((_admin && _tab == 2) || (!_admin && _tab == 1)) {
      content = _customers();
    } else if (_admin && _tab == 3) {
      content = _sessions();
    } else if (_admin && _tab == 6) {
      content = _administratorsView();
    } else if (tabs[_tab] == 'Mon profil') {
      content = _profileView();
    } else {
      content = _journal();
    }
    return Scaffold(
      backgroundColor: const Color(0xFF070B16),
      appBar: AppBar(
        backgroundColor: const Color(0xFF0D1426),
        title: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(_roleLabel, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700)), Text('${_me?['username'] ?? ''}', style: const TextStyle(fontSize: 12, color: Colors.white70))]),
        actions: [IconButton(tooltip: 'Actualiser', onPressed: () => _loadTab(_tab), icon: const Icon(Icons.refresh)), IconButton(tooltip: 'Déconnexion', onPressed: _logout, icon: const Icon(Icons.logout))],
      ),
      body: Column(children: [
        if (_error != null) MaterialBanner(content: Text(_error!), actions: [TextButton(onPressed: () => setState(() => _error = null), child: const Text('Fermer'))]),
        SizedBox(height: 58, child: ListView(scrollDirection: Axis.horizontal, padding: const EdgeInsets.symmetric(horizontal: 8), children: [for (var i=0;i<tabs.length;i++) Padding(padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 8), child: ChoiceChip(label: Text(tabs[i]), selected: _tab == i, onSelected: (_) => _selectTab(i)))])),
        Expanded(child: RefreshIndicator(onRefresh: () => _loadTab(_tab), child: ListView(padding: const EdgeInsets.fromLTRB(16, 8, 16, 28), children: [content]))),
      ]),
    );
  }
}
