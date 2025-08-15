import 'package:bluetooth_comm/utils/constants.dart';

class ErrorHandler {
  // 生成校验和
  static String generateChecksum(String data) {
    int sum = 0;
    for (var char in data.codeUnits) {
      sum += char;
    }
    return sum.toRadixString(16).padLeft(4, '0').substring(0, 4);
  }

  // 验证校验和
  static bool validateChecksum(String data) {
    if (data.length < AppConstants.checksumLength + AppConstants.headerLength) {
      return false;
    }

    final header = data.substring(0, AppConstants.headerLength);
    final receivedChecksum = data.substring(
      AppConstants.headerLength,
      AppConstants.headerLength + AppConstants.checksumLength,
    );
    final payload = data.substring(
      AppConstants.headerLength + AppConstants.checksumLength,
    );

    final calculatedChecksum = generateChecksum(header + payload);
    return receivedChecksum == calculatedChecksum.substring(0, 4);
  }

  // 封装数据（添加校验和）
  static String packageData(String data) {
    final header = DateTime.now().millisecondsSinceEpoch
        .toRadixString(16)
        .padLeft(8, '0')
        .substring(0, 4);
    final checksum = generateChecksum(header + data).substring(0, 4);
    return '$header$checksum$data';
  }

  // 解封装数据（验证校验和）
  static String? unpackData(String packagedData) {
    if (!validateChecksum(packagedData)) {
      return null;
    }
    return packagedData.substring(
      AppConstants.headerLength + AppConstants.checksumLength,
    );
  }
}
