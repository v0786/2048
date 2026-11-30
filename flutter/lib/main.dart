import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'game.dart';

void main() => runApp(const MaterialApp(debugShowCheckedModeBanner:false, home: Puzzle()));
class Puzzle extends StatefulWidget {
  const Puzzle({super.key});
  @override State<Puzzle> createState()=>_PuzzleState();
}
class _PuzzleState extends State<Puzzle> {
  final game=Game(); SharedPreferences? prefs; Offset drag=Offset.zero; bool ready=false;
  @override void initState(){super.initState();load();}
  Future<void> load() async {
    final p=await SharedPreferences.getInstance(); if(!mounted)return;
    setState((){prefs=p; final b=p.getStringList('board')?.map(int.tryParse).toList();
      if(b!=null && b.length==16 && b.every((v)=>v!=null && v>=0) && b.any((v)=>v!=0)){game.board=b.cast<int>();game.score=p.getInt('score')??0;}
      game.best=p.getInt('best')??0;ready=true;});
  }
  void save(){prefs?.setStringList('board',game.board.map((v)=>'$v').toList());prefs?.setInt('score',game.score);prefs?.setInt('best',game.best);}
  void action(VoidCallback f){if(!ready)return;setState(f);save();}
  Color tile(int n)=> switch(n){0=>const Color(0xffcdc1b4),2=>const Color(0xffeee4da),4=>const Color(0xffede0c8),8=>const Color(0xfff2b179),16=>const Color(0xfff59563),32=>const Color(0xfff67c5f),64=>const Color(0xfff65e3b),_=>const Color(0xffb98a25)};
  @override Widget build(BuildContext context)=>Scaffold(backgroundColor:const Color(0xfffaf8ef),body:SafeArea(child:Center(child:SingleChildScrollView(child:ConstrainedBox(constraints:const BoxConstraints(maxWidth:480),child:Padding(padding:const EdgeInsets.all(20),child:Column(children:[
    const Text('2048',style:TextStyle(fontSize:64,fontWeight:FontWeight.w900,color:Color(0xff776e65))),
    Text('Score: ${game.score}     Best: ${game.best}',style:const TextStyle(fontSize:20)),
    const SizedBox(height:20),
    GestureDetector(onPanStart:(_)=>drag=Offset.zero,onPanUpdate:(d)=>drag+=d.delta,onPanEnd:(_){if(drag.distance<24)return;final d=drag.dx.abs()>drag.dy.abs()?(drag.dx>0?Direction.right:Direction.left):(drag.dy>0?Direction.down:Direction.up);action(()=>game.move(d));},child:AspectRatio(aspectRatio:1,child:Container(padding:const EdgeInsets.all(8),decoration:BoxDecoration(color:const Color(0xffbbada0),borderRadius:BorderRadius.circular(12)),child:GridView.count(crossAxisCount:4,physics:const NeverScrollableScrollPhysics(),mainAxisSpacing:8,crossAxisSpacing:8,children:[for(final n in game.board) AnimatedContainer(duration:const Duration(milliseconds:120),decoration:BoxDecoration(color:tile(n),borderRadius:BorderRadius.circular(8)),alignment:Alignment.center,child: FittedBox(fit:BoxFit.scaleDown,child:Text(n==0?'':'$n',style:TextStyle(fontSize:32,fontWeight:FontWeight.bold,color:n<=4?const Color(0xff776e65):Colors.white))))])))),
    const SizedBox(height:16),Text(game.over?'Game over — try again!':game.board.any((v)=>v>=2048)?'2048 reached! Keep going.':'Swipe to merge matching tiles.'),
    Row(mainAxisAlignment:MainAxisAlignment.center,children:[TextButton(onPressed:ready&&game.previous!=null?()=>action(game.undo):null,child:const Text('Undo')),TextButton(onPressed:ready?()=>action(game.restart):null,child:const Text('New game'))]),
  ])))))));
}
