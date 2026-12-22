// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'singbox_config_option.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_SingboxConfigOption _$SingboxConfigOptionFromJson(Map<String, dynamic> json) =>
    _SingboxConfigOption(
      region: json['region'] as String,
      defaultProxy:
          $enumDecodeNullable(_$DefaultProxyEnumMap, json['default-proxy']) ??
          DefaultProxy.lowest,
      useSystemTlsEngine: json['use-system-tls-engine'] as bool? ?? true,
      certificateStore:
          $enumDecodeNullable(
            _$CertificateStoreEnumMap,
            json['certificate-store'],
          ) ??
          CertificateStore.chrome,
      executeConfigAsIs: json['execute-config-as-is'] as bool,
      logLevel: $enumDecode(_$LogLevelEnumMap, json['log-level']),
      logLevelUntil: json['log-level-until'] == null
          ? null
          : DateTime.parse(json['log-level-until'] as String),
      logLevelAfter: $enumDecodeNullable(
        _$LogLevelEnumMap,
        json['log-level-after'],
      ),
      resolveDestination: json['resolve-destination'] as bool,
      blockQuic: json['block-quic'] as bool?,
      ipv6Mode: $enumDecode(_$IPv6ModeEnumMap, json['ipv6-mode']),
      remoteDnsAddress: json['remote-dns-address'] as String,
      remoteDnsDomainStrategy: $enumDecode(
        _$DomainStrategyEnumMap,
        json['remote-dns-domain-strategy'],
      ),
      directDnsAddress: json['direct-dns-address'] as String,
      directDnsDomainStrategy: $enumDecode(
        _$DomainStrategyEnumMap,
        json['direct-dns-domain-strategy'],
      ),
      mixedPort: (json['mixed-port'] as num).toInt(),
      tproxyPort: (json['tproxy-port'] as num).toInt(),
      directPort: (json['direct-port'] as num).toInt(),
      redirectPort: (json['redirect-port'] as num).toInt(),
      enableMixedPort: json['enable-mixed-port'] as bool,
      enableTproxyPort: json['enable-tproxy-port'] as bool,
      enableDirectPort: json['enable-direct-port'] as bool,
      enableRedirectPort: json['enable-redirect-port'] as bool,
      tunImplementation: $enumDecode(
        _$TunImplementationEnumMap,
        json['tun-implementation'],
      ),
      mtu: (json['mtu'] as num).toInt(),
      strictRoute: json['strict-route'] as bool,
      autoRedirect: json['auto-redirect'] as bool? ?? true,
      routeExcludeAddress:
          (json['route-exclude-address'] as List<dynamic>?)
              ?.map((e) => e as String)
              .toList() ??
          const <String>[],
      connectionTestUrl: json['connection-test-url'] as String,
      ipinfoUrl: json['ipinfo-url'] as String?,
      keepTop: (json['keep-top'] as num?)?.toInt() ?? -1,
      keepTopQuick: json['keep-top-quick'] as bool? ?? false,
      keepTopFirstFound: json['keep-top-first-found'] as bool? ?? false,
      keepTopCountries:
          (json['keep-top-countries'] as List<dynamic>?)
              ?.map((e) => e as String)
              .toList() ??
          const <String>[],
      keepTopProtocols:
          (json['keep-top-protocols'] as List<dynamic>?)
              ?.map((e) => e as String)
              .toList() ??
          const <String>[],
      keepTopTransports:
          (json['keep-top-transports'] as List<dynamic>?)
              ?.map((e) => e as String)
              .toList() ??
          const <String>[],
      keepTopPinned:
          (json['keep-top-pinned'] as List<dynamic>?)
              ?.map((e) => e as String)
              .toList() ??
          const <String>[],
      keepTags:
          (json['keep-tags'] as List<dynamic>?)
              ?.map((e) => e as String)
              .toList() ??
          const <String>[],
      urlTestInterval: const IntervalInSecondsConverter().fromJson(
        (json['url-test-interval'] as num).toInt(),
      ),
      transferCheck: json['transfer-check'] == null
          ? const SingboxTransferCheckOption()
          : SingboxTransferCheckOption.fromJson(
              json['transfer-check'] as Map<String, dynamic>,
            ),
      enableClashApi: json['enable-clash-api'] as bool,
      clashApiPort: (json['clash-api-port'] as num).toInt(),
      findProcess: json['find-process'] as bool? ?? false,
      enableTun: json['enable-tun'] as bool,
      routerMode: json['router-mode'] as bool? ?? false,
      killSwitch: json['kill-switch'] as bool? ?? false,
      killSwitchAllowLan: json['kill-switch-allow-lan'] as bool? ?? true,
      killSwitchFirewall: json['kill-switch-firewall'] as bool? ?? true,
      setSystemProxy: json['set-system-proxy'] as bool,
      allowConnectionFromLan: json['allow-connection-from-lan'] as bool,
      lanSharingPassword: json['lan-sharing-password'] as String,
      lanSharingPort: (json['lan-sharing-port'] as num).toInt(),
      lanSharingAllowedIps:
          (json['lan-sharing-allowed-ips'] as List<dynamic>?)
              ?.map((e) => e as String)
              .toList() ??
          const <String>[],
      lanSharingTrustedWifi:
          (json['lan-sharing-trusted-wifi'] as List<dynamic>?)
              ?.map((e) => e as String)
              .toList() ??
          const <String>[],
      lanSharingTrustWired: json['lan-sharing-trust-wired'] as bool? ?? true,
      localProxyAuth: json['local-proxy-auth'] as bool,
      localProxyInVpn: json['local-proxy-in-vpn'] as bool,
      appProxyPort: (json['app-proxy-port'] as num?)?.toInt() ?? 0,
      appProxySecret: json['app-proxy-secret'] as String? ?? '',
      enableFakeDns: json['enable-fake-dns'] as bool,
      independentDnsCache: json['independent-dns-cache'] as bool,
      routeRule: json['route-rule'] as Map<String, dynamic>,
      tlsTricks: SingboxTlsTricks.fromJson(
        json['tls-tricks'] as Map<String, dynamic>,
      ),
      chainStatus: $enumDecode(_$ChainStatusEnumMap, json['chain-status']),
      extraSecurity: SingboxExtraSecurityOption.fromJson(
        json['extra-security'] as Map<String, dynamic>,
      ),
      unblocker: SingboxUnblockerOption.fromJson(
        json['unblocker'] as Map<String, dynamic>,
      ),
    );

