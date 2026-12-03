enum DeviceStatus { online, offline }

/// A paired piggy-bank (ESP32 cofrinho) belonging to a child.
class Device {
  const Device({
    required this.id,
    required this.childId,
    required this.name,
    required this.status,
    this.batteryPercent,
    this.firmwareVersion,
    this.lastSyncAt,
    this.deviceCode,
    this.volumePercent = 70,
    this.brightnessPercent = 45,
  });

  final String id;
  final String childId;
  final String name;
  final DeviceStatus status;
  final int? batteryPercent;
  final String? firmwareVersion;
  final DateTime? lastSyncAt;

  /// Human identifier like "MDH-2381".
  final String? deviceCode;

  final int volumePercent;
  final int brightnessPercent;

  bool get isOnline => status == DeviceStatus.online;
}

/// Result of claiming the 6-digit code the piggy-bank shows on its screen.
///
/// The responsible adult types the code; the backend links it to the child and
/// answers with who was linked. No token passes through the app: the device
/// fetches its own, with a secret only it knows (RFC 8628 device flow).
class PairingClaim {
  const PairingClaim({required this.childId, required this.childName});

  final String childId;
  final String childName;
}
