# MAP.md — carte exacte du code Hiddify (phase P0, Zéphyr)

Ce document recense la structure du code sans modifier une seule ligne. Chaque affirmation cite le chemin exact du fichier et le nom de la classe ou de la fonction. Aucun code de Hiddify n'est altéré.

---

## a) Points d'entrée et séquence de démarrage

- `lib/main.dart` — fonction `main()` : entrée du canal dev. Installe `enableFlutterDriverExtension` si `--dart-define=driver` et `!kReleaseMode`, passe en mode edge-to-edge, puis appelle `lazyBootstrap(widgetsBinding, Environment.dev)`.
- `lib/main_prod.dart` — fonction `main()` : entrée du canal prod. Identique à `main.dart` sauf `lazyBootstrap(widgetsBinding, Environment.prod)`. Le Makefile choisit entre les deux via `CHANNEL`.
- `lib/bootstrap.dart` — fonction `lazyBootstrap(widgetsBinding, env)` : séquence complète d'initialisation.
  1. `NativeSplash.preserve(widgetsBinding)` ; `logStart()` ; `FlutterError.onError = Logger.logFlutterError` ; `platformDispatcher.onError = Logger.logPlatformDispatcherError`.
  2. `ProviderContainer` avec `environmentProvider.overrideWithValue(env)` et `retry: (_, _) => null`.
  3. `_init("directories", ...)` — lit `appDirectoriesProvider.future`.
  4. `logAddFile(...)` sur le fichier d'application ; `openAppCrashStore(...)` sur le répertoire de travail.
  5. `_init("app info", ...)` — lit `appInfoProvider.future` ; `_safeInit("form factor", PlatformUtils.readFormFactor)`.
  6. `_init("preferences", ...)` — lit `sharedPreferencesProvider.future` ; `logRing.capacity = Preferences.logBufferSize`.
  7. `_init("analytics", ...)` — lit `analyticsControllerProvider.future` et l'active si besoin.
  8. `_init("preferences migration", ...)` — `PreferencesMigration.migrate()`.
  9. Si `env == Environment.dev` et `appInfo.release.allowCustomUpdateChecker` : gère `Preferences.betaUpdatesJoinedBy` et `Preferences.betaUpdates`.
  10. Si bureau : `_init("window controller", ...)` — `windowNotifierProvider.future` ; `windowNotifierProvider.notifier.show(...)` si pas `silentStart` ; `_init("auto start service", ...)` — `autoStartNotifierProvider.future`.
  11. `_init("logging", ...)` — `logFinish(keepFile: true)` ; `logMarkRun(appInfo.format())`.
  12. `_init("translations", ...)` — `translationsProvider.future`.
  13. `_init("database", ...)` — `_openDatabase(container)` : `dbProvider.customSelect('SELECT 1').get()`, gère `DbNewerThanAppException` et demande un effacement via `_askWipeDb` + `salvageDb` + `Db.deleteFiles()`.
  14. `_init("profile repository", ...)` — `profileRepositoryProvider.future`.
  15. `_safeInit("active profile", ...)` — `activeProfileProvider.future` (timeout 1000 ms).
  16. `_init("chain profile extra security", ...)` et `"chain profile unblocker"` — `chainProfileNotifierProvider(ChainType.extraSecurity).future` et `ChainType.unblocker`.
  17. `_safeInit("hiddify-core", ...)` — `hiddifyCoreServiceProvider.init()` (`lib/hiddifycore/hiddify_core_service.dart`, `HiddifyCoreService.init()`).
  18. `container.listen(activeProxyNotifierProvider, ...)` — écoute avide pour forcer l'évaluation synchrone.
  19. Bureau : `restoreConnectionOnStartup()` sur `connectionNotifierProvider.notifier` (timeout 5000 ms) ; écoute `systemTrayNotifierProvider`, `appControlNotifierProvider`, `globalHotkeysNotifierProvider`.
  20. Android : `FlutterDisplayMode.setHighRefreshRate()`.
  21. `_safeInit("system colors", ...)` — `systemColorSchemesProvider.future` (timeout 1000 ms).
  22. `_safeInit("logo", ...)` — `NativeSplash.precacheLogo` (timeout 1000 ms).
  23. `runApp(UncontrolledProviderScope(container: container, child: NativeSplash.cover(const App())))` ; `NativeSplash.remove` différé 5 s.
