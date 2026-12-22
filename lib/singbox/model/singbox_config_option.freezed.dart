// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'singbox_config_option.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$SingboxConfigOption {

 String get region; DefaultProxy get defaultProxy; bool get useSystemTlsEngine; CertificateStore get certificateStore; bool get executeConfigAsIs; LogLevel get logLevel;/// The end of [logLevel], when it is for a while (a trace session from Report a problem): the
/// core goes back to [logLevelAfter] then by itself, also when the app is not running.
 DateTime? get logLevelUntil; LogLevel? get logLevelAfter; bool get resolveDestination;/// Rejects the QUIC bound for the proxy (`block-quic`), so apps fall back to TCP at once. Null
/// while the user leaves it to the profile: then a subscription's `block-quic` header decides.
 bool? get blockQuic; IPv6Mode get ipv6Mode; String get remoteDnsAddress; DomainStrategy get remoteDnsDomainStrategy; String get directDnsAddress; DomainStrategy get directDnsDomainStrategy; int get mixedPort; int get tproxyPort; int get directPort; int get redirectPort; bool get enableMixedPort; bool get enableTproxyPort; bool get enableDirectPort; bool get enableRedirectPort; TunImplementation get tunImplementation; int get mtu; bool get strictRoute;/// Linux: whether the TUN may use nftables routing (sing-box `auto_redirect`) where the core can.
/// Off, it routes by ip rules only, which honour the routes other VPNs add. Router mode always
/// uses it (the core decides).
 bool get autoRedirect;/// The IPs and CIDR ranges the TUN leaves out of its routes, the user's turned on ones
/// (`ConfigOptions.tunExcludeRanges`): the system sends them as if the VPN were off. The core
/// ignores them behind the kill switch, and on a Linux TUN without auto redirect, where the
/// system's own routes already come first.
 List<String> get routeExcludeAddress; String get connectionTestUrl;/// Subscription `ipinfo-url` override — custom ipapi-compatible geolocation endpoint.
 String? get ipinfoUrl;/// The profile's `keep-top`: how many of its proxies the core keeps running, the fastest; -1
/// for all of them.
 int get keepTop;/// Whether keep top may pick before every proxy is tested (`keep-top-quick`).
 bool get keepTopQuick;/// Whether keep top ends its pick once `keepTop` proxies answer (`keep-top-first-found`).
 bool get keepTopFirstFound;/// The countries keep top keeps proxies of (`keep-top-countries`); empty for any.
 List<String> get keepTopCountries;/// The protocols and transports of the proxies that run (`keep-top-protocols`,
/// `keep-top-transports`); empty for any.
 List<String> get keepTopProtocols; List<String> get keepTopTransports;/// The profile's proxies keep top keeps loaded whatever their ping (`keep-top-pinned`).
 List<String> get keepTopPinned;/// The profile's proxies the user chose to run, and only them (`keep-tags`).
 List<String> get keepTags;@IntervalInSecondsConverter() Duration get urlTestInterval;/// Auto select by real speed test (`transfer-check`): off by default, and off with both sizes 0.
 SingboxTransferCheckOption get transferCheck; bool get enableClashApi; int get clashApiPort;/// Whether the core looks for the program of each connection (`find-process`), which the
/// connections page shows.
 bool get findProcess; bool get enableTun;/// Router mode (`router-mode`): the TUN, for the whole network this Linux device routes.
 bool get routerMode;/// The kill switch (`kill-switch`): on a computer the VPN service keeps a firewall rule that
/// blocks everything outside the tunnel while [killSwitchFirewall] is on too (hiddify-core
/// v2/killswitch), letting the local network through while [killSwitchAllowLan] is on.
 bool get killSwitch; bool get killSwitchAllowLan; bool get killSwitchFirewall; bool get setSystemProxy; bool get allowConnectionFromLan; String get lanSharingPassword; int get lanSharingPort;/// Only these addresses (an IP or a CIDR range) of the local network may use the shared ports
/// (`lan-sharing-allowed-ips`); every one when empty.
 List<String> get lanSharingAllowedIps;/// The Wi-Fi networks (SSIDs) the VPN is shared on (`lan-sharing-trusted-wifi`); on any other network
/// the shared ports refuse every connection. Every network when empty.
 List<String> get lanSharingTrustedWifi;/// With [lanSharingTrustedWifi] set, whether a wired network (no Wi-Fi) is trusted too.
 bool get lanSharingTrustWired; bool get localProxyAuth; bool get localProxyInVpn;/// The app's own port into the core in VPN mode, always asking for [appProxySecret] (see
/// appProxyProvider): Android leaves the app outside its VPN. 0: none.
 int get appProxyPort; String get appProxySecret; bool get enableFakeDns; bool get independentDnsCache; Map<String, dynamic> get routeRule; SingboxTlsTricks get tlsTricks; ChainStatus get chainStatus; SingboxExtraSecurityOption get extraSecurity; SingboxUnblockerOption get unblocker;
/// Create a copy of SingboxConfigOption
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$SingboxConfigOptionCopyWith<SingboxConfigOption> get copyWith => _$SingboxConfigOptionCopyWithImpl<SingboxConfigOption>(this as SingboxConfigOption, _$identity);

  /// Serializes this SingboxConfigOption to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as SingboxConfigOption;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is SingboxConfigOption&&(identical(other.region, _this.region) || other.region == _this.region)&&(identical(other.defaultProxy, _this.defaultProxy) || other.defaultProxy == _this.defaultProxy)&&(identical(other.useSystemTlsEngine, _this.useSystemTlsEngine) || other.useSystemTlsEngine == _this.useSystemTlsEngine)&&(identical(other.certificateStore, _this.certificateStore) || other.certificateStore == _this.certificateStore)&&(identical(other.executeConfigAsIs, _this.executeConfigAsIs) || other.executeConfigAsIs == _this.executeConfigAsIs)&&(identical(other.logLevel, _this.logLevel) || other.logLevel == _this.logLevel)&&(identical(other.logLevelUntil, _this.logLevelUntil) || other.logLevelUntil == _this.logLevelUntil)&&(identical(other.logLevelAfter, _this.logLevelAfter) || other.logLevelAfter == _this.logLevelAfter)&&(identical(other.resolveDestination, _this.resolveDestination) || other.resolveDestination == _this.resolveDestination)&&(identical(other.blockQuic, _this.blockQuic) || other.blockQuic == _this.blockQuic)&&(identical(other.ipv6Mode, _this.ipv6Mode) || other.ipv6Mode == _this.ipv6Mode)&&(identical(other.remoteDnsAddress, _this.remoteDnsAddress) || other.remoteDnsAddress == _this.remoteDnsAddress)&&(identical(other.remoteDnsDomainStrategy, _this.remoteDnsDomainStrategy) || other.remoteDnsDomainStrategy == _this.remoteDnsDomainStrategy)&&(identical(other.directDnsAddress, _this.directDnsAddress) || other.directDnsAddress == _this.directDnsAddress)&&(identical(other.directDnsDomainStrategy, _this.directDnsDomainStrategy) || other.directDnsDomainStrategy == _this.directDnsDomainStrategy)&&(identical(other.mixedPort, _this.mixedPort) || other.mixedPort == _this.mixedPort)&&(identical(other.tproxyPort, _this.tproxyPort) || other.tproxyPort == _this.tproxyPort)&&(identical(other.directPort, _this.directPort) || other.directPort == _this.directPort)&&(identical(other.redirectPort, _this.redirectPort) || other.redirectPort == _this.redirectPort)&&(identical(other.enableMixedPort, _this.enableMixedPort) || other.enableMixedPort == _this.enableMixedPort)&&(identical(other.enableTproxyPort, _this.enableTproxyPort) || other.enableTproxyPort == _this.enableTproxyPort)&&(identical(other.enableDirectPort, _this.enableDirectPort) || other.enableDirectPort == _this.enableDirectPort)&&(identical(other.enableRedirectPort, _this.enableRedirectPort) || other.enableRedirectPort == _this.enableRedirectPort)&&(identical(other.tunImplementation, _this.tunImplementation) || other.tunImplementation == _this.tunImplementation)&&(identical(other.mtu, _this.mtu) || other.mtu == _this.mtu)&&(identical(other.strictRoute, _this.strictRoute) || other.strictRoute == _this.strictRoute)&&(identical(other.autoRedirect, _this.autoRedirect) || other.autoRedirect == _this.autoRedirect)&&const DeepCollectionEquality().equals(other.routeExcludeAddress, _this.routeExcludeAddress)&&(identical(other.connectionTestUrl, _this.connectionTestUrl) || other.connectionTestUrl == _this.connectionTestUrl)&&(identical(other.ipinfoUrl, _this.ipinfoUrl) || other.ipinfoUrl == _this.ipinfoUrl)&&(identical(other.keepTop, _this.keepTop) || other.keepTop == _this.keepTop)&&(identical(other.keepTopQuick, _this.keepTopQuick) || other.keepTopQuick == _this.keepTopQuick)&&(identical(other.keepTopFirstFound, _this.keepTopFirstFound) || other.keepTopFirstFound == _this.keepTopFirstFound)&&const DeepCollectionEquality().equals(other.keepTopCountries, _this.keepTopCountries)&&const DeepCollectionEquality().equals(other.keepTopProtocols, _this.keepTopProtocols)&&const DeepCollectionEquality().equals(other.keepTopTransports, _this.keepTopTransports)&&const DeepCollectionEquality().equals(other.keepTopPinned, _this.keepTopPinned)&&const DeepCollectionEquality().equals(other.keepTags, _this.keepTags)&&(identical(other.urlTestInterval, _this.urlTestInterval) || other.urlTestInterval == _this.urlTestInterval)&&(identical(other.transferCheck, _this.transferCheck) || other.transferCheck == _this.transferCheck)&&(identical(other.enableClashApi, _this.enableClashApi) || other.enableClashApi == _this.enableClashApi)&&(identical(other.clashApiPort, _this.clashApiPort) || other.clashApiPort == _this.clashApiPort)&&(identical(other.findProcess, _this.findProcess) || other.findProcess == _this.findProcess)&&(identical(other.enableTun, _this.enableTun) || other.enableTun == _this.enableTun)&&(identical(other.routerMode, _this.routerMode) || other.routerMode == _this.routerMode)&&(identical(other.killSwitch, _this.killSwitch) || other.killSwitch == _this.killSwitch)&&(identical(other.killSwitchAllowLan, _this.killSwitchAllowLan) || other.killSwitchAllowLan == _this.killSwitchAllowLan)&&(identical(other.killSwitchFirewall, _this.killSwitchFirewall) || other.killSwitchFirewall == _this.killSwitchFirewall)&&(identical(other.setSystemProxy, _this.setSystemProxy) || other.setSystemProxy == _this.setSystemProxy)&&(identical(other.allowConnectionFromLan, _this.allowConnectionFromLan) || other.allowConnectionFromLan == _this.allowConnectionFromLan)&&(identical(other.lanSharingPassword, _this.lanSharingPassword) || other.lanSharingPassword == _this.lanSharingPassword)&&(identical(other.lanSharingPort, _this.lanSharingPort) || other.lanSharingPort == _this.lanSharingPort)&&const DeepCollectionEquality().equals(other.lanSharingAllowedIps, _this.lanSharingAllowedIps)&&const DeepCollectionEquality().equals(other.lanSharingTrustedWifi, _this.lanSharingTrustedWifi)&&(identical(other.lanSharingTrustWired, _this.lanSharingTrustWired) || other.lanSharingTrustWired == _this.lanSharingTrustWired)&&(identical(other.localProxyAuth, _this.localProxyAuth) || other.localProxyAuth == _this.localProxyAuth)&&(identical(other.localProxyInVpn, _this.localProxyInVpn) || other.localProxyInVpn == _this.localProxyInVpn)&&(identical(other.appProxyPort, _this.appProxyPort) || other.appProxyPort == _this.appProxyPort)&&(identical(other.appProxySecret, _this.appProxySecret) || other.appProxySecret == _this.appProxySecret)&&(identical(other.enableFakeDns, _this.enableFakeDns) || other.enableFakeDns == _this.enableFakeDns)&&(identical(other.independentDnsCache, _this.independentDnsCache) || other.independentDnsCache == _this.independentDnsCache)&&const DeepCollectionEquality().equals(other.routeRule, _this.routeRule)&&(identical(other.tlsTricks, _this.tlsTricks) || other.tlsTricks == _this.tlsTricks)&&(identical(other.chainStatus, _this.chainStatus) || other.chainStatus == _this.chainStatus)&&(identical(other.extraSecurity, _this.extraSecurity) || other.extraSecurity == _this.extraSecurity)&&(identical(other.unblocker, _this.unblocker) || other.unblocker == _this.unblocker));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as SingboxConfigOption;
  return Object.hashAll([runtimeType,_this.region,_this.defaultProxy,_this.useSystemTlsEngine,_this.certificateStore,_this.executeConfigAsIs,_this.logLevel,_this.logLevelUntil,_this.logLevelAfter,_this.resolveDestination,_this.blockQuic,_this.ipv6Mode,_this.remoteDnsAddress,_this.remoteDnsDomainStrategy,_this.directDnsAddress,_this.directDnsDomainStrategy,_this.mixedPort,_this.tproxyPort,_this.directPort,_this.redirectPort,_this.enableMixedPort,_this.enableTproxyPort,_this.enableDirectPort,_this.enableRedirectPort,_this.tunImplementation,_this.mtu,_this.strictRoute,_this.autoRedirect,const DeepCollectionEquality().hash(_this.routeExcludeAddress),_this.connectionTestUrl,_this.ipinfoUrl,_this.keepTop,_this.keepTopQuick,_this.keepTopFirstFound,const DeepCollectionEquality().hash(_this.keepTopCountries),const DeepCollectionEquality().hash(_this.keepTopProtocols),const DeepCollectionEquality().hash(_this.keepTopTransports),const DeepCollectionEquality().hash(_this.keepTopPinned),const DeepCollectionEquality().hash(_this.keepTags),_this.urlTestInterval,_this.transferCheck,_this.enableClashApi,_this.clashApiPort,_this.findProcess,_this.enableTun,_this.routerMode,_this.killSwitch,_this.killSwitchAllowLan,_this.killSwitchFirewall,_this.setSystemProxy,_this.allowConnectionFromLan,_this.lanSharingPassword,_this.lanSharingPort,const DeepCollectionEquality().hash(_this.lanSharingAllowedIps),const DeepCollectionEquality().hash(_this.lanSharingTrustedWifi),_this.lanSharingTrustWired,_this.localProxyAuth,_this.localProxyInVpn,_this.appProxyPort,_this.appProxySecret,_this.enableFakeDns,_this.independentDnsCache,const DeepCollectionEquality().hash(_this.routeRule),_this.tlsTricks,_this.chainStatus,_this.extraSecurity,_this.unblocker]);
}

@override
String toString() {
  final _this = this as SingboxConfigOption;
  return 'SingboxConfigOption(region: ${_this.region}, defaultProxy: ${_this.defaultProxy}, useSystemTlsEngine: ${_this.useSystemTlsEngine}, certificateStore: ${_this.certificateStore}, executeConfigAsIs: ${_this.executeConfigAsIs}, logLevel: ${_this.logLevel}, logLevelUntil: ${_this.logLevelUntil}, logLevelAfter: ${_this.logLevelAfter}, resolveDestination: ${_this.resolveDestination}, blockQuic: ${_this.blockQuic}, ipv6Mode: ${_this.ipv6Mode}, remoteDnsAddress: ${_this.remoteDnsAddress}, remoteDnsDomainStrategy: ${_this.remoteDnsDomainStrategy}, directDnsAddress: ${_this.directDnsAddress}, directDnsDomainStrategy: ${_this.directDnsDomainStrategy}, mixedPort: ${_this.mixedPort}, tproxyPort: ${_this.tproxyPort}, directPort: ${_this.directPort}, redirectPort: ${_this.redirectPort}, enableMixedPort: ${_this.enableMixedPort}, enableTproxyPort: ${_this.enableTproxyPort}, enableDirectPort: ${_this.enableDirectPort}, enableRedirectPort: ${_this.enableRedirectPort}, tunImplementation: ${_this.tunImplementation}, mtu: ${_this.mtu}, strictRoute: ${_this.strictRoute}, autoRedirect: ${_this.autoRedirect}, routeExcludeAddress: ${_this.routeExcludeAddress}, connectionTestUrl: ${_this.connectionTestUrl}, ipinfoUrl: ${_this.ipinfoUrl}, keepTop: ${_this.keepTop}, keepTopQuick: ${_this.keepTopQuick}, keepTopFirstFound: ${_this.keepTopFirstFound}, keepTopCountries: ${_this.keepTopCountries}, keepTopProtocols: ${_this.keepTopProtocols}, keepTopTransports: ${_this.keepTopTransports}, keepTopPinned: ${_this.keepTopPinned}, keepTags: ${_this.keepTags}, urlTestInterval: ${_this.urlTestInterval}, transferCheck: ${_this.transferCheck}, enableClashApi: ${_this.enableClashApi}, clashApiPort: ${_this.clashApiPort}, findProcess: ${_this.findProcess}, enableTun: ${_this.enableTun}, routerMode: ${_this.routerMode}, killSwitch: ${_this.killSwitch}, killSwitchAllowLan: ${_this.killSwitchAllowLan}, killSwitchFirewall: ${_this.killSwitchFirewall}, setSystemProxy: ${_this.setSystemProxy}, allowConnectionFromLan: ${_this.allowConnectionFromLan}, lanSharingPassword: ${_this.lanSharingPassword}, lanSharingPort: ${_this.lanSharingPort}, lanSharingAllowedIps: ${_this.lanSharingAllowedIps}, lanSharingTrustedWifi: ${_this.lanSharingTrustedWifi}, lanSharingTrustWired: ${_this.lanSharingTrustWired}, localProxyAuth: ${_this.localProxyAuth}, localProxyInVpn: ${_this.localProxyInVpn}, appProxyPort: ${_this.appProxyPort}, appProxySecret: ${_this.appProxySecret}, enableFakeDns: ${_this.enableFakeDns}, independentDnsCache: ${_this.independentDnsCache}, routeRule: ${_this.routeRule}, tlsTricks: ${_this.tlsTricks}, chainStatus: ${_this.chainStatus}, extraSecurity: ${_this.extraSecurity}, unblocker: ${_this.unblocker})';
}


}

/// @nodoc
abstract mixin class $SingboxConfigOptionCopyWith<$Res>  {
  factory $SingboxConfigOptionCopyWith(SingboxConfigOption value, $Res Function(SingboxConfigOption) _then) = _$SingboxConfigOptionCopyWithImpl;
@useResult
$Res call({
 String region, DefaultProxy defaultProxy, bool useSystemTlsEngine, CertificateStore certificateStore, bool executeConfigAsIs, LogLevel logLevel, DateTime? logLevelUntil, LogLevel? logLevelAfter, bool resolveDestination, bool? blockQuic, IPv6Mode ipv6Mode, String remoteDnsAddress, DomainStrategy remoteDnsDomainStrategy, String directDnsAddress, DomainStrategy directDnsDomainStrategy, int mixedPort, int tproxyPort, int directPort, int redirectPort, bool enableMixedPort, bool enableTproxyPort, bool enableDirectPort, bool enableRedirectPort, TunImplementation tunImplementation, int mtu, bool strictRoute, bool autoRedirect, List<String> routeExcludeAddress, String connectionTestUrl, String? ipinfoUrl, int keepTop, bool keepTopQuick, bool keepTopFirstFound, List<String> keepTopCountries, List<String> keepTopProtocols, List<String> keepTopTransports, List<String> keepTopPinned, List<String> keepTags,@IntervalInSecondsConverter() Duration urlTestInterval, SingboxTransferCheckOption transferCheck, bool enableClashApi, int clashApiPort, bool findProcess, bool enableTun, bool routerMode, bool killSwitch, bool killSwitchAllowLan, bool killSwitchFirewall, bool setSystemProxy, bool allowConnectionFromLan, String lanSharingPassword, int lanSharingPort, List<String> lanSharingAllowedIps, List<String> lanSharingTrustedWifi, bool lanSharingTrustWired, bool localProxyAuth, bool localProxyInVpn, int appProxyPort, String appProxySecret, bool enableFakeDns, bool independentDnsCache, Map<String, dynamic> routeRule, SingboxTlsTricks tlsTricks, ChainStatus chainStatus, SingboxExtraSecurityOption extraSecurity, SingboxUnblockerOption unblocker
});


$SingboxTransferCheckOptionCopyWith<$Res> get transferCheck;$SingboxTlsTricksCopyWith<$Res> get tlsTricks;$SingboxExtraSecurityOptionCopyWith<$Res> get extraSecurity;$SingboxUnblockerOptionCopyWith<$Res> get unblocker;

}
/// @nodoc
class _$SingboxConfigOptionCopyWithImpl<$Res>
    implements $SingboxConfigOptionCopyWith<$Res> {
  _$SingboxConfigOptionCopyWithImpl(this._self, this._then);

  final SingboxConfigOption _self;
  final $Res Function(SingboxConfigOption) _then;

/// Create a copy of SingboxConfigOption
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? region = null,Object? defaultProxy = null,Object? useSystemTlsEngine = null,Object? certificateStore = null,Object? executeConfigAsIs = null,Object? logLevel = null,Object? logLevelUntil = freezed,Object? logLevelAfter = freezed,Object? resolveDestination = null,Object? blockQuic = freezed,Object? ipv6Mode = null,Object? remoteDnsAddress = null,Object? remoteDnsDomainStrategy = null,Object? directDnsAddress = null,Object? directDnsDomainStrategy = null,Object? mixedPort = null,Object? tproxyPort = null,Object? directPort = null,Object? redirectPort = null,Object? enableMixedPort = null,Object? enableTproxyPort = null,Object? enableDirectPort = null,Object? enableRedirectPort = null,Object? tunImplementation = null,Object? mtu = null,Object? strictRoute = null,Object? autoRedirect = null,Object? routeExcludeAddress = null,Object? connectionTestUrl = null,Object? ipinfoUrl = freezed,Object? keepTop = null,Object? keepTopQuick = null,Object? keepTopFirstFound = null,Object? keepTopCountries = null,Object? keepTopProtocols = null,Object? keepTopTransports = null,Object? keepTopPinned = null,Object? keepTags = null,Object? urlTestInterval = null,Object? transferCheck = null,Object? enableClashApi = null,Object? clashApiPort = null,Object? findProcess = null,Object? enableTun = null,Object? routerMode = null,Object? killSwitch = null,Object? killSwitchAllowLan = null,Object? killSwitchFirewall = null,Object? setSystemProxy = null,Object? allowConnectionFromLan = null,Object? lanSharingPassword = null,Object? lanSharingPort = null,Object? lanSharingAllowedIps = null,Object? lanSharingTrustedWifi = null,Object? lanSharingTrustWired = null,Object? localProxyAuth = null,Object? localProxyInVpn = null,Object? appProxyPort = null,Object? appProxySecret = null,Object? enableFakeDns = null,Object? independentDnsCache = null,Object? routeRule = null,Object? tlsTricks = null,Object? chainStatus = null,Object? extraSecurity = null,Object? unblocker = null,}) {
  return _then(SingboxConfigOption(
region: null == region ? _self.region : region // ignore: cast_nullable_to_non_nullable
as String,defaultProxy: null == defaultProxy ? _self.defaultProxy : defaultProxy // ignore: cast_nullable_to_non_nullable
as DefaultProxy,useSystemTlsEngine: null == useSystemTlsEngine ? _self.useSystemTlsEngine : useSystemTlsEngine // ignore: cast_nullable_to_non_nullable
as bool,certificateStore: null == certificateStore ? _self.certificateStore : certificateStore // ignore: cast_nullable_to_non_nullable
as CertificateStore,executeConfigAsIs: null == executeConfigAsIs ? _self.executeConfigAsIs : executeConfigAsIs // ignore: cast_nullable_to_non_nullable
as bool,logLevel: null == logLevel ? _self.logLevel : logLevel // ignore: cast_nullable_to_non_nullable
as LogLevel,logLevelUntil: freezed == logLevelUntil ? _self.logLevelUntil : logLevelUntil // ignore: cast_nullable_to_non_nullable
as DateTime?,logLevelAfter: freezed == logLevelAfter ? _self.logLevelAfter : logLevelAfter // ignore: cast_nullable_to_non_nullable
as LogLevel?,resolveDestination: null == resolveDestination ? _self.resolveDestination : resolveDestination // ignore: cast_nullable_to_non_nullable
as bool,blockQuic: freezed == blockQuic ? _self.blockQuic : blockQuic // ignore: cast_nullable_to_non_nullable
as bool?,ipv6Mode: null == ipv6Mode ? _self.ipv6Mode : ipv6Mode // ignore: cast_nullable_to_non_nullable
as IPv6Mode,remoteDnsAddress: null == remoteDnsAddress ? _self.remoteDnsAddress : remoteDnsAddress // ignore: cast_nullable_to_non_nullable
as String,remoteDnsDomainStrategy: null == remoteDnsDomainStrategy ? _self.remoteDnsDomainStrategy : remoteDnsDomainStrategy // ignore: cast_nullable_to_non_nullable
as DomainStrategy,directDnsAddress: null == directDnsAddress ? _self.directDnsAddress : directDnsAddress // ignore: cast_nullable_to_non_nullable
as String,directDnsDomainStrategy: null == directDnsDomainStrategy ? _self.directDnsDomainStrategy : directDnsDomainStrategy // ignore: cast_nullable_to_non_nullable
as DomainStrategy,mixedPort: null == mixedPort ? _self.mixedPort : mixedPort // ignore: cast_nullable_to_non_nullable
as int,tproxyPort: null == tproxyPort ? _self.tproxyPort : tproxyPort // ignore: cast_nullable_to_non_nullable
as int,directPort: null == directPort ? _self.directPort : directPort // ignore: cast_nullable_to_non_nullable
as int,redirectPort: null == redirectPort ? _self.redirectPort : redirectPort // ignore: cast_nullable_to_non_nullable
as int,enableMixedPort: null == enableMixedPort ? _self.enableMixedPort : enableMixedPort // ignore: cast_nullable_to_non_nullable
as bool,enableTproxyPort: null == enableTproxyPort ? _self.enableTproxyPort : enableTproxyPort // ignore: cast_nullable_to_non_nullable
as bool,enableDirectPort: null == enableDirectPort ? _self.enableDirectPort : enableDirectPort // ignore: cast_nullable_to_non_nullable
as bool,enableRedirectPort: null == enableRedirectPort ? _self.enableRedirectPort : enableRedirectPort // ignore: cast_nullable_to_non_nullable
as bool,tunImplementation: null == tunImplementation ? _self.tunImplementation : tunImplementation // ignore: cast_nullable_to_non_nullable
as TunImplementation,mtu: null == mtu ? _self.mtu : mtu // ignore: cast_nullable_to_non_nullable
as int,strictRoute: null == strictRoute ? _self.strictRoute : strictRoute // ignore: cast_nullable_to_non_nullable
as bool,autoRedirect: null == autoRedirect ? _self.autoRedirect : autoRedirect // ignore: cast_nullable_to_non_nullable
as bool,routeExcludeAddress: null == routeExcludeAddress ? _self.routeExcludeAddress : routeExcludeAddress // ignore: cast_nullable_to_non_nullable
as List<String>,connectionTestUrl: null == connectionTestUrl ? _self.connectionTestUrl : connectionTestUrl // ignore: cast_nullable_to_non_nullable
as String,ipinfoUrl: freezed == ipinfoUrl ? _self.ipinfoUrl : ipinfoUrl // ignore: cast_nullable_to_non_nullable
as String?,keepTop: null == keepTop ? _self.keepTop : keepTop // ignore: cast_nullable_to_non_nullable
as int,keepTopQuick: null == keepTopQuick ? _self.keepTopQuick : keepTopQuick // ignore: cast_nullable_to_non_nullable
as bool,keepTopFirstFound: null == keepTopFirstFound ? _self.keepTopFirstFound : keepTopFirstFound // ignore: cast_nullable_to_non_nullable
as bool,keepTopCountries: null == keepTopCountries ? _self.keepTopCountries : keepTopCountries // ignore: cast_nullable_to_non_nullable
as List<String>,keepTopProtocols: null == keepTopProtocols ? _self.keepTopProtocols : keepTopProtocols // ignore: cast_nullable_to_non_nullable
as List<String>,keepTopTransports: null == keepTopTransports ? _self.keepTopTransports : keepTopTransports // ignore: cast_nullable_to_non_nullable
as List<String>,keepTopPinned: null == keepTopPinned ? _self.keepTopPinned : keepTopPinned // ignore: cast_nullable_to_non_nullable
as List<String>,keepTags: null == keepTags ? _self.keepTags : keepTags // ignore: cast_nullable_to_non_nullable
as List<String>,urlTestInterval: null == urlTestInterval ? _self.urlTestInterval : urlTestInterval // ignore: cast_nullable_to_non_nullable
as Duration,transferCheck: null == transferCheck ? _self.transferCheck : transferCheck // ignore: cast_nullable_to_non_nullable
as SingboxTransferCheckOption,enableClashApi: null == enableClashApi ? _self.enableClashApi : enableClashApi // ignore: cast_nullable_to_non_nullable
as bool,clashApiPort: null == clashApiPort ? _self.clashApiPort : clashApiPort // ignore: cast_nullable_to_non_nullable
as int,findProcess: null == findProcess ? _self.findProcess : findProcess // ignore: cast_nullable_to_non_nullable
as bool,enableTun: null == enableTun ? _self.enableTun : enableTun // ignore: cast_nullable_to_non_nullable
as bool,routerMode: null == routerMode ? _self.routerMode : routerMode // ignore: cast_nullable_to_non_nullable
as bool,killSwitch: null == killSwitch ? _self.killSwitch : killSwitch // ignore: cast_nullable_to_non_nullable
as bool,killSwitchAllowLan: null == killSwitchAllowLan ? _self.killSwitchAllowLan : killSwitchAllowLan // ignore: cast_nullable_to_non_nullable
as bool,killSwitchFirewall: null == killSwitchFirewall ? _self.killSwitchFirewall : killSwitchFirewall // ignore: cast_nullable_to_non_nullable
as bool,setSystemProxy: null == setSystemProxy ? _self.setSystemProxy : setSystemProxy // ignore: cast_nullable_to_non_nullable
as bool,allowConnectionFromLan: null == allowConnectionFromLan ? _self.allowConnectionFromLan : allowConnectionFromLan // ignore: cast_nullable_to_non_nullable
as bool,lanSharingPassword: null == lanSharingPassword ? _self.lanSharingPassword : lanSharingPassword // ignore: cast_nullable_to_non_nullable
as String,lanSharingPort: null == lanSharingPort ? _self.lanSharingPort : lanSharingPort // ignore: cast_nullable_to_non_nullable
as int,lanSharingAllowedIps: null == lanSharingAllowedIps ? _self.lanSharingAllowedIps : lanSharingAllowedIps // ignore: cast_nullable_to_non_nullable
as List<String>,lanSharingTrustedWifi: null == lanSharingTrustedWifi ? _self.lanSharingTrustedWifi : lanSharingTrustedWifi // ignore: cast_nullable_to_non_nullable
as List<String>,lanSharingTrustWired: null == lanSharingTrustWired ? _self.lanSharingTrustWired : lanSharingTrustWired // ignore: cast_nullable_to_non_nullable
as bool,localProxyAuth: null == localProxyAuth ? _self.localProxyAuth : localProxyAuth // ignore: cast_nullable_to_non_nullable
as bool,localProxyInVpn: null == localProxyInVpn ? _self.localProxyInVpn : localProxyInVpn // ignore: cast_nullable_to_non_nullable
as bool,appProxyPort: null == appProxyPort ? _self.appProxyPort : appProxyPort // ignore: cast_nullable_to_non_nullable
as int,appProxySecret: null == appProxySecret ? _self.appProxySecret : appProxySecret // ignore: cast_nullable_to_non_nullable
as String,enableFakeDns: null == enableFakeDns ? _self.enableFakeDns : enableFakeDns // ignore: cast_nullable_to_non_nullable
as bool,independentDnsCache: null == independentDnsCache ? _self.independentDnsCache : independentDnsCache // ignore: cast_nullable_to_non_nullable
as bool,routeRule: null == routeRule ? _self.routeRule : routeRule // ignore: cast_nullable_to_non_nullable
as Map<String, dynamic>,tlsTricks: null == tlsTricks ? _self.tlsTricks : tlsTricks // ignore: cast_nullable_to_non_nullable
as SingboxTlsTricks,chainStatus: null == chainStatus ? _self.chainStatus : chainStatus // ignore: cast_nullable_to_non_nullable
as ChainStatus,extraSecurity: null == extraSecurity ? _self.extraSecurity : extraSecurity // ignore: cast_nullable_to_non_nullable
as SingboxExtraSecurityOption,unblocker: null == unblocker ? _self.unblocker : unblocker // ignore: cast_nullable_to_non_nullable
as SingboxUnblockerOption,
  ));
}
/// Create a copy of SingboxConfigOption
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$SingboxTransferCheckOptionCopyWith<$Res> get transferCheck {
  
  return $SingboxTransferCheckOptionCopyWith<$Res>(_self.transferCheck, (value) {
    return _then(_self.copyWith(transferCheck: value));
  });
}/// Create a copy of SingboxConfigOption
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$SingboxTlsTricksCopyWith<$Res> get tlsTricks {
  
  return $SingboxTlsTricksCopyWith<$Res>(_self.tlsTricks, (value) {
    return _then(_self.copyWith(tlsTricks: value));
  });
}/// Create a copy of SingboxConfigOption
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$SingboxExtraSecurityOptionCopyWith<$Res> get extraSecurity {
  
  return $SingboxExtraSecurityOptionCopyWith<$Res>(_self.extraSecurity, (value) {
    return _then(_self.copyWith(extraSecurity: value));
  });
}/// Create a copy of SingboxConfigOption
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$SingboxUnblockerOptionCopyWith<$Res> get unblocker {
  
  return $SingboxUnblockerOptionCopyWith<$Res>(_self.unblocker, (value) {
    return _then(_self.copyWith(unblocker: value));
  });
}
}


