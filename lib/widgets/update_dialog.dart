import 'package:flutter/material.dart';
import '../services/update_service.dart';
import 'common.dart';

Future<void> checkForUpdates(BuildContext context,{bool manual=false}) async {
  final service=UpdateService();
  try{
    final update=await service.check();
    if(!context.mounted)return;
    if(update==null){if(manual)showAppMessage(context,'التطبيق محدث لآخر إصدار.');return;}
    await showDialog<void>(context:context,barrierDismissible:false,builder:(_)=>_UpdateDialog(service:service,update:update));
  }catch(_){if(manual&&context.mounted)showAppMessage(context,'تعذر فحص التحديثات. اتأكد من النت وحاول تاني.');}
}
class _UpdateDialog extends StatefulWidget{
  const _UpdateDialog({required this.service,required this.update});
  final UpdateService service; final AppUpdate update;
  @override State<_UpdateDialog> createState()=>_UpdateDialogState();
}
class _UpdateDialogState extends State<_UpdateDialog>{
  double? progress; String? error;
  Future<void> start()async{
    setState((){progress=0;error=null;});
    try{
      await widget.service.downloadAndInstall(widget.update,onProgress:(p){if(mounted)setState(()=>progress=p);});
      if(mounted)Navigator.pop(context);
    }catch(e){if(mounted)setState((){progress=null;error=e.toString().replaceFirst('Exception: ','');});}
  }
  @override Widget build(BuildContext context)=>AlertDialog(
    title:Text('في تحديث جديد ${widget.update.version}'),
    content:SingleChildScrollView(child:Column(mainAxisSize:MainAxisSize.min,crossAxisAlignment:CrossAxisAlignment.stretch,children:[
      Text(widget.update.notes.isEmpty?'إصدار جديد من اللمة الحلوة جاهز.':widget.update.notes),
      const SizedBox(height:14),
      const Text('التحديث هينزل داخل التطبيق ويفتح مثبت Android تلقائيًا. ضغطة تأكيد التثبيت الأخيرة إلزامية من Android لغير تطبيقات النظام وPlay، ولا يمكن تجاوزها.'),
      if(progress!=null)...[const SizedBox(height:18),LinearProgressIndicator(value:progress),const SizedBox(height:8),Text('جاري التنزيل ${(progress!*100).toStringAsFixed(0)}%')],
      if(error!=null)...[const SizedBox(height:14),Text(error!,style:TextStyle(color:Theme.of(context).colorScheme.error))],
    ])),
    actions:[
      TextButton(onPressed:progress==null?()=>Navigator.pop(context):null,child:const Text('بعدين')),
      FilledButton(onPressed:progress==null?start:null,child:Text(progress==null?'تنزيل وتثبيت':'جاري التنزيل…')),
    ],
  );
}