- `lib/features/app/widget/app.dart` — widget `App` racine (lu via import dans `bootstrap.dart`).
- `lib/core/db/db.dart` — classe `Db` extends `_$Db with InfraLogger` : `schemaVersion => 8`, tables `ProfileEntries` et `AppProxyEntries`, connexion via `LazyDatabase` → `driftDatabase` dans `AppDirectories.getDatabaseDirectory`, fichier `db.sqlite`. Migration `onUpgrade` avec `_steps` (v1→v8).
- `lib/core/directories/directories_provider.dart` — `appDirectoriesProvider` : fournit `workingDir` et `getDatabaseDirectory`.
- `lib/hiddifycore/hiddify_core_service_provider.dart` — provider Riverpod `hiddifyCoreService` (`@Riverpod(keepAlive: true)`), retourne `HiddifyCoreService(ref)`, `onDispose` appelle `service.core.dispose()`.
- `lib/hiddifycore/hiddify_core_service.dart` — classe `HiddifyCoreService` avec `InfraLogger` :
  - `init()` : appelle `setup()` puis `ref.read(coreRestartSignalProvider.notifier).restart()`.
  - `setup()` / `_setup()` : appelle `core.setup(directories, debug, 1)` (1 = GRPC_NORMAL / mTLS), démarre l'écoute des logs et du statut via `startListeningLogs` / `startListeningStatus`.
  - `start(String path, String name, bool disableMemoryLimit)` : `TaskEither<ConnectionFailure, Unit>`, démarre le noyau (géré ou background).
  - `stop()` : `TaskEither<String, Unit>`, arrête le noyau.
  - `restart(...)`, `reload(...)`, `resetTunnel()`.
  - `watchStatus()` : `Stream<CoreStatus>` à partir de `statusController.stream`.
  - `watchStats()` : `Stream<SystemInfo>` via `core.bgClient.getSystemInfoStream(Empty()).cancelOnUnsubscribe`.
  - `watchConnections(...)` : `Stream<ConnectionList>` via `core.bgClient.connectionsListener(...)`.
- `lib/hiddifycore/core_interface/core_interface_wrapper.dart` — `getCoreInterface()` : retourne `CoreInterfaceMobile()` (Android/iOS), `CoreInterfaceMacOS()`, `CoreInterfaceDesktopTun()` (Windows/Linux), `CoreInterfaceDesktop()`.
- `lib/hiddifycore/grpc_stream_cancel.dart` — extension `cancelOnUnsubscribe` / `cancelOnUnsubscribeKeeping` pour les flux gRPC.
- `lib/hiddifycore/init_signal.dart` — `coreRestartSignalProvider` (signal de redémarrage du noyau).
- `lib/hiddifycore/grpc_errors.dart` — `GrpcError`, `CoreSetupFailure`, `isCoreGoneError`.

Format de configuration attendu : le noyau reçoit un chemin de fichier (`configPath`) et un nom (`configName`) via `StartRequest(configPath: path, configName: name, disableMemoryLimit: ...)`. Le contenu de la configuration est un JSON sing-box. La configuration est écrite dans un fichier par profil (voir section d). Le noyau ne peut pas démarrer depuis une configuration en mémoire sans fichier : `start()` exige un `path` (chemin du fichier de configuration), passé à `core.startManaged(path, name, ...)` ou `core.bgClient.start(StartRequest(configPath: path, ...))`.

Flux de statut de connexion : observé via `HiddifyCoreService.watchStatus()` (section c/e) qui émet sur `statusController.stream` des `CoreStatus` (`CoreStarted`, `CoreStopped`, `CoreStarting`, `CoreWaiting`, `CoreNoAvailableProxies`, `CoreHotReloading`). `ConnectionNotifier` (section e) écoute `_connectionRepo.watchConnectionStatus()`. Une coupure voulue est signalée par `startedByUser = false` dans `Preferences` (positionné par `toggleConnection` avant `_disconnect()`) ; une coupure involontaire est un `Disconnected` avec `connectionFailure` non null (ex. `ServiceLost`), ce qui déclenche `_reconnectAfterServiceLoss()` si `startedByUser` reste vrai.

---

## b) Routage

- Fichier du routeur : `lib/core/router/go_router/routing_config_notifier.dart` (`RoutingConfigNotifier`, `@Riverpod(keepAlive: true)`), construit par `lib/core/router/go_router/go_router_notifier.dart` (`GoRouterNotifer`, `GoRouter.routingConfig`).
- `lib/core/router/go_router/go_router_notifier.dart` : `initialLocation: '/home'`, `navigatorKey: rootNavKey`, `refreshListenable: RefreshListenable(ref)`, `errorBuilder: routeErrorBuilder(rConfig)` qui renvoie vers `/home` en cas de route inconnue.
- `lib/core/router/go_router/routing_config_notifier.dart` : `redirect` gère l'intro (`/intro` si `!Preferences.introCompleted`), les liens profonds (`LinkParser.protocols`), les liens du widget d'accueil (`isHomeWidgetLink`), l'import d'URL (`host == 'import'`), et empêche `chain-options` sans profil.
- Routes complètes (branche `StatefulShellRoute.indexedStack` avec `MyAdaptiveLayout`) :
  - Branche `home` (toujours) : `/home` → `HomePage` ; sous-routes `proxies` (`ProxiesOverviewPage`), `leak-test` (`LeakTestPage`), `network-check` (`NetworkCheckPage`), `connections` (`ConnectionsPage`), et si mobile `profile-details/:id` (`ProfileDetailsPage`).
  - Branche `profiles` (si `showProfilesAction`) : `/profiles` → `ProfilesPage` ; sous-route `profile-details/:id`.
  - Branche `settings` (toujours) : `/settings` → `SettingsPage` ; sous-routes `general` (`GeneralPage`), `auto-select` (`AutoSelectPage`), `routing-options` (`RoutingOptionsPage`) avec sous-routes `rule/:orderId` (`RulePage`), `generic-list/:ruleEnum` (`GenericListPage`), `package-names` (`PackageNamesPage`), `app-list` (`AppListPage`), `dns-options` (`DnsOptionsPage`), `inbound-options` (`InboundOptionsPage`), `tls-tricks` (`TlsTricksPage`), `advanced` (`AdvancedPage`) avec sous-route `filternet` (`FilternetReportPage`), `subscription` (`SubscriptionPage`), `kill-switch` (`KillSwitchPage`), `chain-options` (`ChainOptionsPage`). Si mobile : `logs` (`LogsPage`), `about` (`AboutPage`).
  - Branche `logs` (si pas mobile) : `/logs` → `LogsPage`.
  - Branche `about` (si pas mobile) : `/about` → `AboutPage`.