/// Adds pattern-matching-related methods to [SingboxConfigOption].
extension SingboxConfigOptionPatterns on SingboxConfigOption {
/// A variant of `map` that fallback to returning `orElse`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _SingboxConfigOption value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _SingboxConfigOption() when $default != null:
return $default(_that);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// Callbacks receives the raw object, upcasted.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case final Subclass2 value:
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _SingboxConfigOption value)  $default,){
final _that = this;
switch (_that) {
case _SingboxConfigOption():
return $default(_that);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `map` that fallback to returning `null`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _SingboxConfigOption value)?  $default,){
final _that = this;
switch (_that) {
case _SingboxConfigOption() when $default != null:
return $default(_that);case _:
  return null;

}
}
/// A variant of `when` that fallback to an `orElse` callback.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String region,  DefaultProxy defaultProxy,  bool useSystemTlsEngine,  CertificateStore certificateStore,  bool executeConfigAsIs,  LogLevel logLevel,  DateTime? logLevelUntil,  LogLevel? logLevelAfter,  bool resolveDestination,  bool? blockQuic,  IPv6Mode ipv6Mode,  String remoteDnsAddress,  DomainStrategy remoteDnsDomainStrategy,  String directDnsAddress,  DomainStrategy directDnsDomainStrategy,  int mixedPort,  int tproxyPort,  int directPort,  int redirectPort,  bool enableMixedPort,  bool enableTproxyPort,  bool enableDirectPort,  bool enableRedirectPort,  TunImplementation tunImplementation,  int mtu,  bool strictRoute,  bool autoRedirect,  List<String> routeExcludeAddress,  String connectionTestUrl,  String? ipinfoUrl,  int keepTop,  bool keepTopQuick,  bool keepTopFirstFound,  List<String> keepTopCountries,  List<String> keepTopProtocols,  List<String> keepTopTransports,  List<String> keepTopPinned,  List<String> keepTags, @IntervalInSecondsConverter()  Duration urlTestInterval,  SingboxTransferCheckOption transferCheck,  bool enableClashApi,  int clashApiPort,  bool findProcess,  bool enableTun,  bool routerMode,  bool killSwitch,  bool killSwitchAllowLan,  bool killSwitchFirewall,  bool setSystemProxy,  bool allowConnectionFromLan,  String lanSharingPassword,  int lanSharingPort,  List<String> lanSharingAllowedIps,  List<String> lanSharingTrustedWifi,  bool lanSharingTrustWired,  bool localProxyAuth,  bool localProxyInVpn,  int appProxyPort,  String appProxySecret,  bool enableFakeDns,  bool independentDnsCache,  Map<String, dynamic> routeRule,  SingboxTlsTricks tlsTricks,  ChainStatus chainStatus,  SingboxExtraSecurityOption extraSecurity,  SingboxUnblockerOption unblocker)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _SingboxConfigOption() when $default != null:
return $default(_that.region,_that.defaultProxy,_that.useSystemTlsEngine,_that.certificateStore,_that.executeConfigAsIs,_that.logLevel,_that.logLevelUntil,_that.logLevelAfter,_that.resolveDestination,_that.blockQuic,_that.ipv6Mode,_that.remoteDnsAddress,_that.remoteDnsDomainStrategy,_that.directDnsAddress,_that.directDnsDomainStrategy,_that.mixedPort,_that.tproxyPort,_that.directPort,_that.redirectPort,_that.enableMixedPort,_that.enableTproxyPort,_that.enableDirectPort,_that.enableRedirectPort,_that.tunImplementation,_that.mtu,_that.strictRoute,_that.autoRedirect,_that.routeExcludeAddress,_that.connectionTestUrl,_that.ipinfoUrl,_that.keepTop,_that.keepTopQuick,_that.keepTopFirstFound,_that.keepTopCountries,_that.keepTopProtocols,_that.keepTopTransports,_that.keepTopPinned,_that.keepTags,_that.urlTestInterval,_that.transferCheck,_that.enableClashApi,_that.clashApiPort,_that.findProcess,_that.enableTun,_that.routerMode,_that.killSwitch,_that.killSwitchAllowLan,_that.killSwitchFirewall,_that.setSystemProxy,_that.allowConnectionFromLan,_that.lanSharingPassword,_that.lanSharingPort,_that.lanSharingAllowedIps,_that.lanSharingTrustedWifi,_that.lanSharingTrustWired,_that.localProxyAuth,_that.localProxyInVpn,_that.appProxyPort,_that.appProxySecret,_that.enableFakeDns,_that.independentDnsCache,_that.routeRule,_that.tlsTricks,_that.chainStatus,_that.extraSecurity,_that.unblocker);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// As opposed to `map`, this offers destructuring.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case Subclass2(:final field2):
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String region,  DefaultProxy defaultProxy,  bool useSystemTlsEngine,  CertificateStore certificateStore,  bool executeConfigAsIs,  LogLevel logLevel,  DateTime? logLevelUntil,  LogLevel? logLevelAfter,  bool resolveDestination,  bool? blockQuic,  IPv6Mode ipv6Mode,  String remoteDnsAddress,  DomainStrategy remoteDnsDomainStrategy,  String directDnsAddress,  DomainStrategy directDnsDomainStrategy,  int mixedPort,  int tproxyPort,  int directPort,  int redirectPort,  bool enableMixedPort,  bool enableTproxyPort,  bool enableDirectPort,  bool enableRedirectPort,  TunImplementation tunImplementation,  int mtu,  bool strictRoute,  bool autoRedirect,  List<String> routeExcludeAddress,  String connectionTestUrl,  String? ipinfoUrl,  int keepTop,  bool keepTopQuick,  bool keepTopFirstFound,  List<String> keepTopCountries,  List<String> keepTopProtocols,  List<String> keepTopTransports,  List<String> keepTopPinned,  List<String> keepTags, @IntervalInSecondsConverter()  Duration urlTestInterval,  SingboxTransferCheckOption transferCheck,  bool enableClashApi,  int clashApiPort,  bool findProcess,  bool enableTun,  bool routerMode,  bool killSwitch,  bool killSwitchAllowLan,  bool killSwitchFirewall,  bool setSystemProxy,  bool allowConnectionFromLan,  String lanSharingPassword,  int lanSharingPort,  List<String> lanSharingAllowedIps,  List<String> lanSharingTrustedWifi,  bool lanSharingTrustWired,  bool localProxyAuth,  bool localProxyInVpn,  int appProxyPort,  String appProxySecret,  bool enableFakeDns,  bool independentDnsCache,  Map<String, dynamic> routeRule,  SingboxTlsTricks tlsTricks,  ChainStatus chainStatus,  SingboxExtraSecurityOption extraSecurity,  SingboxUnblockerOption unblocker)  $default,) {final _that = this;
switch (_that) {
case _SingboxConfigOption():
return $default(_that.region,_that.defaultProxy,_that.useSystemTlsEngine,_that.certificateStore,_that.executeConfigAsIs,_that.logLevel,_that.logLevelUntil,_that.logLevelAfter,_that.resolveDestination,_that.blockQuic,_that.ipv6Mode,_that.remoteDnsAddress,_that.remoteDnsDomainStrategy,_that.directDnsAddress,_that.directDnsDomainStrategy,_that.mixedPort,_that.tproxyPort,_that.directPort,_that.redirectPort,_that.enableMixedPort,_that.enableTproxyPort,_that.enableDirectPort,_that.enableRedirectPort,_that.tunImplementation,_that.mtu,_that.strictRoute,_that.autoRedirect,_that.routeExcludeAddress,_that.connectionTestUrl,_that.ipinfoUrl,_that.keepTop,_that.keepTopQuick,_that.keepTopFirstFound,_that.keepTopCountries,_that.keepTopProtocols,_that.keepTopTransports,_that.keepTopPinned,_that.keepTags,_that.urlTestInterval,_that.transferCheck,_that.enableClashApi,_that.clashApiPort,_that.findProcess,_that.enableTun,_that.routerMode,_that.killSwitch,_that.killSwitchAllowLan,_that.killSwitchFirewall,_that.setSystemProxy,_that.allowConnectionFromLan,_that.lanSharingPassword,_that.lanSharingPort,_that.lanSharingAllowedIps,_that.lanSharingTrustedWifi,_that.lanSharingTrustWired,_that.localProxyAuth,_that.localProxyInVpn,_that.appProxyPort,_that.appProxySecret,_that.enableFakeDns,_that.independentDnsCache,_that.routeRule,_that.tlsTricks,_that.chainStatus,_that.extraSecurity,_that.unblocker);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `when` that fallback to returning `null`
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String region,  DefaultProxy defaultProxy,  bool useSystemTlsEngine,  CertificateStore certificateStore,  bool executeConfigAsIs,  LogLevel logLevel,  DateTime? logLevelUntil,  LogLevel? logLevelAfter,  bool resolveDestination,  bool? blockQuic,  IPv6Mode ipv6Mode,  String remoteDnsAddress,  DomainStrategy remoteDnsDomainStrategy,  String directDnsAddress,  DomainStrategy directDnsDomainStrategy,  int mixedPort,  int tproxyPort,  int directPort,  int redirectPort,  bool enableMixedPort,  bool enableTproxyPort,  bool enableDirectPort,  bool enableRedirectPort,  TunImplementation tunImplementation,  int mtu,  bool strictRoute,  bool autoRedirect,  List<String> routeExcludeAddress,  String connectionTestUrl,  String? ipinfoUrl,  int keepTop,  bool keepTopQuick,  bool keepTopFirstFound,  List<String> keepTopCountries,  List<String> keepTopProtocols,  List<String> keepTopTransports,  List<String> keepTopPinned,  List<String> keepTags, @IntervalInSecondsConverter()  Duration urlTestInterval,  SingboxTransferCheckOption transferCheck,  bool enableClashApi,  int clashApiPort,  bool findProcess,  bool enableTun,  bool routerMode,  bool killSwitch,  bool killSwitchAllowLan,  bool killSwitchFirewall,  bool setSystemProxy,  bool allowConnectionFromLan,  String lanSharingPassword,  int lanSharingPort,  List<String> lanSharingAllowedIps,  List<String> lanSharingTrustedWifi,  bool lanSharingTrustWired,  bool localProxyAuth,  bool localProxyInVpn,  int appProxyPort,  String appProxySecret,  bool enableFakeDns,  bool independentDnsCache,  Map<String, dynamic> routeRule,  SingboxTlsTricks tlsTricks,  ChainStatus chainStatus,  SingboxExtraSecurityOption extraSecurity,  SingboxUnblockerOption unblocker)?  $default,) {final _that = this;
switch (_that) {
case _SingboxConfigOption() when $default != null:
return $default(_that.region,_that.defaultProxy,_that.useSystemTlsEngine,_that.certificateStore,_that.executeConfigAsIs,_that.logLevel,_that.logLevelUntil,_that.logLevelAfter,_that.resolveDestination,_that.blockQuic,_that.ipv6Mode,_that.remoteDnsAddress,_that.remoteDnsDomainStrategy,_that.directDnsAddress,_that.directDnsDomainStrategy,_that.mixedPort,_that.tproxyPort,_that.directPort,_that.redirectPort,_that.enableMixedPort,_that.enableTproxyPort,_that.enableDirectPort,_that.enableRedirectPort,_that.tunImplementation,_that.mtu,_that.strictRoute,_that.autoRedirect,_that.routeExcludeAddress,_that.connectionTestUrl,_that.ipinfoUrl,_that.keepTop,_that.keepTopQuick,_that.keepTopFirstFound,_that.keepTopCountries,_that.keepTopProtocols,_that.keepTopTransports,_that.keepTopPinned,_that.keepTags,_that.urlTestInterval,_that.transferCheck,_that.enableClashApi,_that.clashApiPort,_that.findProcess,_that.enableTun,_that.routerMode,_that.killSwitch,_that.killSwitchAllowLan,_that.killSwitchFirewall,_that.setSystemProxy,_that.allowConnectionFromLan,_that.lanSharingPassword,_that.lanSharingPort,_that.lanSharingAllowedIps,_that.lanSharingTrustedWifi,_that.lanSharingTrustWired,_that.localProxyAuth,_that.localProxyInVpn,_that.appProxyPort,_that.appProxySecret,_that.enableFakeDns,_that.independentDnsCache,_that.routeRule,_that.tlsTricks,_that.chainStatus,_that.extraSecurity,_that.unblocker);case _:
  return null;

}
}

}

/// @nodoc

@JsonSerializable(fieldRename: FieldRename.kebab)
class _SingboxConfigOption extends SingboxConfigOption {
  const _SingboxConfigOption({required this.region, this.defaultProxy = DefaultProxy.lowest, this.useSystemTlsEngine = true, this.certificateStore = CertificateStore.chrome, required this.executeConfigAsIs, required this.logLevel, this.logLevelUntil, this.logLevelAfter, required this.resolveDestination, this.blockQuic, required this.ipv6Mode, required this.remoteDnsAddress, required this.remoteDnsDomainStrategy, required this.directDnsAddress, required this.directDnsDomainStrategy, required this.mixedPort, required this.tproxyPort, required this.directPort, required this.redirectPort, required this.enableMixedPort, required this.enableTproxyPort, required this.enableDirectPort, required this.enableRedirectPort, required this.tunImplementation, required this.mtu, required this.strictRoute, this.autoRedirect = true,  List<String> routeExcludeAddress = const <String>[], required this.connectionTestUrl, this.ipinfoUrl, this.keepTop = -1, this.keepTopQuick = false, this.keepTopFirstFound = false,  List<String> keepTopCountries = const <String>[],  List<String> keepTopProtocols = const <String>[],  List<String> keepTopTransports = const <String>[],  List<String> keepTopPinned = const <String>[],  List<String> keepTags = const <String>[], @IntervalInSecondsConverter() required this.urlTestInterval, this.transferCheck = const SingboxTransferCheckOption(), required this.enableClashApi, required this.clashApiPort, this.findProcess = false, required this.enableTun, this.routerMode = false, this.killSwitch = false, this.killSwitchAllowLan = true, this.killSwitchFirewall = true, required this.setSystemProxy, required this.allowConnectionFromLan, required this.lanSharingPassword, required this.lanSharingPort,  List<String> lanSharingAllowedIps = const <String>[],  List<String> lanSharingTrustedWifi = const <String>[], this.lanSharingTrustWired = true, required this.localProxyAuth, required this.localProxyInVpn, this.appProxyPort = 0, this.appProxySecret = '', required this.enableFakeDns, required this.independentDnsCache, required  Map<String, dynamic> routeRule, required this.tlsTricks, required this.chainStatus, required this.extraSecurity, required this.unblocker}): _routeExcludeAddress = routeExcludeAddress,_keepTopCountries = keepTopCountries,_keepTopProtocols = keepTopProtocols,_keepTopTransports = keepTopTransports,_keepTopPinned = keepTopPinned,_keepTags = keepTags,_lanSharingAllowedIps = lanSharingAllowedIps,_lanSharingTrustedWifi = lanSharingTrustedWifi,_routeRule = routeRule,super._();
  factory _SingboxConfigOption.fromJson(Map<String, dynamic> json) => _$SingboxConfigOptionFromJson(json);

@override final  String region;
@override@JsonKey() final  DefaultProxy defaultProxy;
@override@JsonKey() final  bool useSystemTlsEngine;
@override@JsonKey() final  CertificateStore certificateStore;
@override final  bool executeConfigAsIs;
@override final  LogLevel logLevel;
/// The end of [logLevel], when it is for a while (a trace session from Report a problem): the
/// core goes back to [logLevelAfter] then by itself, also when the app is not running.
@override final  DateTime? logLevelUntil;
@override final  LogLevel? logLevelAfter;
@override final  bool resolveDestination;
/// Rejects the QUIC bound for the proxy (`block-quic`), so apps fall back to TCP at once. Null
/// while the user leaves it to the profile: then a subscription's `block-quic` header decides.
@override final  bool? blockQuic;
@override final  IPv6Mode ipv6Mode;
@override final  String remoteDnsAddress;
@override final  DomainStrategy remoteDnsDomainStrategy;
@override final  String directDnsAddress;
@override final  DomainStrategy directDnsDomainStrategy;
@override final  int mixedPort;
@override final  int tproxyPort;
@override final  int directPort;
@override final  int redirectPort;
@override final  bool enableMixedPort;
@override final  bool enableTproxyPort;
@override final  bool enableDirectPort;
@override final  bool enableRedirectPort;
@override final  TunImplementation tunImplementation;
@override final  int mtu;
@override final  bool strictRoute;
/// Linux: whether the TUN may use nftables routing (sing-box `auto_redirect`) where the core can.
/// Off, it routes by ip rules only, which honour the routes other VPNs add. Router mode always
/// uses it (the core decides).
@override@JsonKey() final  bool autoRedirect;
/// The IPs and CIDR ranges the TUN leaves out of its routes, the user's turned on ones
/// (`ConfigOptions.tunExcludeRanges`): the system sends them as if the VPN were off. The core
/// ignores them behind the kill switch, and on a Linux TUN without auto redirect, where the
/// system's own routes already come first.
 final  List<String> _routeExcludeAddress;
/// The IPs and CIDR ranges the TUN leaves out of its routes, the user's turned on ones
/// (`ConfigOptions.tunExcludeRanges`): the system sends them as if the VPN were off. The core
/// ignores them behind the kill switch, and on a Linux TUN without auto redirect, where the
/// system's own routes already come first.
@override@JsonKey() List<String> get routeExcludeAddress {
  if (_routeExcludeAddress is EqualUnmodifiableListView) return _routeExcludeAddress;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_routeExcludeAddress);
}

@override final  String connectionTestUrl;
/// Subscription `ipinfo-url` override — custom ipapi-compatible geolocation endpoint.
@override final  String? ipinfoUrl;
/// The profile's `keep-top`: how many of its proxies the core keeps running, the fastest; -1
/// for all of them.
@override@JsonKey() final  int keepTop;
/// Whether keep top may pick before every proxy is tested (`keep-top-quick`).
@override@JsonKey() final  bool keepTopQuick;
/// Whether keep top ends its pick once `keepTop` proxies answer (`keep-top-first-found`).
@override@JsonKey() final  bool keepTopFirstFound;
/// The countries keep top keeps proxies of (`keep-top-countries`); empty for any.
 final  List<String> _keepTopCountries;
/// The countries keep top keeps proxies of (`keep-top-countries`); empty for any.
@override@JsonKey() List<String> get keepTopCountries {
  if (_keepTopCountries is EqualUnmodifiableListView) return _keepTopCountries;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_keepTopCountries);
}

/// The protocols and transports of the proxies that run (`keep-top-protocols`,
/// `keep-top-transports`); empty for any.
 final  List<String> _keepTopProtocols;
/// The protocols and transports of the proxies that run (`keep-top-protocols`,
/// `keep-top-transports`); empty for any.
@override@JsonKey() List<String> get keepTopProtocols {
  if (_keepTopProtocols is EqualUnmodifiableListView) return _keepTopProtocols;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_keepTopProtocols);
}

 final  List<String> _keepTopTransports;
@override@JsonKey() List<String> get keepTopTransports {
  if (_keepTopTransports is EqualUnmodifiableListView) return _keepTopTransports;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_keepTopTransports);
}

/// The profile's proxies keep top keeps loaded whatever their ping (`keep-top-pinned`).
 final  List<String> _keepTopPinned;
/// The profile's proxies keep top keeps loaded whatever their ping (`keep-top-pinned`).
@override@JsonKey() List<String> get keepTopPinned {
  if (_keepTopPinned is EqualUnmodifiableListView) return _keepTopPinned;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_keepTopPinned);
}

/// The profile's proxies the user chose to run, and only them (`keep-tags`).
 final  List<String> _keepTags;
/// The profile's proxies the user chose to run, and only them (`keep-tags`).
@override@JsonKey() List<String> get keepTags {
  if (_keepTags is EqualUnmodifiableListView) return _keepTags;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_keepTags);
}

@override@IntervalInSecondsConverter() final  Duration urlTestInterval;
/// Auto select by real speed test (`transfer-check`): off by default, and off with both sizes 0.
@override@JsonKey() final  SingboxTransferCheckOption transferCheck;
@override final  bool enableClashApi;
@override final  int clashApiPort;
/// Whether the core looks for the program of each connection (`find-process`), which the
/// connections page shows.
@override@JsonKey() final  bool findProcess;
@override final  bool enableTun;
/// Router mode (`router-mode`): the TUN, for the whole network this Linux device routes.
@override@JsonKey() final  bool routerMode;
/// The kill switch (`kill-switch`): on a computer the VPN service keeps a firewall rule that
/// blocks everything outside the tunnel while [killSwitchFirewall] is on too (hiddify-core
/// v2/killswitch), letting the local network through while [killSwitchAllowLan] is on.
@override@JsonKey() final  bool killSwitch;
@override@JsonKey() final  bool killSwitchAllowLan;
@override@JsonKey() final  bool killSwitchFirewall;
@override final  bool setSystemProxy;
@override final  bool allowConnectionFromLan;
@override final  String lanSharingPassword;
@override final  int lanSharingPort;
/// Only these addresses (an IP or a CIDR range) of the local network may use the shared ports
/// (`lan-sharing-allowed-ips`); every one when empty.
 final  List<String> _lanSharingAllowedIps;
/// Only these addresses (an IP or a CIDR range) of the local network may use the shared ports
/// (`lan-sharing-allowed-ips`); every one when empty.
@override@JsonKey() List<String> get lanSharingAllowedIps {
  if (_lanSharingAllowedIps is EqualUnmodifiableListView) return _lanSharingAllowedIps;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_lanSharingAllowedIps);
}

/// The Wi-Fi networks (SSIDs) the VPN is shared on (`lan-sharing-trusted-wifi`); on any other network
/// the shared ports refuse every connection. Every network when empty.
 final  List<String> _lanSharingTrustedWifi;
/// The Wi-Fi networks (SSIDs) the VPN is shared on (`lan-sharing-trusted-wifi`); on any other network
/// the shared ports refuse every connection. Every network when empty.
@override@JsonKey() List<String> get lanSharingTrustedWifi {
  if (_lanSharingTrustedWifi is EqualUnmodifiableListView) return _lanSharingTrustedWifi;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_lanSharingTrustedWifi);
}

