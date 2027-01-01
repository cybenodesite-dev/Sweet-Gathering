import 'package:flutter_test/flutter_test.dart';
import 'package:sweet_gathering/services/update_service.dart';
void main(){test('version comparison',(){expect(UpdateService.isNewer('v0.4.0','0.3.1'),isTrue);expect(UpdateService.isNewer('v0.4.0','0.4.0'),isFalse);expect(UpdateService.isNewer('v0.3.9','0.4.0'),isFalse);});}