- Route hors branche : `/intro` → `IntroPage`.
- Route initiale : `/home`.
- Redirections : `/intro` si intro non complétée ; `chain-options` → `/settings` si aucun profil ; liens profonds et liens du widget gérés dans `redirect`.
- Fichiers connexes : `lib/core/router/go_router/helper/active_breakpoint_notifier.dart`, `lib/core/router/go_router/helper/custom_transition.dart`, `lib/core/router/go_router/refresh_listenable.dart`, `lib/core/router/go_router/helper/popup_count_notifier.dart`, `lib/core/router/adaptive_layout/`, `lib/core/router/bottom_sheets/`, `lib/core/router/dialog/`, `lib/core/router/deep_linking/`.

---

## c) Écran d'accueil

- Fichier : `lib/features/home/widget/home_page.dart` — classe `HomePage extends HookConsumerWidget`.
- Widgets : `HomeTitle` (logo + nom + version), `AppVersionLabel`, `ConnectionButton` (`lib/features/home/widget/connection_button.dart`), `ActiveProxyDelayIndicator`, `ActiveProxyFooter` (référencés mais non lus en détail ici), `LocalProxyHint` (`lib/features/home/widget/local_proxy_hint.dart`), `ProfileTile` (`lib/features/home/widget/profile_tile.dart` via import, pas dans le dossier widget listé), `EmptyProfilesHomeBody` (`lib/features/home/widget/empty_profiles_home_body.dart`), `connection_button.dart`, `eclipse_button_painter.dart`, `new_connection_button.dart`, `new_con_button.dart`.
- Bouton de connexion : `ConnectionButton` dans `lib/features/home/widget/connection_button.dart`.
- Carte de profil : `ProfileTile` avec `isMain: true` dans `home_page.dart:150`.
- Sélecteur de proxy : pas de sélecteur dédié sur l'écran d'accueil ; le choix du proxy actif se fait via `ProxiesOverviewPage` (route `/home/proxies`) et `activeProxyNotifierProvider`.
- Providers lus : `translationsProvider` (`lib/core/localization/translations.dart`), `activeProfileProvider` (`lib/features/profile/notifier/active_profile_notifier.dart`), `serviceRunningProvider` (`lib/features/connection/notifier/connection_notifier.dart:417`), `hasAnyProfileProvider` (`lib/features/profile/notifier/active_profile_notifier.dart:20`), `appInfoProvider` (`lib/core/app_info/app_info_provider.dart`), `bottomSheetsNotifierProvider` (`lib/core/router/bottom_sheets/bottom_sheets_notifier.dart`).

---

## d) Profils

### Ajout d'un profil
- `lib/features/profile/data/profile_repository.dart` — `ProfileRepositoryImpl.upsertRemote(url, {replaces, userOverride, cancelToken, activate, profileId, onDuplicate, onRetry})` : ajoute ou met à jour un profil distant depuis une URL. `activate=true` rend le profil actif. `onDuplicate` demande à l'utilisateur s'il utilise l'existant ou ajoute une copie.
- `lib/features/profile/data/profile_repository.dart` — `addLocal(content, {userOverride})` : ajoute un profil local depuis du contenu, retourne son `id`.
- `lib/features/profile/data/profile_parser.dart` — classe `ProfileParser` : `addLocal(...)`, `addRemote(...)`, `updateRemote(...)`, `parse(...)` (nom depuis `profile-title`, `content-disposition`, fragment d'URL, extension de fichier), `expandLinks(...)` (développe les liens d'abonnement imbriqués, 4 téléchargements simultanés), `protocol(...)` (détecte le protocole d'un lien), `profileOverride(...)` (construit le JSON d'override de configuration).
- `lib/features/profile/data/profile_data_source.dart` — `ProfileDao` (Drift) : `insert`, `edit`, `getById`, `getByUrl`, `getByName`, `watchActiveProfile`, `watchProfilesCount`, `watchAll`, `setSortIndexes`, `deleteById`.
- `lib/features/profile/data/profile_path_resolver.dart` — `ProfilePathResolver` : résout `file(id)` et `tempFile(id)` dans le répertoire de travail.
- `lib/features/profile/data/profile_credentials.dart` — `ProfileCredentials` : gestion des identifiants OpenVPN (`carryOvpnUserEdits`, `hasOvpnEndpoint`).
- `lib/features/profile/data/subscription_identity.dart` — `SubscriptionIdentity` : user-agent et headers pour les requêtes d'abonnement.
- `lib/features/profile/model/profile_entity.dart` — `ProfileEntity` (freezed) : `LocalProfileEntity`, `RemoteProfileEntity`.
- `lib/features/profile/data/profile_data_mapper.dart` — `toEntity()`, `toInsertEntry()`, `toUpdateEntry()` sur `ProfileEntry`.