/// With [lanSharingTrustedWifi] set, whether a wired network (no Wi-Fi) is trusted too.
@override@JsonKey() final  bool lanSharingTrustWired;
@override final  bool localProxyAuth;
@override final  bool localProxyInVpn;
/// The app's own port into the core in VPN mode, always asking for [appProxySecret] (see
/// appProxyProvider): Android leaves the app outside its VPN. 0: none.
@override@JsonKey() final  int appProxyPort;
@override@JsonKey() final  String appProxySecret;
@override final  bool enableFakeDns;
@override final  bool independentDnsCache;
 final  Map<String, dynamic> _routeRule;
@override Map<String, dynamic> get routeRule {
  if (_routeRule is EqualUnmodifiableMapView) return _routeRule;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableMapView(_routeRule);
}

@override final  SingboxTlsTricks tlsTricks;
@override final  ChainStatus chainStatus;
@override final  SingboxExtraSecurityOption extraSecurity;
@override final  SingboxUnblockerOption unblocker;

/// Create a copy of SingboxConfigOption
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$SingboxConfigOptionCopyWith<_SingboxConfigOption> get copyWith => __$SingboxConfigOptionCopyWithImpl<_SingboxConfigOption>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$SingboxConfigOptionToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _SingboxConfigOption&&(identical(other.region, region) || other.region == region)&&(identical(other.defaultProxy, defaultProxy) || other.defaultProxy == defaultProxy)&&(identical(other.useSystemTlsEngine, useSystemTlsEngine) || other.useSystemTlsEngine == useSystemTlsEngine)&&(identical(other.certificateStore, certificateStore) || other.certificateStore == certificateStore)&&(identical(other.executeConfigAsIs, executeConfigAsIs) || other.executeConfigAsIs == executeConfigAsIs)&&(identical(other.logLevel, logLevel) || other.logLevel == logLevel)&&(identical(other.logLevelUntil, logLevelUntil) || other.logLevelUntil == logLevelUntil)&&(identical(other.logLevelAfter, logLevelAfter) || other.logLevelAfter == logLevelAfter)&&(identical(other.resolveDestination, resolveDestination) || other.resolveDestination == resolveDestination)&&(identical(other.blockQuic, blockQuic) || other.blockQuic == blockQuic)&&(identical(other.ipv6Mode, ipv6Mode) || other.ipv6Mode == ipv6Mode)&&(identical(other.remoteDnsAddress, remoteDnsAddress) || other.remoteDnsAddress == remoteDnsAddress)&&(identical(other.remoteDnsDomainStrategy, remoteDnsDomainStrategy) || other.remoteDnsDomainStrategy == remoteDnsDomainStrategy)&&(identical(other.directDnsAddress, directDnsAddress) || other.directDnsAddress == directDnsAddress)&&(identical(other.directDnsDomainStrategy, directDnsDomainStrategy) || other.directDnsDomainStrategy == directDnsDomainStrategy)&&(identical(other.mixedPort, mixedPort) || other.mixedPort == mixedPort)&&(identical(other.tproxyPort, tproxyPort) || other.tproxyPort == tproxyPort)&&(identical(other.directPort, directPort) || other.directPort == directPort)&&(identical(other.redirectPort, redirectPort) || other.redirectPort == redirectPort)&&(identical(other.enableMixedPort, enableMixedPort) || other.enableMixedPort == enableMixedPort)&&(identical(other.enableTproxyPort, enableTproxyPort) || other.enableTproxyPort == enableTproxyPort)&&(identical(other.enableDirectPort, enableDirectPort) || other.enableDirectPort == enableDirectPort)&&(identical(other.enableRedirectPort, enableRedirectPort) || other.enableRedirectPort == enableRedirectPort)&&(identical(other.tunImplementation, tunImplementation) || other.tunImplementation == tunImplementation)&&(identical(other.mtu, mtu) || other.mtu == mtu)&&(identical(other.strictRoute, strictRoute) || other.strictRoute == strictRoute)&&(identical(other.autoRedirect, autoRedirect) || other.autoRedirect == autoRedirect)&&const DeepCollectionEquality().equals(other.routeExcludeAddress, _routeExcludeAddress)&&(identical(other.connectionTestUrl, connectionTestUrl) || other.connectionTestUrl == connectionTestUrl)&&(identical(other.ipinfoUrl, ipinfoUrl) || other.ipinfoUrl == ipinfoUrl)&&(identical(other.keepTop, keepTop) || other.keepTop == keepTop)&&(identical(other.keepTopQuick, keepTopQuick) || other.keepTopQuick == keepTopQuick)&&(identical(other.keepTopFirstFound, keepTopFirstFound) || other.keepTopFirstFound == keepTopFirstFound)&&const DeepCollectionEquality().equals(other.keepTopCountries, _keepTopCountries)&&const DeepCollectionEquality().equals(other.keepTopProtocols, _keepTopProtocols)&&const DeepCollectionEquality().equals(other.keepTopTransports, _keepTopTransports)&&const DeepCollectionEquality().equals(other.keepTopPinned, _keepTopPinned)&&const DeepCollectionEquality().equals(other.keepTags, _keepTags)&&(identical(other.urlTestInterval, urlTestInterval) || other.urlTestInterval == urlTestInterval)&&(identical(other.transferCheck, transferCheck) || other.transferCheck == transferCheck)&&(identical(other.enableClashApi, enableClashApi) || other.enableClashApi == enableClashApi)&&(identical(other.clashApiPort, clashApiPort) || other.clashApiPort == clashApiPort)&&(identical(other.findProcess, findProcess) || other.findProcess == findProcess)&&(identical(other.enableTun, enableTun) || other.enableTun == enableTun)&&(identical(other.routerMode, routerMode) || other.routerMode == routerMode)&&(identical(other.killSwitch, killSwitch) || other.killSwitch == killSwitch)&&(identical(other.killSwitchAllowLan, killSwitchAllowLan) || other.killSwitchAllowLan == killSwitchAllowLan)&&(identical(other.killSwitchFirewall, killSwitchFirewall) || other.killSwitchFirewall == killSwitchFirewall)&&(identical(other.setSystemProxy, setSystemProxy) || other.setSystemProxy == setSystemProxy)&&(identical(other.allowConnectionFromLan, allowConnectionFromLan) || other.allowConnectionFromLan == allowConnectionFromLan)&&(identical(other.lanSharingPassword, lanSharingPassword) || other.lanSharingPassword == lanSharingPassword)&&(identical(other.lanSharingPort, lanSharingPort) || other.lanSharingPort == lanSharingPort)&&const DeepCollectionEquality().equals(other.lanSharingAllowedIps, _lanSharingAllowedIps)&&const DeepCollectionEquality().equals(other.lanSharingTrustedWifi, _lanSharingTrustedWifi)&&(identical(other.lanSharingTrustWired, lanSharingTrustWired) || other.lanSharingTrustWired == lanSharingTrustWired)&&(identical(other.localProxyAuth, localProxyAuth) || other.localProxyAuth == localProxyAuth)&&(identical(other.localProxyInVpn, localProxyInVpn) || other.localProxyInVpn == localProxyInVpn)&&(identical(other.appProxyPort, appProxyPort) || other.appProxyPort == appProxyPort)&&(identical(other.appProxySecret, appProxySecret) || other.appProxySecret == appProxySecret)&&(identical(other.enableFakeDns, enableFakeDns) || other.enableFakeDns == enableFakeDns)&&(identical(other.independentDnsCache, independentDnsCache) || other.independentDnsCache == independentDnsCache)&&const DeepCollectionEquality().equals(other.routeRule, _routeRule)&&(identical(other.tlsTricks, tlsTricks) || other.tlsTricks == tlsTricks)&&(identical(other.chainStatus, chainStatus) || other.chainStatus == chainStatus)&&(identical(other.extraSecurity, extraSecurity) || other.extraSecurity == extraSecurity)&&(identical(other.unblocker, unblocker) || other.unblocker == unblocker));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hashAll([runtimeType,region,defaultProxy,useSystemTlsEngine,certificateStore,executeConfigAsIs,logLevel,logLevelUntil,logLevelAfter,resolveDestination,blockQuic,ipv6Mode,remoteDnsAddress,remoteDnsDomainStrategy,directDnsAddress,directDnsDomainStrategy,mixedPort,tproxyPort,directPort,redirectPort,enableMixedPort,enableTproxyPort,enableDirectPort,enableRedirectPort,tunImplementation,mtu,strictRoute,autoRedirect,const DeepCollectionEquality().hash(_routeExcludeAddress),connectionTestUrl,ipinfoUrl,keepTop,keepTopQuick,keepTopFirstFound,const DeepCollectionEquality().hash(_keepTopCountries),const DeepCollectionEquality().hash(_keepTopProtocols),const DeepCollectionEquality().hash(_keepTopTransports),const DeepCollectionEquality().hash(_keepTopPinned),const DeepCollectionEquality().hash(_keepTags),urlTestInterval,transferCheck,enableClashApi,clashApiPort,findProcess,enableTun,routerMode,killSwitch,killSwitchAllowLan,killSwitchFirewall,setSystemProxy,allowConnectionFromLan,lanSharingPassword,lanSharingPort,const DeepCollectionEquality().hash(_lanSharingAllowedIps),const DeepCollectionEquality().hash(_lanSharingTrustedWifi),lanSharingTrustWired,localProxyAuth,localProxyInVpn,appProxyPort,appProxySecret,enableFakeDns,independentDnsCache,const DeepCollectionEquality().hash(_routeRule),tlsTricks,chainStatus,extraSecurity,unblocker]);
}

@override
String toString() {
    return 'SingboxConfigOption(region: $region, defaultProxy: $defaultProxy, useSystemTlsEngine: $useSystemTlsEngine, certificateStore: $certificateStore, executeConfigAsIs: $executeConfigAsIs, logLevel: $logLevel, logLevelUntil: $logLevelUntil, logLevelAfter: $logLevelAfter, resolveDestination: $resolveDestination, blockQuic: $blockQuic, ipv6Mode: $ipv6Mode, remoteDnsAddress: $remoteDnsAddress, remoteDnsDomainStrategy: $remoteDnsDomainStrategy, directDnsAddress: $directDnsAddress, directDnsDomainStrategy: $directDnsDomainStrategy, mixedPort: $mixedPort, tproxyPort: $tproxyPort, directPort: $directPort, redirectPort: $redirectPort, enableMixedPort: $enableMixedPort, enableTproxyPort: $enableTproxyPort, enableDirectPort: $enableDirectPort, enableRedirectPort: $enableRedirectPort, tunImplementation: $tunImplementation, mtu: $mtu, strictRoute: $strictRoute, autoRedirect: $autoRedirect, routeExcludeAddress: $routeExcludeAddress, connectionTestUrl: $connectionTestUrl, ipinfoUrl: $ipinfoUrl, keepTop: $keepTop, keepTopQuick: $keepTopQuick, keepTopFirstFound: $keepTopFirstFound, keepTopCountries: $keepTopCountries, keepTopProtocols: $keepTopProtocols, keepTopTransports: $keepTopTransports, keepTopPinned: $keepTopPinned, keepTags: $keepTags, urlTestInterval: $urlTestInterval, transferCheck: $transferCheck, enableClashApi: $enableClashApi, clashApiPort: $clashApiPort, findProcess: $findProcess, enableTun: $enableTun, routerMode: $routerMode, killSwitch: $killSwitch, killSwitchAllowLan: $killSwitchAllowLan, killSwitchFirewall: $killSwitchFirewall, setSystemProxy: $setSystemProxy, allowConnectionFromLan: $allowConnectionFromLan, lanSharingPassword: $lanSharingPassword, lanSharingPort: $lanSharingPort, lanSharingAllowedIps: $lanSharingAllowedIps, lanSharingTrustedWifi: $lanSharingTrustedWifi, lanSharingTrustWired: $lanSharingTrustWired, localProxyAuth: $localProxyAuth, localProxyInVpn: $localProxyInVpn, appProxyPort: $appProxyPort, appProxySecret: $appProxySecret, enableFakeDns: $enableFakeDns, independentDnsCache: $independentDnsCache, routeRule: $routeRule, tlsTricks: $tlsTricks, chainStatus: $chainStatus, extraSecurity: $extraSecurity, unblocker: $unblocker)';
}


}

/// @nodoc
abstract mixin class _$SingboxConfigOptionCopyWith<$Res> implements $SingboxConfigOptionCopyWith<$Res> {
  factory _$SingboxConfigOptionCopyWith(_SingboxConfigOption value, $Res Function(_SingboxConfigOption) _then) = __$SingboxConfigOptionCopyWithImpl;
@override @useResult
$Res call({
 String region, DefaultProxy defaultProxy, bool useSystemTlsEngine, CertificateStore certificateStore, bool executeConfigAsIs, LogLevel logLevel, DateTime? logLevelUntil, LogLevel? logLevelAfter, bool resolveDestination, bool? blockQuic, IPv6Mode ipv6Mode, String remoteDnsAddress, DomainStrategy remoteDnsDomainStrategy, String directDnsAddress, DomainStrategy directDnsDomainStrategy, int mixedPort, int tproxyPort, int directPort, int redirectPort, bool enableMixedPort, bool enableTproxyPort, bool enableDirectPort, bool enableRedirectPort, TunImplementation tunImplementation, int mtu, bool strictRoute, bool autoRedirect, List<String> routeExcludeAddress, String connectionTestUrl, String? ipinfoUrl, int keepTop, bool keepTopQuick, bool keepTopFirstFound, List<String> keepTopCountries, List<String> keepTopProtocols, List<String> keepTopTransports, List<String> keepTopPinned, List<String> keepTags,@IntervalInSecondsConverter() Duration urlTestInterval, SingboxTransferCheckOption transferCheck, bool enableClashApi, int clashApiPort, bool findProcess, bool enableTun, bool routerMode, bool killSwitch, bool killSwitchAllowLan, bool killSwitchFirewall, bool setSystemProxy, bool allowConnectionFromLan, String lanSharingPassword, int lanSharingPort, List<String> lanSharingAllowedIps, List<String> lanSharingTrustedWifi, bool lanSharingTrustWired, bool localProxyAuth, bool localProxyInVpn, int appProxyPort, String appProxySecret, bool enableFakeDns, bool independentDnsCache, Map<String, dynamic> routeRule, SingboxTlsTricks tlsTricks, ChainStatus chainStatus, SingboxExtraSecurityOption extraSecurity, SingboxUnblockerOption unblocker
});


@override $SingboxTransferCheckOptionCopyWith<$Res> get transferCheck;@override $SingboxTlsTricksCopyWith<$Res> get tlsTricks;@override $SingboxExtraSecurityOptionCopyWith<$Res> get extraSecurity;@override $SingboxUnblockerOptionCopyWith<$Res> get unblocker;

}
/// @nodoc
class __$SingboxConfigOptionCopyWithImpl<$Res>
    implements _$SingboxConfigOptionCopyWith<$Res> {
  __$SingboxConfigOptionCopyWithImpl(this._self, this._then);

  final _SingboxConfigOption _self;
  final $Res Function(_SingboxConfigOption) _then;

/// Create a copy of SingboxConfigOption
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? region = null,Object? defaultProxy = null,Object? useSystemTlsEngine = null,Object? certificateStore = null,Object? executeConfigAsIs = null,Object? logLevel = null,Object? logLevelUntil = freezed,Object? logLevelAfter = freezed,Object? resolveDestination = null,Object? blockQuic = freezed,Object? ipv6Mode = null,Object? remoteDnsAddress = null,Object? remoteDnsDomainStrategy = null,Object? directDnsAddress = null,Object? directDnsDomainStrategy = null,Object? mixedPort = null,Object? tproxyPort = null,Object? directPort = null,Object? redirectPort = null,Object? enableMixedPort = null,Object? enableTproxyPort = null,Object? enableDirectPort = null,Object? enableRedirectPort = null,Object? tunImplementation = null,Object? mtu = null,Object? strictRoute = null,Object? autoRedirect = null,Object? routeExcludeAddress = null,Object? connectionTestUrl = null,Object? ipinfoUrl = freezed,Object? keepTop = null,Object? keepTopQuick = null,Object? keepTopFirstFound = null,Object? keepTopCountries = null,Object? keepTopProtocols = null,Object? keepTopTransports = null,Object? keepTopPinned = null,Object? keepTags = null,Object? urlTestInterval = null,Object? transferCheck = null,Object? enableClashApi = null,Object? clashApiPort = null,Object? findProcess = null,Object? enableTun = null,Object? routerMode = null,Object? killSwitch = null,Object? killSwitchAllowLan = null,Object? killSwitchFirewall = null,Object? setSystemProxy = null,Object? allowConnectionFromLan = null,Object? lanSharingPassword = null,Object? lanSharingPort = null,Object? lanSharingAllowedIps = null,Object? lanSharingTrustedWifi = null,Object? lanSharingTrustWired = null,Object? localProxyAuth = null,Object? localProxyInVpn = null,Object? appProxyPort = null,Object? appProxySecret = null,Object? enableFakeDns = null,Object? independentDnsCache = null,Object? routeRule = null,Object? tlsTricks = null,Object? chainStatus = null,Object? extraSecurity = null,Object? unblocker = null,}) {
  return _then(_SingboxConfigOption(
region: null == region ? _self.region : region // ignore: cast_nullable_to_non_nullable
as String,defaultProxy: null == defaultProxy ? _self.defaultProxy : defaultProxy // ignore: cast_nullable_to_non_nullable
as DefaultProxy,useSystemTlsEngine: null == useSystemTlsEngine ? _self.useSystemTlsEngine : useSystemTlsEngine // ignore: cast_nullable_to_non_nullable
as bool,certificateStore: null == certificateStore ? _self.certificateStore : certificateStore // ignore: cast_nullable_to_non_nullable
as CertificateStore,executeConfigAsIs: null == executeConfigAsIs ? _self.executeConfigAsIs : executeConfigAsIs // ignore: cast_nullable_to_non_nullable
as bool,logLevel: null == logLevel ? _self.logLevel : logLevel // ignore: cast_nullable_to_non_nullable
as LogLevel,logLevelUntil: freezed == logLevelUntil ? _self.logLevelUntil : logLevelUntil // ignore: cast_nullable_to_non_nullable
as DateTime?,logLevelAfter: freezed == logLevelAfter ? _self.logLevelAfter : logLevelAfter // ignore: cast_nullable_to_non_nullable
as LogLevel?,resolveDestination: null == resolveDestination ? _self.resolveDestination : resolveDestination // ignore: cast_nullable_to_non_nullable
as bool,blockQuic: freezed == blockQuic ? _self.blockQuic : blockQuic // ignore: cast_nullable_to_non_nullable
as bool?,ipv6Mode: null == ipv6Mode ? _self.ipv6Mode : ipv6Mode // ignore: cast_nullable_to_non_nullable
as IPv6Mode,remoteDnsAddress: null == remoteDnsAddress ? _self.remoteDnsAddress : remoteDnsAddress // ignore: cast_nullable_to_non_nullable
as String,remoteDnsDomainStrategy: null == remoteDnsDomainStrategy ? _self.remoteDnsDomainStrategy : remoteDnsDomainStrategy // ignore: cast_nullable_to_non_nullable
as DomainStrategy,directDnsAddress: null == directDnsAddress ? _self.directDnsAddress : directDnsAddress // ignore: cast_nullable_to_non_nullable
as String,directDnsDomainStrategy: null == directDnsDomainStrategy ? _self.directDnsDomainStrategy : directDnsDomainStrategy // ignore: cast_nullable_to_non_nullable
as DomainStrategy,mixedPort: null == mixedPort ? _self.mixedPort : mixedPort // ignore: cast_nullable_to_non_nullable
as int,tproxyPort: null == tproxyPort ? _self.tproxyPort : tproxyPort // ignore: cast_nullable_to_non_nullable
as int,directPort: null == directPort ? _self.directPort : directPort // ignore: cast_nullable_to_non_nullable
as int,redirectPort: null == redirectPort ? _self.redirectPort : redirectPort // ignore: cast_nullable_to_non_nullable
as int,enableMixedPort: null == enableMixedPort ? _self.enableMixedPort : enableMixedPort // ignore: cast_nullable_to_non_nullable
as bool,enableTproxyPort: null == enableTproxyPort ? _self.enableTproxyPort : enableTproxyPort // ignore: cast_nullable_to_non_nullable
as bool,enableDirectPort: null == enableDirectPort ? _self.enableDirectPort : enableDirectPort // ignore: cast_nullable_to_non_nullable
as bool,enableRedirectPort: null == enableRedirectPort ? _self.enableRedirectPort : enableRedirectPort // ignore: cast_nullable_to_non_nullable
as bool,tunImplementation: null == tunImplementation ? _self.tunImplementation : tunImplementation // ignore: cast_nullable_to_non_nullable
as TunImplementation,mtu: null == mtu ? _self.mtu : mtu // ignore: cast_nullable_to_non_nullable
as int,strictRoute: null == strictRoute ? _self.strictRoute : strictRoute // ignore: cast_nullable_to_non_nullable
as bool,autoRedirect: null == autoRedirect ? _self.autoRedirect : autoRedirect // ignore: cast_nullable_to_non_nullable
as bool,routeExcludeAddress: null == routeExcludeAddress ? _self._routeExcludeAddress : routeExcludeAddress // ignore: cast_nullable_to_non_nullable
as List<String>,connectionTestUrl: null == connectionTestUrl ? _self.connectionTestUrl : connectionTestUrl // ignore: cast_nullable_to_non_nullable
as String,ipinfoUrl: freezed == ipinfoUrl ? _self.ipinfoUrl : ipinfoUrl // ignore: cast_nullable_to_non_nullable
as String?,keepTop: null == keepTop ? _self.keepTop : keepTop // ignore: cast_nullable_to_non_nullable
as int,keepTopQuick: null == keepTopQuick ? _self.keepTopQuick : keepTopQuick // ignore: cast_nullable_to_non_nullable
as bool,keepTopFirstFound: null == keepTopFirstFound ? _self.keepTopFirstFound : keepTopFirstFound // ignore: cast_nullable_to_non_nullable
as bool,keepTopCountries: null == keepTopCountries ? _self._keepTopCountries : keepTopCountries // ignore: cast_nullable_to_non_nullable
as List<String>,keepTopProtocols: null == keepTopProtocols ? _self._keepTopProtocols : keepTopProtocols // ignore: cast_nullable_to_non_nullable
as List<String>,keepTopTransports: null == keepTopTransports ? _self._keepTopTransports : keepTopTransports // ignore: cast_nullable_to_non_nullable
as List<String>,keepTopPinned: null == keepTopPinned ? _self._keepTopPinned : keepTopPinned // ignore: cast_nullable_to_non_nullable
as List<String>,keepTags: null == keepTags ? _self._keepTags : keepTags // ignore: cast_nullable_to_non_nullable
as List<String>,urlTestInterval: null == urlTestInterval ? _self.urlTestInterval : urlTestInterval // ignore: cast_nullable_to_non_nullable
as Duration,transferCheck: null == transferCheck ? _self.transferCheck : transferCheck // ignore: cast_nullable_to_non_nullable
as SingboxTransferCheckOption,enableClashApi: null == enableClashApi ? _self.enableClashApi : enableClashApi // ignore: cast_nullable_to_non_nullable
as bool,clashApiPort: null == clashApiPort ? _self.clashApiPort : clashApiPort // ignore: cast_nullable_to_non_nullable
as int,findProcess: null == findProcess ? _self.findProcess : findProcess // ignore: cast_nullable_to_non_nullable
as bool,enableTun: null == enableTun ? _self.enableTun : enableTun // ignore: cast_nullable_to_non_nullable
as bool,routerMode: null == routerMode ? _self.routerMode : routerMode // ignore: cast_nullable_to_non_nullable
as bool,killSwitch: null == killSwitch ? _self.killSwitch : killSwitch // ignore: cast_nullable_to_non_nullable
as bool,killSwitchAllowLan: null == killSwitchAllowLan ? _self.killSwitchAllowLan : killSwitchAllowLan // ignore: cast_nullable_to_non_nullable
as bool,killSwitchFirewall: null == killSwitchFirewall ? _self.killSwitchFirewall : killSwitchFirewall // ignore: cast_nullable_to_non_nullable
as bool,setSystemProxy: null == setSystemProxy ? _self.setSystemProxy : setSystemProxy // ignore: cast_nullable_to_non_nullable
as bool,allowConnectionFromLan: null == allowConnectionFromLan ? _self.allowConnectionFromLan : allowConnectionFromLan // ignore: cast_nullable_to_non_nullable
as bool,lanSharingPassword: null == lanSharingPassword ? _self.lanSharingPassword : lanSharingPassword // ignore: cast_nullable_to_non_nullable
as String,lanSharingPort: null == lanSharingPort ? _self.lanSharingPort : lanSharingPort // ignore: cast_nullable_to_non_nullable
as int,lanSharingAllowedIps: null == lanSharingAllowedIps ? _self._lanSharingAllowedIps : lanSharingAllowedIps // ignore: cast_nullable_to_non_nullable
as List<String>,lanSharingTrustedWifi: null == lanSharingTrustedWifi ? _self._lanSharingTrustedWifi : lanSharingTrustedWifi // ignore: cast_nullable_to_non_nullable
as List<String>,lanSharingTrustWired: null == lanSharingTrustWired ? _self.lanSharingTrustWired : lanSharingTrustWired // ignore: cast_nullable_to_non_nullable
as bool,localProxyAuth: null == localProxyAuth ? _self.localProxyAuth : localProxyAuth // ignore: cast_nullable_to_non_nullable
as bool,localProxyInVpn: null == localProxyInVpn ? _self.localProxyInVpn : localProxyInVpn // ignore: cast_nullable_to_non_nullable
as bool,appProxyPort: null == appProxyPort ? _self.appProxyPort : appProxyPort // ignore: cast_nullable_to_non_nullable
as int,appProxySecret: null == appProxySecret ? _self.appProxySecret : appProxySecret // ignore: cast_nullable_to_non_nullable
as String,enableFakeDns: null == enableFakeDns ? _self.enableFakeDns : enableFakeDns // ignore: cast_nullable_to_non_nullable
as bool,independentDnsCache: null == independentDnsCache ? _self.independentDnsCache : independentDnsCache // ignore: cast_nullable_to_non_nullable
as bool,routeRule: null == routeRule ? _self._routeRule : routeRule // ignore: cast_nullable_to_non_nullable
as Map<String, dynamic>,tlsTricks: null == tlsTricks ? _self.tlsTricks : tlsTricks // ignore: cast_nullable_to_non_nullable
as SingboxTlsTricks,chainStatus: null == chainStatus ? _self.chainStatus : chainStatus // ignore: cast_nullable_to_non_nullable
as ChainStatus,extraSecurity: null == extraSecurity ? _self.extraSecurity : extraSecurity // ignore: cast_nullable_to_non_nullable
as SingboxExtraSecurityOption,unblocker: null == unblocker ? _self.unblocker : unblocker // ignore: cast_nullable_to_non_nullable
as SingboxUnblockerOption,
  ));
}

/// Create a copy of SingboxConfigOption
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$SingboxTransferCheckOptionCopyWith<$Res> get transferCheck {
  
  return $SingboxTransferCheckOptionCopyWith<$Res>(_self.transferCheck, (value) {
    return _then(_self.copyWith(transferCheck: value));
  });
}/// Create a copy of SingboxConfigOption
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$SingboxTlsTricksCopyWith<$Res> get tlsTricks {
  
  return $SingboxTlsTricksCopyWith<$Res>(_self.tlsTricks, (value) {
    return _then(_self.copyWith(tlsTricks: value));
  });
}/// Create a copy of SingboxConfigOption
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$SingboxExtraSecurityOptionCopyWith<$Res> get extraSecurity {
  
  return $SingboxExtraSecurityOptionCopyWith<$Res>(_self.extraSecurity, (value) {
    return _then(_self.copyWith(extraSecurity: value));
  });
}/// Create a copy of SingboxConfigOption
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$SingboxUnblockerOptionCopyWith<$Res> get unblocker {
  
  return $SingboxUnblockerOptionCopyWith<$Res>(_self.unblocker, (value) {
    return _then(_self.copyWith(unblocker: value));
  });
}
}