Map<String, dynamic> _$SingboxConfigOptionToJson(
  _SingboxConfigOption instance,
) => <String, dynamic>{
  'region': instance.region,
  'default-proxy': _$DefaultProxyEnumMap[instance.defaultProxy]!,
  'use-system-tls-engine': instance.useSystemTlsEngine,
  'certificate-store': _$CertificateStoreEnumMap[instance.certificateStore]!,
  'execute-config-as-is': instance.executeConfigAsIs,
  'log-level': _$LogLevelEnumMap[instance.logLevel]!,
  'log-level-until': instance.logLevelUntil?.toIso8601String(),
  'log-level-after': _$LogLevelEnumMap[instance.logLevelAfter],
  'resolve-destination': instance.resolveDestination,
  'block-quic': instance.blockQuic,
  'ipv6-mode': _$IPv6ModeEnumMap[instance.ipv6Mode]!,
  'remote-dns-address': instance.remoteDnsAddress,
  'remote-dns-domain-strategy':
      _$DomainStrategyEnumMap[instance.remoteDnsDomainStrategy]!,
  'direct-dns-address': instance.directDnsAddress,
  'direct-dns-domain-strategy':
      _$DomainStrategyEnumMap[instance.directDnsDomainStrategy]!,
  'mixed-port': instance.mixedPort,
  'tproxy-port': instance.tproxyPort,
  'direct-port': instance.directPort,
  'redirect-port': instance.redirectPort,
  'enable-mixed-port': instance.enableMixedPort,
  'enable-tproxy-port': instance.enableTproxyPort,
  'enable-direct-port': instance.enableDirectPort,
  'enable-redirect-port': instance.enableRedirectPort,
  'tun-implementation': _$TunImplementationEnumMap[instance.tunImplementation]!,
  'mtu': instance.mtu,
  'strict-route': instance.strictRoute,
  'auto-redirect': instance.autoRedirect,
  'route-exclude-address': instance.routeExcludeAddress,
  'connection-test-url': instance.connectionTestUrl,
  'ipinfo-url': instance.ipinfoUrl,
  'keep-top': instance.keepTop,
  'keep-top-quick': instance.keepTopQuick,
  'keep-top-first-found': instance.keepTopFirstFound,
  'keep-top-countries': instance.keepTopCountries,
  'keep-top-protocols': instance.keepTopProtocols,
  'keep-top-transports': instance.keepTopTransports,
  'keep-top-pinned': instance.keepTopPinned,
  'keep-tags': instance.keepTags,
  'url-test-interval': const IntervalInSecondsConverter().toJson(
    instance.urlTestInterval,
  ),
  'transfer-check': instance.transferCheck.toJson(),
  'enable-clash-api': instance.enableClashApi,
  'clash-api-port': instance.clashApiPort,
  'find-process': instance.findProcess,
  'enable-tun': instance.enableTun,
  'router-mode': instance.routerMode,
  'kill-switch': instance.killSwitch,
  'kill-switch-allow-lan': instance.killSwitchAllowLan,
  'kill-switch-firewall': instance.killSwitchFirewall,
  'set-system-proxy': instance.setSystemProxy,
  'allow-connection-from-lan': instance.allowConnectionFromLan,
  'lan-sharing-password': instance.lanSharingPassword,
  'lan-sharing-port': instance.lanSharingPort,
  'lan-sharing-allowed-ips': instance.lanSharingAllowedIps,
  'lan-sharing-trusted-wifi': instance.lanSharingTrustedWifi,
  'lan-sharing-trust-wired': instance.lanSharingTrustWired,
  'local-proxy-auth': instance.localProxyAuth,
  'local-proxy-in-vpn': instance.localProxyInVpn,
  'app-proxy-port': instance.appProxyPort,
  'app-proxy-secret': instance.appProxySecret,
  'enable-fake-dns': instance.enableFakeDns,
  'independent-dns-cache': instance.independentDnsCache,
  'route-rule': instance.routeRule,
  'tls-tricks': instance.tlsTricks.toJson(),
  'chain-status': _$ChainStatusEnumMap[instance.chainStatus]!,
  'extra-security': instance.extraSecurity.toJson(),
  'unblocker': instance.unblocker.toJson(),
};

