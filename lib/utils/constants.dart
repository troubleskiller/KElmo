class AppConstants {
  static const String appName = "蓝牙通信助手";
  static const String serviceUuid = "6E400001-B5A3-F393-E0A9-E50E24DCCA9E";
  static const String txCharacteristicUuid =
      "6E400002-B5A3-F393-E0A9-E50E24DCCA9E";
  static const String rxCharacteristicUuid =
      "6E400003-B5A3-F393-E0A9-E50E24DCCA9E";

  // 错误处理相关常量
  static const int maxRetryCount = 3;
  static const int checksumLength = 2;
  static const int headerLength = 4;
}