/// @nodoc
mixin _$SingboxExtraSecurityOption {

 String get mode; SingboxExtraSecurityWarpOption get warp; SingboxExtraSecurityPsiphonOption get psiphon; SingboxExtraSecurityProfileOption get profile;
/// Create a copy of SingboxExtraSecurityOption
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$SingboxExtraSecurityOptionCopyWith<SingboxExtraSecurityOption> get copyWith => _$SingboxExtraSecurityOptionCopyWithImpl<SingboxExtraSecurityOption>(this as SingboxExtraSecurityOption, _$identity);

  /// Serializes this SingboxExtraSecurityOption to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as SingboxExtraSecurityOption;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is SingboxExtraSecurityOption&&(identical(other.mode, _this.mode) || other.mode == _this.mode)&&(identical(other.warp, _this.warp) || other.warp == _this.warp)&&(identical(other.psiphon, _this.psiphon) || other.psiphon == _this.psiphon)&&(identical(other.profile, _this.profile) || other.profile == _this.profile));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as SingboxExtraSecurityOption;
  return Object.hash(runtimeType,_this.mode,_this.warp,_this.psiphon,_this.profile);
}

@override
String toString() {
  final _this = this as SingboxExtraSecurityOption;
  return 'SingboxExtraSecurityOption(mode: ${_this.mode}, warp: ${_this.warp}, psiphon: ${_this.psiphon}, profile: ${_this.profile})';
}


}

/// @nodoc
abstract mixin class $SingboxExtraSecurityOptionCopyWith<$Res>  {
  factory $SingboxExtraSecurityOptionCopyWith(SingboxExtraSecurityOption value, $Res Function(SingboxExtraSecurityOption) _then) = _$SingboxExtraSecurityOptionCopyWithImpl;
@useResult
$Res call({
 String mode, SingboxExtraSecurityWarpOption warp, SingboxExtraSecurityPsiphonOption psiphon, SingboxExtraSecurityProfileOption profile
});


$SingboxExtraSecurityWarpOptionCopyWith<$Res> get warp;$SingboxExtraSecurityPsiphonOptionCopyWith<$Res> get psiphon;$SingboxExtraSecurityProfileOptionCopyWith<$Res> get profile;

}
/// @nodoc
class _$SingboxExtraSecurityOptionCopyWithImpl<$Res>
    implements $SingboxExtraSecurityOptionCopyWith<$Res> {
  _$SingboxExtraSecurityOptionCopyWithImpl(this._self, this._then);

  final SingboxExtraSecurityOption _self;
  final $Res Function(SingboxExtraSecurityOption) _then;

/// Create a copy of SingboxExtraSecurityOption
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? mode = null,Object? warp = null,Object? psiphon = null,Object? profile = null,}) {
  return _then(SingboxExtraSecurityOption(
mode: null == mode ? _self.mode : mode // ignore: cast_nullable_to_non_nullable
as String,warp: null == warp ? _self.warp : warp // ignore: cast_nullable_to_non_nullable
as SingboxExtraSecurityWarpOption,psiphon: null == psiphon ? _self.psiphon : psiphon // ignore: cast_nullable_to_non_nullable
as SingboxExtraSecurityPsiphonOption,profile: null == profile ? _self.profile : profile // ignore: cast_nullable_to_non_nullable
as SingboxExtraSecurityProfileOption,
  ));
}
/// Create a copy of SingboxExtraSecurityOption
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$SingboxExtraSecurityWarpOptionCopyWith<$Res> get warp {
  
  return $SingboxExtraSecurityWarpOptionCopyWith<$Res>(_self.warp, (value) {
    return _then(_self.copyWith(warp: value));
  });
}/// Create a copy of SingboxExtraSecurityOption
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$SingboxExtraSecurityPsiphonOptionCopyWith<$Res> get psiphon {
  
  return $SingboxExtraSecurityPsiphonOptionCopyWith<$Res>(_self.psiphon, (value) {
    return _then(_self.copyWith(psiphon: value));
  });
}/// Create a copy of SingboxExtraSecurityOption
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$SingboxExtraSecurityProfileOptionCopyWith<$Res> get profile {
  
  return $SingboxExtraSecurityProfileOptionCopyWith<$Res>(_self.profile, (value) {
    return _then(_self.copyWith(profile: value));
  });
}
}


/// Adds pattern-matching-related methods to [SingboxExtraSecurityOption].
extension SingboxExtraSecurityOptionPatterns on SingboxExtraSecurityOption {
/// A variant of `map` that fallback to returning `orElse`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _SingboxExtraSecurityOption value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _SingboxExtraSecurityOption() when $default != null:
return $default(_that);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// Callbacks receives the raw object, upcasted.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case final Subclass2 value:
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _SingboxExtraSecurityOption value)  $default,){
final _that = this;
switch (_that) {
case _SingboxExtraSecurityOption():
return $default(_that);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `map` that fallback to returning `null`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _SingboxExtraSecurityOption value)?  $default,){
final _that = this;
switch (_that) {
case _SingboxExtraSecurityOption() when $default != null:
return $default(_that);case _:
  return null;

}
}
/// A variant of `when` that fallback to an `orElse` callback.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String mode,  SingboxExtraSecurityWarpOption warp,  SingboxExtraSecurityPsiphonOption psiphon,  SingboxExtraSecurityProfileOption profile)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _SingboxExtraSecurityOption() when $default != null:
return $default(_that.mode,_that.warp,_that.psiphon,_that.profile);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// As opposed to `map`, this offers destructuring.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case Subclass2(:final field2):
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String mode,  SingboxExtraSecurityWarpOption warp,  SingboxExtraSecurityPsiphonOption psiphon,  SingboxExtraSecurityProfileOption profile)  $default,) {final _that = this;
switch (_that) {
case _SingboxExtraSecurityOption():
return $default(_that.mode,_that.warp,_that.psiphon,_that.profile);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `when` that fallback to returning `null`
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String mode,  SingboxExtraSecurityWarpOption warp,  SingboxExtraSecurityPsiphonOption psiphon,  SingboxExtraSecurityProfileOption profile)?  $default,) {final _that = this;
switch (_that) {
case _SingboxExtraSecurityOption() when $default != null:
return $default(_that.mode,_that.warp,_that.psiphon,_that.profile);case _:
  return null;

}
}

}

/// @nodoc

@JsonSerializable(fieldRename: FieldRename.kebab)
class _SingboxExtraSecurityOption implements SingboxExtraSecurityOption {
  const _SingboxExtraSecurityOption({required this.mode, required this.warp, required this.psiphon, required this.profile});
  factory _SingboxExtraSecurityOption.fromJson(Map<String, dynamic> json) => _$SingboxExtraSecurityOptionFromJson(json);

@override final  String mode;
@override final  SingboxExtraSecurityWarpOption warp;
@override final  SingboxExtraSecurityPsiphonOption psiphon;
@override final  SingboxExtraSecurityProfileOption profile;

/// Create a copy of SingboxExtraSecurityOption
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$SingboxExtraSecurityOptionCopyWith<_SingboxExtraSecurityOption> get copyWith => __$SingboxExtraSecurityOptionCopyWithImpl<_SingboxExtraSecurityOption>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$SingboxExtraSecurityOptionToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _SingboxExtraSecurityOption&&(identical(other.mode, mode) || other.mode == mode)&&(identical(other.warp, warp) || other.warp == warp)&&(identical(other.psiphon, psiphon) || other.psiphon == psiphon)&&(identical(other.profile, profile) || other.profile == profile));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,mode,warp,psiphon,profile);
}

@override
String toString() {
    return 'SingboxExtraSecurityOption(mode: $mode, warp: $warp, psiphon: $psiphon, profile: $profile)';
}


}

/// @nodoc
abstract mixin class _$SingboxExtraSecurityOptionCopyWith<$Res> implements $SingboxExtraSecurityOptionCopyWith<$Res> {
  factory _$SingboxExtraSecurityOptionCopyWith(_SingboxExtraSecurityOption value, $Res Function(_SingboxExtraSecurityOption) _then) = __$SingboxExtraSecurityOptionCopyWithImpl;
@override @useResult
$Res call({
 String mode, SingboxExtraSecurityWarpOption warp, SingboxExtraSecurityPsiphonOption psiphon, SingboxExtraSecurityProfileOption profile
});


@override $SingboxExtraSecurityWarpOptionCopyWith<$Res> get warp;@override $SingboxExtraSecurityPsiphonOptionCopyWith<$Res> get psiphon;@override $SingboxExtraSecurityProfileOptionCopyWith<$Res> get profile;

}
/// @nodoc
class __$SingboxExtraSecurityOptionCopyWithImpl<$Res>
    implements _$SingboxExtraSecurityOptionCopyWith<$Res> {
  __$SingboxExtraSecurityOptionCopyWithImpl(this._self, this._then);

  final _SingboxExtraSecurityOption _self;
  final $Res Function(_SingboxExtraSecurityOption) _then;

/// Create a copy of SingboxExtraSecurityOption
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? mode = null,Object? warp = null,Object? psiphon = null,Object? profile = null,}) {
  return _then(_SingboxExtraSecurityOption(
mode: null == mode ? _self.mode : mode // ignore: cast_nullable_to_non_nullable
as String,warp: null == warp ? _self.warp : warp // ignore: cast_nullable_to_non_nullable
as SingboxExtraSecurityWarpOption,psiphon: null == psiphon ? _self.psiphon : psiphon // ignore: cast_nullable_to_non_nullable
as SingboxExtraSecurityPsiphonOption,profile: null == profile ? _self.profile : profile // ignore: cast_nullable_to_non_nullable
as SingboxExtraSecurityProfileOption,
  ));
}

/// Create a copy of SingboxExtraSecurityOption
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$SingboxExtraSecurityWarpOptionCopyWith<$Res> get warp {
  
  return $SingboxExtraSecurityWarpOptionCopyWith<$Res>(_self.warp, (value) {
    return _then(_self.copyWith(warp: value));
  });
}/// Create a copy of SingboxExtraSecurityOption
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$SingboxExtraSecurityPsiphonOptionCopyWith<$Res> get psiphon {
  
  return $SingboxExtraSecurityPsiphonOptionCopyWith<$Res>(_self.psiphon, (value) {
    return _then(_self.copyWith(psiphon: value));
  });
}/// Create a copy of SingboxExtraSecurityOption
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$SingboxExtraSecurityProfileOptionCopyWith<$Res> get profile {
  
  return $SingboxExtraSecurityProfileOptionCopyWith<$Res>(_self.profile, (value) {
    return _then(_self.copyWith(profile: value));
  });
}
}


/// @nodoc
mixin _$SingboxUnblockerOption {

 String get mode; SingboxUnblockerWarpOption get warp; SingboxUnblockerPsiphonOption get psiphon; SingboxUnblockerProfileOption get profile;
/// Create a copy of SingboxUnblockerOption
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$SingboxUnblockerOptionCopyWith<SingboxUnblockerOption> get copyWith => _$SingboxUnblockerOptionCopyWithImpl<SingboxUnblockerOption>(this as SingboxUnblockerOption, _$identity);

  /// Serializes this SingboxUnblockerOption to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as SingboxUnblockerOption;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is SingboxUnblockerOption&&(identical(other.mode, _this.mode) || other.mode == _this.mode)&&(identical(other.warp, _this.warp) || other.warp == _this.warp)&&(identical(other.psiphon, _this.psiphon) || other.psiphon == _this.psiphon)&&(identical(other.profile, _this.profile) || other.profile == _this.profile));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as SingboxUnblockerOption;
  return Object.hash(runtimeType,_this.mode,_this.warp,_this.psiphon,_this.profile);
}

@override
String toString() {
  final _this = this as SingboxUnblockerOption;
  return 'SingboxUnblockerOption(mode: ${_this.mode}, warp: ${_this.warp}, psiphon: ${_this.psiphon}, profile: ${_this.profile})';
}


}

/// @nodoc
abstract mixin class $SingboxUnblockerOptionCopyWith<$Res>  {
  factory $SingboxUnblockerOptionCopyWith(SingboxUnblockerOption value, $Res Function(SingboxUnblockerOption) _then) = _$SingboxUnblockerOptionCopyWithImpl;
@useResult
$Res call({
 String mode, SingboxUnblockerWarpOption warp, SingboxUnblockerPsiphonOption psiphon, SingboxUnblockerProfileOption profile
});


$SingboxUnblockerWarpOptionCopyWith<$Res> get warp;$SingboxUnblockerPsiphonOptionCopyWith<$Res> get psiphon;$SingboxUnblockerProfileOptionCopyWith<$Res> get profile;

}
/// @nodoc
class _$SingboxUnblockerOptionCopyWithImpl<$Res>
    implements $SingboxUnblockerOptionCopyWith<$Res> {
  _$SingboxUnblockerOptionCopyWithImpl(this._self, this._then);

  final SingboxUnblockerOption _self;
  final $Res Function(SingboxUnblockerOption) _then;

/// Create a copy of SingboxUnblockerOption
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? mode = null,Object? warp = null,Object? psiphon = null,Object? profile = null,}) {
  return _then(SingboxUnblockerOption(
mode: null == mode ? _self.mode : mode // ignore: cast_nullable_to_non_nullable
as String,warp: null == warp ? _self.warp : warp // ignore: cast_nullable_to_non_nullable
as SingboxUnblockerWarpOption,psiphon: null == psiphon ? _self.psiphon : psiphon // ignore: cast_nullable_to_non_nullable
as SingboxUnblockerPsiphonOption,profile: null == profile ? _self.profile : profile // ignore: cast_nullable_to_non_nullable
as SingboxUnblockerProfileOption,
  ));
}
/// Create a copy of SingboxUnblockerOption
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$SingboxUnblockerWarpOptionCopyWith<$Res> get warp {
  
  return $SingboxUnblockerWarpOptionCopyWith<$Res>(_self.warp, (value) {
    return _then(_self.copyWith(warp: value));
  });
}/// Create a copy of SingboxUnblockerOption
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$SingboxUnblockerPsiphonOptionCopyWith<$Res> get psiphon {
  
  return $SingboxUnblockerPsiphonOptionCopyWith<$Res>(_self.psiphon, (value) {
    return _then(_self.copyWith(psiphon: value));
  });
}/// Create a copy of SingboxUnblockerOption
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$SingboxUnblockerProfileOptionCopyWith<$Res> get profile {
  
  return $SingboxUnblockerProfileOptionCopyWith<$Res>(_self.profile, (value) {
    return _then(_self.copyWith(profile: value));
  });
}
}


/// Adds pattern-matching-related methods to [SingboxUnblockerOption].
extension SingboxUnblockerOptionPatterns on SingboxUnblockerOption {
/// A variant of `map` that fallback to returning `orElse`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _SingboxUnblockerOption value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _SingboxUnblockerOption() when $default != null:
return $default(_that);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// Callbacks receives the raw object, upcasted.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case final Subclass2 value:
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _SingboxUnblockerOption value)  $default,){
final _that = this;
switch (_that) {
case _SingboxUnblockerOption():
return $default(_that);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `map` that fallback to returning `null`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _SingboxUnblockerOption value)?  $default,){
final _that = this;
switch (_that) {
case _SingboxUnblockerOption() when $default != null:
return $default(_that);case _:
  return null;

}
}
/// A variant of `when` that fallback to an `orElse` callback.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String mode,  SingboxUnblockerWarpOption warp,  SingboxUnblockerPsiphonOption psiphon,  SingboxUnblockerProfileOption profile)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _SingboxUnblockerOption() when $default != null:
return $default(_that.mode,_that.warp,_that.psiphon,_that.profile);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// As opposed to `map`, this offers destructuring.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case Subclass2(:final field2):
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String mode,  SingboxUnblockerWarpOption warp,  SingboxUnblockerPsiphonOption psiphon,  SingboxUnblockerProfileOption profile)  $default,) {final _that = this;
switch (_that) {
case _SingboxUnblockerOption():
return $default(_that.mode,_that.warp,_that.psiphon,_that.profile);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `when` that fallback to returning `null`
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String mode,  SingboxUnblockerWarpOption warp,  SingboxUnblockerPsiphonOption psiphon,  SingboxUnblockerProfileOption profile)?  $default,) {final _that = this;
switch (_that) {
case _SingboxUnblockerOption() when $default != null:
return $default(_that.mode,_that.warp,_that.psiphon,_that.profile);case _:
  return null;

}
}

}

/// @nodoc

@JsonSerializable(fieldRename: FieldRename.kebab)
class _SingboxUnblockerOption implements SingboxUnblockerOption {
  const _SingboxUnblockerOption({required this.mode, required this.warp, required this.psiphon, required this.profile});
  factory _SingboxUnblockerOption.fromJson(Map<String, dynamic> json) => _$SingboxUnblockerOptionFromJson(json);

@override final  String mode;
@override final  SingboxUnblockerWarpOption warp;
@override final  SingboxUnblockerPsiphonOption psiphon;
@override final  SingboxUnblockerProfileOption profile;

/// Create a copy of SingboxUnblockerOption
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$SingboxUnblockerOptionCopyWith<_SingboxUnblockerOption> get copyWith => __$SingboxUnblockerOptionCopyWithImpl<_SingboxUnblockerOption>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$SingboxUnblockerOptionToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _SingboxUnblockerOption&&(identical(other.mode, mode) || other.mode == mode)&&(identical(other.warp, warp) || other.warp == warp)&&(identical(other.psiphon, psiphon) || other.psiphon == psiphon)&&(identical(other.profile, profile) || other.profile == profile));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,mode,warp,psiphon,profile);
}

@override
String toString() {
    return 'SingboxUnblockerOption(mode: $mode, warp: $warp, psiphon: $psiphon, profile: $profile)';
}


}

/// @nodoc
abstract mixin class _$SingboxUnblockerOptionCopyWith<$Res> implements $SingboxUnblockerOptionCopyWith<$Res> {
  factory _$SingboxUnblockerOptionCopyWith(_SingboxUnblockerOption value, $Res Function(_SingboxUnblockerOption) _then) = __$SingboxUnblockerOptionCopyWithImpl;
@override @useResult
$Res call({
 String mode, SingboxUnblockerWarpOption warp, SingboxUnblockerPsiphonOption psiphon, SingboxUnblockerProfileOption profile
});


@override $SingboxUnblockerWarpOptionCopyWith<$Res> get warp;@override $SingboxUnblockerPsiphonOptionCopyWith<$Res> get psiphon;@override $SingboxUnblockerProfileOptionCopyWith<$Res> get profile;

}
/// @nodoc
class __$SingboxUnblockerOptionCopyWithImpl<$Res>
    implements _$SingboxUnblockerOptionCopyWith<$Res> {
  __$SingboxUnblockerOptionCopyWithImpl(this._self, this._then);

  final _SingboxUnblockerOption _self;
  final $Res Function(_SingboxUnblockerOption) _then;

/// Create a copy of SingboxUnblockerOption
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? mode = null,Object? warp = null,Object? psiphon = null,Object? profile = null,}) {
  return _then(_SingboxUnblockerOption(
mode: null == mode ? _self.mode : mode // ignore: cast_nullable_to_non_nullable
as String,warp: null == warp ? _self.warp : warp // ignore: cast_nullable_to_non_nullable
as SingboxUnblockerWarpOption,psiphon: null == psiphon ? _self.psiphon : psiphon // ignore: cast_nullable_to_non_nullable
as SingboxUnblockerPsiphonOption,profile: null == profile ? _self.profile : profile // ignore: cast_nullable_to_non_nullable
as SingboxUnblockerProfileOption,
  ));
}

/// Create a copy of SingboxUnblockerOption
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$SingboxUnblockerWarpOptionCopyWith<$Res> get warp {
  
  return $SingboxUnblockerWarpOptionCopyWith<$Res>(_self.warp, (value) {
    return _then(_self.copyWith(warp: value));
  });
}/// Create a copy of SingboxUnblockerOption
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$SingboxUnblockerPsiphonOptionCopyWith<$Res> get psiphon {
  
  return $SingboxUnblockerPsiphonOptionCopyWith<$Res>(_self.psiphon, (value) {
    return _then(_self.copyWith(psiphon: value));
  });
}/// Create a copy of SingboxUnblockerOption
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$SingboxUnblockerProfileOptionCopyWith<$Res> get profile {
  
  return $SingboxUnblockerProfileOptionCopyWith<$Res>(_self.profile, (value) {
    return _then(_self.copyWith(profile: value));
  });
}
}


/// @nodoc
mixin _$SingboxWarpScannerOption {

 bool get searchNoise; int get maxRtt; int get timeout; int get count; int get concurrency; List<int> get ports; List<String> get cidrs;
/// Create a copy of SingboxWarpScannerOption
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$SingboxWarpScannerOptionCopyWith<SingboxWarpScannerOption> get copyWith => _$SingboxWarpScannerOptionCopyWithImpl<SingboxWarpScannerOption>(this as SingboxWarpScannerOption, _$identity);

  /// Serializes this SingboxWarpScannerOption to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as SingboxWarpScannerOption;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is SingboxWarpScannerOption&&(identical(other.searchNoise, _this.searchNoise) || other.searchNoise == _this.searchNoise)&&(identical(other.maxRtt, _this.maxRtt) || other.maxRtt == _this.maxRtt)&&(identical(other.timeout, _this.timeout) || other.timeout == _this.timeout)&&(identical(other.count, _this.count) || other.count == _this.count)&&(identical(other.concurrency, _this.concurrency) || other.concurrency == _this.concurrency)&&const DeepCollectionEquality().equals(other.ports, _this.ports)&&const DeepCollectionEquality().equals(other.cidrs, _this.cidrs));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as SingboxWarpScannerOption;
  return Object.hash(runtimeType,_this.searchNoise,_this.maxRtt,_this.timeout,_this.count,_this.concurrency,const DeepCollectionEquality().hash(_this.ports),const DeepCollectionEquality().hash(_this.cidrs));
}

@override
String toString() {
  final _this = this as SingboxWarpScannerOption;
  return 'SingboxWarpScannerOption(searchNoise: ${_this.searchNoise}, maxRtt: ${_this.maxRtt}, timeout: ${_this.timeout}, count: ${_this.count}, concurrency: ${_this.concurrency}, ports: ${_this.ports}, cidrs: ${_this.cidrs})';
}


}

/// @nodoc
abstract mixin class $SingboxWarpScannerOptionCopyWith<$Res>  {
  factory $SingboxWarpScannerOptionCopyWith(SingboxWarpScannerOption value, $Res Function(SingboxWarpScannerOption) _then) = _$SingboxWarpScannerOptionCopyWithImpl;
@useResult
$Res call({
 bool searchNoise, int maxRtt, int timeout, int count, int concurrency, List<int> ports, List<String> cidrs
});




}
/// @nodoc
class _$SingboxWarpScannerOptionCopyWithImpl<$Res>
    implements $SingboxWarpScannerOptionCopyWith<$Res> {
  _$SingboxWarpScannerOptionCopyWithImpl(this._self, this._then);

  final SingboxWarpScannerOption _self;
  final $Res Function(SingboxWarpScannerOption) _then;

/// Create a copy of SingboxWarpScannerOption
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? searchNoise = null,Object? maxRtt = null,Object? timeout = null,Object? count = null,Object? concurrency = null,Object? ports = null,Object? cidrs = null,}) {
  return _then(SingboxWarpScannerOption(
searchNoise: null == searchNoise ? _self.searchNoise : searchNoise // ignore: cast_nullable_to_non_nullable
as bool,maxRtt: null == maxRtt ? _self.maxRtt : maxRtt // ignore: cast_nullable_to_non_nullable
as int,timeout: null == timeout ? _self.timeout : timeout // ignore: cast_nullable_to_non_nullable
as int,count: null == count ? _self.count : count // ignore: cast_nullable_to_non_nullable
as int,concurrency: null == concurrency ? _self.concurrency : concurrency // ignore: cast_nullable_to_non_nullable
as int,ports: null == ports ? _self.ports : ports // ignore: cast_nullable_to_non_nullable
as List<int>,cidrs: null == cidrs ? _self.cidrs : cidrs // ignore: cast_nullable_to_non_nullable
as List<String>,
  ));
}

}


/// Adds pattern-matching-related methods to [SingboxWarpScannerOption].
extension SingboxWarpScannerOptionPatterns on SingboxWarpScannerOption {
/// A variant of `map` that fallback to returning `orElse`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _SingboxWarpScannerOption value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _SingboxWarpScannerOption() when $default != null:
return $default(_that);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// Callbacks receives the raw object, upcasted.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case final Subclass2 value:
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _SingboxWarpScannerOption value)  $default,){
final _that = this;
switch (_that) {
case _SingboxWarpScannerOption():
return $default(_that);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `map` that fallback to returning `null`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _SingboxWarpScannerOption value)?  $default,){
final _that = this;
switch (_that) {
case _SingboxWarpScannerOption() when $default != null:
return $default(_that);case _:
  return null;

}
}
/// A variant of `when` that fallback to an `orElse` callback.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( bool searchNoise,  int maxRtt,  int timeout,  int count,  int concurrency,  List<int> ports,  List<String> cidrs)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _SingboxWarpScannerOption() when $default != null:
return $default(_that.searchNoise,_that.maxRtt,_that.timeout,_that.count,_that.concurrency,_that.ports,_that.cidrs);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// As opposed to `map`, this offers destructuring.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case Subclass2(:final field2):
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( bool searchNoise,  int maxRtt,  int timeout,  int count,  int concurrency,  List<int> ports,  List<String> cidrs)  $default,) {final _that = this;
switch (_that) {
case _SingboxWarpScannerOption():
return $default(_that.searchNoise,_that.maxRtt,_that.timeout,_that.count,_that.concurrency,_that.ports,_that.cidrs);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `when` that fallback to returning `null`
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( bool searchNoise,  int maxRtt,  int timeout,  int count,  int concurrency,  List<int> ports,  List<String> cidrs)?  $default,) {final _that = this;
switch (_that) {
case _SingboxWarpScannerOption() when $default != null:
return $default(_that.searchNoise,_that.maxRtt,_that.timeout,_that.count,_that.concurrency,_that.ports,_that.cidrs);case _:
  return null;

}
}

}

/// @nodoc

@JsonSerializable(fieldRename: FieldRename.kebab)
class _SingboxWarpScannerOption extends SingboxWarpScannerOption {
  const _SingboxWarpScannerOption({this.searchNoise = true, this.maxRtt = 0, this.timeout = 0, this.count = 0, this.concurrency = 0,  List<int> ports = const <int>[],  List<String> cidrs = const <String>[]}): _ports = ports,_cidrs = cidrs,super._();
  factory _SingboxWarpScannerOption.fromJson(Map<String, dynamic> json) => _$SingboxWarpScannerOptionFromJson(json);

@override@JsonKey() final  bool searchNoise;
@override@JsonKey() final  int maxRtt;
@override@JsonKey() final  int timeout;
@override@JsonKey() final  int count;
@override@JsonKey() final  int concurrency;
 final  List<int> _ports;
@override@JsonKey() List<int> get ports {
  if (_ports is EqualUnmodifiableListView) return _ports;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_ports);
}

 final  List<String> _cidrs;
@override@JsonKey() List<String> get cidrs {
  if (_cidrs is EqualUnmodifiableListView) return _cidrs;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_cidrs);
}


/// Create a copy of SingboxWarpScannerOption
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$SingboxWarpScannerOptionCopyWith<_SingboxWarpScannerOption> get copyWith => __$SingboxWarpScannerOptionCopyWithImpl<_SingboxWarpScannerOption>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$SingboxWarpScannerOptionToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _SingboxWarpScannerOption&&(identical(other.searchNoise, searchNoise) || other.searchNoise == searchNoise)&&(identical(other.maxRtt, maxRtt) || other.maxRtt == maxRtt)&&(identical(other.timeout, timeout) || other.timeout == timeout)&&(identical(other.count, count) || other.count == count)&&(identical(other.concurrency, concurrency) || other.concurrency == concurrency)&&const DeepCollectionEquality().equals(other.ports, _ports)&&const DeepCollectionEquality().equals(other.cidrs, _cidrs));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,searchNoise,maxRtt,timeout,count,concurrency,const DeepCollectionEquality().hash(_ports),const DeepCollectionEquality().hash(_cidrs));
}

@override
String toString() {
    return 'SingboxWarpScannerOption(searchNoise: $searchNoise, maxRtt: $maxRtt, timeout: $timeout, count: $count, concurrency: $concurrency, ports: $ports, cidrs: $cidrs)';
}


}

