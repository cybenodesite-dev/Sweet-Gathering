import 'dart:convert';
import 'dart:io';
import 'package:crypto/crypto.dart';
import 'package:http/http.dart' as http;
import 'package:flutter/services.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:path_provider/path_provider.dart';

class AppUpdate {
  const AppUpdate({required this.version, required this.notes, required this.apkUrl, required this.releaseUrl, this.sha256 = ''});
  final String version; final String notes; final String apkUrl; final String releaseUrl; final String sha256;
}

class UpdateService {
  static const _api = 'https://api.github.com/repos/cybenodesite-dev/Sweet-Gathering/releases/latest';
  static List<int> parseVersion(String v) => v.replaceFirst(RegExp(r'^v'), '').split('+').first.split('-').first.split('.').map((e) => int.tryParse(e) ?? 0).toList();
  static bool isNewer(String latest, String current) {
    final a = parseVersion(latest), b = parseVersion(current);
    for (var i = 0; i < 3; i++) { final x=i<a.length?a[i]:0,y=i<b.length?b[i]:0; if(x!=y)return x>y; }
    return false;
  }
  Future<AppUpdate?> check() async {
    final info = await PackageInfo.fromPlatform();
    final res = await http.get(Uri.parse(_api), headers: {'Accept':'application/vnd.github+json','User-Agent':'SweetGathering/${info.version}'});
    if (res.statusCode != 200) throw Exception('GitHub ${res.statusCode}');
    final json = jsonDecode(res.body) as Map<String, dynamic>;
    final tag = (json['tag_name'] ?? '').toString();
    if (!isNewer(tag, info.version)) return null;
    final assets=(json['assets'] as List? ?? []).whereType<Map>().toList();
    final apk=assets.firstWhere((a)=>(a['name']??'').toString().toLowerCase().endsWith('.apk'),orElse:()=>{});
    final url=(apk['browser_download_url']??'').toString(); if(url.isEmpty)return null;
    var digest=(apk['digest']??'').toString();
    if(digest.isEmpty){
      final shaAsset=assets.firstWhere((a)=>(a['name']??'').toString().toLowerCase().contains('sha256'),orElse:()=>{});
      final shaUrl=(shaAsset['browser_download_url']??'').toString();
      if(shaUrl.isNotEmpty){ try{ final r=await http.get(Uri.parse(shaUrl)); digest=RegExp(r'[a-fA-F0-9]{64}').firstMatch(r.body)?.group(0)??''; }catch(_){} }
    }
    return AppUpdate(version:tag,notes:(json['body']??'').toString(),apkUrl:url,releaseUrl:(json['html_url']??'').toString(),sha256:digest.replaceFirst('sha256:','').toLowerCase());
  }
  Future<File> download(AppUpdate update,{required void Function(double progress) onProgress}) async {
    final dir=await getTemporaryDirectory();
    final file=File('${dir.path}/sweet-gathering-${update.version}.apk');
    final client=http.Client();
    try{
      final response=await client.send(http.Request('GET',Uri.parse(update.apkUrl)));
      if(response.statusCode!=200) throw Exception('فشل التنزيل ${response.statusCode}');
      final total=response.contentLength??0; var received=0;
      final sink=file.openWrite();
      await for(final chunk in response.stream){ sink.add(chunk); received+=chunk.length; if(total>0)onProgress(received/total); }
      await sink.close();
    } finally { client.close(); }
    if(update.sha256.isNotEmpty){
      final actual=(await sha256.bind(file.openRead()).first).toString();
      if(actual!=update.sha256){ await file.delete(); throw Exception('فشل التحقق من سلامة ملف التحديث.'); }
    }
    onProgress(1);
    return file;
  }
  Future<void> downloadAndInstall(AppUpdate update,{required void Function(double progress) onProgress}) async {
    const channel=MethodChannel('sweet_gathering/installer');
    final canInstall=await channel.invokeMethod<bool>('canInstall') ?? false;
    if(!canInstall){ await channel.invokeMethod('openInstallSettings'); throw Exception('فعّل سماح تثبيت التطبيقات من اللمة الحلوة في إعدادات Android، ثم اضغط تنزيل وتثبيت تاني.'); }
    final file=await download(update,onProgress:onProgress);
    await channel.invokeMethod('installApk',{'path':file.path});
  }
}