const _$DefaultProxyEnumMap = {
  DefaultProxy.lowest: 'lowest',
  DefaultProxy.stable: 'stable',
  DefaultProxy.spread: 'spread',
  DefaultProxy.firstAlive: 'first-alive',
  DefaultProxy.gaming: 'gaming',
  DefaultProxy.streaming: 'streaming',
};

const _$CertificateStoreEnumMap = {
  CertificateStore.chrome: 'chrome',
  CertificateStore.mozilla: 'mozilla',
  CertificateStore.system: 'system',
};

const _$LogLevelEnumMap = {
  LogLevel.trace: 'trace',
  LogLevel.debug: 'debug',
  LogLevel.info: 'info',
  LogLevel.warn: 'warn',
  LogLevel.error: 'error',
  LogLevel.fatal: 'fatal',
  LogLevel.panic: 'panic',
};

const _$IPv6ModeEnumMap = {
  IPv6Mode.ipv4Only: 'ipv4_only',
  IPv6Mode.preferIPv4: 'prefer_ipv4',
  IPv6Mode.preferIPv6: 'prefer_ipv6',
};

const _$DomainStrategyEnumMap = {
  DomainStrategy.auto: '',
  DomainStrategy.preferIpv6: 'prefer_ipv6',
  DomainStrategy.preferIpv4: 'prefer_ipv4',
  DomainStrategy.ipv4Only: 'ipv4_only',
  DomainStrategy.ipv6Only: 'ipv6_only',
};

const _$TunImplementationEnumMap = {
  TunImplementation.sing15: 'sing15',
  TunImplementation.mixed: 'mixed',
  TunImplementation.system: 'system',
  TunImplementation.gvisor: 'gvisor',
};

const _$ChainStatusEnumMap = {
  ChainStatus.off: 'off',
  ChainStatus.extraSecurity: 'extra_security',
  ChainStatus.unblocker: 'unblocker',
};

_SingboxExtraSecurityOption _$SingboxExtraSecurityOptionFromJson(
  Map<String, dynamic> json,
) => _SingboxExtraSecurityOption(
  mode: json['mode'] as String,
  warp: SingboxExtraSecurityWarpOption.fromJson(
    json['warp'] as Map<String, dynamic>,
  ),
  psiphon: SingboxExtraSecurityPsiphonOption.fromJson(
    json['psiphon'] as Map<String, dynamic>,
  ),
  profile: SingboxExtraSecurityProfileOption.fromJson(
    json['profile'] as Map<String, dynamic>,
  ),
);

