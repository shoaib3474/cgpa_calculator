import 'package:flutter/material.dart';
import '../models/semester.dart';
import '../services/storage_service.dart';
import '../services/calculation_service.dart';

class HistoryScreen extends StatefulWidget {
  const HistoryScreen({super.key});
  @override State<HistoryScreen> createState()=>_HistoryScreenState();
}
class _HistoryScreenState extends State<HistoryScreen>{
  List<SemesterRecord> records=[];
  @override void initState(){super.initState();load();}
  void load()=>setState(()=>records=StorageService.instance.loadSemesters());
  double get cgpa=>records.isEmpty?0:CalculationService.weightedCgpa(records.map((r)=>(gpa:r.gpa,credits:r.credits)));
  Future<void> remove(SemesterRecord r)async{
    records.removeWhere((e)=>e.id==r.id);await StorageService.instance.saveSemesters(records);load();
  }
  @override Widget build(BuildContext context)=>Scaffold(
    appBar:AppBar(title:const Text('CGPA & history')),
    body:ListView(padding:const EdgeInsets.all(20),children:[
      Container(padding:const EdgeInsets.all(22),decoration:BoxDecoration(color:const Color(0xFF14213D),borderRadius:BorderRadius.circular(20)),
        child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
          const Text('Cumulative GPA',style:TextStyle(color:Colors.white70)),
          const SizedBox(height:6),Text(records.isEmpty?'—':cgpa.toStringAsFixed(2),style:const TextStyle(color:Colors.white,fontSize:38,fontWeight:FontWeight.w900)),
          Text('${records.length} semesters recorded',style:const TextStyle(color:Colors.white70))
        ])),
      const SizedBox(height:20),
      const Text('Semester records',style:TextStyle(fontWeight:FontWeight.w800,fontSize:18)),
      const SizedBox(height:10),
      if(records.isEmpty)const Padding(padding:EdgeInsets.all(24),child:Text('No saved semesters yet.',textAlign:TextAlign.center))
      else ...records.map((r)=>Card(child:ListTile(
        title:Text(r.name,style:const TextStyle(fontWeight:FontWeight.w700)),
        subtitle:Text('${r.credits.toStringAsFixed(1)} credit hours • ${r.createdAt.toLocal().toString().split(' ').first}'),
        trailing:Row(mainAxisSize:MainAxisSize.min,children:[
          Text(r.gpa.toStringAsFixed(2),style:const TextStyle(fontWeight:FontWeight.w800,color:Color(0xFF3157D5),fontSize:17)),
          IconButton(tooltip:'Delete',icon:const Icon(Icons.delete_outline),onPressed:()=>remove(r))
        ]),
      ))),
    ]),
  );
}