/// @nodoc
abstract mixin class _$SingboxWarpScannerOptionCopyWith<$Res> implements $SingboxWarpScannerOptionCopyWith<$Res> {
  factory _$SingboxWarpScannerOptionCopyWith(_SingboxWarpScannerOption value, $Res Function(_SingboxWarpScannerOption) _then) = __$SingboxWarpScannerOptionCopyWithImpl;
@override @useResult
$Res call({
 bool searchNoise, int maxRtt, int timeout, int count, int concurrency, List<int> ports, List<String> cidrs
});




}
/// @nodoc
class __$SingboxWarpScannerOptionCopyWithImpl<$Res>
    implements _$SingboxWarpScannerOptionCopyWith<$Res> {
  __$SingboxWarpScannerOptionCopyWithImpl(this._self, this._then);

  final _SingboxWarpScannerOption _self;
  final $Res Function(_SingboxWarpScannerOption) _then;

/// Create a copy of SingboxWarpScannerOption
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? searchNoise = null,Object? maxRtt = null,Object? timeout = null,Object? count = null,Object? concurrency = null,Object? ports = null,Object? cidrs = null,}) {
  return _then(_SingboxWarpScannerOption(
searchNoise: null == searchNoise ? _self.searchNoise : searchNoise // ignore: cast_nullable_to_non_nullable
as bool,maxRtt: null == maxRtt ? _self.maxRtt : maxRtt // ignore: cast_nullable_to_non_nullable
as int,timeout: null == timeout ? _self.timeout : timeout // ignore: cast_nullable_to_non_nullable
as int,count: null == count ? _self.count : count // ignore: cast_nullable_to_non_nullable
as int,concurrency: null == concurrency ? _self.concurrency : concurrency // ignore: cast_nullable_to_non_nullable
as int,ports: null == ports ? _self._ports : ports // ignore: cast_nullable_to_non_nullable
as List<int>,cidrs: null == cidrs ? _self._cidrs : cidrs // ignore: cast_nullable_to_non_nullable
as List<String>,
  ));
}


}


/// @nodoc
mixin _$SingboxWarpMasqueOption {

 String get vhttp; String get serverName; bool get useIpv6; int get udpTimeout; int get udpKeepalive; int get udpInitialPacketSize; int get reconnectDelay; bool get tlsInsecure; bool get tlsFragment; int get tlsFragmentFallbackDelay; bool get tlsRecordFragment; bool get echEnabled; String get echConfig; String get echQueryServerName;
/// Create a copy of SingboxWarpMasqueOption
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$SingboxWarpMasqueOptionCopyWith<SingboxWarpMasqueOption> get copyWith => _$SingboxWarpMasqueOptionCopyWithImpl<SingboxWarpMasqueOption>(this as SingboxWarpMasqueOption, _$identity);

  /// Serializes this SingboxWarpMasqueOption to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as SingboxWarpMasqueOption;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is SingboxWarpMasqueOption&&(identical(other.vhttp, _this.vhttp) || other.vhttp == _this.vhttp)&&(identical(other.serverName, _this.serverName) || other.serverName == _this.serverName)&&(identical(other.useIpv6, _this.useIpv6) || other.useIpv6 == _this.useIpv6)&&(identical(other.udpTimeout, _this.udpTimeout) || other.udpTimeout == _this.udpTimeout)&&(identical(other.udpKeepalive, _this.udpKeepalive) || other.udpKeepalive == _this.udpKeepalive)&&(identical(other.udpInitialPacketSize, _this.udpInitialPacketSize) || other.udpInitialPacketSize == _this.udpInitialPacketSize)&&(identical(other.reconnectDelay, _this.reconnectDelay) || other.reconnectDelay == _this.reconnectDelay)&&(identical(other.tlsInsecure, _this.tlsInsecure) || other.tlsInsecure == _this.tlsInsecure)&&(identical(other.tlsFragment, _this.tlsFragment) || other.tlsFragment == _this.tlsFragment)&&(identical(other.tlsFragmentFallbackDelay, _this.tlsFragmentFallbackDelay) || other.tlsFragmentFallbackDelay == _this.tlsFragmentFallbackDelay)&&(identical(other.tlsRecordFragment, _this.tlsRecordFragment) || other.tlsRecordFragment == _this.tlsRecordFragment)&&(identical(other.echEnabled, _this.echEnabled) || other.echEnabled == _this.echEnabled)&&(identical(other.echConfig, _this.echConfig) || other.echConfig == _this.echConfig)&&(identical(other.echQueryServerName, _this.echQueryServerName) || other.echQueryServerName == _this.echQueryServerName));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as SingboxWarpMasqueOption;
  return Object.hash(runtimeType,_this.vhttp,_this.serverName,_this.useIpv6,_this.udpTimeout,_this.udpKeepalive,_this.udpInitialPacketSize,_this.reconnectDelay,_this.tlsInsecure,_this.tlsFragment,_this.tlsFragmentFallbackDelay,_this.tlsRecordFragment,_this.echEnabled,_this.echConfig,_this.echQueryServerName);
}

@override
String toString() {
  final _this = this as SingboxWarpMasqueOption;
  return 'SingboxWarpMasqueOption(vhttp: ${_this.vhttp}, serverName: ${_this.serverName}, useIpv6: ${_this.useIpv6}, udpTimeout: ${_this.udpTimeout}, udpKeepalive: ${_this.udpKeepalive}, udpInitialPacketSize: ${_this.udpInitialPacketSize}, reconnectDelay: ${_this.reconnectDelay}, tlsInsecure: ${_this.tlsInsecure}, tlsFragment: ${_this.tlsFragment}, tlsFragmentFallbackDelay: ${_this.tlsFragmentFallbackDelay}, tlsRecordFragment: ${_this.tlsRecordFragment}, echEnabled: ${_this.echEnabled}, echConfig: ${_this.echConfig}, echQueryServerName: ${_this.echQueryServerName})';
}


}

/// @nodoc
abstract mixin class $SingboxWarpMasqueOptionCopyWith<$Res>  {
  factory $SingboxWarpMasqueOptionCopyWith(SingboxWarpMasqueOption value, $Res Function(SingboxWarpMasqueOption) _then) = _$SingboxWarpMasqueOptionCopyWithImpl;
@useResult
$Res call({
 String vhttp, String serverName, bool useIpv6, int udpTimeout, int udpKeepalive, int udpInitialPacketSize, int reconnectDelay, bool tlsInsecure, bool tlsFragment, int tlsFragmentFallbackDelay, bool tlsRecordFragment, bool echEnabled, String echConfig, String echQueryServerName
});




}
/// @nodoc
class _$SingboxWarpMasqueOptionCopyWithImpl<$Res>
    implements $SingboxWarpMasqueOptionCopyWith<$Res> {
  _$SingboxWarpMasqueOptionCopyWithImpl(this._self, this._then);

  final SingboxWarpMasqueOption _self;
  final $Res Function(SingboxWarpMasqueOption) _then;

/// Create a copy of SingboxWarpMasqueOption
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? vhttp = null,Object? serverName = null,Object? useIpv6 = null,Object? udpTimeout = null,Object? udpKeepalive = null,Object? udpInitialPacketSize = null,Object? reconnectDelay = null,Object? tlsInsecure = null,Object? tlsFragment = null,Object? tlsFragmentFallbackDelay = null,Object? tlsRecordFragment = null,Object? echEnabled = null,Object? echConfig = null,Object? echQueryServerName = null,}) {
  return _then(SingboxWarpMasqueOption(
vhttp: null == vhttp ? _self.vhttp : vhttp // ignore: cast_nullable_to_non_nullable
as String,serverName: null == serverName ? _self.serverName : serverName // ignore: cast_nullable_to_non_nullable
as String,useIpv6: null == useIpv6 ? _self.useIpv6 : useIpv6 // ignore: cast_nullable_to_non_nullable
as bool,udpTimeout: null == udpTimeout ? _self.udpTimeout : udpTimeout // ignore: cast_nullable_to_non_nullable
as int,udpKeepalive: null == udpKeepalive ? _self.udpKeepalive : udpKeepalive // ignore: cast_nullable_to_non_nullable
as int,udpInitialPacketSize: null == udpInitialPacketSize ? _self.udpInitialPacketSize : udpInitialPacketSize // ignore: cast_nullable_to_non_nullable
as int,reconnectDelay: null == reconnectDelay ? _self.reconnectDelay : reconnectDelay // ignore: cast_nullable_to_non_nullable
as int,tlsInsecure: null == tlsInsecure ? _self.tlsInsecure : tlsInsecure // ignore: cast_nullable_to_non_nullable
as bool,tlsFragment: null == tlsFragment ? _self.tlsFragment : tlsFragment // ignore: cast_nullable_to_non_nullable
as bool,tlsFragmentFallbackDelay: null == tlsFragmentFallbackDelay ? _self.tlsFragmentFallbackDelay : tlsFragmentFallbackDelay // ignore: cast_nullable_to_non_nullable
as int,tlsRecordFragment: null == tlsRecordFragment ? _self.tlsRecordFragment : tlsRecordFragment // ignore: cast_nullable_to_non_nullable
as bool,echEnabled: null == echEnabled ? _self.echEnabled : echEnabled // ignore: cast_nullable_to_non_nullable
as bool,echConfig: null == echConfig ? _self.echConfig : echConfig // ignore: cast_nullable_to_non_nullable
as String,echQueryServerName: null == echQueryServerName ? _self.echQueryServerName : echQueryServerName // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}


/// Adds pattern-matching-related methods to [SingboxWarpMasqueOption].
extension SingboxWarpMasqueOptionPatterns on SingboxWarpMasqueOption {
/// A variant of `map` that fallback to returning `orElse`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _SingboxWarpMasqueOption value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _SingboxWarpMasqueOption() when $default != null:
return $default(_that);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// Callbacks receives the raw object, upcasted.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case final Subclass2 value:
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _SingboxWarpMasqueOption value)  $default,){
final _that = this;
switch (_that) {
case _SingboxWarpMasqueOption():
return $default(_that);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `map` that fallback to returning `null`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _SingboxWarpMasqueOption value)?  $default,){
final _that = this;
switch (_that) {
case _SingboxWarpMasqueOption() when $default != null:
return $default(_that);case _:
  return null;

}
}
/// A variant of `when` that fallback to an `orElse` callback.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String vhttp,  String serverName,  bool useIpv6,  int udpTimeout,  int udpKeepalive,  int udpInitialPacketSize,  int reconnectDelay,  bool tlsInsecure,  bool tlsFragment,  int tlsFragmentFallbackDelay,  bool tlsRecordFragment,  bool echEnabled,  String echConfig,  String echQueryServerName)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _SingboxWarpMasqueOption() when $default != null:
return $default(_that.vhttp,_that.serverName,_that.useIpv6,_that.udpTimeout,_that.udpKeepalive,_that.udpInitialPacketSize,_that.reconnectDelay,_that.tlsInsecure,_that.tlsFragment,_that.tlsFragmentFallbackDelay,_that.tlsRecordFragment,_that.echEnabled,_that.echConfig,_that.echQueryServerName);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// As opposed to `map`, this offers destructuring.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case Subclass2(:final field2):
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String vhttp,  String serverName,  bool useIpv6,  int udpTimeout,  int udpKeepalive,  int udpInitialPacketSize,  int reconnectDelay,  bool tlsInsecure,  bool tlsFragment,  int tlsFragmentFallbackDelay,  bool tlsRecordFragment,  bool echEnabled,  String echConfig,  String echQueryServerName)  $default,) {final _that = this;
switch (_that) {
case _SingboxWarpMasqueOption():
return $default(_that.vhttp,_that.serverName,_that.useIpv6,_that.udpTimeout,_that.udpKeepalive,_that.udpInitialPacketSize,_that.reconnectDelay,_that.tlsInsecure,_that.tlsFragment,_that.tlsFragmentFallbackDelay,_that.tlsRecordFragment,_that.echEnabled,_that.echConfig,_that.echQueryServerName);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `when` that fallback to returning `null`
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String vhttp,  String serverName,  bool useIpv6,  int udpTimeout,  int udpKeepalive,  int udpInitialPacketSize,  int reconnectDelay,  bool tlsInsecure,  bool tlsFragment,  int tlsFragmentFallbackDelay,  bool tlsRecordFragment,  bool echEnabled,  String echConfig,  String echQueryServerName)?  $default,) {final _that = this;
switch (_that) {
case _SingboxWarpMasqueOption() when $default != null:
return $default(_that.vhttp,_that.serverName,_that.useIpv6,_that.udpTimeout,_that.udpKeepalive,_that.udpInitialPacketSize,_that.reconnectDelay,_that.tlsInsecure,_that.tlsFragment,_that.tlsFragmentFallbackDelay,_that.tlsRecordFragment,_that.echEnabled,_that.echConfig,_that.echQueryServerName);case _:
  return null;

}
}

}

/// @nodoc

@JsonSerializable(fieldRename: FieldRename.kebab)
class _SingboxWarpMasqueOption extends SingboxWarpMasqueOption {
  const _SingboxWarpMasqueOption({this.vhttp = 'auto', this.serverName = '', this.useIpv6 = false, this.udpTimeout = 0, this.udpKeepalive = 0, this.udpInitialPacketSize = 0, this.reconnectDelay = 0, this.tlsInsecure = false, this.tlsFragment = false, this.tlsFragmentFallbackDelay = 0, this.tlsRecordFragment = false, this.echEnabled = false, this.echConfig = '', this.echQueryServerName = ''}): super._();
  factory _SingboxWarpMasqueOption.fromJson(Map<String, dynamic> json) => _$SingboxWarpMasqueOptionFromJson(json);

@override@JsonKey() final  String vhttp;
@override@JsonKey() final  String serverName;
@override@JsonKey() final  bool useIpv6;
@override@JsonKey() final  int udpTimeout;
@override@JsonKey() final  int udpKeepalive;
@override@JsonKey() final  int udpInitialPacketSize;
@override@JsonKey() final  int reconnectDelay;
@override@JsonKey() final  bool tlsInsecure;
@override@JsonKey() final  bool tlsFragment;
@override@JsonKey() final  int tlsFragmentFallbackDelay;
@override@JsonKey() final  bool tlsRecordFragment;
@override@JsonKey() final  bool echEnabled;
@override@JsonKey() final  String echConfig;
@override@JsonKey() final  String echQueryServerName;

/// Create a copy of SingboxWarpMasqueOption
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$SingboxWarpMasqueOptionCopyWith<_SingboxWarpMasqueOption> get copyWith => __$SingboxWarpMasqueOptionCopyWithImpl<_SingboxWarpMasqueOption>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$SingboxWarpMasqueOptionToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _SingboxWarpMasqueOption&&(identical(other.vhttp, vhttp) || other.vhttp == vhttp)&&(identical(other.serverName, serverName) || other.serverName == serverName)&&(identical(other.useIpv6, useIpv6) || other.useIpv6 == useIpv6)&&(identical(other.udpTimeout, udpTimeout) || other.udpTimeout == udpTimeout)&&(identical(other.udpKeepalive, udpKeepalive) || other.udpKeepalive == udpKeepalive)&&(identical(other.udpInitialPacketSize, udpInitialPacketSize) || other.udpInitialPacketSize == udpInitialPacketSize)&&(identical(other.reconnectDelay, reconnectDelay) || other.reconnectDelay == reconnectDelay)&&(identical(other.tlsInsecure, tlsInsecure) || other.tlsInsecure == tlsInsecure)&&(identical(other.tlsFragment, tlsFragment) || other.tlsFragment == tlsFragment)&&(identical(other.tlsFragmentFallbackDelay, tlsFragmentFallbackDelay) || other.tlsFragmentFallbackDelay == tlsFragmentFallbackDelay)&&(identical(other.tlsRecordFragment, tlsRecordFragment) || other.tlsRecordFragment == tlsRecordFragment)&&(identical(other.echEnabled, echEnabled) || other.echEnabled == echEnabled)&&(identical(other.echConfig, echConfig) || other.echConfig == echConfig)&&(identical(other.echQueryServerName, echQueryServerName) || other.echQueryServerName == echQueryServerName));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,vhttp,serverName,useIpv6,udpTimeout,udpKeepalive,udpInitialPacketSize,reconnectDelay,tlsInsecure,tlsFragment,tlsFragmentFallbackDelay,tlsRecordFragment,echEnabled,echConfig,echQueryServerName);
}

@override
String toString() {
    return 'SingboxWarpMasqueOption(vhttp: $vhttp, serverName: $serverName, useIpv6: $useIpv6, udpTimeout: $udpTimeout, udpKeepalive: $udpKeepalive, udpInitialPacketSize: $udpInitialPacketSize, reconnectDelay: $reconnectDelay, tlsInsecure: $tlsInsecure, tlsFragment: $tlsFragment, tlsFragmentFallbackDelay: $tlsFragmentFallbackDelay, tlsRecordFragment: $tlsRecordFragment, echEnabled: $echEnabled, echConfig: $echConfig, echQueryServerName: $echQueryServerName)';
}


}

/// @nodoc
abstract mixin class _$SingboxWarpMasqueOptionCopyWith<$Res> implements $SingboxWarpMasqueOptionCopyWith<$Res> {
  factory _$SingboxWarpMasqueOptionCopyWith(_SingboxWarpMasqueOption value, $Res Function(_SingboxWarpMasqueOption) _then) = __$SingboxWarpMasqueOptionCopyWithImpl;
@override @useResult
$Res call({
 String vhttp, String serverName, bool useIpv6, int udpTimeout, int udpKeepalive, int udpInitialPacketSize, int reconnectDelay, bool tlsInsecure, bool tlsFragment, int tlsFragmentFallbackDelay, bool tlsRecordFragment, bool echEnabled, String echConfig, String echQueryServerName
});




}
/// @nodoc
class __$SingboxWarpMasqueOptionCopyWithImpl<$Res>
    implements _$SingboxWarpMasqueOptionCopyWith<$Res> {
  __$SingboxWarpMasqueOptionCopyWithImpl(this._self, this._then);

  final _SingboxWarpMasqueOption _self;
  final $Res Function(_SingboxWarpMasqueOption) _then;

/// Create a copy of SingboxWarpMasqueOption
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? vhttp = null,Object? serverName = null,Object? useIpv6 = null,Object? udpTimeout = null,Object? udpKeepalive = null,Object? udpInitialPacketSize = null,Object? reconnectDelay = null,Object? tlsInsecure = null,Object? tlsFragment = null,Object? tlsFragmentFallbackDelay = null,Object? tlsRecordFragment = null,Object? echEnabled = null,Object? echConfig = null,Object? echQueryServerName = null,}) {
  return _then(_SingboxWarpMasqueOption(
vhttp: null == vhttp ? _self.vhttp : vhttp // ignore: cast_nullable_to_non_nullable
as String,serverName: null == serverName ? _self.serverName : serverName // ignore: cast_nullable_to_non_nullable
as String,useIpv6: null == useIpv6 ? _self.useIpv6 : useIpv6 // ignore: cast_nullable_to_non_nullable
as bool,udpTimeout: null == udpTimeout ? _self.udpTimeout : udpTimeout // ignore: cast_nullable_to_non_nullable
as int,udpKeepalive: null == udpKeepalive ? _self.udpKeepalive : udpKeepalive // ignore: cast_nullable_to_non_nullable
as int,udpInitialPacketSize: null == udpInitialPacketSize ? _self.udpInitialPacketSize : udpInitialPacketSize // ignore: cast_nullable_to_non_nullable
as int,reconnectDelay: null == reconnectDelay ? _self.reconnectDelay : reconnectDelay // ignore: cast_nullable_to_non_nullable
as int,tlsInsecure: null == tlsInsecure ? _self.tlsInsecure : tlsInsecure // ignore: cast_nullable_to_non_nullable
as bool,tlsFragment: null == tlsFragment ? _self.tlsFragment : tlsFragment // ignore: cast_nullable_to_non_nullable
as bool,tlsFragmentFallbackDelay: null == tlsFragmentFallbackDelay ? _self.tlsFragmentFallbackDelay : tlsFragmentFallbackDelay // ignore: cast_nullable_to_non_nullable
as int,tlsRecordFragment: null == tlsRecordFragment ? _self.tlsRecordFragment : tlsRecordFragment // ignore: cast_nullable_to_non_nullable
as bool,echEnabled: null == echEnabled ? _self.echEnabled : echEnabled // ignore: cast_nullable_to_non_nullable
as bool,echConfig: null == echConfig ? _self.echConfig : echConfig // ignore: cast_nullable_to_non_nullable
as String,echQueryServerName: null == echQueryServerName ? _self.echQueryServerName : echQueryServerName // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}


/// @nodoc
mixin _$SingboxWarpAwgOption {

 int get jc; int get jmin; int get jmax; int get s1; int get s2; int get s3; int get s4; String get h1; String get h2; String get h3; String get h4; String get i1; String get i2; String get i3; String get i4; String get i5;
/// Create a copy of SingboxWarpAwgOption
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$SingboxWarpAwgOptionCopyWith<SingboxWarpAwgOption> get copyWith => _$SingboxWarpAwgOptionCopyWithImpl<SingboxWarpAwgOption>(this as SingboxWarpAwgOption, _$identity);

  /// Serializes this SingboxWarpAwgOption to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as SingboxWarpAwgOption;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is SingboxWarpAwgOption&&(identical(other.jc, _this.jc) || other.jc == _this.jc)&&(identical(other.jmin, _this.jmin) || other.jmin == _this.jmin)&&(identical(other.jmax, _this.jmax) || other.jmax == _this.jmax)&&(identical(other.s1, _this.s1) || other.s1 == _this.s1)&&(identical(other.s2, _this.s2) || other.s2 == _this.s2)&&(identical(other.s3, _this.s3) || other.s3 == _this.s3)&&(identical(other.s4, _this.s4) || other.s4 == _this.s4)&&(identical(other.h1, _this.h1) || other.h1 == _this.h1)&&(identical(other.h2, _this.h2) || other.h2 == _this.h2)&&(identical(other.h3, _this.h3) || other.h3 == _this.h3)&&(identical(other.h4, _this.h4) || other.h4 == _this.h4)&&(identical(other.i1, _this.i1) || other.i1 == _this.i1)&&(identical(other.i2, _this.i2) || other.i2 == _this.i2)&&(identical(other.i3, _this.i3) || other.i3 == _this.i3)&&(identical(other.i4, _this.i4) || other.i4 == _this.i4)&&(identical(other.i5, _this.i5) || other.i5 == _this.i5));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as SingboxWarpAwgOption;
  return Object.hash(runtimeType,_this.jc,_this.jmin,_this.jmax,_this.s1,_this.s2,_this.s3,_this.s4,_this.h1,_this.h2,_this.h3,_this.h4,_this.i1,_this.i2,_this.i3,_this.i4,_this.i5);
}

@override
String toString() {
  final _this = this as SingboxWarpAwgOption;
  return 'SingboxWarpAwgOption(jc: ${_this.jc}, jmin: ${_this.jmin}, jmax: ${_this.jmax}, s1: ${_this.s1}, s2: ${_this.s2}, s3: ${_this.s3}, s4: ${_this.s4}, h1: ${_this.h1}, h2: ${_this.h2}, h3: ${_this.h3}, h4: ${_this.h4}, i1: ${_this.i1}, i2: ${_this.i2}, i3: ${_this.i3}, i4: ${_this.i4}, i5: ${_this.i5})';
}


}

/// @nodoc
abstract mixin class $SingboxWarpAwgOptionCopyWith<$Res>  {
  factory $SingboxWarpAwgOptionCopyWith(SingboxWarpAwgOption value, $Res Function(SingboxWarpAwgOption) _then) = _$SingboxWarpAwgOptionCopyWithImpl;
@useResult
$Res call({
 int jc, int jmin, int jmax, int s1, int s2, int s3, int s4, String h1, String h2, String h3, String h4, String i1, String i2, String i3, String i4, String i5
});




}
/// @nodoc
class _$SingboxWarpAwgOptionCopyWithImpl<$Res>
    implements $SingboxWarpAwgOptionCopyWith<$Res> {
  _$SingboxWarpAwgOptionCopyWithImpl(this._self, this._then);

  final SingboxWarpAwgOption _self;
  final $Res Function(SingboxWarpAwgOption) _then;

/// Create a copy of SingboxWarpAwgOption
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? jc = null,Object? jmin = null,Object? jmax = null,Object? s1 = null,Object? s2 = null,Object? s3 = null,Object? s4 = null,Object? h1 = null,Object? h2 = null,Object? h3 = null,Object? h4 = null,Object? i1 = null,Object? i2 = null,Object? i3 = null,Object? i4 = null,Object? i5 = null,}) {
  return _then(SingboxWarpAwgOption(
jc: null == jc ? _self.jc : jc // ignore: cast_nullable_to_non_nullable
as int,jmin: null == jmin ? _self.jmin : jmin // ignore: cast_nullable_to_non_nullable
as int,jmax: null == jmax ? _self.jmax : jmax // ignore: cast_nullable_to_non_nullable
as int,s1: null == s1 ? _self.s1 : s1 // ignore: cast_nullable_to_non_nullable
as int,s2: null == s2 ? _self.s2 : s2 // ignore: cast_nullable_to_non_nullable
as int,s3: null == s3 ? _self.s3 : s3 // ignore: cast_nullable_to_non_nullable
as int,s4: null == s4 ? _self.s4 : s4 // ignore: cast_nullable_to_non_nullable
as int,h1: null == h1 ? _self.h1 : h1 // ignore: cast_nullable_to_non_nullable
as String,h2: null == h2 ? _self.h2 : h2 // ignore: cast_nullable_to_non_nullable
as String,h3: null == h3 ? _self.h3 : h3 // ignore: cast_nullable_to_non_nullable
as String,h4: null == h4 ? _self.h4 : h4 // ignore: cast_nullable_to_non_nullable
as String,i1: null == i1 ? _self.i1 : i1 // ignore: cast_nullable_to_non_nullable
as String,i2: null == i2 ? _self.i2 : i2 // ignore: cast_nullable_to_non_nullable
as String,i3: null == i3 ? _self.i3 : i3 // ignore: cast_nullable_to_non_nullable
as String,i4: null == i4 ? _self.i4 : i4 // ignore: cast_nullable_to_non_nullable
as String,i5: null == i5 ? _self.i5 : i5 // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}


/// Adds pattern-matching-related methods to [SingboxWarpAwgOption].
extension SingboxWarpAwgOptionPatterns on SingboxWarpAwgOption {
/// A variant of `map` that fallback to returning `orElse`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _SingboxWarpAwgOption value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _SingboxWarpAwgOption() when $default != null:
return $default(_that);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// Callbacks receives the raw object, upcasted.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case final Subclass2 value:
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _SingboxWarpAwgOption value)  $default,){
final _that = this;
switch (_that) {
case _SingboxWarpAwgOption():
return $default(_that);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `map` that fallback to returning `null`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _SingboxWarpAwgOption value)?  $default,){
final _that = this;
switch (_that) {
case _SingboxWarpAwgOption() when $default != null:
return $default(_that);case _:
  return null;

}
}
/// A variant of `when` that fallback to an `orElse` callback.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int jc,  int jmin,  int jmax,  int s1,  int s2,  int s3,  int s4,  String h1,  String h2,  String h3,  String h4,  String i1,  String i2,  String i3,  String i4,  String i5)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _SingboxWarpAwgOption() when $default != null:
return $default(_that.jc,_that.jmin,_that.jmax,_that.s1,_that.s2,_that.s3,_that.s4,_that.h1,_that.h2,_that.h3,_that.h4,_that.i1,_that.i2,_that.i3,_that.i4,_that.i5);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// As opposed to `map`, this offers destructuring.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case Subclass2(:final field2):
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int jc,  int jmin,  int jmax,  int s1,  int s2,  int s3,  int s4,  String h1,  String h2,  String h3,  String h4,  String i1,  String i2,  String i3,  String i4,  String i5)  $default,) {final _that = this;
switch (_that) {
case _SingboxWarpAwgOption():
return $default(_that.jc,_that.jmin,_that.jmax,_that.s1,_that.s2,_that.s3,_that.s4,_that.h1,_that.h2,_that.h3,_that.h4,_that.i1,_that.i2,_that.i3,_that.i4,_that.i5);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `when` that fallback to returning `null`
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int jc,  int jmin,  int jmax,  int s1,  int s2,  int s3,  int s4,  String h1,  String h2,  String h3,  String h4,  String i1,  String i2,  String i3,  String i4,  String i5)?  $default,) {final _that = this;
switch (_that) {
case _SingboxWarpAwgOption() when $default != null:
return $default(_that.jc,_that.jmin,_that.jmax,_that.s1,_that.s2,_that.s3,_that.s4,_that.h1,_that.h2,_that.h3,_that.h4,_that.i1,_that.i2,_that.i3,_that.i4,_that.i5);case _:
  return null;

}
}

}