Map<String, dynamic> _$SingboxExtraSecurityOptionToJson(
  _SingboxExtraSecurityOption instance,
) => <String, dynamic>{
  'mode': instance.mode,
  'warp': instance.warp.toJson(),
  'psiphon': instance.psiphon.toJson(),
  'profile': instance.profile.toJson(),
};

_SingboxUnblockerOption _$SingboxUnblockerOptionFromJson(
  Map<String, dynamic> json,
) => _SingboxUnblockerOption(
  mode: json['mode'] as String,
  warp: SingboxUnblockerWarpOption.fromJson(
    json['warp'] as Map<String, dynamic>,
  ),
  psiphon: SingboxUnblockerPsiphonOption.fromJson(
    json['psiphon'] as Map<String, dynamic>,
  ),
  profile: SingboxUnblockerProfileOption.fromJson(
    json['profile'] as Map<String, dynamic>,
  ),
);

Map<String, dynamic> _$SingboxUnblockerOptionToJson(
  _SingboxUnblockerOption instance,
) => <String, dynamic>{
  'mode': instance.mode,
  'warp': instance.warp.toJson(),
  'psiphon': instance.psiphon.toJson(),
  'profile': instance.profile.toJson(),
};

_SingboxWarpScannerOption _$SingboxWarpScannerOptionFromJson(
  Map<String, dynamic> json,
) => _SingboxWarpScannerOption(
  searchNoise: json['search-noise'] as bool? ?? true,
  maxRtt: (json['max-rtt'] as num?)?.toInt() ?? 0,
  timeout: (json['timeout'] as num?)?.toInt() ?? 0,
  count: (json['count'] as num?)?.toInt() ?? 0,
  concurrency: (json['concurrency'] as num?)?.toInt() ?? 0,
  ports:
      (json['ports'] as List<dynamic>?)
          ?.map((e) => (e as num).toInt())
          .toList() ??
      const <int>[],
  cidrs:
      (json['cidrs'] as List<dynamic>?)?.map((e) => e as String).toList() ??
      const <String>[],
);

Map<String, dynamic> _$SingboxWarpScannerOptionToJson(
  _SingboxWarpScannerOption instance,
) => <String, dynamic>{
  'search-noise': instance.searchNoise,
  'max-rtt': instance.maxRtt,
  'timeout': instance.timeout,
  'count': instance.count,
  'concurrency': instance.concurrency,
  'ports': instance.ports,
  'cidrs': instance.cidrs,
};

_SingboxWarpMasqueOption _$SingboxWarpMasqueOptionFromJson(
  Map<String, dynamic> json,
) => _SingboxWarpMasqueOption(
  vhttp: json['vhttp'] as String? ?? 'auto',
  serverName: json['server-name'] as String? ?? '',
  useIpv6: json['use-ipv6'] as bool? ?? false,
  udpTimeout: (json['udp-timeout'] as num?)?.toInt() ?? 0,
  udpKeepalive: (json['udp-keepalive'] as num?)?.toInt() ?? 0,
  udpInitialPacketSize: (json['udp-initial-packet-size'] as num?)?.toInt() ?? 0,
  reconnectDelay: (json['reconnect-delay'] as num?)?.toInt() ?? 0,
  tlsInsecure: json['tls-insecure'] as bool? ?? false,
  tlsFragment: json['tls-fragment'] as bool? ?? false,
  tlsFragmentFallbackDelay:
      (json['tls-fragment-fallback-delay'] as num?)?.toInt() ?? 0,
  tlsRecordFragment: json['tls-record-fragment'] as bool? ?? false,
  echEnabled: json['ech-enabled'] as bool? ?? false,
  echConfig: json['ech-config'] as String? ?? '',
  echQueryServerName: json['ech-query-server-name'] as String? ?? '',
);

Map<String, dynamic> _$SingboxWarpMasqueOptionToJson(
  _SingboxWarpMasqueOption instance,
) => <String, dynamic>{
  'vhttp': instance.vhttp,
  'server-name': instance.serverName,
  'use-ipv6': instance.useIpv6,
  'udp-timeout': instance.udpTimeout,
  'udp-keepalive': instance.udpKeepalive,
  'udp-initial-packet-size': instance.udpInitialPacketSize,
  'reconnect-delay': instance.reconnectDelay,
  'tls-insecure': instance.tlsInsecure,
  'tls-fragment': instance.tlsFragment,
  'tls-fragment-fallback-delay': instance.tlsFragmentFallbackDelay,
  'tls-record-fragment': instance.tlsRecordFragment,
  'ech-enabled': instance.echEnabled,
  'ech-config': instance.echConfig,
  'ech-query-server-name': instance.echQueryServerName,
};

