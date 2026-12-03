import '../../../../core/typedefs.dart';
import '../../../../core/utils/json_parse.dart';
import '../../domain/entities/device.dart';

class DeviceModel extends Device {
  const DeviceModel({
    required super.id,
    required super.childId,
    required super.name,
    required super.status,
    super.batteryPercent,
    super.firmwareVersion,
    super.lastSyncAt,
    super.deviceCode,
    super.volumePercent,
    super.brightnessPercent,
  });

  factory DeviceModel.fromJson(DataMap json) {
    final statusStr = JsonParse.str(json, ['status', 'situacao']).toLowerCase();
    return DeviceModel(
      id: JsonParse.str(json, ['id', '_id']),
      childId: JsonParse.str(json, ['childId', 'criancaId', 'crianca_id']),
      name: JsonParse.str(json, ['apelido', 'nome', 'name'], fallback: 'Cofrinho'),
      status: statusStr == 'online'
          ? DeviceStatus.online
          : DeviceStatus.offline,
      batteryPercent:
          JsonParse.intOrNull(json, ['batteryPercent', 'bateria', 'battery']),
      firmwareVersion:
          JsonParse.pick(json, ['firmwareVersion', 'versao', 'version'])
              ?.toString(),
      lastSyncAt: JsonParse.date(
          json, ['lastSyncAt', 'ultimaSincronia', 'lastSync']),
      deviceCode:
          JsonParse.pick(json, ['deviceCode', 'codigo', 'code', 'identificador'])
              ?.toString(),
      volumePercent:
          JsonParse.intOrNull(json, ['volumePercent', 'volume']) ?? 70,
      brightnessPercent:
          JsonParse.intOrNull(json, ['brightnessPercent', 'brilho']) ?? 45,
    );
  }
}

class PairingClaimModel extends PairingClaim {
  const PairingClaimModel({required super.childId, required super.childName});

  factory PairingClaimModel.fromJson(DataMap json) {
    return PairingClaimModel(
      childId: JsonParse.str(json, ['criancaId', 'childId']),
      childName: JsonParse.str(json, ['nomeCrianca', 'childName'],
          fallback: 'a criança'),
    );
  }
}
