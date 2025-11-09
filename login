import 'package:flutter/material.dart';

void main() {
runApp(MyApp());
}

class MyApp extends StatelessWidget {
@override
Widget build(BuildContext context) {
return MaterialApp(
title: 'Login UI',
theme: ThemeData(
primarySwatch: Colors.blue,
),
home: LoginScreen(),
);
}
}

class LoginScreen extends StatefulWidget {
@override
_LoginScreenState createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
final _formKey = GlobalKey<FormState>();
String loginId = '';
String rollNo = '';
String name = '';

@override
Widget build(BuildContext context) {
return Scaffold(
appBar: AppBar(
title: Text('Login'),
),
body: Padding(
padding: EdgeInsets.all(16),
child: Form(
key: _formKey,
child: Column(
children: [
TextFormField(
decoration: InputDecoration(labelText: 'Login ID'),
onSaved: (value) => loginId = value ?? '',
validator: (value) {
if (value == null ||value.isEmpty) {
return 'Please enter login ID';
}
return null;
},
),
TextFormField(
decoration: InputDecoration(labelText: 'Roll Number'),
onSaved: (value) => rollNo = value ?? '',
validator: (value) {
if (value == null|| value.isEmpty) {
return 'Please enter roll number';
}
return null;
},
),
TextFormField(
decoration: InputDecoration(labelText: 'Name'),
onSaved: (value) => name = value ?? '',
validator: (value) {
if (value == null value.isEmpty) {
return 'Please enter your name';
}
return null;
},
),
SizedBox(height: 20),
ElevatedButton(
child: Text('Login'),
onPressed: () {
if (_formKey.currentState?.validate() == true) {
_formKey.currentState?.save();
// Use the collected input values here
print('Login ID: $loginId, Roll No: $rollNo, Name: $name');
ScaffoldMessenger.of(context).showSnackBar(
SnackBar(content: Text('Login Successful')),
);
}
},
),
],
),
),
),
);
}
}