_SingboxWarpAwgOption _$SingboxWarpAwgOptionFromJson(
  Map<String, dynamic> json,
) => _SingboxWarpAwgOption(
  jc: (json['jc'] as num?)?.toInt() ?? 0,
  jmin: (json['jmin'] as num?)?.toInt() ?? 0,
  jmax: (json['jmax'] as num?)?.toInt() ?? 0,
  s1: (json['s1'] as num?)?.toInt() ?? 0,
  s2: (json['s2'] as num?)?.toInt() ?? 0,
  s3: (json['s3'] as num?)?.toInt() ?? 0,
  s4: (json['s4'] as num?)?.toInt() ?? 0,
  h1: json['h1'] as String? ?? '',
  h2: json['h2'] as String? ?? '',
  h3: json['h3'] as String? ?? '',
  h4: json['h4'] as String? ?? '',
  i1: json['i1'] as String? ?? '',
  i2: json['i2'] as String? ?? '',
  i3: json['i3'] as String? ?? '',
  i4: json['i4'] as String? ?? '',
  i5: json['i5'] as String? ?? '',
);

Map<String, dynamic> _$SingboxWarpAwgOptionToJson(
  _SingboxWarpAwgOption instance,
) => <String, dynamic>{
  'jc': instance.jc,
  'jmin': instance.jmin,
  'jmax': instance.jmax,
  's1': instance.s1,
  's2': instance.s2,
  's3': instance.s3,
  's4': instance.s4,
  'h1': instance.h1,
  'h2': instance.h2,
  'h3': instance.h3,
  'h4': instance.h4,
  'i1': instance.i1,
  'i2': instance.i2,
  'i3': instance.i3,
  'i4': instance.i4,
  'i5': instance.i5,
};

_SingboxExtraSecurityWarpOption _$SingboxExtraSecurityWarpOptionFromJson(
  Map<String, dynamic> json,
) => _SingboxExtraSecurityWarpOption(
  licenseKey: json['license-key'] as String,
  endpoint:
      $enumDecodeNullable(_$WarpEndpointSourceEnumMap, json['endpoint']) ??
      WarpEndpointSource.profile,
  cleanIp: json['clean-ip'] as String? ?? '',
  cleanPort: (json['clean-port'] as num?)?.toInt() ?? 0,
  mtu: (json['mtu'] as num?)?.toInt() ?? 0,
  masque: json['masque'] == null
      ? null
      : SingboxWarpMasqueOption.fromJson(
          json['masque'] as Map<String, dynamic>,
        ),
  awg: json['awg'] == null
      ? null
      : SingboxWarpAwgOption.fromJson(json['awg'] as Map<String, dynamic>),
);

Map<String, dynamic> _$SingboxExtraSecurityWarpOptionToJson(
  _SingboxExtraSecurityWarpOption instance,
) => <String, dynamic>{
  'license-key': instance.licenseKey,
  'endpoint': _$WarpEndpointSourceEnumMap[instance.endpoint]!,
  'clean-ip': instance.cleanIp,
  'clean-port': instance.cleanPort,
  'mtu': instance.mtu,
  'masque': instance.masque?.toJson(),
  'awg': instance.awg?.toJson(),
};

const _$WarpEndpointSourceEnumMap = {
  WarpEndpointSource.profile: 'profile',
  WarpEndpointSource.scan: 'scan',
  WarpEndpointSource.custom: 'custom',
};

