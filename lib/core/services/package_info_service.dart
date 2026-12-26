import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:package_info_plus/package_info_plus.dart';

final packageInfoProvider = FutureProvider<PackageInfo>(
  (ref) => PackageInfo.fromPlatform(),
);

String formatAppVersion(PackageInfo info) {
  final buildNumber = info.buildNumber.trim();
  if (buildNumber.isEmpty) return info.version;
  return '${info.version}+$buildNumber';
}
