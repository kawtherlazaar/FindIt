import 'package:flutter/material.dart';
import '../services/api_service.dart';
import 'login_screen.dart';

class RegisterScreen extends StatefulWidget {const RegisterScreen({super.key});@override State<RegisterScreen> createState()=>_RegisterScreenState();}
class _RegisterScreenState extends State<RegisterScreen>{
 final name=TextEditingController(),email=TextEditingController(),pass=TextEditingController(),confirm=TextEditingController();bool loading=false;
 Future<void> register() async{
  if(name.text.trim().isEmpty||email.text.trim().isEmpty||pass.text.length<8||pass.text!=confirm.text){ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content:Text('Vérifiez les champs et les mots de passe (8 caractères minimum).')));return;}
  setState(()=>loading=true);
  try{await ApiService.post('/auth/register',{'fullName':name.text.trim(),'email':email.text.trim(),'password':pass.text,'confirmPassword':confirm.text});
   if(mounted){ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content:Text('Compte créé. Connectez-vous.')));Navigator.pushReplacement(context,MaterialPageRoute(builder:(_)=>const LoginScreen()));}
  }catch(e){if(mounted)ScaffoldMessenger.of(context).showSnackBar(SnackBar(content:Text(e.toString())));}
  finally{if(mounted)setState(()=>loading=false);}
 }
 @override Widget build(BuildContext context)=>Scaffold(appBar:AppBar(title:const Text('Créer un compte')),body:ListView(padding:const EdgeInsets.all(20),children:[
  TextField(controller:name,decoration:const InputDecoration(labelText:'Nom complet',border:OutlineInputBorder())),
  const SizedBox(height:12),TextField(controller:email,decoration:const InputDecoration(labelText:'Email',border:OutlineInputBorder())),
  const SizedBox(height:12),TextField(controller:pass,obscureText:true,decoration:const InputDecoration(labelText:'Mot de passe (8 caractères minimum)',border:OutlineInputBorder())),
  const SizedBox(height:12),TextField(controller:confirm,obscureText:true,decoration:const InputDecoration(labelText:'Confirmer le mot de passe',border:OutlineInputBorder())),
  const SizedBox(height:20),FilledButton(onPressed:loading?null:register,child:Text(loading?'Création...':'S’inscrire'))
 ]));
}