_SingboxUnblockerWarpOption _$SingboxUnblockerWarpOptionFromJson(
  Map<String, dynamic> json,
) => _SingboxUnblockerWarpOption(
  licenseKey: json['license-key'] as String,
  endpoint:
      $enumDecodeNullable(_$WarpEndpointSourceEnumMap, json['endpoint']) ??
      WarpEndpointSource.scan,
  cleanIp: json['clean-ip'] as String,
  cleanPort: (json['clean-port'] as num).toInt(),
  mtu: (json['mtu'] as num?)?.toInt() ?? 0,
  scanner: json['scanner'] == null
      ? null
      : SingboxWarpScannerOption.fromJson(
          json['scanner'] as Map<String, dynamic>,
        ),
  masque: json['masque'] == null
      ? null
      : SingboxWarpMasqueOption.fromJson(
          json['masque'] as Map<String, dynamic>,
        ),
  awg: json['awg'] == null
      ? null
      : SingboxWarpAwgOption.fromJson(json['awg'] as Map<String, dynamic>),
  noise: const OptionalRangeJsonConverter().fromJson(json['noise'] as String),
  noiseSize: const OptionalRangeJsonConverter().fromJson(
    json['noise-size'] as String,
  ),
  noiseDelay: const OptionalRangeJsonConverter().fromJson(
    json['noise-delay'] as String,
  ),
  noiseMode: json['noise-mode'] as String,
);

Map<String, dynamic> _$SingboxUnblockerWarpOptionToJson(
  _SingboxUnblockerWarpOption instance,
) => <String, dynamic>{
  'license-key': instance.licenseKey,
  'endpoint': _$WarpEndpointSourceEnumMap[instance.endpoint]!,
  'clean-ip': instance.cleanIp,
  'clean-port': instance.cleanPort,
  'mtu': instance.mtu,
  'scanner': instance.scanner?.toJson(),
  'masque': instance.masque?.toJson(),
  'awg': instance.awg?.toJson(),
  'noise': const OptionalRangeJsonConverter().toJson(instance.noise),
  'noise-size': const OptionalRangeJsonConverter().toJson(instance.noiseSize),
  'noise-delay': const OptionalRangeJsonConverter().toJson(instance.noiseDelay),
  'noise-mode': instance.noiseMode,
};

_SingboxExtraSecurityPsiphonOption _$SingboxExtraSecurityPsiphonOptionFromJson(
  Map<String, dynamic> json,
) => _SingboxExtraSecurityPsiphonOption(
  region: $enumDecode(_$PsiphonRegionEnumMap, json['region']),
  protocolMode: $enumDecode(
    _$PsiphonProtocolModeEnumMap,
    json['protocol-mode'],
  ),
  oslRootUrl: json['osl-root-url'] as String,
);

Map<String, dynamic> _$SingboxExtraSecurityPsiphonOptionToJson(
  _SingboxExtraSecurityPsiphonOption instance,
) => <String, dynamic>{
  'region': _$PsiphonRegionEnumMap[instance.region]!,
  'protocol-mode': _$PsiphonProtocolModeEnumMap[instance.protocolMode]!,
  'osl-root-url': instance.oslRootUrl,
};

const _$PsiphonRegionEnumMap = {
  PsiphonRegion.auto: 'AUTO',
  PsiphonRegion.austria: 'AT',
  PsiphonRegion.australia: 'AU',
  PsiphonRegion.belgium: 'BE',
  PsiphonRegion.bulgaria: 'BG',
  PsiphonRegion.canada: 'CA',
  PsiphonRegion.switzerland: 'CH',
  PsiphonRegion.czechRepublic: 'CZ',
  PsiphonRegion.germany: 'DE',
  PsiphonRegion.denmark: 'DK',
  PsiphonRegion.estonia: 'EE',
  PsiphonRegion.spain: 'ES',
  PsiphonRegion.finland: 'FI',
  PsiphonRegion.france: 'FR',
  PsiphonRegion.unitedKingdom: 'GB',
  PsiphonRegion.croatia: 'HR',
  PsiphonRegion.hungary: 'HU',
  PsiphonRegion.ireland: 'IE',
  PsiphonRegion.india: 'IN',
  PsiphonRegion.italy: 'IT',
  PsiphonRegion.japan: 'JP',
  PsiphonRegion.latvia: 'LV',
  PsiphonRegion.netherlands: 'NL',
  PsiphonRegion.norway: 'NO',
  PsiphonRegion.poland: 'PL',
  PsiphonRegion.portugal: 'PT',
  PsiphonRegion.romania: 'RO',
  PsiphonRegion.serbia: 'RS',
  PsiphonRegion.sweden: 'SE',
  PsiphonRegion.singapore: 'SG',
  PsiphonRegion.slovakia: 'SK',
  PsiphonRegion.unitedStates: 'US',
};

