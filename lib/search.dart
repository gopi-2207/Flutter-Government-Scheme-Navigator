import 'package:flutter/material.dart';
import 'services/firestore_repository.dart';

class SearchPage extends StatefulWidget {
  const SearchPage({super.key});
  @override
  State<SearchPage> createState()=>_SearchPageState();
}
class _SearchPageState extends State<SearchPage>{
  final controller=TextEditingController();
  String query='';
  static const blue=Color(0xFF164489);
  @override
  void dispose(){controller.dispose();super.dispose();}
  @override
  Widget build(BuildContext context)=>Scaffold(
    backgroundColor:const Color(0xFFF5F7FB),
    appBar:AppBar(title:const Text('Search Services & Schemes'),backgroundColor:blue,foregroundColor:Colors.white),
    body:Column(children:[
      Padding(padding:const EdgeInsets.all(16),child:TextField(controller:controller,onChanged:(v)=>setState(()=>query=v.trim().toLowerCase()),decoration:InputDecoration(hintText:'Search by name, category or keyword',prefixIcon:const Icon(Icons.search),filled:true,fillColor:Colors.white,border:OutlineInputBorder(borderRadius:BorderRadius.circular(16),borderSide:BorderSide.none)))),
      Expanded(child:StreamBuilder<List<Map<String,dynamic>>>(
        stream:FirestoreRepository.instance.watchCollection('services',activeOnly:true),
        builder:(context,services)=>StreamBuilder<List<Map<String,dynamic>>>(
          stream:FirestoreRepository.instance.watchCollection('schemes',activeOnly:true),
          builder:(context,schemes){
            if(services.hasError||schemes.hasError)return Center(child:Text('Search could not load data: ${services.error??schemes.error}'));
            if(!services.hasData||!schemes.hasData)return const Center(child:CircularProgressIndicator());
            final all=[...services.data!.map((e)=>{...e,'kind':'Service'}),...schemes.data!.map((e)=>{...e,'kind':'Scheme'})];
            final results=all.where((e)=>query.isEmpty||['name','category','description','kind'].any((k)=>(e[k]??'').toString().toLowerCase().contains(query))).toList();
            if(results.isEmpty)return const Center(child:Text('No matching services or schemes found.'));
            return ListView.separated(padding:const EdgeInsets.fromLTRB(16,0,16,20),itemCount:results.length,separatorBuilder:(_,_)=>const SizedBox(height:9),itemBuilder:(context,i){
              final e=results[i];return Card(elevation:0,child:ListTile(leading:Icon(e['kind']=='Scheme'?Icons.volunteer_activism:Icons.account_balance,color:blue),title:Text('${e['name']??''}',style:const TextStyle(fontWeight:FontWeight.w700)),subtitle:Text('${e['kind']} • ${e['category']??'General'}\n${e['description']??''}',maxLines:3,overflow:TextOverflow.ellipsis),isThreeLine:true,onTap:()=>showModalBottomSheet(context:context,showDragHandle:true,builder:(ctx)=>Padding(padding:const EdgeInsets.all(22),child:ListView(shrinkWrap:true,children:[Text('${e['name']}',style:const TextStyle(fontSize:22,fontWeight:FontWeight.bold)),const SizedBox(height:12),Text('${e['description']??''}'),const SizedBox(height:12),Text('Eligibility: ${e['eligibility']??'See official department'}'),Text('Required documents: ${e['documents']??'Not specified'}'),Text('Processing time: ${e['processingTime']??'Not specified'}')])))));
            });
          },
        ),
      )),
    ]),
  );
}
