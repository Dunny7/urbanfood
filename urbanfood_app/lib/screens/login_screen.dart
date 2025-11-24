import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../services/auth_service.dart';

class LoginScreen extends StatefulWidget {
  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _email = TextEditingController();
  final _password = TextEditingController();
  bool loading = false;

  @override
  Widget build(BuildContext context) {
    final auth = Provider.of<AuthService>(context);
    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(colors: [Colors.deepOrange.shade400, Colors.orangeAccent.shade200], begin: Alignment.topLeft, end: Alignment.bottomRight),
        ),
        child: Center(
          child: SingleChildScrollView(
            child: Card(
              elevation: 12,
              margin: EdgeInsets.symmetric(horizontal: 24),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              child: Padding(
                padding: EdgeInsets.all(20),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    FlutterLogo(size: 72),
                    SizedBox(height: 12),
                    Text('Urban Food', style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
                    SizedBox(height: 18),
                    TextField(controller: _email, decoration: InputDecoration(labelText: 'Email')),
                    SizedBox(height: 8),
                    TextField(controller: _password, decoration: InputDecoration(labelText: 'Contraseña'), obscureText: true),
                    SizedBox(height: 18),
                    ElevatedButton(
                      style: ElevatedButton.styleFrom(minimumSize: Size(double.infinity, 48)),
                      onPressed: loading ? null : () async {
                        setState((){loading=true;});
                        final ok = await auth.login(_email.text.trim(), _password.text.trim());
                        setState((){loading=false;});
                        if (ok) Navigator.pushReplacementNamed(context, '/home');
                        else ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Credenciales inválidas')));
                      },
                      child: loading ? CircularProgressIndicator(color: Colors.white) : Text('Entrar')
                    )
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
