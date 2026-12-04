import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'login_screen.dart';
class HomeScreen extends StatelessWidget {const HomeScreen({super.key});
 Future<void> logout(BuildContext context) async{final p=await SharedPreferences.getInstance();await p.remove('jwt');if(context.mounted)Navigator.pushAndRemoveUntil(context,MaterialPageRoute(builder:(_)=>const LoginScreen()),(_)=>false);}
 @override Widget build(BuildContext context)=>Scaffold(appBar:AppBar(title:const Text('FindIt'),actions:[IconButton(onPressed:()=>logout(context),icon:const Icon(Icons.logout),tooltip:'Déconnexion')]),
 body:const Center(child:Padding(padding:EdgeInsets.all(24),child:Column(mainAxisAlignment:MainAxisAlignment.center,children:[Icon(Icons.travel_explore,size:64,color:Color(0xFF16836B)),SizedBox(height:16),Text('Bienvenue sur FindIt',style:TextStyle(fontSize:24,fontWeight:FontWeight.bold)),SizedBox(height:8),Text('La base de l’authentification est prête. Les écrans annonces, recherche, matching et demandes sont à développer dans les prochaines étapes.',textAlign:TextAlign.center)]))));
}
