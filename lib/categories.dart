import 'package:flutter/material.dart';
import 'services/firestore_repository.dart';

class CategoriesPage extends StatefulWidget {
  const CategoriesPage({super.key});
  @override
  State<CategoriesPage> createState() => _CategoriesPageState();
}

class _CategoriesPageState extends State<CategoriesPage> with SingleTickerProviderStateMixin {
  late final TabController _tabs;
  static const blue = Color(0xFF164489);
  @override
  void initState(){super.initState();_tabs=TabController(length:2,vsync:this);}
  @override
  void dispose(){_tabs.dispose();super.dispose();}

  @override
  Widget build(BuildContext context)=>Scaffold(
    backgroundColor:const Color(0xFFF5F7FB),
    appBar:AppBar(title:const Text('Government Directory'),backgroundColor:blue,foregroundColor:Colors.white,
      bottom:TabBar(controller:_tabs,tabs:const[Tab(text:'Services'),Tab(text:'Schemes')],indicatorColor:Colors.white,labelColor:Colors.white,unselectedLabelColor:Colors.white70)),
    body:TabBarView(controller:_tabs,children:[
      _liveList('services',false),_liveList('schemes',true),
    ]),
  );

  Widget _liveList(String collection,bool scheme)=>StreamBuilder<List<Map<String,dynamic>>>(
    stream:FirestoreRepository.instance.watchCollection(collection,activeOnly:true),
    builder:(context,snap){
      if(snap.hasError)return Center(child:Text('Unable to load ${scheme?'schemes':'services'}: ${snap.error}'));
      if(!snap.hasData)return const Center(child:CircularProgressIndicator());
      final items=snap.data!;
      if(items.isEmpty)return Center(child:Text('No active ${scheme?'schemes':'services'} are available yet.'));
      return ListView.separated(padding:const EdgeInsets.all(16),itemCount:items.length,separatorBuilder:(_, _)=>const SizedBox(height:10),itemBuilder:(context,i){
        final item=items[i];
        return Card(elevation:0,color:Colors.white,shape:RoundedRectangleBorder(borderRadius:BorderRadius.circular(16),side:const BorderSide(color:Color(0xFFE4EAF3))),
          child:ListTile(contentPadding:const EdgeInsets.all(16),leading:CircleAvatar(backgroundColor:const Color(0xFFEAF1FC),child:Icon(scheme?Icons.volunteer_activism_outlined:Icons.account_balance_outlined,color:blue)),
            title:Text('${item['name']??'Untitled'}',style:const TextStyle(fontWeight:FontWeight.w700)),subtitle:Padding(padding:const EdgeInsets.only(top:6),child:Text('${item['category']??'General'}\n${item['description']??''}\n${scheme?'Benefit: ${item['benefit']??'See details'}':'Processing: ${item['processingTime']??'Not specified'}'}')),
            isThreeLine:true,trailing:const Icon(Icons.chevron_right,color:blue),onTap:()=>_showDetails(item,scheme),
          ));
      });
    });

  void _showDetails(Map<String,dynamic> item,bool scheme){
    showModalBottomSheet(context:context,isScrollControlled:true,showDragHandle:true,backgroundColor:Colors.white,
      builder:(ctx)=>SafeArea(child:Padding(padding:const EdgeInsets.fromLTRB(22,8,22,28),child:SingleChildScrollView(child:Column(crossAxisAlignment:CrossAxisAlignment.start,mainAxisSize:MainAxisSize.min,children:[
        Text('${item['name']??'Details'}',style:const TextStyle(fontSize:22,fontWeight:FontWeight.w800,color:blue)),
        const SizedBox(height:8),Text('${item['category']??'General'}',style:const TextStyle(color:blue,fontWeight:FontWeight.w600)),
        const SizedBox(height:14),Text('${item['description']??'No description provided.'}'),
        const SizedBox(height:16),_detail('Eligibility',item['eligibility']),_detail('Benefits',item['benefit']),_detail('Required documents',item['documents']),_detail('Processing time',item['processingTime']),_detail('Department',item['department']),
        if((item['applicationUrl']??'').toString().isNotEmpty) Padding(padding:const EdgeInsets.only(top:12),child:SelectableText('Application link: ${item['applicationUrl']}')),
      ])))));
  }
  Widget _detail(String label,dynamic value)=>value==null?const SizedBox.shrink():Padding(padding:const EdgeInsets.only(top:9),child:Text('$label: $value'));
}