import 'package:flutter/material.dart';
import '../models/semester.dart';
import '../services/storage_service.dart';
import '../services/calculation_service.dart';
import '../widgets/summary_card.dart';
import 'gpa_screen.dart';
import 'history_screen.dart';
import 'settings_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});
  @override State<HomeScreen> createState() => _HomeScreenState();
}
class _HomeScreenState extends State<HomeScreen> {
  List<SemesterRecord> records = [];
  @override void initState() { super.initState(); _refresh(); }
  void _refresh() { setState(() => records = StorageService.instance.loadSemesters()); }
  double get cgpa {
    if (records.isEmpty) return 0;
    return CalculationService.weightedCgpa(records.map((r) => (gpa:r.gpa, credits:r.credits)));
  }
  Future<void> _open(Widget page) async {
    await Navigator.push(context, MaterialPageRoute(builder: (_) => page));
    _refresh();
  }
  @override Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('GradePoint'), actions: [
      IconButton(tooltip:'Settings', onPressed:()=>_open(const SettingsScreen()), icon:const Icon(Icons.tune_rounded))
    ]),
    body: RefreshIndicator(
      onRefresh: () async => _refresh(),
      child: ListView(padding: const EdgeInsets.fromLTRB(20, 8, 20, 28), children: [
        const Text('Your academic journey,\\nmade simpler.', style: TextStyle(fontSize: 27, height:1.18, fontWeight:FontWeight.w800, color:Color(0xFF14213D))),
        const SizedBox(height:8),
        Text('Track your semester performance in one place.', style: TextStyle(color:Colors.blueGrey.shade600)),
        const SizedBox(height:22),
        SummaryCard(label:'Current cumulative GPA', value:records.isEmpty?'—':cgpa.toStringAsFixed(2), icon:Icons.school_rounded),
        const SizedBox(height:20),
        Row(children: [
          Expanded(child:_ActionTile(icon:Icons.calculate_rounded,title:'Calculate GPA',subtitle:'Add subjects and grades',onTap:()=>_open(const GpaScreen()))),
          const SizedBox(width:12),
          Expanded(child:_ActionTile(icon:Icons.stacked_line_chart_rounded,title:'CGPA history',subtitle:'Review semesters',onTap:()=>_open(const HistoryScreen()))),
        ]),
        const SizedBox(height:25),
        Row(mainAxisAlignment:MainAxisAlignment.spaceBetween, children: [
          const Text('Recent semesters',style:TextStyle(fontSize:18,fontWeight:FontWeight.w800)),
          TextButton(onPressed:()=>_open(const HistoryScreen()),child:const Text('View all'))
        ]),
        if(records.isEmpty)
          Container(padding:const EdgeInsets.all(22), decoration:BoxDecoration(color:Colors.white,borderRadius:BorderRadius.circular(18),border:Border.all(color:const Color(0xFFE8ECF5))),
            child:const Column(children:[Icon(Icons.auto_awesome_outlined,size:34,color:Color(0xFF3157D5)),SizedBox(height:9),Text('Your results will appear here',style:TextStyle(fontWeight:FontWeight.w700)),SizedBox(height:4),Text('Calculate your first semester GPA to get started.',textAlign:TextAlign.center,style:TextStyle(color:Colors.blueGrey))]))
        else
          ...records.reversed.take(3).map((r)=>Padding(padding:const EdgeInsets.only(bottom:9),child:ListTile(
            tileColor:Colors.white,shape:RoundedRectangleBorder(borderRadius:BorderRadius.circular(16),side:const BorderSide(color:Color(0xFFE8ECF5))),
            title:Text(r.name,style:const TextStyle(fontWeight:FontWeight.w700)),subtitle:Text('${r.credits.toStringAsFixed(1)} credit hours'),
            trailing:Text(r.gpa.toStringAsFixed(2),style:const TextStyle(fontWeight:FontWeight.w800,fontSize:18,color:Color(0xFF3157D5))),
          ))),
      ]),
    ),
  );
}
class _ActionTile extends StatelessWidget {
  final IconData icon; final String title,subtitle; final VoidCallback onTap;
  const _ActionTile({required this.icon,required this.title,required this.subtitle,required this.onTap});
  @override Widget build(BuildContext context)=>Material(
    color:Colors.white,borderRadius:BorderRadius.circular(18),
    child: InkWell(onTap:onTap,borderRadius:BorderRadius.circular(18),
      child: Container(padding:const EdgeInsets.all(15),decoration:BoxDecoration(borderRadius:BorderRadius.circular(18),border:Border.all(color:const Color(0xFFE8ECF5))),
        child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
          Icon(icon,color:const Color(0xFF3157D5),size:26),const SizedBox(height:15),
          Text(title,style:const TextStyle(fontWeight:FontWeight.w800)),const SizedBox(height:4),
          Text(subtitle,style:const TextStyle(fontSize:11,color:Colors.blueGrey))
        ]))),
  );
}
