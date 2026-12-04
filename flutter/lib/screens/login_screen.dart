import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../services/api_service.dart';
import 'home_screen.dart';
import 'register_screen.dart';

class LoginScreen extends StatefulWidget { const LoginScreen({super.key}); @override State<LoginScreen> createState()=>_LoginScreenState(); }
class _LoginScreenState extends State<LoginScreen>{
 final email=TextEditingController(),password=TextEditingController(); bool loading=false;
 Future<void> login() async {
  if(email.text.trim().isEmpty||password.text.isEmpty){ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content:Text('Remplissez tous les champs.')));return;}
  setState(()=>loading=true);
  try{final data=await ApiService.post('/auth/login',{'email':email.text.trim(),'password':password.text});
   final prefs=await SharedPreferences.getInstance();await prefs.setString('jwt',data['token']);
   if(mounted)Navigator.pushReplacement(context,MaterialPageRoute(builder:(_)=>const HomeScreen()));
  }catch(e){if(mounted)ScaffoldMessenger.of(context).showSnackBar(SnackBar(content:Text(e.toString())));}
  finally{if(mounted)setState(()=>loading=false);}
 }
 @override Widget build(BuildContext context)=>Scaffold(body:Center(child:SingleChildScrollView(padding:const EdgeInsets.all(24),child:Column(mainAxisAlignment:MainAxisAlignment.center,children:[
  const Icon(Icons.search_rounded,size:64,color:Color(0xFF16836B)),const SizedBox(height:12),
  const Text('FindIt',style:TextStyle(fontSize:32,fontWeight:FontWeight.bold)),const Text('Retrouvons ce qui compte'),
  const SizedBox(height:30),TextField(controller:email,decoration:const InputDecoration(labelText:'Adresse email',border:OutlineInputBorder())),
  const SizedBox(height:12),TextField(controller:password,obscureText:true,decoration:const InputDecoration(labelText:'Mot de passe',border:OutlineInputBorder())),
  const SizedBox(height:20),FilledButton(onPressed:loading?null:login,child:Text(loading?'Connexion...':'Se connecter')),
  TextButton(onPressed:()=>Navigator.push(context,MaterialPageRoute(builder:(_)=>const RegisterScreen())),child:const Text('Créer un compte'))
 ]))));
}
