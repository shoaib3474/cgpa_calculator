import 'package:flutter/material.dart';
import '../services/storage_service.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});
  @override State<SettingsScreen> createState()=>_SettingsScreenState();
}
class _SettingsScreenState extends State<SettingsScreen>{
  late Map<String,double> scale;
  @override void initState(){super.initState();scale=StorageService.instance.loadScale();}
  Future<void> save()async{await StorageService.instance.saveScale(scale);if(mounted)ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content:Text('Grading scale saved')));}
  @override Widget build(BuildContext context)=>Scaffold(
    appBar:AppBar(title:const Text('Settings')),
    body:ListView(padding:const EdgeInsets.all(20),children:[
      const Text('Grading scale',style:TextStyle(fontSize:20,fontWeight:FontWeight.w800)),
      const SizedBox(height:6),
      const Text('Adjust grade points to match your university policy. Changes apply to future calculations.',style:TextStyle(color:Colors.blueGrey)),
      const SizedBox(height:14),
      ...scale.entries.toList().map((entry)=>Padding(padding:const EdgeInsets.only(bottom:9),child:Row(children:[
        SizedBox(width:65,child:Text(entry.key,style:const TextStyle(fontWeight:FontWeight.w800))),
        Expanded(child:TextFormField(key:ValueKey('${entry.key}_${entry.value}'),initialValue:entry.value.toStringAsFixed(2),
          keyboardType:const TextInputType.numberWithOptions(decimal:true),
          decoration:const InputDecoration(isDense:true,contentPadding:EdgeInsets.all(12)),
          onChanged:(v){final d=double.tryParse(v);if(d!=null&&d>=0&&d<=4)scale[entry.key]=d;})),
      ]))),
      const SizedBox(height:12),ElevatedButton(onPressed:save,child:const Text('Save grading scale')),
      const SizedBox(height:28),
      const Text('About GradePoint',style:TextStyle(fontSize:18,fontWeight:FontWeight.w800)),
      const SizedBox(height:8),
      const Text('An offline academic calculator. Your semester data is stored locally on this device. The app does not require an account.'),
      const SizedBox(height:8),
      const Text('Version 1.0.0'),
    ]),
  );
}