/// @nodoc

@JsonSerializable(fieldRename: FieldRename.kebab)
class _SingboxWarpAwgOption extends SingboxWarpAwgOption {
  const _SingboxWarpAwgOption({this.jc = 0, this.jmin = 0, this.jmax = 0, this.s1 = 0, this.s2 = 0, this.s3 = 0, this.s4 = 0, this.h1 = '', this.h2 = '', this.h3 = '', this.h4 = '', this.i1 = '', this.i2 = '', this.i3 = '', this.i4 = '', this.i5 = ''}): super._();
  factory _SingboxWarpAwgOption.fromJson(Map<String, dynamic> json) => _$SingboxWarpAwgOptionFromJson(json);

@override@JsonKey() final  int jc;
@override@JsonKey() final  int jmin;
@override@JsonKey() final  int jmax;
@override@JsonKey() final  int s1;
@override@JsonKey() final  int s2;
@override@JsonKey() final  int s3;
@override@JsonKey() final  int s4;
@override@JsonKey() final  String h1;
@override@JsonKey() final  String h2;
@override@JsonKey() final  String h3;
@override@JsonKey() final  String h4;
@override@JsonKey() final  String i1;
@override@JsonKey() final  String i2;
@override@JsonKey() final  String i3;
@override@JsonKey() final  String i4;
@override@JsonKey() final  String i5;

/// Create a copy of SingboxWarpAwgOption
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$SingboxWarpAwgOptionCopyWith<_SingboxWarpAwgOption> get copyWith => __$SingboxWarpAwgOptionCopyWithImpl<_SingboxWarpAwgOption>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$SingboxWarpAwgOptionToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _SingboxWarpAwgOption&&(identical(other.jc, jc) || other.jc == jc)&&(identical(other.jmin, jmin) || other.jmin == jmin)&&(identical(other.jmax, jmax) || other.jmax == jmax)&&(identical(other.s1, s1) || other.s1 == s1)&&(identical(other.s2, s2) || other.s2 == s2)&&(identical(other.s3, s3) || other.s3 == s3)&&(identical(other.s4, s4) || other.s4 == s4)&&(identical(other.h1, h1) || other.h1 == h1)&&(identical(other.h2, h2) || other.h2 == h2)&&(identical(other.h3, h3) || other.h3 == h3)&&(identical(other.h4, h4) || other.h4 == h4)&&(identical(other.i1, i1) || other.i1 == i1)&&(identical(other.i2, i2) || other.i2 == i2)&&(identical(other.i3, i3) || other.i3 == i3)&&(identical(other.i4, i4) || other.i4 == i4)&&(identical(other.i5, i5) || other.i5 == i5));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,jc,jmin,jmax,s1,s2,s3,s4,h1,h2,h3,h4,i1,i2,i3,i4,i5);
}

@override
String toString() {
    return 'SingboxWarpAwgOption(jc: $jc, jmin: $jmin, jmax: $jmax, s1: $s1, s2: $s2, s3: $s3, s4: $s4, h1: $h1, h2: $h2, h3: $h3, h4: $h4, i1: $i1, i2: $i2, i3: $i3, i4: $i4, i5: $i5)';
}


}

/// @nodoc
abstract mixin class _$SingboxWarpAwgOptionCopyWith<$Res> implements $SingboxWarpAwgOptionCopyWith<$Res> {
  factory _$SingboxWarpAwgOptionCopyWith(_SingboxWarpAwgOption value, $Res Function(_SingboxWarpAwgOption) _then) = __$SingboxWarpAwgOptionCopyWithImpl;
@override @useResult
$Res call({
 int jc, int jmin, int jmax, int s1, int s2, int s3, int s4, String h1, String h2, String h3, String h4, String i1, String i2, String i3, String i4, String i5
});




}
/// @nodoc
class __$SingboxWarpAwgOptionCopyWithImpl<$Res>
    implements _$SingboxWarpAwgOptionCopyWith<$Res> {
  __$SingboxWarpAwgOptionCopyWithImpl(this._self, this._then);

  final _SingboxWarpAwgOption _self;
  final $Res Function(_SingboxWarpAwgOption) _then;

/// Create a copy of SingboxWarpAwgOption
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? jc = null,Object? jmin = null,Object? jmax = null,Object? s1 = null,Object? s2 = null,Object? s3 = null,Object? s4 = null,Object? h1 = null,Object? h2 = null,Object? h3 = null,Object? h4 = null,Object? i1 = null,Object? i2 = null,Object? i3 = null,Object? i4 = null,Object? i5 = null,}) {
  return _then(_SingboxWarpAwgOption(
jc: null == jc ? _self.jc : jc // ignore: cast_nullable_to_non_nullable
as int,jmin: null == jmin ? _self.jmin : jmin // ignore: cast_nullable_to_non_nullable
as int,jmax: null == jmax ? _self.jmax : jmax // ignore: cast_nullable_to_non_nullable
as int,s1: null == s1 ? _self.s1 : s1 // ignore: cast_nullable_to_non_nullable
as int,s2: null == s2 ? _self.s2 : s2 // ignore: cast_nullable_to_non_nullable
as int,s3: null == s3 ? _self.s3 : s3 // ignore: cast_nullable_to_non_nullable
as int,s4: null == s4 ? _self.s4 : s4 // ignore: cast_nullable_to_non_nullable
as int,h1: null == h1 ? _self.h1 : h1 // ignore: cast_nullable_to_non_nullable
as String,h2: null == h2 ? _self.h2 : h2 // ignore: cast_nullable_to_non_nullable
as String,h3: null == h3 ? _self.h3 : h3 // ignore: cast_nullable_to_non_nullable
as String,h4: null == h4 ? _self.h4 : h4 // ignore: cast_nullable_to_non_nullable
as String,i1: null == i1 ? _self.i1 : i1 // ignore: cast_nullable_to_non_nullable
as String,i2: null == i2 ? _self.i2 : i2 // ignore: cast_nullable_to_non_nullable
as String,i3: null == i3 ? _self.i3 : i3 // ignore: cast_nullable_to_non_nullable
as String,i4: null == i4 ? _self.i4 : i4 // ignore: cast_nullable_to_non_nullable
as String,i5: null == i5 ? _self.i5 : i5 // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}


/// @nodoc
mixin _$SingboxExtraSecurityWarpOption {

 String get licenseKey; WarpEndpointSource get endpoint; String get cleanIp; int get cleanPort; int get mtu; SingboxWarpMasqueOption? get masque; SingboxWarpAwgOption? get awg;
/// Create a copy of SingboxExtraSecurityWarpOption
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$SingboxExtraSecurityWarpOptionCopyWith<SingboxExtraSecurityWarpOption> get copyWith => _$SingboxExtraSecurityWarpOptionCopyWithImpl<SingboxExtraSecurityWarpOption>(this as SingboxExtraSecurityWarpOption, _$identity);

  /// Serializes this SingboxExtraSecurityWarpOption to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as SingboxExtraSecurityWarpOption;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is SingboxExtraSecurityWarpOption&&(identical(other.licenseKey, _this.licenseKey) || other.licenseKey == _this.licenseKey)&&(identical(other.endpoint, _this.endpoint) || other.endpoint == _this.endpoint)&&(identical(other.cleanIp, _this.cleanIp) || other.cleanIp == _this.cleanIp)&&(identical(other.cleanPort, _this.cleanPort) || other.cleanPort == _this.cleanPort)&&(identical(other.mtu, _this.mtu) || other.mtu == _this.mtu)&&(identical(other.masque, _this.masque) || other.masque == _this.masque)&&(identical(other.awg, _this.awg) || other.awg == _this.awg));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as SingboxExtraSecurityWarpOption;
  return Object.hash(runtimeType,_this.licenseKey,_this.endpoint,_this.cleanIp,_this.cleanPort,_this.mtu,_this.masque,_this.awg);
}

@override
String toString() {
  final _this = this as SingboxExtraSecurityWarpOption;
  return 'SingboxExtraSecurityWarpOption(licenseKey: ${_this.licenseKey}, endpoint: ${_this.endpoint}, cleanIp: ${_this.cleanIp}, cleanPort: ${_this.cleanPort}, mtu: ${_this.mtu}, masque: ${_this.masque}, awg: ${_this.awg})';
}


}

/// @nodoc
abstract mixin class $SingboxExtraSecurityWarpOptionCopyWith<$Res>  {
  factory $SingboxExtraSecurityWarpOptionCopyWith(SingboxExtraSecurityWarpOption value, $Res Function(SingboxExtraSecurityWarpOption) _then) = _$SingboxExtraSecurityWarpOptionCopyWithImpl;
@useResult
$Res call({
 String licenseKey, WarpEndpointSource endpoint, String cleanIp, int cleanPort, int mtu, SingboxWarpMasqueOption? masque, SingboxWarpAwgOption? awg
});


$SingboxWarpMasqueOptionCopyWith<$Res>? get masque;$SingboxWarpAwgOptionCopyWith<$Res>? get awg;

}
/// @nodoc
class _$SingboxExtraSecurityWarpOptionCopyWithImpl<$Res>
    implements $SingboxExtraSecurityWarpOptionCopyWith<$Res> {
  _$SingboxExtraSecurityWarpOptionCopyWithImpl(this._self, this._then);

  final SingboxExtraSecurityWarpOption _self;
  final $Res Function(SingboxExtraSecurityWarpOption) _then;

/// Create a copy of SingboxExtraSecurityWarpOption
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? licenseKey = null,Object? endpoint = null,Object? cleanIp = null,Object? cleanPort = null,Object? mtu = null,Object? masque = freezed,Object? awg = freezed,}) {
  return _then(SingboxExtraSecurityWarpOption(
licenseKey: null == licenseKey ? _self.licenseKey : licenseKey // ignore: cast_nullable_to_non_nullable
as String,endpoint: null == endpoint ? _self.endpoint : endpoint // ignore: cast_nullable_to_non_nullable
as WarpEndpointSource,cleanIp: null == cleanIp ? _self.cleanIp : cleanIp // ignore: cast_nullable_to_non_nullable
as String,cleanPort: null == cleanPort ? _self.cleanPort : cleanPort // ignore: cast_nullable_to_non_nullable
as int,mtu: null == mtu ? _self.mtu : mtu // ignore: cast_nullable_to_non_nullable
as int,masque: freezed == masque ? _self.masque : masque // ignore: cast_nullable_to_non_nullable
as SingboxWarpMasqueOption?,awg: freezed == awg ? _self.awg : awg // ignore: cast_nullable_to_non_nullable
as SingboxWarpAwgOption?,
  ));
}
/// Create a copy of SingboxExtraSecurityWarpOption
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$SingboxWarpMasqueOptionCopyWith<$Res>? get masque {
    if (_self.masque == null) {
    return null;
  }

  return $SingboxWarpMasqueOptionCopyWith<$Res>(_self.masque!, (value) {
    return _then(_self.copyWith(masque: value));
  });
}/// Create a copy of SingboxExtraSecurityWarpOption
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$SingboxWarpAwgOptionCopyWith<$Res>? get awg {
    if (_self.awg == null) {
    return null;
  }

  return $SingboxWarpAwgOptionCopyWith<$Res>(_self.awg!, (value) {
    return _then(_self.copyWith(awg: value));
  });
}
}


/// Adds pattern-matching-related methods to [SingboxExtraSecurityWarpOption].
extension SingboxExtraSecurityWarpOptionPatterns on SingboxExtraSecurityWarpOption {
/// A variant of `map` that fallback to returning `orElse`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _SingboxExtraSecurityWarpOption value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _SingboxExtraSecurityWarpOption() when $default != null:
return $default(_that);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// Callbacks receives the raw object, upcasted.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case final Subclass2 value:
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _SingboxExtraSecurityWarpOption value)  $default,){
final _that = this;
switch (_that) {
case _SingboxExtraSecurityWarpOption():
return $default(_that);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `map` that fallback to returning `null`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _SingboxExtraSecurityWarpOption value)?  $default,){
final _that = this;
switch (_that) {
case _SingboxExtraSecurityWarpOption() when $default != null:
return $default(_that);case _:
  return null;

}
}
/// A variant of `when` that fallback to an `orElse` callback.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String licenseKey,  WarpEndpointSource endpoint,  String cleanIp,  int cleanPort,  int mtu,  SingboxWarpMasqueOption? masque,  SingboxWarpAwgOption? awg)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _SingboxExtraSecurityWarpOption() when $default != null:
return $default(_that.licenseKey,_that.endpoint,_that.cleanIp,_that.cleanPort,_that.mtu,_that.masque,_that.awg);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// As opposed to `map`, this offers destructuring.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case Subclass2(:final field2):
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String licenseKey,  WarpEndpointSource endpoint,  String cleanIp,  int cleanPort,  int mtu,  SingboxWarpMasqueOption? masque,  SingboxWarpAwgOption? awg)  $default,) {final _that = this;
switch (_that) {
case _SingboxExtraSecurityWarpOption():
return $default(_that.licenseKey,_that.endpoint,_that.cleanIp,_that.cleanPort,_that.mtu,_that.masque,_that.awg);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `when` that fallback to returning `null`
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String licenseKey,  WarpEndpointSource endpoint,  String cleanIp,  int cleanPort,  int mtu,  SingboxWarpMasqueOption? masque,  SingboxWarpAwgOption? awg)?  $default,) {final _that = this;
switch (_that) {
case _SingboxExtraSecurityWarpOption() when $default != null:
return $default(_that.licenseKey,_that.endpoint,_that.cleanIp,_that.cleanPort,_that.mtu,_that.masque,_that.awg);case _:
  return null;

}
}

}

/// @nodoc

@JsonSerializable(fieldRename: FieldRename.kebab)
class _SingboxExtraSecurityWarpOption implements SingboxExtraSecurityWarpOption {
  const _SingboxExtraSecurityWarpOption({required this.licenseKey, this.endpoint = WarpEndpointSource.profile, this.cleanIp = '', this.cleanPort = 0, this.mtu = 0, this.masque, this.awg});
  factory _SingboxExtraSecurityWarpOption.fromJson(Map<String, dynamic> json) => _$SingboxExtraSecurityWarpOptionFromJson(json);

@override final  String licenseKey;
@override@JsonKey() final  WarpEndpointSource endpoint;
@override@JsonKey() final  String cleanIp;
@override@JsonKey() final  int cleanPort;
@override@JsonKey() final  int mtu;
@override final  SingboxWarpMasqueOption? masque;
@override final  SingboxWarpAwgOption? awg;

/// Create a copy of SingboxExtraSecurityWarpOption
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$SingboxExtraSecurityWarpOptionCopyWith<_SingboxExtraSecurityWarpOption> get copyWith => __$SingboxExtraSecurityWarpOptionCopyWithImpl<_SingboxExtraSecurityWarpOption>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$SingboxExtraSecurityWarpOptionToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _SingboxExtraSecurityWarpOption&&(identical(other.licenseKey, licenseKey) || other.licenseKey == licenseKey)&&(identical(other.endpoint, endpoint) || other.endpoint == endpoint)&&(identical(other.cleanIp, cleanIp) || other.cleanIp == cleanIp)&&(identical(other.cleanPort, cleanPort) || other.cleanPort == cleanPort)&&(identical(other.mtu, mtu) || other.mtu == mtu)&&(identical(other.masque, masque) || other.masque == masque)&&(identical(other.awg, awg) || other.awg == awg));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,licenseKey,endpoint,cleanIp,cleanPort,mtu,masque,awg);
}

@override
String toString() {
    return 'SingboxExtraSecurityWarpOption(licenseKey: $licenseKey, endpoint: $endpoint, cleanIp: $cleanIp, cleanPort: $cleanPort, mtu: $mtu, masque: $masque, awg: $awg)';
}


}

/// @nodoc
abstract mixin class _$SingboxExtraSecurityWarpOptionCopyWith<$Res> implements $SingboxExtraSecurityWarpOptionCopyWith<$Res> {
  factory _$SingboxExtraSecurityWarpOptionCopyWith(_SingboxExtraSecurityWarpOption value, $Res Function(_SingboxExtraSecurityWarpOption) _then) = __$SingboxExtraSecurityWarpOptionCopyWithImpl;
@override @useResult
$Res call({
 String licenseKey, WarpEndpointSource endpoint, String cleanIp, int cleanPort, int mtu, SingboxWarpMasqueOption? masque, SingboxWarpAwgOption? awg
});


@override $SingboxWarpMasqueOptionCopyWith<$Res>? get masque;@override $SingboxWarpAwgOptionCopyWith<$Res>? get awg;

}
/// @nodoc
class __$SingboxExtraSecurityWarpOptionCopyWithImpl<$Res>
    implements _$SingboxExtraSecurityWarpOptionCopyWith<$Res> {
  __$SingboxExtraSecurityWarpOptionCopyWithImpl(this._self, this._then);

  final _SingboxExtraSecurityWarpOption _self;
  final $Res Function(_SingboxExtraSecurityWarpOption) _then;

/// Create a copy of SingboxExtraSecurityWarpOption
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? licenseKey = null,Object? endpoint = null,Object? cleanIp = null,Object? cleanPort = null,Object? mtu = null,Object? masque = freezed,Object? awg = freezed,}) {
  return _then(_SingboxExtraSecurityWarpOption(
licenseKey: null == licenseKey ? _self.licenseKey : licenseKey // ignore: cast_nullable_to_non_nullable
as String,endpoint: null == endpoint ? _self.endpoint : endpoint // ignore: cast_nullable_to_non_nullable
as WarpEndpointSource,cleanIp: null == cleanIp ? _self.cleanIp : cleanIp // ignore: cast_nullable_to_non_nullable
as String,cleanPort: null == cleanPort ? _self.cleanPort : cleanPort // ignore: cast_nullable_to_non_nullable
as int,mtu: null == mtu ? _self.mtu : mtu // ignore: cast_nullable_to_non_nullable
as int,masque: freezed == masque ? _self.masque : masque // ignore: cast_nullable_to_non_nullable
as SingboxWarpMasqueOption?,awg: freezed == awg ? _self.awg : awg // ignore: cast_nullable_to_non_nullable
as SingboxWarpAwgOption?,
  ));
}

/// Create a copy of SingboxExtraSecurityWarpOption
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$SingboxWarpMasqueOptionCopyWith<$Res>? get masque {
    if (_self.masque == null) {
    return null;
  }

  return $SingboxWarpMasqueOptionCopyWith<$Res>(_self.masque!, (value) {
    return _then(_self.copyWith(masque: value));
  });
}/// Create a copy of SingboxExtraSecurityWarpOption
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$SingboxWarpAwgOptionCopyWith<$Res>? get awg {
    if (_self.awg == null) {
    return null;
  }

  return $SingboxWarpAwgOptionCopyWith<$Res>(_self.awg!, (value) {
    return _then(_self.copyWith(awg: value));
  });
}
}


/// @nodoc
mixin _$SingboxUnblockerWarpOption {

 String get licenseKey; WarpEndpointSource get endpoint; String get cleanIp; int get cleanPort; int get mtu; SingboxWarpScannerOption? get scanner; SingboxWarpMasqueOption? get masque; SingboxWarpAwgOption? get awg;@OptionalRangeJsonConverter() OptionalRange get noise;@OptionalRangeJsonConverter() OptionalRange get noiseSize;@OptionalRangeJsonConverter() OptionalRange get noiseDelay; String get noiseMode;
/// Create a copy of SingboxUnblockerWarpOption
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$SingboxUnblockerWarpOptionCopyWith<SingboxUnblockerWarpOption> get copyWith => _$SingboxUnblockerWarpOptionCopyWithImpl<SingboxUnblockerWarpOption>(this as SingboxUnblockerWarpOption, _$identity);

  /// Serializes this SingboxUnblockerWarpOption to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as SingboxUnblockerWarpOption;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is SingboxUnblockerWarpOption&&(identical(other.licenseKey, _this.licenseKey) || other.licenseKey == _this.licenseKey)&&(identical(other.endpoint, _this.endpoint) || other.endpoint == _this.endpoint)&&(identical(other.cleanIp, _this.cleanIp) || other.cleanIp == _this.cleanIp)&&(identical(other.cleanPort, _this.cleanPort) || other.cleanPort == _this.cleanPort)&&(identical(other.mtu, _this.mtu) || other.mtu == _this.mtu)&&(identical(other.scanner, _this.scanner) || other.scanner == _this.scanner)&&(identical(other.masque, _this.masque) || other.masque == _this.masque)&&(identical(other.awg, _this.awg) || other.awg == _this.awg)&&(identical(other.noise, _this.noise) || other.noise == _this.noise)&&(identical(other.noiseSize, _this.noiseSize) || other.noiseSize == _this.noiseSize)&&(identical(other.noiseDelay, _this.noiseDelay) || other.noiseDelay == _this.noiseDelay)&&(identical(other.noiseMode, _this.noiseMode) || other.noiseMode == _this.noiseMode));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as SingboxUnblockerWarpOption;
  return Object.hash(runtimeType,_this.licenseKey,_this.endpoint,_this.cleanIp,_this.cleanPort,_this.mtu,_this.scanner,_this.masque,_this.awg,_this.noise,_this.noiseSize,_this.noiseDelay,_this.noiseMode);
}

@override
String toString() {
  final _this = this as SingboxUnblockerWarpOption;
  return 'SingboxUnblockerWarpOption(licenseKey: ${_this.licenseKey}, endpoint: ${_this.endpoint}, cleanIp: ${_this.cleanIp}, cleanPort: ${_this.cleanPort}, mtu: ${_this.mtu}, scanner: ${_this.scanner}, masque: ${_this.masque}, awg: ${_this.awg}, noise: ${_this.noise}, noiseSize: ${_this.noiseSize}, noiseDelay: ${_this.noiseDelay}, noiseMode: ${_this.noiseMode})';
}


}

/// @nodoc
abstract mixin class $SingboxUnblockerWarpOptionCopyWith<$Res>  {
  factory $SingboxUnblockerWarpOptionCopyWith(SingboxUnblockerWarpOption value, $Res Function(SingboxUnblockerWarpOption) _then) = _$SingboxUnblockerWarpOptionCopyWithImpl;
@useResult
$Res call({
 String licenseKey, WarpEndpointSource endpoint, String cleanIp, int cleanPort, int mtu, SingboxWarpScannerOption? scanner, SingboxWarpMasqueOption? masque, SingboxWarpAwgOption? awg,@OptionalRangeJsonConverter() OptionalRange noise,@OptionalRangeJsonConverter() OptionalRange noiseSize,@OptionalRangeJsonConverter() OptionalRange noiseDelay, String noiseMode
});


$SingboxWarpScannerOptionCopyWith<$Res>? get scanner;$SingboxWarpMasqueOptionCopyWith<$Res>? get masque;$SingboxWarpAwgOptionCopyWith<$Res>? get awg;

}
/// @nodoc
class _$SingboxUnblockerWarpOptionCopyWithImpl<$Res>
    implements $SingboxUnblockerWarpOptionCopyWith<$Res> {
  _$SingboxUnblockerWarpOptionCopyWithImpl(this._self, this._then);

  final SingboxUnblockerWarpOption _self;
  final $Res Function(SingboxUnblockerWarpOption) _then;

/// Create a copy of SingboxUnblockerWarpOption
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? licenseKey = null,Object? endpoint = null,Object? cleanIp = null,Object? cleanPort = null,Object? mtu = null,Object? scanner = freezed,Object? masque = freezed,Object? awg = freezed,Object? noise = null,Object? noiseSize = null,Object? noiseDelay = null,Object? noiseMode = null,}) {
  return _then(SingboxUnblockerWarpOption(
licenseKey: null == licenseKey ? _self.licenseKey : licenseKey // ignore: cast_nullable_to_non_nullable
as String,endpoint: null == endpoint ? _self.endpoint : endpoint // ignore: cast_nullable_to_non_nullable
as WarpEndpointSource,cleanIp: null == cleanIp ? _self.cleanIp : cleanIp // ignore: cast_nullable_to_non_nullable
as String,cleanPort: null == cleanPort ? _self.cleanPort : cleanPort // ignore: cast_nullable_to_non_nullable
as int,mtu: null == mtu ? _self.mtu : mtu // ignore: cast_nullable_to_non_nullable
as int,scanner: freezed == scanner ? _self.scanner : scanner // ignore: cast_nullable_to_non_nullable
as SingboxWarpScannerOption?,masque: freezed == masque ? _self.masque : masque // ignore: cast_nullable_to_non_nullable
as SingboxWarpMasqueOption?,awg: freezed == awg ? _self.awg : awg // ignore: cast_nullable_to_non_nullable
as SingboxWarpAwgOption?,noise: null == noise ? _self.noise : noise // ignore: cast_nullable_to_non_nullable
as OptionalRange,noiseSize: null == noiseSize ? _self.noiseSize : noiseSize // ignore: cast_nullable_to_non_nullable
as OptionalRange,noiseDelay: null == noiseDelay ? _self.noiseDelay : noiseDelay // ignore: cast_nullable_to_non_nullable
as OptionalRange,noiseMode: null == noiseMode ? _self.noiseMode : noiseMode // ignore: cast_nullable_to_non_nullable
as String,
  ));
}
/// Create a copy of SingboxUnblockerWarpOption
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$SingboxWarpScannerOptionCopyWith<$Res>? get scanner {
    if (_self.scanner == null) {
    return null;
  }

  return $SingboxWarpScannerOptionCopyWith<$Res>(_self.scanner!, (value) {
    return _then(_self.copyWith(scanner: value));
  });
}/// Create a copy of SingboxUnblockerWarpOption
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$SingboxWarpMasqueOptionCopyWith<$Res>? get masque {
    if (_self.masque == null) {
    return null;
  }

  return $SingboxWarpMasqueOptionCopyWith<$Res>(_self.masque!, (value) {
    return _then(_self.copyWith(masque: value));
  });
}/// Create a copy of SingboxUnblockerWarpOption
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$SingboxWarpAwgOptionCopyWith<$Res>? get awg {
    if (_self.awg == null) {
    return null;
  }

  return $SingboxWarpAwgOptionCopyWith<$Res>(_self.awg!, (value) {
    return _then(_self.copyWith(awg: value));
  });
}
}


