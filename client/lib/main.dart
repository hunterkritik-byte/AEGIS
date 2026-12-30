import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'scanner_page.dart';

Future<void> main() async {
 WidgetsFlutterBinding.ensureInitialized();
 runApp(const AegisApp());
}
class AegisApp extends StatelessWidget {
 const AegisApp({super.key});
 @override Widget build(BuildContext context) => MaterialApp(
  title:'AEGIS', debugShowCheckedModeBanner:false,
  theme:ThemeData(colorScheme:ColorScheme.fromSeed(seedColor:const Color(0xff4f7cff),brightness:Brightness.dark),useMaterial3:true,scaffoldBackgroundColor:const Color(0xff0b1020)),
  home:const SetupPage());
}
class SetupPage extends StatefulWidget { const SetupPage({super.key}); @override State<SetupPage> createState()=>_SetupPageState(); }
class _SetupPageState extends State<SetupPage> {
 final api=TextEditingController(text:'https://aegis-api-6ess.onrender.com');
 final url=TextEditingController(text:'https://sodcolgsnsdnehalwcjn.supabase.co'); final key=TextEditingController(text:'sb_publishable_SsCkHnZR-rQleFLp6uL6eA_jCN5JhAR');
 bool busy=false; String? error;
 @override void initState(){super.initState();_load();}
 Future<void> _load() async {final p=await SharedPreferences.getInstance();api.text=p.getString('api')??api.text;url.text=p.getString('supabaseUrl')??'';key.text=p.getString('anonKey')??'';if(url.text.isNotEmpty&&key.text.isNotEmpty){try{await Supabase.initialize(url:url.text,anonKey:key.text);if(mounted)Navigator.pushReplacement(context,MaterialPageRoute(builder:(_)=>const LoginPage()));}catch(_){}}}
 Future<void> _save() async {
  if(!api.text.startsWith('https://')||!url.text.startsWith('https://')||key.text.trim().isEmpty){setState(()=>error='Enter valid HTTPS API and Supabase settings.');return;}
  setState(()=>busy=true);try{final p=await SharedPreferences.getInstance();await p.setString('api',api.text.trim());await p.setString('supabaseUrl',url.text.trim());await p.setString('anonKey',key.text.trim());await Supabase.initialize(url:url.text.trim(),anonKey:key.text.trim());if(mounted)Navigator.pushReplacement(context,MaterialPageRoute(builder:(_)=>const LoginPage()));}catch(e){setState(()=>error='Could not initialize Supabase. Check the project URL and public anon key.');}finally{if(mounted)setState(()=>busy=false);}
 }
 @override Widget build(BuildContext context)=>Scaffold(body:Center(child:ConstrainedBox(constraints:const BoxConstraints(maxWidth:520),child:Padding(padding:const EdgeInsets.all(28),child:ListView(shrinkWrap:true,children:[
  const Icon(Icons.shield_moon_outlined,size:54,color:Color(0xff7ea1ff)),const SizedBox(height:18),const Text('AEGIS',style:TextStyle(fontSize:34,fontWeight:FontWeight.w800,letterSpacing:2)),const Text('See the signal. Stay in control.',style:TextStyle(color:Colors.white70)),const SizedBox(height:30),
  const Text('Connect your workspace',style:TextStyle(fontSize:20,fontWeight:FontWeight.w700)),const SizedBox(height:8),const Text('Enter the public Supabase project settings and AEGIS API address. Never enter a service-role key here.',style:TextStyle(color:Colors.white60)),
  const SizedBox(height:18),_field('API base URL',api),_field('Supabase project URL',url),_field('Supabase anon / publishable key',key,secret:true),
  if(error!=null)Padding(padding:const EdgeInsets.only(top:10),child:Text(error!,style:const TextStyle(color:Colors.orangeAccent))),
  const SizedBox(height:18),FilledButton(onPressed:busy?null:_save,child:Text(busy?'Connecting…':'Save and continue'))
 ])))));
 Widget _field(String label,TextEditingController c,{bool secret=false})=>Padding(padding:const EdgeInsets.only(top:12),child:TextField(controller:c,obscureText:secret,decoration:InputDecoration(labelText:label,border:const OutlineInputBorder(),filled:true)));
}
class LoginPage extends StatefulWidget { const LoginPage({super.key}); @override State<LoginPage> createState()=>_LoginPageState(); }
class _LoginPageState extends State<LoginPage>{
 final email=TextEditingController(),password=TextEditingController();bool busy=false,register=false;String? error;
 Future<void> submit()async{setState(()=>busy=true);try{final auth=Supabase.instance.client.auth;if(register){await auth.signUp(email:email.text.trim(),password:password.text);}else{await auth.signInWithPassword(email:email.text.trim(),password:password.text);}if(mounted&&auth.currentSession!=null)Navigator.pushReplacement(context,MaterialPageRoute(builder:(_)=>const DashboardPage()));else if(mounted)setState(()=>error='Check your email if confirmation is enabled, then sign in.');}on AuthException catch(e){setState(()=>error=e.message);}catch(_){setState(()=>error='Unable to sign in. Check your connection and settings.');}finally{if(mounted)setState(()=>busy=false);}}
 @override Widget build(BuildContext context)=>Scaffold(body:Center(child:ConstrainedBox(constraints:const BoxConstraints(maxWidth:440),child:Padding(padding:const EdgeInsets.all(28),child:ListView(shrinkWrap:true,children:[
 const Icon(Icons.shield_outlined,size:50),const SizedBox(height:18),Text(register?'Create AEGIS account':'Welcome to AEGIS',style:const TextStyle(fontSize:25,fontWeight:FontWeight.bold)),
 TextField(controller:email,keyboardType:TextInputType.emailAddress,decoration:const InputDecoration(labelText:'Email',border:OutlineInputBorder())),const SizedBox(height:12),TextField(controller:password,obscureText:true,decoration:const InputDecoration(labelText:'Password',border:OutlineInputBorder())),
 if(error!=null)Padding(padding:const EdgeInsets.all(8),child:Text(error!,style:const TextStyle(color:Colors.orangeAccent))),
 const SizedBox(height:16),FilledButton(onPressed:busy?null:submit,child:Text(busy?'Please wait…':register?'Create account':'Sign in')),
 TextButton(onPressed:()=>setState(()=>register=!register),child:Text(register?'Already have an account? Sign in':'Create an account'))
 ])))));
}
class DashboardPage extends StatefulWidget{const DashboardPage({super.key});@override State<DashboardPage> createState()=>_DashboardPageState();}
class _DashboardPageState extends State<DashboardPage>{
 String status='Checking API…';String role='';String api='';List<dynamic> inspections=[];String? error;
 @override void initState(){super.initState();_load();}
 Future<void> _load()async{final p=await SharedPreferences.getInstance();api=p.getString('api')??'';final token=Supabase.instance.client.auth.currentSession?.accessToken;if(token==null)return;try{final res=await http.get(Uri.parse('$api/v1/status'),headers:{'Authorization':'Bearer $token'});final me=await http.get(Uri.parse('$api/v1/me'),headers:{'Authorization':'Bearer $token'});final list=await http.get(Uri.parse('$api/v1/inspections'),headers:{'Authorization':'Bearer $token'});if(res.statusCode==200){final data=jsonDecode(res.body);status='API: ${data['api']} · Storage: ${data['storage']} · Agent: ${data['inspection_agent']}';}if(me.statusCode==200)role=jsonDecode(me.body)['role']??'';if(list.statusCode==200)inspections=jsonDecode(list.body)['inspections']??[];}catch(_){error='API is not reachable or is awaiting server configuration.';}if(mounted)setState((){});}
 Future<void> logout()async{await Supabase.instance.client.auth.signOut();if(mounted)Navigator.pushAndRemoveUntil(context,MaterialPageRoute(builder:(_)=>const LoginPage()),(_)=>false);}
 @override Widget build(BuildContext context)=>Scaffold(appBar:AppBar(title:const Text('AEGIS workspace'),actions:[IconButton(onPressed:logout,icon:const Icon(Icons.logout),tooltip:'Sign out')]),body:RefreshIndicator(onRefresh:_load,child:ListView(padding:const EdgeInsets.all(20),children:[
 Card(child:Padding(padding:const EdgeInsets.all(18),child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[const Text('Workspace status',style:TextStyle(fontWeight:FontWeight.bold,fontSize:18)),const SizedBox(height:8),Text(status),if(role.isNotEmpty)Text('Your role: $role'),if(error!=null)Text(error!,style:const TextStyle(color:Colors.orangeAccent))]))),
 if(Platform.isWindows)Card(child:ListTile(leading:const Icon(Icons.shield_outlined),title:const Text('Local malware scan'),subtitle:const Text('Choose a file or folder and scan it on this Windows PC with ClamAV.'),trailing:const Icon(Icons.chevron_right),onTap:()=>Navigator.push(context,MaterialPageRoute(builder:(_)=>const LocalScannerPage())))),
 const SizedBox(height:16),const Text('Inspection requests',style:TextStyle(fontSize:19,fontWeight:FontWeight.bold)),const SizedBox(height:8),
 if(inspections.isEmpty)const Card(child:Padding(padding:EdgeInsets.all(16),child:Text('No saved inspection requests. The device agent is not connected yet.'))),
 ...inspections.map((v)=>Card(child:ListTile(title:Text(v['target']??'Target'),subtitle:Text(v['status']??'Unknown'),leading:const Icon(Icons.devices_other)))),
 const SizedBox(height:18),const Text('Safety status',style:TextStyle(fontWeight:FontWeight.bold)),Text(Platform.isWindows?'The local scanner runs on this Windows PC using the installed ClamAV engine. It does not delete, quarantine, repair, or upload files. The workspace API still does not dispatch device inspections.':'This preview only displays API state and saved requests. Local scanning is currently available in the Windows desktop build only.'),
 ]))));
}
