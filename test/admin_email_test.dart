import 'package:flutter_test/flutter_test.dart';
import 'package:sweet_gathering/models/models.dart';
void main(){test('CybeNode email is admin',(){expect(isAdminEmail('cybenode.site@gmail.com'),isTrue);expect(isAdminEmail(' CYBENODE.SITE@GMAIL.COM '),isTrue);expect(isAdminEmail('other@gmail.com'),isFalse);});}