### Import
- Lien (URL) : `profile_repository.dart:upsertRemote` via `bottomSheetsNotifierProvider.notifier.showAddProfile(url: ...)` (déclenché par le routeur dans `routing_config_notifier.dart:104,114` quand `host == 'import'`).
- QR : `lib/features/qr_image/` (notifier + widget), import par scan (pas de détail de lecture QR dans les fichiers lus, dossier présent).
- Presse-papiers : `lib/features/settings/overview/settings_page.dart:79` — `configOptionNotifierProvider.notifier.importFromClipboard()` ; aussi depuis l'écran d'accueil via `showAddProfile`.
- Fichier : `android/app/src/main/AndroidManifest.xml` — `OpenFileActivity` (`.ovpn`, `.conf`, `.zip`, mime types `application/x-openvpn-profile`, `application/zip`, `text/plain`, etc.) ; `lib/features/settings/overview/settings_page.dart:93` — `importFromJsonFile()`.
- Liens profonds app_links : `AndroidManifest.xml` — intent-filter `VIEW` avec schémas `hiddify`, `v2ray`, `v2rayn`, `v2rayng`, `clash`, `clashmeta`, `sing-box` ; `lib/core/router/deep_linking/my_app_links.dart` — `myAppLinks` provider (`AppLinks().uriLinkStream`) ; `lib/core/router/deep_linking/url_protocol/` (API, protocole, handlers Windows/Web) ; `lib/features/deep_link/notifier/deep_link_notifier.dart` — fichier commenté (non actif).
- Stockage (tables Drift) : `lib/core/db/db.dart` — `ProfileEntries` (colonnes `id`, `type`, `active`, `name`, `url`, `lastUpdate`, `updateInterval`, `upload`, `download`, `total`, `expire`, `webPageUrl`, `supportUrl`, `populatedHeaders`, `userOverride`, `pinned`, `sortIndex`) et `AppProxyEntries` (colonnes `mode`, `pkgName`, `flags`). Schémas versionnés dans `lib/core/db/schemas/db/drift_schema_v1.json` … `drift_schema_v8.json`.
- Activation : `profile_repository.dart:setAsActive(id)` met `active = true` et désactive les autres ; `lib/features/profile/notifier/active_profile_notifier.dart` — `ActiveProfile` provider (stream du profil actif), `hasAnyProfile` provider. `HomePage` lit `activeProfileProvider`.

---

## e) Connexion

- Provider qui démarre/arrête : `lib/features/connection/notifier/connection_notifier.dart` — classe `ConnectionNotifier extends _$ConnectionNotifier with AppLogger` (`@Riverpod(keepAlive: true)`).
  - `toggleConnection()` : si `Disconnected` → met `startedByUser = true` puis `_connect()` ; sinon → met `startedByUser = false` puis `_disconnect()`.
  - `mayConnect()` : connecte si état `Disconnected`.
  - `restoreConnectionOnStartup()` : restaure la connexion au démarrage du bureau si `startedByUser` et qu'il y a un profil actif.
  - `_connect(...)` : `_ensureConfig(...)` puis `_connectionRepo.connect(activeProfile, disableMemoryLimit)`.
  - `_disconnect()` : met `Disconnecting()` puis appelle `_connectionRepo.disconnect()`.
  - `reconnect(profile)` : reconnecte quand le profil actif change.
- Service qui parle au noyau en gRPC : `lib/hiddifycore/hiddify_core_service.dart` — classe `HiddifyCoreService`.
  - `start(String path, String name, bool disableMemoryLimit)` : `TaskEither<ConnectionFailure, Unit>`, appelle `core.startManaged(...)` ou `core.bgClient.start(StartRequest(configPath: path, configName: name, disableMemoryLimit: ...))`, attend le résultat via `_startAndWait(...)` qui lit le flux de statut (`CoreStarted` / `CoreStopped`).
  - `stop()` : `TaskEither<String, Unit>`, appelle `core.stop()` ou `core.bgClient.stop(Empty())` via `_stopAndWait()`.
  - `restart(...)` : `core.restartManaged(...)` ou `core.bgClient.restart(...)`.
  - `reload(...)` : hot reload via `core.reloadManaged(...)` ou `core.bgClient.hotReload(...)`, sinon redémarre.
