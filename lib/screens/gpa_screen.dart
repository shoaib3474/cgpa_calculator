import 'package:flutter/material.dart';
import '../models/subject.dart';
import '../models/semester.dart';
import '../services/calculation_service.dart';
import '../services/storage_service.dart';

class GpaScreen extends StatefulWidget {
  const GpaScreen({super.key});
  @override State<GpaScreen> createState()=>_GpaScreenState();
}
class _GpaScreenState extends State<GpaScreen> {
  final semesterCtrl=TextEditingController(text:'Semester 1');
  final nameCtrl=TextEditingController();
  final creditCtrl=TextEditingController(text:'3');
  final subjects=<Subject>[];
  late Map<String,double> scale;
  String grade='A';
  double? result;
  String? error;
  @override void initState(){super.initState();scale=StorageService.instance.loadScale();grade=scale.keys.first;}
  @override void dispose(){semesterCtrl.dispose();nameCtrl.dispose();creditCtrl.dispose();super.dispose();}
  void addSubject(){
    final name=nameCtrl.text.trim(); final credits=double.tryParse(creditCtrl.text);
    if(name.isEmpty||credits==null||credits<=0||credits>10){setState(()=>error='Enter a subject name and valid credit hours (0–10).');return;}
    setState(()=>subjects.add(Subject(name:name,creditHours:credits,grade:grade)));
    nameCtrl.clear();creditCtrl.text='3';error=null;result=null;
  }
  Future<void> calculate() async {
    try{
      final gpa=CalculationService.weightedGpa(subjects,scale);
      final credits=subjects.fold<double>(0,(s,e)=>s+e.creditHours);
      final record=SemesterRecord(id:DateTime.now().microsecondsSinceEpoch.toString(),
        name:semesterCtrl.text.trim().isEmpty?'Semester':semesterCtrl.text.trim(),
        gpa:gpa,credits:credits,createdAt:DateTime.now(),subjects:List.of(subjects));
      final all=StorageService.instance.loadSemesters()..removeWhere((e)=>e.name==record.name)..add(record);
      await StorageService.instance.saveSemesters(all);
      if(mounted)setState(()=>result=gpa);
    }catch(e){setState(()=>error=e.toString().replaceFirst('Invalid argument(s): ',''));}
  }
  @override Widget build(BuildContext context)=>Scaffold(
    appBar:AppBar(title:const Text('GPA calculator')),
    body:ListView(padding:const EdgeInsets.all(20),children:[
      TextField(controller:semesterCtrl,decoration:const InputDecoration(labelText:'Semester name',prefixIcon:Icon(Icons.calendar_month))),
      const SizedBox(height:18),
      const Text('Add subjects',style:TextStyle(fontSize:18,fontWeight:FontWeight.w800)),
      const SizedBox(height:12),
      TextField(controller:nameCtrl,decoration:const InputDecoration(labelText:'Subject name',hintText:'e.g. Programming Fundamentals')),
      const SizedBox(height:10),
      Row(children:[
        Expanded(child:TextField(controller:creditCtrl,keyboardType:const TextInputType.numberWithOptions(decimal:true),decoration:const InputDecoration(labelText:'Credit hours'))),
        const SizedBox(width:10),
        Expanded(child:DropdownButtonFormField<String>(initialValue:grade,decoration:const InputDecoration(labelText:'Grade'),
          items:scale.keys.map((g)=>DropdownMenuItem(value:g,child:Text(g))).toList(),onChanged:(v){if(v!=null)setState(()=>grade=v);})),
      ]),
      const SizedBox(height:12),
      OutlinedButton.icon(onPressed:addSubject,icon:const Icon(Icons.add),label:const Text('Add subject')),
      if(error!=null)Padding(padding:const EdgeInsets.only(top:10),child:Text(error!,style:const TextStyle(color:Colors.red))),
      const SizedBox(height:18),
      ...subjects.asMap().entries.map((entry)=>Card(child:ListTile(
        title:Text(entry.value.name,style:const TextStyle(fontWeight:FontWeight.w700)),
        subtitle:Text('${entry.value.creditHours} credits • Grade ${entry.value.grade}'),
        trailing:IconButton(icon:const Icon(Icons.delete_outline,color:Colors.red),onPressed:()=>setState(()=>subjects.removeAt(entry.key))),
      ))),
      const SizedBox(height:18),
      ElevatedButton(onPressed:calculate,child:const Text('Calculate and save GPA')),
      if(result!=null)Container(margin:const EdgeInsets.only(top:18),padding:const EdgeInsets.all(20),
        decoration:BoxDecoration(color:const Color(0xFFEAF0FF),borderRadius:BorderRadius.circular(18)),
        child:Column(children:[const Text('Your semester GPA'),Text(result!.toStringAsFixed(2),style:const TextStyle(fontSize:40,fontWeight:FontWeight.w900,color:Color(0xFF3157D5)))])),
    ]),
  );
}