const _$PsiphonProtocolModeEnumMap = {
  PsiphonProtocolMode.auto: 'auto',
  PsiphonProtocolMode.direct: 'direct',
  PsiphonProtocolMode.cdn: 'cdn',
  PsiphonProtocolMode.inproxy: 'inproxy',
};

_SingboxUnblockerPsiphonOption _$SingboxUnblockerPsiphonOptionFromJson(
  Map<String, dynamic> json,
) => _SingboxUnblockerPsiphonOption(
  region: $enumDecode(_$PsiphonRegionEnumMap, json['region']),
  protocolMode: $enumDecode(
    _$PsiphonProtocolModeEnumMap,
    json['protocol-mode'],
  ),
  conduitPairingId: json['conduit-pairing-id'] as String,
  oslRootUrl: json['osl-root-url'] as String,
  beastMode: json['beast-mode'] as bool,
);

Map<String, dynamic> _$SingboxUnblockerPsiphonOptionToJson(
  _SingboxUnblockerPsiphonOption instance,
) => <String, dynamic>{
  'region': _$PsiphonRegionEnumMap[instance.region]!,
  'protocol-mode': _$PsiphonProtocolModeEnumMap[instance.protocolMode]!,
  'conduit-pairing-id': instance.conduitPairingId,
  'osl-root-url': instance.oslRootUrl,
  'beast-mode': instance.beastMode,
};

_SingboxExtraSecurityProfileOption _$SingboxExtraSecurityProfileOptionFromJson(
  Map<String, dynamic> json,
) => _SingboxExtraSecurityProfileOption(id: json['id'] as String?);

Map<String, dynamic> _$SingboxExtraSecurityProfileOptionToJson(
  _SingboxExtraSecurityProfileOption instance,
) => <String, dynamic>{'id': instance.id};

_SingboxUnblockerProfileOption _$SingboxUnblockerProfileOptionFromJson(
  Map<String, dynamic> json,
) => _SingboxUnblockerProfileOption(id: json['id'] as String?);

Map<String, dynamic> _$SingboxUnblockerProfileOptionToJson(
  _SingboxUnblockerProfileOption instance,
) => <String, dynamic>{'id': instance.id};

_SingboxTransferCheckOption _$SingboxTransferCheckOptionFromJson(
  Map<String, dynamic> json,
) => _SingboxTransferCheckOption(
  enable: json['enable'] as bool? ?? false,
  uploadBytes: (json['upload-bytes'] as num?)?.toInt() ?? 0,
  downloadBytes: (json['download-bytes'] as num?)?.toInt() ?? 0,
);

Map<String, dynamic> _$SingboxTransferCheckOptionToJson(
  _SingboxTransferCheckOption instance,
) => <String, dynamic>{
  'enable': instance.enable,
  'upload-bytes': instance.uploadBytes,
  'download-bytes': instance.downloadBytes,
};

_SingboxTlsTricks _$SingboxTlsTricksFromJson(Map<String, dynamic> json) =>
    _SingboxTlsTricks(
      enableFragment: json['enable-fragment'] as bool,
      fragmentSize: const OptionalRangeJsonConverter().fromJson(
        json['fragment-size'] as String,
      ),
      fragmentSleep: const OptionalRangeJsonConverter().fromJson(
        json['fragment-sleep'] as String,
      ),
      mixedSniCase: json['mixed-sni-case'] as bool,
      enablePadding: json['enable-padding'] as bool,
      paddingSize: const OptionalRangeJsonConverter().fromJson(
        json['padding-size'] as String,
      ),
      spoofSni: json['spoof-sni'] as String? ?? "",
      spoofMethod: json['spoof-method'] as String? ?? "wrong-sequence",
    );

Map<String, dynamic> _$SingboxTlsTricksToJson(_SingboxTlsTricks instance) =>
    <String, dynamic>{
      'enable-fragment': instance.enableFragment,
      'fragment-size': const OptionalRangeJsonConverter().toJson(
        instance.fragmentSize,
      ),
      'fragment-sleep': const OptionalRangeJsonConverter().toJson(
        instance.fragmentSleep,
      ),
      'mixed-sni-case': instance.mixedSniCase,
      'enable-padding': instance.enablePadding,
      'padding-size': const OptionalRangeJsonConverter().toJson(
        instance.paddingSize,
      ),
      'spoof-sni': instance.spoofSni,
      'spoof-method': instance.spoofMethod,
    };