- Fonction qui démarre le noyau : `HiddifyCoreService.init()` → `setup()` → `core.setup(directories, debug, 1)` (mTLS, mode 1).
- Format de configuration attendu : JSON sing-box, passé par chemin de fichier (`configPath`) au noyau. Pas de configuration en mémoire : le noyau exige un fichier sur disque (`lib/features/profile/data/profile_path_resolver.dart` résout `file(id)` ; le fichier est écrit par `profile_repository.dart` via `_profileDataSource.insert` puis `validateConfig` → `_singbox.validateConfigByPath(path, tempPath, ...)`).
- Le noyau ne peut pas démarrer depuis une configuration en mémoire sans fichier : `start()` exige un `path` de fichier ; il n'existe pas d'API `startFromContent` ou équivalent dans `HiddifyCoreService`.
- Où le fichier de configuration est écrit : `lib/features/profile/data/profile_repository.dart` — `upsertRemote` écrit le fichier temp puis le fichier final via `_profileDataSource.insert(profEntity)` ; `addLocal` écrit `tempFile` puis `file`. Le résolveur de chemin est `lib/features/profile/data/profile_path_resolver.dart`.
- Flux de statut de connexion : observé via `HiddifyCoreService.watchStatus()` → `statusController.stream` (`CoreStatus`) ; `ConnectionNotifier.build()` écoute `_connectionRepo.watchConnectionStatus()` et émet `ConnectionStatus` (`Connecting`, `Connected`, `Waiting`, `NoAvailableProxies`, `Disconnecting`, `Disconnected`, `HotReloading`).
- Distinguer coupure voulue / involontaire : `Preferences.startedByUser` (booléen). Positionné à `true` avant `_connect()` (`connection_notifier.dart:247`) et à `false` avant `_disconnect()` (`connection_notifier.dart:253`). Un `Disconnected` avec `connectionFailure == null` et `startedByUser == false` est une coupure voulue ; un `Disconnected` avec `connectionFailure != null` (ex. `ServiceLost`) est une coupure involontaire, qui déclenche `_reconnectAfterServiceLoss()` si `startedByUser` reste vrai.

Fichiers de données de la connexion :
- `lib/features/connection/data/connection_repository.dart` — `ConnectionRepository`.
- `lib/features/connection/data/connection_data_providers.dart` — providers de données.
- `lib/features/connection/model/connection_status.dart` — `ConnectionStatus` (freezed).
- `lib/features/connection/model/connection_failure.dart` — `ConnectionFailure` (freezed).
- `lib/features/connection/model/startup_connection.dart` — `startupConnection`.

---

## f) Statistiques de trafic

- `lib/features/stats/notifier/stats_notifier.dart` — `StatsNotifier` (`@riverpod`), émet `Stream<SystemInfo>` via `statsRepositoryProvider.watchStats()` et `coreRestartSignalProvider`.
- `lib/features/stats/data/stats_repository.dart` — `StatsRepositoryImpl.watchStats()` délègue à `singbox.watchStats()`.
- `lib/hiddifycore/hiddify_core_service.dart:watchStats()` — retourne `core.bgClient.getSystemInfoStream(Empty()).cancelOnUnsubscribe` → `Stream<SystemInfo>`.
- `lib/singbox/model/singbox_stats.dart` — `SystemInfo` (modèle des stats du noyau).
- Les octets envoyés/reçus : `SystemInfo` contient `uplinkTotal` / `downlinkTotal` (lu dans `connection_notifier.dart:59` : `stats.value?.downlinkTotal.toInt()` pour le prompt de avis magasin).
- Widgets : `lib/features/stats/widget/stats_card.dart`, `lib/features/stats/widget/side_bar_stats_overview.dart`.

---

## g) Thème

- `lib/core/theme/app_theme.dart` — classe `AppTheme(mode, fontFamily)` :
  - `lightTheme(ColorScheme?)` : `ThemeData(useMaterial3: true, colorScheme: ColorScheme.fromSeed(seedColor: 0xFF293CA0), fontFamily, fontFamilyFallback: [FontFamily.hiddify, FontFamily.emoji], extensions: [ConnectionButtonTheme.light])`.
  - `darkTheme(ColorScheme?)` : `ThemeData(useMaterial3: true, colorScheme: ColorScheme.fromSeed(seedColor: 0xFF293CA0, brightness: Brightness.dark), scaffoldBackgroundColor: mode.trueBlack ? Colors.black : scheme.surface, ...)`.
  - `cupertinoThemeData(...)` : thème Cupertino basé sur Material.