/// Adds pattern-matching-related methods to [SingboxUnblockerWarpOption].
extension SingboxUnblockerWarpOptionPatterns on SingboxUnblockerWarpOption {
/// A variant of `map` that fallback to returning `orElse`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _SingboxUnblockerWarpOption value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _SingboxUnblockerWarpOption() when $default != null:
return $default(_that);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// Callbacks receives the raw object, upcasted.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case final Subclass2 value:
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _SingboxUnblockerWarpOption value)  $default,){
final _that = this;
switch (_that) {
case _SingboxUnblockerWarpOption():
return $default(_that);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `map` that fallback to returning `null`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _SingboxUnblockerWarpOption value)?  $default,){
final _that = this;
switch (_that) {
case _SingboxUnblockerWarpOption() when $default != null:
return $default(_that);case _:
  return null;

}
}
/// A variant of `when` that fallback to an `orElse` callback.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String licenseKey,  WarpEndpointSource endpoint,  String cleanIp,  int cleanPort,  int mtu,  SingboxWarpScannerOption? scanner,  SingboxWarpMasqueOption? masque,  SingboxWarpAwgOption? awg, @OptionalRangeJsonConverter()  OptionalRange noise, @OptionalRangeJsonConverter()  OptionalRange noiseSize, @OptionalRangeJsonConverter()  OptionalRange noiseDelay,  String noiseMode)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _SingboxUnblockerWarpOption() when $default != null:
return $default(_that.licenseKey,_that.endpoint,_that.cleanIp,_that.cleanPort,_that.mtu,_that.scanner,_that.masque,_that.awg,_that.noise,_that.noiseSize,_that.noiseDelay,_that.noiseMode);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// As opposed to `map`, this offers destructuring.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case Subclass2(:final field2):
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String licenseKey,  WarpEndpointSource endpoint,  String cleanIp,  int cleanPort,  int mtu,  SingboxWarpScannerOption? scanner,  SingboxWarpMasqueOption? masque,  SingboxWarpAwgOption? awg, @OptionalRangeJsonConverter()  OptionalRange noise, @OptionalRangeJsonConverter()  OptionalRange noiseSize, @OptionalRangeJsonConverter()  OptionalRange noiseDelay,  String noiseMode)  $default,) {final _that = this;
switch (_that) {
case _SingboxUnblockerWarpOption():
return $default(_that.licenseKey,_that.endpoint,_that.cleanIp,_that.cleanPort,_that.mtu,_that.scanner,_that.masque,_that.awg,_that.noise,_that.noiseSize,_that.noiseDelay,_that.noiseMode);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `when` that fallback to returning `null`
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String licenseKey,  WarpEndpointSource endpoint,  String cleanIp,  int cleanPort,  int mtu,  SingboxWarpScannerOption? scanner,  SingboxWarpMasqueOption? masque,  SingboxWarpAwgOption? awg, @OptionalRangeJsonConverter()  OptionalRange noise, @OptionalRangeJsonConverter()  OptionalRange noiseSize, @OptionalRangeJsonConverter()  OptionalRange noiseDelay,  String noiseMode)?  $default,) {final _that = this;
switch (_that) {
case _SingboxUnblockerWarpOption() when $default != null:
return $default(_that.licenseKey,_that.endpoint,_that.cleanIp,_that.cleanPort,_that.mtu,_that.scanner,_that.masque,_that.awg,_that.noise,_that.noiseSize,_that.noiseDelay,_that.noiseMode);case _:
  return null;

}
}

}

/// @nodoc

@JsonSerializable(fieldRename: FieldRename.kebab)
class _SingboxUnblockerWarpOption implements SingboxUnblockerWarpOption {
  const _SingboxUnblockerWarpOption({required this.licenseKey, this.endpoint = WarpEndpointSource.scan, required this.cleanIp, required this.cleanPort, this.mtu = 0, this.scanner, this.masque, this.awg, @OptionalRangeJsonConverter() required this.noise, @OptionalRangeJsonConverter() required this.noiseSize, @OptionalRangeJsonConverter() required this.noiseDelay, required this.noiseMode});
  factory _SingboxUnblockerWarpOption.fromJson(Map<String, dynamic> json) => _$SingboxUnblockerWarpOptionFromJson(json);

@override final  String licenseKey;
@override@JsonKey() final  WarpEndpointSource endpoint;
@override final  String cleanIp;
@override final  int cleanPort;
@override@JsonKey() final  int mtu;
@override final  SingboxWarpScannerOption? scanner;
@override final  SingboxWarpMasqueOption? masque;
@override final  SingboxWarpAwgOption? awg;
@override@OptionalRangeJsonConverter() final  OptionalRange noise;
@override@OptionalRangeJsonConverter() final  OptionalRange noiseSize;
@override@OptionalRangeJsonConverter() final  OptionalRange noiseDelay;
@override final  String noiseMode;

/// Create a copy of SingboxUnblockerWarpOption
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$SingboxUnblockerWarpOptionCopyWith<_SingboxUnblockerWarpOption> get copyWith => __$SingboxUnblockerWarpOptionCopyWithImpl<_SingboxUnblockerWarpOption>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$SingboxUnblockerWarpOptionToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _SingboxUnblockerWarpOption&&(identical(other.licenseKey, licenseKey) || other.licenseKey == licenseKey)&&(identical(other.endpoint, endpoint) || other.endpoint == endpoint)&&(identical(other.cleanIp, cleanIp) || other.cleanIp == cleanIp)&&(identical(other.cleanPort, cleanPort) || other.cleanPort == cleanPort)&&(identical(other.mtu, mtu) || other.mtu == mtu)&&(identical(other.scanner, scanner) || other.scanner == scanner)&&(identical(other.masque, masque) || other.masque == masque)&&(identical(other.awg, awg) || other.awg == awg)&&(identical(other.noise, noise) || other.noise == noise)&&(identical(other.noiseSize, noiseSize) || other.noiseSize == noiseSize)&&(identical(other.noiseDelay, noiseDelay) || other.noiseDelay == noiseDelay)&&(identical(other.noiseMode, noiseMode) || other.noiseMode == noiseMode));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,licenseKey,endpoint,cleanIp,cleanPort,mtu,scanner,masque,awg,noise,noiseSize,noiseDelay,noiseMode);
}

@override
String toString() {
    return 'SingboxUnblockerWarpOption(licenseKey: $licenseKey, endpoint: $endpoint, cleanIp: $cleanIp, cleanPort: $cleanPort, mtu: $mtu, scanner: $scanner, masque: $masque, awg: $awg, noise: $noise, noiseSize: $noiseSize, noiseDelay: $noiseDelay, noiseMode: $noiseMode)';
}


}

/// @nodoc
abstract mixin class _$SingboxUnblockerWarpOptionCopyWith<$Res> implements $SingboxUnblockerWarpOptionCopyWith<$Res> {
  factory _$SingboxUnblockerWarpOptionCopyWith(_SingboxUnblockerWarpOption value, $Res Function(_SingboxUnblockerWarpOption) _then) = __$SingboxUnblockerWarpOptionCopyWithImpl;
@override @useResult
$Res call({
 String licenseKey, WarpEndpointSource endpoint, String cleanIp, int cleanPort, int mtu, SingboxWarpScannerOption? scanner, SingboxWarpMasqueOption? masque, SingboxWarpAwgOption? awg,@OptionalRangeJsonConverter() OptionalRange noise,@OptionalRangeJsonConverter() OptionalRange noiseSize,@OptionalRangeJsonConverter() OptionalRange noiseDelay, String noiseMode
});


@override $SingboxWarpScannerOptionCopyWith<$Res>? get scanner;@override $SingboxWarpMasqueOptionCopyWith<$Res>? get masque;@override $SingboxWarpAwgOptionCopyWith<$Res>? get awg;

}
/// @nodoc
class __$SingboxUnblockerWarpOptionCopyWithImpl<$Res>
    implements _$SingboxUnblockerWarpOptionCopyWith<$Res> {
  __$SingboxUnblockerWarpOptionCopyWithImpl(this._self, this._then);

  final _SingboxUnblockerWarpOption _self;
  final $Res Function(_SingboxUnblockerWarpOption) _then;

/// Create a copy of SingboxUnblockerWarpOption
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? licenseKey = null,Object? endpoint = null,Object? cleanIp = null,Object? cleanPort = null,Object? mtu = null,Object? scanner = freezed,Object? masque = freezed,Object? awg = freezed,Object? noise = null,Object? noiseSize = null,Object? noiseDelay = null,Object? noiseMode = null,}) {
  return _then(_SingboxUnblockerWarpOption(
licenseKey: null == licenseKey ? _self.licenseKey : licenseKey // ignore: cast_nullable_to_non_nullable
as String,endpoint: null == endpoint ? _self.endpoint : endpoint // ignore: cast_nullable_to_non_nullable
as WarpEndpointSource,cleanIp: null == cleanIp ? _self.cleanIp : cleanIp // ignore: cast_nullable_to_non_nullable
as String,cleanPort: null == cleanPort ? _self.cleanPort : cleanPort // ignore: cast_nullable_to_non_nullable
as int,mtu: null == mtu ? _self.mtu : mtu // ignore: cast_nullable_to_non_nullable
as int,scanner: freezed == scanner ? _self.scanner : scanner // ignore: cast_nullable_to_non_nullable
as SingboxWarpScannerOption?,masque: freezed == masque ? _self.masque : masque // ignore: cast_nullable_to_non_nullable
as SingboxWarpMasqueOption?,awg: freezed == awg ? _self.awg : awg // ignore: cast_nullable_to_non_nullable
as SingboxWarpAwgOption?,noise: null == noise ? _self.noise : noise // ignore: cast_nullable_to_non_nullable
as OptionalRange,noiseSize: null == noiseSize ? _self.noiseSize : noiseSize // ignore: cast_nullable_to_non_nullable
as OptionalRange,noiseDelay: null == noiseDelay ? _self.noiseDelay : noiseDelay // ignore: cast_nullable_to_non_nullable
as OptionalRange,noiseMode: null == noiseMode ? _self.noiseMode : noiseMode // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

/// Create a copy of SingboxUnblockerWarpOption
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$SingboxWarpScannerOptionCopyWith<$Res>? get scanner {
    if (_self.scanner == null) {
    return null;
  }

  return $SingboxWarpScannerOptionCopyWith<$Res>(_self.scanner!, (value) {
    return _then(_self.copyWith(scanner: value));
  });
}/// Create a copy of SingboxUnblockerWarpOption
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$SingboxWarpMasqueOptionCopyWith<$Res>? get masque {
    if (_self.masque == null) {
    return null;
  }

  return $SingboxWarpMasqueOptionCopyWith<$Res>(_self.masque!, (value) {
    return _then(_self.copyWith(masque: value));
  });
}/// Create a copy of SingboxUnblockerWarpOption
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$SingboxWarpAwgOptionCopyWith<$Res>? get awg {
    if (_self.awg == null) {
    return null;
  }

  return $SingboxWarpAwgOptionCopyWith<$Res>(_self.awg!, (value) {
    return _then(_self.copyWith(awg: value));
  });
}
}


/// @nodoc
mixin _$SingboxExtraSecurityPsiphonOption {

 PsiphonRegion get region; PsiphonProtocolMode get protocolMode; String get oslRootUrl;
/// Create a copy of SingboxExtraSecurityPsiphonOption
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$SingboxExtraSecurityPsiphonOptionCopyWith<SingboxExtraSecurityPsiphonOption> get copyWith => _$SingboxExtraSecurityPsiphonOptionCopyWithImpl<SingboxExtraSecurityPsiphonOption>(this as SingboxExtraSecurityPsiphonOption, _$identity);

  /// Serializes this SingboxExtraSecurityPsiphonOption to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as SingboxExtraSecurityPsiphonOption;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is SingboxExtraSecurityPsiphonOption&&(identical(other.region, _this.region) || other.region == _this.region)&&(identical(other.protocolMode, _this.protocolMode) || other.protocolMode == _this.protocolMode)&&(identical(other.oslRootUrl, _this.oslRootUrl) || other.oslRootUrl == _this.oslRootUrl));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as SingboxExtraSecurityPsiphonOption;
  return Object.hash(runtimeType,_this.region,_this.protocolMode,_this.oslRootUrl);
}

@override
String toString() {
  final _this = this as SingboxExtraSecurityPsiphonOption;
  return 'SingboxExtraSecurityPsiphonOption(region: ${_this.region}, protocolMode: ${_this.protocolMode}, oslRootUrl: ${_this.oslRootUrl})';
}


}

/// @nodoc
abstract mixin class $SingboxExtraSecurityPsiphonOptionCopyWith<$Res>  {
  factory $SingboxExtraSecurityPsiphonOptionCopyWith(SingboxExtraSecurityPsiphonOption value, $Res Function(SingboxExtraSecurityPsiphonOption) _then) = _$SingboxExtraSecurityPsiphonOptionCopyWithImpl;
@useResult
$Res call({
 PsiphonRegion region, PsiphonProtocolMode protocolMode, String oslRootUrl
});




}
/// @nodoc
class _$SingboxExtraSecurityPsiphonOptionCopyWithImpl<$Res>
    implements $SingboxExtraSecurityPsiphonOptionCopyWith<$Res> {
  _$SingboxExtraSecurityPsiphonOptionCopyWithImpl(this._self, this._then);

  final SingboxExtraSecurityPsiphonOption _self;
  final $Res Function(SingboxExtraSecurityPsiphonOption) _then;

/// Create a copy of SingboxExtraSecurityPsiphonOption
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? region = null,Object? protocolMode = null,Object? oslRootUrl = null,}) {
  return _then(SingboxExtraSecurityPsiphonOption(
region: null == region ? _self.region : region // ignore: cast_nullable_to_non_nullable
as PsiphonRegion,protocolMode: null == protocolMode ? _self.protocolMode : protocolMode // ignore: cast_nullable_to_non_nullable
as PsiphonProtocolMode,oslRootUrl: null == oslRootUrl ? _self.oslRootUrl : oslRootUrl // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}


/// Adds pattern-matching-related methods to [SingboxExtraSecurityPsiphonOption].
extension SingboxExtraSecurityPsiphonOptionPatterns on SingboxExtraSecurityPsiphonOption {
/// A variant of `map` that fallback to returning `orElse`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _SingboxExtraSecurityPsiphonOption value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _SingboxExtraSecurityPsiphonOption() when $default != null:
return $default(_that);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// Callbacks receives the raw object, upcasted.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case final Subclass2 value:
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _SingboxExtraSecurityPsiphonOption value)  $default,){
final _that = this;
switch (_that) {
case _SingboxExtraSecurityPsiphonOption():
return $default(_that);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `map` that fallback to returning `null`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _SingboxExtraSecurityPsiphonOption value)?  $default,){
final _that = this;
switch (_that) {
case _SingboxExtraSecurityPsiphonOption() when $default != null:
return $default(_that);case _:
  return null;

}
}
/// A variant of `when` that fallback to an `orElse` callback.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( PsiphonRegion region,  PsiphonProtocolMode protocolMode,  String oslRootUrl)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _SingboxExtraSecurityPsiphonOption() when $default != null:
return $default(_that.region,_that.protocolMode,_that.oslRootUrl);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// As opposed to `map`, this offers destructuring.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case Subclass2(:final field2):
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( PsiphonRegion region,  PsiphonProtocolMode protocolMode,  String oslRootUrl)  $default,) {final _that = this;
switch (_that) {
case _SingboxExtraSecurityPsiphonOption():
return $default(_that.region,_that.protocolMode,_that.oslRootUrl);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `when` that fallback to returning `null`
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( PsiphonRegion region,  PsiphonProtocolMode protocolMode,  String oslRootUrl)?  $default,) {final _that = this;
switch (_that) {
case _SingboxExtraSecurityPsiphonOption() when $default != null:
return $default(_that.region,_that.protocolMode,_that.oslRootUrl);case _:
  return null;

}
}

}

/// @nodoc

@JsonSerializable(fieldRename: FieldRename.kebab)
class _SingboxExtraSecurityPsiphonOption implements SingboxExtraSecurityPsiphonOption {
  const _SingboxExtraSecurityPsiphonOption({required this.region, required this.protocolMode, required this.oslRootUrl});
  factory _SingboxExtraSecurityPsiphonOption.fromJson(Map<String, dynamic> json) => _$SingboxExtraSecurityPsiphonOptionFromJson(json);

@override final  PsiphonRegion region;
@override final  PsiphonProtocolMode protocolMode;
@override final  String oslRootUrl;

/// Create a copy of SingboxExtraSecurityPsiphonOption
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$SingboxExtraSecurityPsiphonOptionCopyWith<_SingboxExtraSecurityPsiphonOption> get copyWith => __$SingboxExtraSecurityPsiphonOptionCopyWithImpl<_SingboxExtraSecurityPsiphonOption>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$SingboxExtraSecurityPsiphonOptionToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _SingboxExtraSecurityPsiphonOption&&(identical(other.region, region) || other.region == region)&&(identical(other.protocolMode, protocolMode) || other.protocolMode == protocolMode)&&(identical(other.oslRootUrl, oslRootUrl) || other.oslRootUrl == oslRootUrl));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,region,protocolMode,oslRootUrl);
}

@override
String toString() {
    return 'SingboxExtraSecurityPsiphonOption(region: $region, protocolMode: $protocolMode, oslRootUrl: $oslRootUrl)';
}


}

/// @nodoc
abstract mixin class _$SingboxExtraSecurityPsiphonOptionCopyWith<$Res> implements $SingboxExtraSecurityPsiphonOptionCopyWith<$Res> {
  factory _$SingboxExtraSecurityPsiphonOptionCopyWith(_SingboxExtraSecurityPsiphonOption value, $Res Function(_SingboxExtraSecurityPsiphonOption) _then) = __$SingboxExtraSecurityPsiphonOptionCopyWithImpl;
@override @useResult
$Res call({
 PsiphonRegion region, PsiphonProtocolMode protocolMode, String oslRootUrl
});




}
/// @nodoc
class __$SingboxExtraSecurityPsiphonOptionCopyWithImpl<$Res>
    implements _$SingboxExtraSecurityPsiphonOptionCopyWith<$Res> {
  __$SingboxExtraSecurityPsiphonOptionCopyWithImpl(this._self, this._then);

  final _SingboxExtraSecurityPsiphonOption _self;
  final $Res Function(_SingboxExtraSecurityPsiphonOption) _then;

/// Create a copy of SingboxExtraSecurityPsiphonOption
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? region = null,Object? protocolMode = null,Object? oslRootUrl = null,}) {
  return _then(_SingboxExtraSecurityPsiphonOption(
region: null == region ? _self.region : region // ignore: cast_nullable_to_non_nullable
as PsiphonRegion,protocolMode: null == protocolMode ? _self.protocolMode : protocolMode // ignore: cast_nullable_to_non_nullable
as PsiphonProtocolMode,oslRootUrl: null == oslRootUrl ? _self.oslRootUrl : oslRootUrl // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}


/// @nodoc
mixin _$SingboxUnblockerPsiphonOption {

 PsiphonRegion get region; PsiphonProtocolMode get protocolMode; String get conduitPairingId; String get oslRootUrl; bool get beastMode;
/// Create a copy of SingboxUnblockerPsiphonOption
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$SingboxUnblockerPsiphonOptionCopyWith<SingboxUnblockerPsiphonOption> get copyWith => _$SingboxUnblockerPsiphonOptionCopyWithImpl<SingboxUnblockerPsiphonOption>(this as SingboxUnblockerPsiphonOption, _$identity);

  /// Serializes this SingboxUnblockerPsiphonOption to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as SingboxUnblockerPsiphonOption;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is SingboxUnblockerPsiphonOption&&(identical(other.region, _this.region) || other.region == _this.region)&&(identical(other.protocolMode, _this.protocolMode) || other.protocolMode == _this.protocolMode)&&(identical(other.conduitPairingId, _this.conduitPairingId) || other.conduitPairingId == _this.conduitPairingId)&&(identical(other.oslRootUrl, _this.oslRootUrl) || other.oslRootUrl == _this.oslRootUrl)&&(identical(other.beastMode, _this.beastMode) || other.beastMode == _this.beastMode));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as SingboxUnblockerPsiphonOption;
  return Object.hash(runtimeType,_this.region,_this.protocolMode,_this.conduitPairingId,_this.oslRootUrl,_this.beastMode);
}

@override
String toString() {
  final _this = this as SingboxUnblockerPsiphonOption;
  return 'SingboxUnblockerPsiphonOption(region: ${_this.region}, protocolMode: ${_this.protocolMode}, conduitPairingId: ${_this.conduitPairingId}, oslRootUrl: ${_this.oslRootUrl}, beastMode: ${_this.beastMode})';
}


}

/// @nodoc
abstract mixin class $SingboxUnblockerPsiphonOptionCopyWith<$Res>  {
  factory $SingboxUnblockerPsiphonOptionCopyWith(SingboxUnblockerPsiphonOption value, $Res Function(SingboxUnblockerPsiphonOption) _then) = _$SingboxUnblockerPsiphonOptionCopyWithImpl;
@useResult
$Res call({
 PsiphonRegion region, PsiphonProtocolMode protocolMode, String conduitPairingId, String oslRootUrl, bool beastMode
});




}
/// @nodoc
class _$SingboxUnblockerPsiphonOptionCopyWithImpl<$Res>
    implements $SingboxUnblockerPsiphonOptionCopyWith<$Res> {
  _$SingboxUnblockerPsiphonOptionCopyWithImpl(this._self, this._then);

  final SingboxUnblockerPsiphonOption _self;
  final $Res Function(SingboxUnblockerPsiphonOption) _then;

/// Create a copy of SingboxUnblockerPsiphonOption
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? region = null,Object? protocolMode = null,Object? conduitPairingId = null,Object? oslRootUrl = null,Object? beastMode = null,}) {
  return _then(SingboxUnblockerPsiphonOption(
region: null == region ? _self.region : region // ignore: cast_nullable_to_non_nullable
as PsiphonRegion,protocolMode: null == protocolMode ? _self.protocolMode : protocolMode // ignore: cast_nullable_to_non_nullable
as PsiphonProtocolMode,conduitPairingId: null == conduitPairingId ? _self.conduitPairingId : conduitPairingId // ignore: cast_nullable_to_non_nullable
as String,oslRootUrl: null == oslRootUrl ? _self.oslRootUrl : oslRootUrl // ignore: cast_nullable_to_non_nullable
as String,beastMode: null == beastMode ? _self.beastMode : beastMode // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

}


/// Adds pattern-matching-related methods to [SingboxUnblockerPsiphonOption].
extension SingboxUnblockerPsiphonOptionPatterns on SingboxUnblockerPsiphonOption {
/// A variant of `map` that fallback to returning `orElse`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _SingboxUnblockerPsiphonOption value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _SingboxUnblockerPsiphonOption() when $default != null:
return $default(_that);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// Callbacks receives the raw object, upcasted.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case final Subclass2 value:
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _SingboxUnblockerPsiphonOption value)  $default,){
final _that = this;
switch (_that) {
case _SingboxUnblockerPsiphonOption():
return $default(_that);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `map` that fallback to returning `null`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _SingboxUnblockerPsiphonOption value)?  $default,){
final _that = this;
switch (_that) {
case _SingboxUnblockerPsiphonOption() when $default != null:
return $default(_that);case _:
  return null;

}
}
/// A variant of `when` that fallback to an `orElse` callback.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( PsiphonRegion region,  PsiphonProtocolMode protocolMode,  String conduitPairingId,  String oslRootUrl,  bool beastMode)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _SingboxUnblockerPsiphonOption() when $default != null:
return $default(_that.region,_that.protocolMode,_that.conduitPairingId,_that.oslRootUrl,_that.beastMode);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// As opposed to `map`, this offers destructuring.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case Subclass2(:final field2):
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( PsiphonRegion region,  PsiphonProtocolMode protocolMode,  String conduitPairingId,  String oslRootUrl,  bool beastMode)  $default,) {final _that = this;
switch (_that) {
case _SingboxUnblockerPsiphonOption():
return $default(_that.region,_that.protocolMode,_that.conduitPairingId,_that.oslRootUrl,_that.beastMode);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `when` that fallback to returning `null`
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( PsiphonRegion region,  PsiphonProtocolMode protocolMode,  String conduitPairingId,  String oslRootUrl,  bool beastMode)?  $default,) {final _that = this;
switch (_that) {
case _SingboxUnblockerPsiphonOption() when $default != null:
return $default(_that.region,_that.protocolMode,_that.conduitPairingId,_that.oslRootUrl,_that.beastMode);case _:
  return null;

}
}

}

/// @nodoc

@JsonSerializable(fieldRename: FieldRename.kebab)
class _SingboxUnblockerPsiphonOption implements SingboxUnblockerPsiphonOption {
  const _SingboxUnblockerPsiphonOption({required this.region, required this.protocolMode, required this.conduitPairingId, required this.oslRootUrl, required this.beastMode});
  factory _SingboxUnblockerPsiphonOption.fromJson(Map<String, dynamic> json) => _$SingboxUnblockerPsiphonOptionFromJson(json);

@override final  PsiphonRegion region;
@override final  PsiphonProtocolMode protocolMode;
@override final  String conduitPairingId;
@override final  String oslRootUrl;
@override final  bool beastMode;

/// Create a copy of SingboxUnblockerPsiphonOption
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$SingboxUnblockerPsiphonOptionCopyWith<_SingboxUnblockerPsiphonOption> get copyWith => __$SingboxUnblockerPsiphonOptionCopyWithImpl<_SingboxUnblockerPsiphonOption>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$SingboxUnblockerPsiphonOptionToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _SingboxUnblockerPsiphonOption&&(identical(other.region, region) || other.region == region)&&(identical(other.protocolMode, protocolMode) || other.protocolMode == protocolMode)&&(identical(other.conduitPairingId, conduitPairingId) || other.conduitPairingId == conduitPairingId)&&(identical(other.oslRootUrl, oslRootUrl) || other.oslRootUrl == oslRootUrl)&&(identical(other.beastMode, beastMode) || other.beastMode == beastMode));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,region,protocolMode,conduitPairingId,oslRootUrl,beastMode);
}

@override
String toString() {
    return 'SingboxUnblockerPsiphonOption(region: $region, protocolMode: $protocolMode, conduitPairingId: $conduitPairingId, oslRootUrl: $oslRootUrl, beastMode: $beastMode)';
}


}

/// @nodoc
abstract mixin class _$SingboxUnblockerPsiphonOptionCopyWith<$Res> implements $SingboxUnblockerPsiphonOptionCopyWith<$Res> {
  factory _$SingboxUnblockerPsiphonOptionCopyWith(_SingboxUnblockerPsiphonOption value, $Res Function(_SingboxUnblockerPsiphonOption) _then) = __$SingboxUnblockerPsiphonOptionCopyWithImpl;
@override @useResult
$Res call({
 PsiphonRegion region, PsiphonProtocolMode protocolMode, String conduitPairingId, String oslRootUrl, bool beastMode
});




}
/// @nodoc
class __$SingboxUnblockerPsiphonOptionCopyWithImpl<$Res>
    implements _$SingboxUnblockerPsiphonOptionCopyWith<$Res> {
  __$SingboxUnblockerPsiphonOptionCopyWithImpl(this._self, this._then);

  final _SingboxUnblockerPsiphonOption _self;
  final $Res Function(_SingboxUnblockerPsiphonOption) _then;

/// Create a copy of SingboxUnblockerPsiphonOption
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? region = null,Object? protocolMode = null,Object? conduitPairingId = null,Object? oslRootUrl = null,Object? beastMode = null,}) {
  return _then(_SingboxUnblockerPsiphonOption(
region: null == region ? _self.region : region // ignore: cast_nullable_to_non_nullable
as PsiphonRegion,protocolMode: null == protocolMode ? _self.protocolMode : protocolMode // ignore: cast_nullable_to_non_nullable
as PsiphonProtocolMode,conduitPairingId: null == conduitPairingId ? _self.conduitPairingId : conduitPairingId // ignore: cast_nullable_to_non_nullable
as String,oslRootUrl: null == oslRootUrl ? _self.oslRootUrl : oslRootUrl // ignore: cast_nullable_to_non_nullable
as String,beastMode: null == beastMode ? _self.beastMode : beastMode // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}


}


/// @nodoc
mixin _$SingboxExtraSecurityProfileOption {

 String? get id;
/// Create a copy of SingboxExtraSecurityProfileOption
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$SingboxExtraSecurityProfileOptionCopyWith<SingboxExtraSecurityProfileOption> get copyWith => _$SingboxExtraSecurityProfileOptionCopyWithImpl<SingboxExtraSecurityProfileOption>(this as SingboxExtraSecurityProfileOption, _$identity);

  /// Serializes this SingboxExtraSecurityProfileOption to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as SingboxExtraSecurityProfileOption;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is SingboxExtraSecurityProfileOption&&(identical(other.id, _this.id) || other.id == _this.id));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as SingboxExtraSecurityProfileOption;
  return Object.hash(runtimeType,_this.id);
}

@override
String toString() {
  final _this = this as SingboxExtraSecurityProfileOption;
  return 'SingboxExtraSecurityProfileOption(id: ${_this.id})';
}


}

/// @nodoc
abstract mixin class $SingboxExtraSecurityProfileOptionCopyWith<$Res>  {
  factory $SingboxExtraSecurityProfileOptionCopyWith(SingboxExtraSecurityProfileOption value, $Res Function(SingboxExtraSecurityProfileOption) _then) = _$SingboxExtraSecurityProfileOptionCopyWithImpl;
@useResult
$Res call({
 String? id
});




}
/// @nodoc
class _$SingboxExtraSecurityProfileOptionCopyWithImpl<$Res>
    implements $SingboxExtraSecurityProfileOptionCopyWith<$Res> {
  _$SingboxExtraSecurityProfileOptionCopyWithImpl(this._self, this._then);

  final SingboxExtraSecurityProfileOption _self;
  final $Res Function(SingboxExtraSecurityProfileOption) _then;

/// Create a copy of SingboxExtraSecurityProfileOption
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = freezed,}) {
  return _then(SingboxExtraSecurityProfileOption(
id: freezed == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [SingboxExtraSecurityProfileOption].
extension SingboxExtraSecurityProfileOptionPatterns on SingboxExtraSecurityProfileOption {
/// A variant of `map` that fallback to returning `orElse`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _SingboxExtraSecurityProfileOption value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _SingboxExtraSecurityProfileOption() when $default != null:
return $default(_that);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// Callbacks receives the raw object, upcasted.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case final Subclass2 value:
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _SingboxExtraSecurityProfileOption value)  $default,){
final _that = this;
switch (_that) {
case _SingboxExtraSecurityProfileOption():
return $default(_that);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `map` that fallback to returning `null`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _SingboxExtraSecurityProfileOption value)?  $default,){
final _that = this;
switch (_that) {
case _SingboxExtraSecurityProfileOption() when $default != null:
return $default(_that);case _:
  return null;

}
}
/// A variant of `when` that fallback to an `orElse` callback.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String? id)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _SingboxExtraSecurityProfileOption() when $default != null:
return $default(_that.id);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// As opposed to `map`, this offers destructuring.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case Subclass2(:final field2):
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String? id)  $default,) {final _that = this;
switch (_that) {
case _SingboxExtraSecurityProfileOption():
return $default(_that.id);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `when` that fallback to returning `null`
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String? id)?  $default,) {final _that = this;
switch (_that) {
case _SingboxExtraSecurityProfileOption() when $default != null:
return $default(_that.id);case _:
  return null;

}
}

}

