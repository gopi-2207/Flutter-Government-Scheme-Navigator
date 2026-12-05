import 'package:flutter/material.dart';
import '../services/firestore_repository.dart';

class FirestoreAdminListPage extends StatelessWidget {
  final String title;
  final String collection;
  final String primaryField;
  final String hint;
  const FirestoreAdminListPage({super.key,required this.title,required this.collection,this.primaryField='name',this.hint='Enter a name'});
  static const blue=Color(0xFF164489);

  Future<void> _add(BuildContext context) async {
    final name=TextEditingController(); final description=TextEditingController();
    final form=GlobalKey<FormState>();
    final ok=await showDialog<bool>(context:context,builder:(ctx)=>AlertDialog(
      title:Text('Add $title item'),
      content:Form(key:form,child:Column(mainAxisSize:MainAxisSize.min,children:[
        TextFormField(controller:name,decoration:InputDecoration(labelText:title),validator:(v)=>v==null||v.trim().isEmpty?'Required':null),
        const SizedBox(height:10),
        TextField(controller:description,maxLines:3,decoration:const InputDecoration(labelText:'Description (optional)')),
      ])),
      actions:[TextButton(onPressed:()=>Navigator.pop(ctx,false),child:const Text('Cancel')),FilledButton(onPressed:(){if(form.currentState!.validate())Navigator.pop(ctx,true);},child:const Text('Save'))],
    ));
    if(ok==true){
      try{await FirestoreRepository.instance.add(collection,{primaryField:name.text.trim(),'description':description.text.trim(),'status':'Active'});if(context.mounted)ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content:Text('Saved to Firestore')));}
      catch(e){if(context.mounted)ScaffoldMessenger.of(context).showSnackBar(SnackBar(content:Text('Save failed: $e')));}
    }
    name.dispose();description.dispose();
  }

  @override
  Widget build(BuildContext context)=>Scaffold(
    backgroundColor:const Color(0xFFF5F7FB),
    appBar:AppBar(title:Text(title),backgroundColor:blue,foregroundColor:Colors.white),
    floatingActionButton:FloatingActionButton.extended(onPressed:()=>_add(context),backgroundColor:blue,foregroundColor:Colors.white,icon:const Icon(Icons.add),label:const Text('Add')),
    body:StreamBuilder<List<Map<String,dynamic>>>(stream:FirestoreRepository.instance.watchCollection(collection),builder:(context,snap){
      if(snap.hasError)return Center(child:Text('Could not load $title: ${snap.error}'));
      if(!snap.hasData)return const Center(child:CircularProgressIndicator());
      final items=snap.data!;
      if(items.isEmpty)return Center(child:Text('No $title records found. Tap Add to create one.'));
      return ListView.separated(padding:const EdgeInsets.fromLTRB(16,16,16,100),itemCount:items.length,separatorBuilder:(_, _)=>const SizedBox(height:9),itemBuilder:(context,i){
        final item=items[i];final id=item['id'].toString();
        return Card(elevation:0,child:ListTile(title:Text('${item[primaryField]??'Untitled'}',style:const TextStyle(fontWeight:FontWeight.w700)),subtitle:Text('${item['description']??''}\\n${item['status']??'Active'}'),isThreeLine:true,leading:const Icon(Icons.folder_copy_outlined,color:blue),trailing:IconButton(icon:const Icon(Icons.delete_outline,color:Colors.red),onPressed:()async{
          final yes=await showDialog<bool>(context:context,builder:(d)=>AlertDialog(title:const Text('Delete record?'),content:const Text('This action cannot be undone.'),actions:[TextButton(onPressed:()=>Navigator.pop(d,false),child:const Text('Cancel')),FilledButton(onPressed:()=>Navigator.pop(d,true),child:const Text('Delete'))]));
          if(yes==true){try{await FirestoreRepository.instance.delete(collection,id);}catch(e){if(context.mounted)ScaffoldMessenger.of(context).showSnackBar(SnackBar(content:Text('Delete failed: $e')));}}
        })));
      });
    }),
  );
}