- `lib/core/theme/app_theme_mode.dart` — enum `AppThemeMode` (`system`, `light`, `dark`, `black`).
- `lib/core/theme/theme_extensions.dart` — extensions de thème (dont `ConnectionButtonTheme`).
- `lib/core/theme/theme_preferences.dart` + `theme_preferences.g.dart` — préférences de thème (`themeMode`, etc.).
- `lib/core/theme/system_color_schemes.dart` — `systemColorSchemesProvider` (Material You / dynamic_color).
- Police de Hiddify : `pubspec.yaml` — famille `Hiddify` avec `assets/fonts/Hiddify-Regular.ttf`, `Hiddify-Medium.ttf` (weight 500), `Hiddify-Bold.ttf` (weight 700) ; famille `Emoji` avec `assets/fonts/Emoji.ttf`. `lib/core/theme/app_theme.dart:16` — `fontFamilyFallback = [FontFamily.hiddify, FontFamily.emoji]`. `lib/gen/fonts.gen.dart` — génération `FontFamily`.
- `pubspec.yaml:211` — `flutter_gen: output: lib/gen/`.
- dynamic_color : `pubspec.yaml:99` — dépendance `dynamic_color: ^2.1.0` ; utilisée via `lib/core/theme/system_color_schemes.dart`.
- Mode sombre et clair : géré par `AppThemeMode` et `ThemeData` (light/dark).

---

## h) Traductions

- Structure slang : `lib/core/localization/translations.dart` — provider `translations` (`@Riverpod(keepAlive: true)`) qui retourne `Future<Translations>` via `localePreferencesProvider.build()`. Exporte `package:hiddify/gen/translations.g.dart`.
- Dossier des fichiers : `lib/core/localization/` (`translations.dart`, `translations.g.dart`, `locale_preferences.dart`, `locale_preferences.g.dart`, `fallback_localizations.dart`, `locale_extensions.dart`). Fichiers de traduction générés dans `lib/gen/translations.g.dart` (via slang, `pubspec.yaml:29-30`).
- Langue par défaut : définie dans `lib/core/localization/locale_preferences.dart` (localePreferencesProvider), français par défaut selon MASTER.md section 4 ("français par défaut puis anglais").
- Comment ajouter une clé : éditer le fichier source de traduction slang (généralement un fichier `.dart` avec les annotations slang ou un fichier JSON source, selon la config slang du projet), puis lancer `dart run slang` (ou `make translate`) pour régénérer `lib/gen/translations.g.dart`. Les clés sont accessibles via `t.pages.xxx`, `t.common.xxx`, `t.dialogs.xxx`, etc.
- `lib/core/localization/locale_preferences.dart` — gère la langue choisie et `languageCode`.

---

## i) Paramètres et écrans avancés

- `lib/features/settings/overview/settings_page.dart` — `SettingsPage` : écran principal des réglages. Sections :
  - `general` → `GeneralPage` (`lib/features/settings/overview/sections/general_page.dart`)
  - `subscriptionOptions` → `SubscriptionPage` (`lib/features/settings/overview/sections/subscription_page.dart`)
  - `chainOptions` → `ChainOptionsPage` (`lib/features/settings/overview/sections/chain_options_page.dart`)
  - `autoSelect` → `AutoSelectPage` (`lib/features/settings/overview/sections/auto_select_page.dart`)
  - `routingOptions` → `RoutingOptionsPage` (`lib/features/settings/overview/sections/routing_options_page.dart`) avec sous-routes `rule/:orderId` (`RulePage`, `lib/features/route_rules/overview/rule_page.dart`), `generic-list/:ruleEnum` (`GenericListPage`, `lib/features/route_rules/overview/generic_list_page.dart`), `package-names` (`PackageNamesPage`, `lib/features/route_rules/overview/package_names_page.dart`), `app-list` (`AppListPage`, `lib/features/app_based_routing/overview/app_list_page.dart`)
  - `dnsOptions` → `DnsOptionsPage` (`lib/features/settings/overview/sections/dns_options_page.dart`)
  - `inboundOptions` → `InboundOptionsPage` (`lib/features/settings/overview/sections/inbound_options_page.dart`)
  - `tlsTricks` → `TlsTricksPage` (`lib/features/settings/overview/sections/tls_tricks_page.dart`)
  - `advanced` → `AdvancedPage` (`lib/features/settings/overview/sections/advanced_page.dart`) avec sous-route `filternet` (`FilternetReportPage`, `lib/features/filternet/widget/filternet_report_page.dart`)
  - `kill-switch` → `KillSwitchPage` (`lib/features/kill_switch/widget/kill_switch_page.dart`)
  - `logs` (mobile uniquement) → `LogsPage` (`lib/features/log/overview/logs_page.dart`)
  - `about` (mobile uniquement) → `AboutPage` (`lib/features/about/widget/about_page.dart`)
  - `resetTunnel` (iOS/macOS uniquement) → `resetTunnelNotifierProvider` (`lib/features/settings/notifier/reset_tunnel/`)
