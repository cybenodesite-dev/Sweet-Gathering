import 'dart:async';
import 'dart:convert';
import 'package:agora_rtc_engine/agora_rtc_engine.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import '../services/app_config.dart';
import '../state/app_state.dart';
import '../design/design_tokens.dart';
import '../widgets/common.dart';

class VoiceRoomsScreen extends StatefulWidget {
  const VoiceRoomsScreen({super.key, required this.state});
  final AppState state;
  @override State<VoiceRoomsScreen> createState() => _VoiceRoomsScreenState();
}
class _VoiceRoomsScreenState extends State<VoiceRoomsScreen> {
  final db = FirebaseDatabase.instanceFor(app: Firebase.app(), databaseURL: 'https://group-afc70-default-rtdb.firebaseio.com').ref('voiceRooms');
  RtcEngine? engine;
  String? joinedRoomId;
  bool muted = false;
  bool reconnecting = false;
  final speaking = <int>{};
  int get agoraUid => (widget.state.currentUser?.id.hashCode.abs() ?? 1) % 1000000000;

  Future<void> createRoom() async {
    final controller = TextEditingController();
    final title = await showDialog<String>(context: context, builder: (c) => AlertDialog(title: const Text('إنشاء غرفة صوتية'), content: TextField(controller: controller, decoration: const InputDecoration(labelText: 'اسم الغرفة')), actions: [TextButton(onPressed: () => Navigator.pop(c), child: const Text('إلغاء')), FilledButton(onPressed: () => Navigator.pop(c, controller.text.trim()), child: const Text('إنشاء'))]));
    if (title == null || title.isEmpty) return;
    final id = 'room${DateTime.now().millisecondsSinceEpoch}';
    await db.child(id).set({'title': title, 'ownerId': widget.state.currentUser!.id, 'ownerName': widget.state.currentUser!.name, 'createdAt': ServerValue.timestamp, 'maxParticipants': 10});
    await join(id);
  }
  Future<void> join(String roomId) async {
    final snap = await db.child(roomId).get();
    if (!snap.exists) return;
    final data = Map<String,dynamic>.from(snap.value as Map);
    final participants = data['participants'] is Map ? Map.from(data['participants'] as Map) : {};
    if (!participants.containsKey(widget.state.currentUser!.id) && participants.length >= 10) {
      if (mounted) showAppMessage(context, 'الغرفة كاملة: الحد الأقصى 10 مشاركين.');
      return;
    }
    final ref = db.child('$roomId/participants/${widget.state.currentUser!.id}');
    await ref.set({'name': widget.state.currentUser!.name, 'muted': muted, 'agoraUid': agoraUid, 'joinedAt': ServerValue.timestamp});
    await ref.onDisconnect().remove();
    setState(() => joinedRoomId = roomId);
    if (AppConfig.agoraConfigured) {
      try { await _joinAgora(roomId); } catch (_) { if (mounted) showAppMessage(context, 'تعذر تشغيل الصوت. تحقق من Agora Token.'); }
    }
  }
  Future<void> _joinAgora(String roomId) async {
    final res = await http.post(Uri.parse(AppConfig.agoraTokenEndpoint), headers: {'Content-Type':'application/json','Authorization':'Bearer ${await FirebaseAuth.instance.currentUser?.getIdToken() ?? ''}'}, body: jsonEncode({'channel': roomId, 'uid': agoraUid}));
    if (res.statusCode != 200) throw Exception('token');
    final token = (jsonDecode(res.body) as Map)['token'].toString();
    engine = createAgoraRtcEngine();
    await engine!.initialize(RtcEngineContext(appId: AppConfig.agoraAppId, channelProfile: ChannelProfileType.channelProfileCommunication));
    engine!.registerEventHandler(RtcEngineEventHandler(
      onConnectionStateChanged: (connection, state, reason) { if (mounted) setState(() => reconnecting = state == ConnectionStateType.connectionStateReconnecting); },
      onAudioVolumeIndication: (connection, speakers, speakerNumber, totalVolume) {
        if (!mounted) return;
        setState(() { speaking..clear()..addAll(speakers.where((s)=>(s.volume??0)>8).map((s)=>s.uid==0?agoraUid:(s.uid??0))); });
      },
    ));
    await engine!.enableAudio();
    await engine!.enableAudioVolumeIndication(interval: 300, smooth: 3, reportVad: true);
    await engine!.joinChannel(token: token, channelId: roomId, uid: agoraUid, options: const ChannelMediaOptions(clientRoleType: ClientRoleType.clientRoleBroadcaster, publishMicrophoneTrack: true, autoSubscribeAudio: true));
  }
  Future<void> leave() async {
    if (joinedRoomId != null) await db.child('$joinedRoomId/participants/${widget.state.currentUser!.id}').remove();
    await engine?.leaveChannel(); await engine?.release(); engine = null;
    if (mounted) setState(() { joinedRoomId = null; speaking.clear(); });
  }
  Future<void> toggleMute() async {
    setState(() => muted = !muted);
    await engine?.muteLocalAudioStream(muted);
    if (joinedRoomId != null) await db.child('$joinedRoomId/participants/${widget.state.currentUser!.id}/muted').set(muted);
  }
  @override void dispose() { unawaited(leave()); super.dispose(); }
  @override Widget build(BuildContext context) {
    final palette = context.palette;
    return Scaffold(backgroundColor: Colors.transparent, appBar: AppBar(title: const Text('الغرف الصوتية')), floatingActionButton: FloatingActionButton.extended(onPressed: createRoom, icon: VectorIcon(GatheringIcon.add, color: palette.onHero), label: const Text('غرفة جديدة')), body: GatheringContentWidth(child: ListView(padding: const EdgeInsets.fromLTRB(18,12,18,110), children: [
      if (!AppConfig.agoraConfigured) Card(child: ListTile(leading: VectorIcon(GatheringIcon.volume, color: palette.warning), title: const Text('وضع اختبار الغرف'), subtitle: const Text('الغرف والحضور يعملان، لكن الصوت الفعلي يحتاج AGORA_APP_ID ورابط توليد Token من Worker. لا نضع App Certificate داخل التطبيق.'))),
      if (reconnecting) const Padding(padding: EdgeInsets.all(12), child: Text('جاري إعادة الاتصال بالصوت…')),
      const SizedBox(height: 14),
      StreamBuilder<DatabaseEvent>(stream: db.onValue, builder: (context, snapshot) {
        final raw = snapshot.data?.snapshot.value;
        if (raw is! Map || raw.isEmpty) return const Card(child: Padding(padding: EdgeInsets.all(24), child: Text('لا توجد غرف الآن. أنشئ أول غرفة صوتية.', textAlign: TextAlign.center)));
        final rooms = raw.entries.toList();
        return Column(children: [for (final entry in rooms) _roomCard(entry.key.toString(), Map<String,dynamic>.from(entry.value as Map))]);
      }),
    ])));
  }
  Widget _roomCard(String id, Map<String,dynamic> room) {
    final palette = context.palette;
    final participants = room['participants'] is Map ? Map<String,dynamic>.from(room['participants'] as Map) : <String,dynamic>{};
    final joined = joinedRoomId == id;
    final canManage = room['ownerId'] == widget.state.currentUser?.id || widget.state.isAdmin;
    return Card(margin: const EdgeInsets.only(bottom: 14), child: Padding(padding: const EdgeInsets.all(16), child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      Row(children: [VectorIcon(GatheringIcon.volume, color: palette.primary), const SizedBox(width: 9), Expanded(child: Text(room['title']?.toString() ?? 'غرفة صوتية', style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800))), Text('${participants.length}/10')]),
      const SizedBox(height: 6), Text('صاحب الغرفة: ${room['ownerName'] ?? ''}', style: TextStyle(color: palette.muted)),
      const SizedBox(height: 12),
      Wrap(spacing: 8, runSpacing: 8, children: [for (final p in participants.values) Builder(builder: (_) { final m = Map<String,dynamic>.from(p as Map); final active = speaking.contains(m['agoraUid']); return Chip(avatar: VectorIcon(m['muted']==true?GatheringIcon.lock:GatheringIcon.volume, size: 16, color: active?palette.success:palette.primary), label: Text('${m['name'] ?? 'مشارك'}${active?' • يتحدث':''}'), side: BorderSide(color: active?palette.success:palette.border, width: active?2:1)); })]),
      const SizedBox(height: 14),
      Row(children: [
        Expanded(child: FilledButton(onPressed: joined ? leave : () => join(id), child: Text(joined ? 'خروج' : participants.length>=10 ? 'الغرفة كاملة' : 'دخول'))),
        if (joined) ...[const SizedBox(width: 10), OutlinedButton.icon(onPressed: toggleMute, icon: VectorIcon(GatheringIcon.volume, color: palette.primary), label: Text(muted?'إلغاء الكتم':'كتم'))],
        if (canManage) IconButton(tooltip: 'إغلاق الغرفة', onPressed: () async { if (joined) await leave(); await db.child(id).remove(); }, icon: VectorIcon(GatheringIcon.close, color: palette.danger)),
      ]),
    ])));
  }
}
