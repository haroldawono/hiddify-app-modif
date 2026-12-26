import 'package:hiddify/zephyr/domain/activation_models.dart';

enum ZephyrSessionStatus { unknown, signedOut, active, blocked }

typedef ZephyrSessionState = ZephyrSession;
typedef ZephyrBlockReason = BlockReason;

class ZephyrSession {
  const ZephyrSession({
    required this.status,
    this.reason,
    this.userId,
    this.sessionId,
    this.ticket,
    this.ticketExpiresAt,
    this.licenseSession,
  });

  final ZephyrSessionStatus status;
  final ZephyrBlockReason? reason;
  final String? userId;
  final String? sessionId;
  final String? ticket;
  final DateTime? ticketExpiresAt;
  final LicenseSession? licenseSession;

  bool get isActive => status == ZephyrSessionStatus.active;
  bool get isBlocked => status == ZephyrSessionStatus.blocked;
  bool get isSignedOut => status == ZephyrSessionStatus.signedOut;
  bool get isUnknown => status == ZephyrSessionStatus.unknown;

  ZephyrSession copyWith({
    ZephyrSessionStatus? status,
    ZephyrBlockReason? reason,
    String? userId,
    String? sessionId,
    String? ticket,
    DateTime? ticketExpiresAt,
    LicenseSession? licenseSession,
  }) {
    return ZephyrSession(
      status: status ?? this.status,
      reason: reason ?? this.reason,
      userId: userId ?? this.userId,
      sessionId: sessionId ?? this.sessionId,
      ticket: ticket ?? this.ticket,
      ticketExpiresAt: ticketExpiresAt ?? this.ticketExpiresAt,
      licenseSession: licenseSession ?? this.licenseSession,
    );
  }

  @override
  String toString() {
    return 'ZephyrSession(status: $status, reason: $reason, userId: $userId)';
  }
}