- Fichiers de chaque écran :
  - `lib/features/settings/overview/sections/general_page.dart`
  - `lib/features/settings/overview/sections/subscription_page.dart`
  - `lib/features/settings/overview/sections/chain_options_page.dart`
  - `lib/features/settings/overview/sections/auto_select_page.dart`
  - `lib/features/settings/overview/sections/routing_options_page.dart`
  - `lib/features/settings/overview/sections/dns_options_page.dart`
  - `lib/features/settings/overview/sections/inbound_options_page.dart`
  - `lib/features/settings/overview/sections/tls_tricks_page.dart`
  - `lib/features/settings/overview/sections/advanced_page.dart`
  - `lib/features/kill_switch/widget/kill_switch_page.dart`
  - `lib/features/log/overview/logs_page.dart`
  - `lib/features/about/widget/about_page.dart`
  - `lib/features/route_rules/overview/rule_page.dart`
  - `lib/features/route_rules/overview/generic_list_page.dart`
  - `lib/features/route_rules/overview/package_names_page.dart`
  - `lib/features/app_based_routing/overview/app_list_page.dart`
  - `lib/features/filternet/widget/filternet_report_page.dart`
- Notifiers de réglages : `lib/features/settings/notifier/config_option/config_option_notifier.dart`, `lib/features/settings/notifier/battery_optimization/`, `lib/features/settings/notifier/reset_tunnel/`.
- Répository d'options : `lib/features/settings/data/config_option_repository.dart`.
- Modèles de réglages : `lib/features/settings/model/`.

---

## j) Télémétrie et réseau tiers

- Sentry : `pubspec.yaml:60-61` — `sentry: ^10.3.0`, `sentry_dart_plugin: ^2.4.1` ; `pubspec.yaml:236-240` — config `sentry` (upload_debug_symbols, upload_source_maps, upload_sources, log_level: info, ignore_missing: true) ; `lib/utils/sentry_utils.dart` — `sentryBeforeSend(event, hint)` et `canSendEvent(throwable)` (filtre `DioException`, `SocketException`, `UnknownIp`, `HttpException`, `HandshakeException`, `ExpectedFailure`, `ExpectedMeasuredFailure`) ; `lib/utils/sentry_riverpod_observer.dart` — observateur Riverpod pour Sentry ; `lib/core/analytics/analytics_controller.dart` — contrôleur d'analytics ; `lib/core/logger/sinks/sentry_sink.dart` (référencé dans `logger_setup.dart:8`) ; `connection_notifier.dart:370` — `Sentry.captureException(Exception(err.toString()))` quand l'erreur contient "panic".
  - Domaine : configuré via `--dart-define sentry_dsn=` (Makefile:66,67), pas de domaine en dur dans le code Dart lu.
- Vérification de mise à jour (upgrader) : `pubspec.yaml:78` — `upgrader: ^14.0.0` ; `lib/features/app_update/notifier/app_update_notifier.dart` — provider `upgrader` (`@riverpod`) qui crée `UpgraderPlayStore()` (Android/Google Play) ou `UpgraderAppStore()` (iOS/App Store) ; `lib/features/app_update/notifier/app_updater.dart` — `AppUpdater` télécharge et installe les mises à jour via `hiddifyCoreServiceProvider.downloadFile(...)` depuis les assets GitHub (domaine `github.com` et jsDelivr/mirror via le noyau).
- Demande d'avis (advanced_in_app_review) : `pubspec.yaml:90` — `advanced_in_app_review: ^2.1.0` ; `lib/features/connection/notifier/connection_notifier.dart:40-77` — `_watchForStoreReview()` utilise `AdvancedInAppReview()` pour demander un avis après 5 min de connexion et 5 Mo téléchargés (Android uniquement, une fois).
- Appels dio vers des domaines externes : `pubspec.yaml:43` — `dio: ^5.4.1` ; `lib/features/app_update/data/app_update_repository.dart` + `lib/features/app_update/data/github_release_parser.dart` — vérification de version sur GitHub (domaine `github.com` ou API GitHub) ; `lib/features/profile/data/profile_parser.dart` — téléchargement de profils depuis des URLs utilisateur (domaines variables, pas de domaine en dur) ; `lib/features/profile/data/http_proxy_link.dart` — liens proxy HTTP.
- Pas d'autre appel réseau vers un service tiers autorisé (MASTER.md section 5, point 49 : "Aucun appel réseau vers un service tiers. Le seul trafic autorisé est celui du noyau pour la connexion de test.").

---

## k) Android

- `android/app/build.gradle` :
  - `namespace 'com.hiddify.hiddify'` (ligne 61)
  - `applicationId "app.hiddify.com"` (ligne 76)
  - `compileSdkVersion 36`, `targetSdkVersion 36`, `minSdkVersion flutter.minSdkVersion`
  - `versionCode` / `versionName` depuis `local.properties`
  - Signing config conditionnelle (`key.properties`)
