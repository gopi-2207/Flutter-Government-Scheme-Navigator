import 'package:flutter/material.dart';
import 'services/firestore_repository.dart';

class NotificationsPage extends StatelessWidget {
  const NotificationsPage({super.key});
  static const blue=Color(0xFF164489);
  @override
  Widget build(BuildContext context)=>Scaffold(
    backgroundColor:const Color(0xFFF5F7FB),
    appBar:AppBar(title:const Text('Notifications'),backgroundColor:blue,foregroundColor:Colors.white),
    body:StreamBuilder<List<Map<String,dynamic>>>(
      stream:FirestoreRepository.instance.watchCollection('notifications'),
      builder:(context,snap){
        if(snap.hasError)return Center(child:Text('Could not load notifications: ${snap.error}'));
        if(!snap.hasData)return const Center(child:CircularProgressIndicator());
        final rows=snap.data!;
        if(rows.isEmpty)return const Center(child:Text('You are all caught up. No notifications yet.'));
        return ListView.separated(padding:const EdgeInsets.all(16),itemCount:rows.length,separatorBuilder:(_, _)=>const SizedBox(height:9),itemBuilder:(context,i){
          final n=rows[i];return Card(elevation:0,child:ListTile(leading:const CircleAvatar(backgroundColor:Color(0xFFEAF1FC),child:Icon(Icons.notifications_active_outlined,color:blue)),title:Text('${n['title']??'Government update'}',style:const TextStyle(fontWeight:FontWeight.w700)),subtitle:Text('${n['message']??n['description']??''}'),isThreeLine:true));
        });
      },
    ),
  );
}
