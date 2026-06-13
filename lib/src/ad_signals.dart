enum AdSignalKey {
  idfv('idfv'),
  idfa('idfa'),
  androidId('androidId'),
  oaid('oaid'),
  userAgent('userAgent'),
  packageName('packageName'),
  ipAddress('ipAddress');

  const AdSignalKey(this.nativeName);

  final String nativeName;
}

enum AdSignalPermission {
  tracking('tracking');

  const AdSignalPermission(this.nativeName);

  final String nativeName;
}

class AdSignals {
  const AdSignals({
    this.idfv,
    this.idfa,
    this.androidId,
    this.oaid,
    this.userAgent,
    this.packageName,
    this.ipAddress,
  });

  factory AdSignals.fromMap(Map<String, Object?> map) {
    return AdSignals(
      idfv: _string(map['idfv']),
      idfa: _string(map['idfa']),
      androidId: _string(map['androidId']),
      oaid: _string(map['oaid']),
      userAgent: _string(map['userAgent']),
      packageName: _string(map['packageName']),
      ipAddress: _string(map['ipAddress']),
    );
  }

  final String? idfv;
  final String? idfa;
  final String? androidId;
  final String? oaid;
  final String? userAgent;
  final String? packageName;
  final String? ipAddress;

  Map<String, Object?> toMap() {
    return <String, Object?>{
      'idfv': idfv,
      'idfa': idfa,
      'androidId': androidId,
      'oaid': oaid,
      'userAgent': userAgent,
      'packageName': packageName,
      'ipAddress': ipAddress,
    };
  }
}

String? _string(Object? value) {
  if (value == null) {
    return null;
  }
  final text = value.toString();
  return text.isEmpty ? null : text;
}