- Label : `AndroidManifest.xml:34` — `android:label="Hiddify"`.
- Icônes : `AndroidManifest.xml:33` — `android:icon="@mipmap/ic_launcher"` ; `android:roundIcon="@mipmap/ic_launcher_round"` ; `android:banner="@mipmap/ic_banner"` ; dossiers `mipmap-anydpi-v26`, `mipmap-hdpi`, `mipmap-mdpi`, `mipmap-xhdpi`, `mipmap-xxhdpi`, `mipmap-xxxhdpi`.
- `flutter_native_splash` : `pubspec.yaml:218-226` — `color: "#FBF8FF"`, `color_dark: "#121318"`, `image: assets/images/source/ic_launcher_splash.png`, `android_12` avec `ic_launcher_foreground.png`.
- Service VPN : `AndroidManifest.xml:204-217` — `.bg.VPNService` avec `android.permission.BIND_VPN_SERVICE`, `foregroundServiceType="specialUse"`, intent-filter `android.net.VpnService`, `SUPPORTS_ALWAYS_ON=true` ; `.bg.ProxyService` (foregroundServiceType specialUse, subtype "proxy") ; `.bg.TileService` (quick settings, `BIND_QUICK_SETTINGS_TILE`).
- Permission VPN : `android.permission.INTERNET`, `FOREGROUND_SERVICE`, `FOREGROUND_SERVICE_SPECIAL_USE`, `POST_NOTIFICATIONS`, `RECEIVE_BOOT_COMPLETED`, `CHANGE_NETWORK_STATE`, `REQUEST_IGNORE_BATTERY_OPTIMIZATIONS`, `CAMERA`, `QUERY_ALL_PACKAGES`, `${installPackagesPermission}`.
- Notification de premier plan : `FOREGROUND_SERVICE_SPECIAL_USE` + `VPNService` avec `foregroundServiceType="specialUse"`.
- Liens profonds déclarés : `AndroidManifest.xml:90-108` — intent-filter `VIEW` avec schémas `hiddify`, `v2ray`, `v2rayn`, `v2rayng`, `clash`, `clashmeta`, `sing-box` ; `OpenFileActivity` (lignes 133-153) pour `.ovpn`, `.conf`, `.zip`, mime types divers.
- `android/app/src/main/res/values/strings.xml` — chaînes Android (Stop, Toggle, Connect, Disconnect, statuts, widget, etc.).
- `android/gradle.properties` — modifié (LF→CRLF), contient `kotlin.incremental=false` (MASTER.md section 3).

---

## Tableau — Zones de patch (Zéphyr)

| Zone | Fichier | Fonction / élément | Nature du changement prévu |
|------|---------|-------------------|----------------------------|
| Point d'entrée | `lib/main.dart` | `main()` | Ajouter l'initialisation Zephyr (flags, thème, zonage) avant `lazyBootstrap` |
| Point d'entrée | `lib/main_prod.dart` | `main()` | Idem pour le canal prod |
| Bootstrap | `lib/bootstrap.dart` | `lazyBootstrap()` | Ajouter l'initialisation des services Zephyr (licence, vault, identité) avant `runApp` |
| Routage | `lib/core/router/go_router/routing_config_notifier.dart` | `RoutingConfigNotifier.build()` | Ajouter les routes Zephyr (activation, statut, paramètres Zéphyr) et redirections |
| Thème | `lib/core/theme/app_theme.dart` | `AppTheme.lightTheme/darkTheme` | Remplacer les couleurs et polices par la charte Zéphyr (bg0/bg1/bg2, accent, Sora, Plus Jakarta Sans) |
| Thème | `pubspec.yaml` | `flutter > fonts` | Ajouter les polices Zéphyr dans `assets/fonts/zephyr/` |
| Accueil | `lib/features/home/widget/home_page.dart` | `HomePage.build()` | Remplacer le bouton de connexion, la carte de profil et l'interface par le design Zéphyr |
| Connexion | `lib/features/connection/notifier/connection_notifier.dart` | `ConnectionNotifier.toggleConnection()` / `_connect()` / `_disconnect()` | Contrôle d'accès Zéphyr avant connexion (ticket, quota, session) |
| Connexion | `lib/hiddifycore/hiddify_core_service.dart` | `HiddifyCoreService.start()` / `stop()` | Passer la configuration générée par le serveur (Zéphyr) au noyau |
| Liens profonds | `lib/core/router/deep_linking/my_app_links.dart` | `myAppLinks` | Gérer les liens d'activation/import Zéphyr |
| Liens profonds | `android/app/src/main/AndroidManifest.xml` | intent-filter `VIEW` | Ajouter les schémas de liens profonds Zéphyr |
| Télémétrie | `lib/utils/sentry_utils.dart` | `sentryBeforeSend()` | Masquer la clé de licence avant envoi à Sentry |
| Télémétrie | `lib/features/connection/notifier/connection_notifier.dart` | `_watchForStoreReview()` | Désactiver/remplacer le prompt de avis magasin Zéphyr |
| Branding | `android/app/src/main/AndroidManifest.xml` | `android:label` | Changer "Hiddify" en "Zéphyr" |
| Branding | `lib/features/home/widget/home_page.dart` | `HomeTitle` | Remplacer le logo et le nom par Zéphyr |
| Branding | `pubspec.yaml` | `flutter_native_splash` | Changer l'image et les couleurs du splash |
| Données | `lib/core/db/db.dart` | `Db` (schemaVersion) | Ajouter les tables Zéphyr (ticket, autorité, quotas) avec migration |

---

Fin de MAP.md. Aucune ligne de code n'a été modifiée. `git diff` ne montre que `docs/zephyr/`.