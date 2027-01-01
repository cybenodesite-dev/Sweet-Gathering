import 'dart:io';
import 'package:http/http.dart' as http;
import 'app_config.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'dart:convert';

class SupabaseStorageService {
  bool get configured => AppConfig.supabaseConfigured;
  Future<String> uploadImage({required File file, required String ownerId, required String folder}) async {
    if (!configured) throw StateError('Supabase غير مربوط بعد. أضف SUPABASE_URL وSUPABASE_ANON_KEY وقت البناء.');
    final ext = file.path.split('.').last.toLowerCase();
    final safeExt = ['jpg','jpeg','png','webp'].contains(ext) ? ext : 'jpg';
    final path = '$folder/$ownerId/${DateTime.now().millisecondsSinceEpoch}.$safeExt';
    final idToken = await FirebaseAuth.instance.currentUser?.getIdToken();
    if (AppConfig.mediaUploadEndpoint.startsWith('https://') && idToken != null) {
      final uploadUri = Uri.parse(AppConfig.mediaUploadEndpoint).replace(queryParameters: {'folder': folder, 'ext': safeExt});
      final uploadRes = await http.post(uploadUri, headers: {'Authorization': 'Bearer $idToken', 'Content-Type': safeExt == 'png' ? 'image/png' : safeExt == 'webp' ? 'image/webp' : 'image/jpeg'}, body: await file.readAsBytes());
      if (uploadRes.statusCode < 200 || uploadRes.statusCode >= 300) throw Exception('فشل رفع الصورة (${uploadRes.statusCode})');
      return (jsonDecode(uploadRes.body) as Map)['url'].toString();
    }
    final base = AppConfig.supabaseUrl.replaceAll(RegExp(r'/$'), '');
    final uri = Uri.parse('$base/storage/v1/object/${AppConfig.supabaseBucket}/$path');
    final res = await http.post(uri, headers: {
      'apikey': AppConfig.supabaseAnonKey,
      'Authorization': 'Bearer ${AppConfig.supabaseAnonKey}',
      'Content-Type': safeExt == 'png' ? 'image/png' : safeExt == 'webp' ? 'image/webp' : 'image/jpeg',
      'x-upsert': 'false',
    }, body: await file.readAsBytes());
    if (res.statusCode < 200 || res.statusCode >= 300) throw Exception('فشل رفع الصورة (${res.statusCode})');
    return '$base/storage/v1/object/public/${AppConfig.supabaseBucket}/$path';
  }
}