/// @nodoc

@JsonSerializable(fieldRename: FieldRename.kebab)
class _SingboxExtraSecurityProfileOption implements SingboxExtraSecurityProfileOption {
  const _SingboxExtraSecurityProfileOption({required this.id});
  factory _SingboxExtraSecurityProfileOption.fromJson(Map<String, dynamic> json) => _$SingboxExtraSecurityProfileOptionFromJson(json);

@override final  String? id;

/// Create a copy of SingboxExtraSecurityProfileOption
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$SingboxExtraSecurityProfileOptionCopyWith<_SingboxExtraSecurityProfileOption> get copyWith => __$SingboxExtraSecurityProfileOptionCopyWithImpl<_SingboxExtraSecurityProfileOption>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$SingboxExtraSecurityProfileOptionToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _SingboxExtraSecurityProfileOption&&(identical(other.id, id) || other.id == id));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id);
}

@override
String toString() {
    return 'SingboxExtraSecurityProfileOption(id: $id)';
}


}

/// @nodoc
abstract mixin class _$SingboxExtraSecurityProfileOptionCopyWith<$Res> implements $SingboxExtraSecurityProfileOptionCopyWith<$Res> {
  factory _$SingboxExtraSecurityProfileOptionCopyWith(_SingboxExtraSecurityProfileOption value, $Res Function(_SingboxExtraSecurityProfileOption) _then) = __$SingboxExtraSecurityProfileOptionCopyWithImpl;
@override @useResult
$Res call({
 String? id
});




}
/// @nodoc
class __$SingboxExtraSecurityProfileOptionCopyWithImpl<$Res>
    implements _$SingboxExtraSecurityProfileOptionCopyWith<$Res> {
  __$SingboxExtraSecurityProfileOptionCopyWithImpl(this._self, this._then);

  final _SingboxExtraSecurityProfileOption _self;
  final $Res Function(_SingboxExtraSecurityProfileOption) _then;

/// Create a copy of SingboxExtraSecurityProfileOption
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = freezed,}) {
  return _then(_SingboxExtraSecurityProfileOption(
id: freezed == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}


/// @nodoc
mixin _$SingboxUnblockerProfileOption {

 String? get id;
/// Create a copy of SingboxUnblockerProfileOption
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$SingboxUnblockerProfileOptionCopyWith<SingboxUnblockerProfileOption> get copyWith => _$SingboxUnblockerProfileOptionCopyWithImpl<SingboxUnblockerProfileOption>(this as SingboxUnblockerProfileOption, _$identity);

  /// Serializes this SingboxUnblockerProfileOption to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as SingboxUnblockerProfileOption;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is SingboxUnblockerProfileOption&&(identical(other.id, _this.id) || other.id == _this.id));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as SingboxUnblockerProfileOption;
  return Object.hash(runtimeType,_this.id);
}

@override
String toString() {
  final _this = this as SingboxUnblockerProfileOption;
  return 'SingboxUnblockerProfileOption(id: ${_this.id})';
}


}

/// @nodoc
abstract mixin class $SingboxUnblockerProfileOptionCopyWith<$Res>  {
  factory $SingboxUnblockerProfileOptionCopyWith(SingboxUnblockerProfileOption value, $Res Function(SingboxUnblockerProfileOption) _then) = _$SingboxUnblockerProfileOptionCopyWithImpl;
@useResult
$Res call({
 String? id
});




}
/// @nodoc
class _$SingboxUnblockerProfileOptionCopyWithImpl<$Res>
    implements $SingboxUnblockerProfileOptionCopyWith<$Res> {
  _$SingboxUnblockerProfileOptionCopyWithImpl(this._self, this._then);

  final SingboxUnblockerProfileOption _self;
  final $Res Function(SingboxUnblockerProfileOption) _then;

/// Create a copy of SingboxUnblockerProfileOption
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = freezed,}) {
  return _then(SingboxUnblockerProfileOption(
id: freezed == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [SingboxUnblockerProfileOption].
extension SingboxUnblockerProfileOptionPatterns on SingboxUnblockerProfileOption {
/// A variant of `map` that fallback to returning `orElse`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _SingboxUnblockerProfileOption value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _SingboxUnblockerProfileOption() when $default != null:
return $default(_that);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// Callbacks receives the raw object, upcasted.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case final Subclass2 value:
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _SingboxUnblockerProfileOption value)  $default,){
final _that = this;
switch (_that) {
case _SingboxUnblockerProfileOption():
return $default(_that);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `map` that fallback to returning `null`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _SingboxUnblockerProfileOption value)?  $default,){
final _that = this;
switch (_that) {
case _SingboxUnblockerProfileOption() when $default != null:
return $default(_that);case _:
  return null;

}
}
/// A variant of `when` that fallback to an `orElse` callback.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String? id)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _SingboxUnblockerProfileOption() when $default != null:
return $default(_that.id);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// As opposed to `map`, this offers destructuring.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case Subclass2(:final field2):
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String? id)  $default,) {final _that = this;
switch (_that) {
case _SingboxUnblockerProfileOption():
return $default(_that.id);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `when` that fallback to returning `null`
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String? id)?  $default,) {final _that = this;
switch (_that) {
case _SingboxUnblockerProfileOption() when $default != null:
return $default(_that.id);case _:
  return null;

}
}

}

/// @nodoc

@JsonSerializable(fieldRename: FieldRename.kebab)
class _SingboxUnblockerProfileOption implements SingboxUnblockerProfileOption {
  const _SingboxUnblockerProfileOption({required this.id});
  factory _SingboxUnblockerProfileOption.fromJson(Map<String, dynamic> json) => _$SingboxUnblockerProfileOptionFromJson(json);

@override final  String? id;

/// Create a copy of SingboxUnblockerProfileOption
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$SingboxUnblockerProfileOptionCopyWith<_SingboxUnblockerProfileOption> get copyWith => __$SingboxUnblockerProfileOptionCopyWithImpl<_SingboxUnblockerProfileOption>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$SingboxUnblockerProfileOptionToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _SingboxUnblockerProfileOption&&(identical(other.id, id) || other.id == id));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id);
}

@override
String toString() {
    return 'SingboxUnblockerProfileOption(id: $id)';
}


}

/// @nodoc
abstract mixin class _$SingboxUnblockerProfileOptionCopyWith<$Res> implements $SingboxUnblockerProfileOptionCopyWith<$Res> {
  factory _$SingboxUnblockerProfileOptionCopyWith(_SingboxUnblockerProfileOption value, $Res Function(_SingboxUnblockerProfileOption) _then) = __$SingboxUnblockerProfileOptionCopyWithImpl;
@override @useResult
$Res call({
 String? id
});




}
/// @nodoc
class __$SingboxUnblockerProfileOptionCopyWithImpl<$Res>
    implements _$SingboxUnblockerProfileOptionCopyWith<$Res> {
  __$SingboxUnblockerProfileOptionCopyWithImpl(this._self, this._then);

  final _SingboxUnblockerProfileOption _self;
  final $Res Function(_SingboxUnblockerProfileOption) _then;

/// Create a copy of SingboxUnblockerProfileOption
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = freezed,}) {
  return _then(_SingboxUnblockerProfileOption(
id: freezed == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}


/// @nodoc
mixin _$SingboxTransferCheckOption {

 bool get enable; int get uploadBytes; int get downloadBytes;
/// Create a copy of SingboxTransferCheckOption
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$SingboxTransferCheckOptionCopyWith<SingboxTransferCheckOption> get copyWith => _$SingboxTransferCheckOptionCopyWithImpl<SingboxTransferCheckOption>(this as SingboxTransferCheckOption, _$identity);

  /// Serializes this SingboxTransferCheckOption to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as SingboxTransferCheckOption;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is SingboxTransferCheckOption&&(identical(other.enable, _this.enable) || other.enable == _this.enable)&&(identical(other.uploadBytes, _this.uploadBytes) || other.uploadBytes == _this.uploadBytes)&&(identical(other.downloadBytes, _this.downloadBytes) || other.downloadBytes == _this.downloadBytes));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as SingboxTransferCheckOption;
  return Object.hash(runtimeType,_this.enable,_this.uploadBytes,_this.downloadBytes);
}

@override
String toString() {
  final _this = this as SingboxTransferCheckOption;
  return 'SingboxTransferCheckOption(enable: ${_this.enable}, uploadBytes: ${_this.uploadBytes}, downloadBytes: ${_this.downloadBytes})';
}


}

/// @nodoc
abstract mixin class $SingboxTransferCheckOptionCopyWith<$Res>  {
  factory $SingboxTransferCheckOptionCopyWith(SingboxTransferCheckOption value, $Res Function(SingboxTransferCheckOption) _then) = _$SingboxTransferCheckOptionCopyWithImpl;
@useResult
$Res call({
 bool enable, int uploadBytes, int downloadBytes
});




}
/// @nodoc
class _$SingboxTransferCheckOptionCopyWithImpl<$Res>
    implements $SingboxTransferCheckOptionCopyWith<$Res> {
  _$SingboxTransferCheckOptionCopyWithImpl(this._self, this._then);

  final SingboxTransferCheckOption _self;
  final $Res Function(SingboxTransferCheckOption) _then;

/// Create a copy of SingboxTransferCheckOption
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? enable = null,Object? uploadBytes = null,Object? downloadBytes = null,}) {
  return _then(SingboxTransferCheckOption(
enable: null == enable ? _self.enable : enable // ignore: cast_nullable_to_non_nullable
as bool,uploadBytes: null == uploadBytes ? _self.uploadBytes : uploadBytes // ignore: cast_nullable_to_non_nullable
as int,downloadBytes: null == downloadBytes ? _self.downloadBytes : downloadBytes // ignore: cast_nullable_to_non_nullable
as int,
  ));
}

}


/// Adds pattern-matching-related methods to [SingboxTransferCheckOption].
extension SingboxTransferCheckOptionPatterns on SingboxTransferCheckOption {
/// A variant of `map` that fallback to returning `orElse`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _SingboxTransferCheckOption value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _SingboxTransferCheckOption() when $default != null:
return $default(_that);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// Callbacks receives the raw object, upcasted.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case final Subclass2 value:
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _SingboxTransferCheckOption value)  $default,){
final _that = this;
switch (_that) {
case _SingboxTransferCheckOption():
return $default(_that);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `map` that fallback to returning `null`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _SingboxTransferCheckOption value)?  $default,){
final _that = this;
switch (_that) {
case _SingboxTransferCheckOption() when $default != null:
return $default(_that);case _:
  return null;

}
}
/// A variant of `when` that fallback to an `orElse` callback.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( bool enable,  int uploadBytes,  int downloadBytes)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _SingboxTransferCheckOption() when $default != null:
return $default(_that.enable,_that.uploadBytes,_that.downloadBytes);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// As opposed to `map`, this offers destructuring.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case Subclass2(:final field2):
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( bool enable,  int uploadBytes,  int downloadBytes)  $default,) {final _that = this;
switch (_that) {
case _SingboxTransferCheckOption():
return $default(_that.enable,_that.uploadBytes,_that.downloadBytes);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `when` that fallback to returning `null`
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( bool enable,  int uploadBytes,  int downloadBytes)?  $default,) {final _that = this;
switch (_that) {
case _SingboxTransferCheckOption() when $default != null:
return $default(_that.enable,_that.uploadBytes,_that.downloadBytes);case _:
  return null;

}
}

}

/// @nodoc

@JsonSerializable(fieldRename: FieldRename.kebab)
class _SingboxTransferCheckOption implements SingboxTransferCheckOption {
  const _SingboxTransferCheckOption({this.enable = false, this.uploadBytes = 0, this.downloadBytes = 0});
  factory _SingboxTransferCheckOption.fromJson(Map<String, dynamic> json) => _$SingboxTransferCheckOptionFromJson(json);

@override@JsonKey() final  bool enable;
@override@JsonKey() final  int uploadBytes;
@override@JsonKey() final  int downloadBytes;

/// Create a copy of SingboxTransferCheckOption
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$SingboxTransferCheckOptionCopyWith<_SingboxTransferCheckOption> get copyWith => __$SingboxTransferCheckOptionCopyWithImpl<_SingboxTransferCheckOption>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$SingboxTransferCheckOptionToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _SingboxTransferCheckOption&&(identical(other.enable, enable) || other.enable == enable)&&(identical(other.uploadBytes, uploadBytes) || other.uploadBytes == uploadBytes)&&(identical(other.downloadBytes, downloadBytes) || other.downloadBytes == downloadBytes));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,enable,uploadBytes,downloadBytes);
}

@override
String toString() {
    return 'SingboxTransferCheckOption(enable: $enable, uploadBytes: $uploadBytes, downloadBytes: $downloadBytes)';
}


}

/// @nodoc
abstract mixin class _$SingboxTransferCheckOptionCopyWith<$Res> implements $SingboxTransferCheckOptionCopyWith<$Res> {
  factory _$SingboxTransferCheckOptionCopyWith(_SingboxTransferCheckOption value, $Res Function(_SingboxTransferCheckOption) _then) = __$SingboxTransferCheckOptionCopyWithImpl;
@override @useResult
$Res call({
 bool enable, int uploadBytes, int downloadBytes
});




}
/// @nodoc
class __$SingboxTransferCheckOptionCopyWithImpl<$Res>
    implements _$SingboxTransferCheckOptionCopyWith<$Res> {
  __$SingboxTransferCheckOptionCopyWithImpl(this._self, this._then);

  final _SingboxTransferCheckOption _self;
  final $Res Function(_SingboxTransferCheckOption) _then;

/// Create a copy of SingboxTransferCheckOption
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? enable = null,Object? uploadBytes = null,Object? downloadBytes = null,}) {
  return _then(_SingboxTransferCheckOption(
enable: null == enable ? _self.enable : enable // ignore: cast_nullable_to_non_nullable
as bool,uploadBytes: null == uploadBytes ? _self.uploadBytes : uploadBytes // ignore: cast_nullable_to_non_nullable
as int,downloadBytes: null == downloadBytes ? _self.downloadBytes : downloadBytes // ignore: cast_nullable_to_non_nullable
as int,
  ));
}


}


/// @nodoc
mixin _$SingboxTlsTricks {

 bool get enableFragment;@OptionalRangeJsonConverter() OptionalRange get fragmentSize;@OptionalRangeJsonConverter() OptionalRange get fragmentSleep; bool get mixedSniCase; bool get enablePadding;@OptionalRangeJsonConverter() OptionalRange get paddingSize; String get spoofSni; String get spoofMethod;
/// Create a copy of SingboxTlsTricks
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$SingboxTlsTricksCopyWith<SingboxTlsTricks> get copyWith => _$SingboxTlsTricksCopyWithImpl<SingboxTlsTricks>(this as SingboxTlsTricks, _$identity);

  /// Serializes this SingboxTlsTricks to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as SingboxTlsTricks;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is SingboxTlsTricks&&(identical(other.enableFragment, _this.enableFragment) || other.enableFragment == _this.enableFragment)&&(identical(other.fragmentSize, _this.fragmentSize) || other.fragmentSize == _this.fragmentSize)&&(identical(other.fragmentSleep, _this.fragmentSleep) || other.fragmentSleep == _this.fragmentSleep)&&(identical(other.mixedSniCase, _this.mixedSniCase) || other.mixedSniCase == _this.mixedSniCase)&&(identical(other.enablePadding, _this.enablePadding) || other.enablePadding == _this.enablePadding)&&(identical(other.paddingSize, _this.paddingSize) || other.paddingSize == _this.paddingSize)&&(identical(other.spoofSni, _this.spoofSni) || other.spoofSni == _this.spoofSni)&&(identical(other.spoofMethod, _this.spoofMethod) || other.spoofMethod == _this.spoofMethod));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as SingboxTlsTricks;
  return Object.hash(runtimeType,_this.enableFragment,_this.fragmentSize,_this.fragmentSleep,_this.mixedSniCase,_this.enablePadding,_this.paddingSize,_this.spoofSni,_this.spoofMethod);
}

@override
String toString() {
  final _this = this as SingboxTlsTricks;
  return 'SingboxTlsTricks(enableFragment: ${_this.enableFragment}, fragmentSize: ${_this.fragmentSize}, fragmentSleep: ${_this.fragmentSleep}, mixedSniCase: ${_this.mixedSniCase}, enablePadding: ${_this.enablePadding}, paddingSize: ${_this.paddingSize}, spoofSni: ${_this.spoofSni}, spoofMethod: ${_this.spoofMethod})';
}


}

/// @nodoc
abstract mixin class $SingboxTlsTricksCopyWith<$Res>  {
  factory $SingboxTlsTricksCopyWith(SingboxTlsTricks value, $Res Function(SingboxTlsTricks) _then) = _$SingboxTlsTricksCopyWithImpl;
@useResult
$Res call({
 bool enableFragment,@OptionalRangeJsonConverter() OptionalRange fragmentSize,@OptionalRangeJsonConverter() OptionalRange fragmentSleep, bool mixedSniCase, bool enablePadding,@OptionalRangeJsonConverter() OptionalRange paddingSize, String spoofSni, String spoofMethod
});




}
/// @nodoc
class _$SingboxTlsTricksCopyWithImpl<$Res>
    implements $SingboxTlsTricksCopyWith<$Res> {
  _$SingboxTlsTricksCopyWithImpl(this._self, this._then);

  final SingboxTlsTricks _self;
  final $Res Function(SingboxTlsTricks) _then;

/// Create a copy of SingboxTlsTricks
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? enableFragment = null,Object? fragmentSize = null,Object? fragmentSleep = null,Object? mixedSniCase = null,Object? enablePadding = null,Object? paddingSize = null,Object? spoofSni = null,Object? spoofMethod = null,}) {
  return _then(SingboxTlsTricks(
enableFragment: null == enableFragment ? _self.enableFragment : enableFragment // ignore: cast_nullable_to_non_nullable
as bool,fragmentSize: null == fragmentSize ? _self.fragmentSize : fragmentSize // ignore: cast_nullable_to_non_nullable
as OptionalRange,fragmentSleep: null == fragmentSleep ? _self.fragmentSleep : fragmentSleep // ignore: cast_nullable_to_non_nullable
as OptionalRange,mixedSniCase: null == mixedSniCase ? _self.mixedSniCase : mixedSniCase // ignore: cast_nullable_to_non_nullable
as bool,enablePadding: null == enablePadding ? _self.enablePadding : enablePadding // ignore: cast_nullable_to_non_nullable
as bool,paddingSize: null == paddingSize ? _self.paddingSize : paddingSize // ignore: cast_nullable_to_non_nullable
as OptionalRange,spoofSni: null == spoofSni ? _self.spoofSni : spoofSni // ignore: cast_nullable_to_non_nullable
as String,spoofMethod: null == spoofMethod ? _self.spoofMethod : spoofMethod // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}


/// Adds pattern-matching-related methods to [SingboxTlsTricks].
extension SingboxTlsTricksPatterns on SingboxTlsTricks {
/// A variant of `map` that fallback to returning `orElse`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _SingboxTlsTricks value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _SingboxTlsTricks() when $default != null:
return $default(_that);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// Callbacks receives the raw object, upcasted.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case final Subclass2 value:
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _SingboxTlsTricks value)  $default,){
final _that = this;
switch (_that) {
case _SingboxTlsTricks():
return $default(_that);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `map` that fallback to returning `null`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _SingboxTlsTricks value)?  $default,){
final _that = this;
switch (_that) {
case _SingboxTlsTricks() when $default != null:
return $default(_that);case _:
  return null;

}
}
/// A variant of `when` that fallback to an `orElse` callback.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( bool enableFragment, @OptionalRangeJsonConverter()  OptionalRange fragmentSize, @OptionalRangeJsonConverter()  OptionalRange fragmentSleep,  bool mixedSniCase,  bool enablePadding, @OptionalRangeJsonConverter()  OptionalRange paddingSize,  String spoofSni,  String spoofMethod)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _SingboxTlsTricks() when $default != null:
return $default(_that.enableFragment,_that.fragmentSize,_that.fragmentSleep,_that.mixedSniCase,_that.enablePadding,_that.paddingSize,_that.spoofSni,_that.spoofMethod);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// As opposed to `map`, this offers destructuring.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case Subclass2(:final field2):
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( bool enableFragment, @OptionalRangeJsonConverter()  OptionalRange fragmentSize, @OptionalRangeJsonConverter()  OptionalRange fragmentSleep,  bool mixedSniCase,  bool enablePadding, @OptionalRangeJsonConverter()  OptionalRange paddingSize,  String spoofSni,  String spoofMethod)  $default,) {final _that = this;
switch (_that) {
case _SingboxTlsTricks():
return $default(_that.enableFragment,_that.fragmentSize,_that.fragmentSleep,_that.mixedSniCase,_that.enablePadding,_that.paddingSize,_that.spoofSni,_that.spoofMethod);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `when` that fallback to returning `null`
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( bool enableFragment, @OptionalRangeJsonConverter()  OptionalRange fragmentSize, @OptionalRangeJsonConverter()  OptionalRange fragmentSleep,  bool mixedSniCase,  bool enablePadding, @OptionalRangeJsonConverter()  OptionalRange paddingSize,  String spoofSni,  String spoofMethod)?  $default,) {final _that = this;
switch (_that) {
case _SingboxTlsTricks() when $default != null:
return $default(_that.enableFragment,_that.fragmentSize,_that.fragmentSleep,_that.mixedSniCase,_that.enablePadding,_that.paddingSize,_that.spoofSni,_that.spoofMethod);case _:
  return null;

}
}

}

/// @nodoc

@JsonSerializable(fieldRename: FieldRename.kebab)
class _SingboxTlsTricks implements SingboxTlsTricks {
  const _SingboxTlsTricks({required this.enableFragment, @OptionalRangeJsonConverter() required this.fragmentSize, @OptionalRangeJsonConverter() required this.fragmentSleep, required this.mixedSniCase, required this.enablePadding, @OptionalRangeJsonConverter() required this.paddingSize, this.spoofSni = "", this.spoofMethod = "wrong-sequence"});
  factory _SingboxTlsTricks.fromJson(Map<String, dynamic> json) => _$SingboxTlsTricksFromJson(json);

@override final  bool enableFragment;
@override@OptionalRangeJsonConverter() final  OptionalRange fragmentSize;
@override@OptionalRangeJsonConverter() final  OptionalRange fragmentSleep;
@override final  bool mixedSniCase;
@override final  bool enablePadding;
@override@OptionalRangeJsonConverter() final  OptionalRange paddingSize;
@override@JsonKey() final  String spoofSni;
@override@JsonKey() final  String spoofMethod;

/// Create a copy of SingboxTlsTricks
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$SingboxTlsTricksCopyWith<_SingboxTlsTricks> get copyWith => __$SingboxTlsTricksCopyWithImpl<_SingboxTlsTricks>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$SingboxTlsTricksToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _SingboxTlsTricks&&(identical(other.enableFragment, enableFragment) || other.enableFragment == enableFragment)&&(identical(other.fragmentSize, fragmentSize) || other.fragmentSize == fragmentSize)&&(identical(other.fragmentSleep, fragmentSleep) || other.fragmentSleep == fragmentSleep)&&(identical(other.mixedSniCase, mixedSniCase) || other.mixedSniCase == mixedSniCase)&&(identical(other.enablePadding, enablePadding) || other.enablePadding == enablePadding)&&(identical(other.paddingSize, paddingSize) || other.paddingSize == paddingSize)&&(identical(other.spoofSni, spoofSni) || other.spoofSni == spoofSni)&&(identical(other.spoofMethod, spoofMethod) || other.spoofMethod == spoofMethod));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,enableFragment,fragmentSize,fragmentSleep,mixedSniCase,enablePadding,paddingSize,spoofSni,spoofMethod);
}

@override
String toString() {
    return 'SingboxTlsTricks(enableFragment: $enableFragment, fragmentSize: $fragmentSize, fragmentSleep: $fragmentSleep, mixedSniCase: $mixedSniCase, enablePadding: $enablePadding, paddingSize: $paddingSize, spoofSni: $spoofSni, spoofMethod: $spoofMethod)';
}


}

/// @nodoc
abstract mixin class _$SingboxTlsTricksCopyWith<$Res> implements $SingboxTlsTricksCopyWith<$Res> {
  factory _$SingboxTlsTricksCopyWith(_SingboxTlsTricks value, $Res Function(_SingboxTlsTricks) _then) = __$SingboxTlsTricksCopyWithImpl;
@override @useResult
$Res call({
 bool enableFragment,@OptionalRangeJsonConverter() OptionalRange fragmentSize,@OptionalRangeJsonConverter() OptionalRange fragmentSleep, bool mixedSniCase, bool enablePadding,@OptionalRangeJsonConverter() OptionalRange paddingSize, String spoofSni, String spoofMethod
});




}
/// @nodoc
class __$SingboxTlsTricksCopyWithImpl<$Res>
    implements _$SingboxTlsTricksCopyWith<$Res> {
  __$SingboxTlsTricksCopyWithImpl(this._self, this._then);

  final _SingboxTlsTricks _self;
  final $Res Function(_SingboxTlsTricks) _then;

/// Create a copy of SingboxTlsTricks
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? enableFragment = null,Object? fragmentSize = null,Object? fragmentSleep = null,Object? mixedSniCase = null,Object? enablePadding = null,Object? paddingSize = null,Object? spoofSni = null,Object? spoofMethod = null,}) {
  return _then(_SingboxTlsTricks(
enableFragment: null == enableFragment ? _self.enableFragment : enableFragment // ignore: cast_nullable_to_non_nullable
as bool,fragmentSize: null == fragmentSize ? _self.fragmentSize : fragmentSize // ignore: cast_nullable_to_non_nullable
as OptionalRange,fragmentSleep: null == fragmentSleep ? _self.fragmentSleep : fragmentSleep // ignore: cast_nullable_to_non_nullable
as OptionalRange,mixedSniCase: null == mixedSniCase ? _self.mixedSniCase : mixedSniCase // ignore: cast_nullable_to_non_nullable
as bool,enablePadding: null == enablePadding ? _self.enablePadding : enablePadding // ignore: cast_nullable_to_non_nullable
as bool,paddingSize: null == paddingSize ? _self.paddingSize : paddingSize // ignore: cast_nullable_to_non_nullable
as OptionalRange,spoofSni: null == spoofSni ? _self.spoofSni : spoofSni // ignore: cast_nullable_to_non_nullable
as String,spoofMethod: null == spoofMethod ? _self.spoofMethod : spoofMethod // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

// dart format on
