import 'package:flutter/material.dart';
import 'package:musicapp/auth_service.dart';
import 'package:musicapp/main.dart';

class AuthScreen extends StatefulWidget {
  const AuthScreen({super.key});

  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen> {
  final AuthService _authServer = AuthService();
  TextEditingController emailController = TextEditingController();
  TextEditingController passwordController = TextEditingController();
  //String? result;
  bool isLogin = true;
  bool isLoading = false;

  void _authenticate() async {
    setState(() {
      isLoading = true;
    });
    String email = emailController.text.trim();
    String password = passwordController.text.trim();
    String? result;
    if (isLogin == true) {
      result = await _authServer.signIn(email, password);
    } else {
      result = await _authServer.signUp(email, password);
    }
    setState(() {
      isLoading = false;
    });
    if (result == 'Başarılı') {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (context) => ModernMusic()),
      );
    } else {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(result ?? 'Xata')));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: Center(
        child: SingleChildScrollView(
          padding: EdgeInsets.all(20),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.music_note, color: Colors.blue, size: 100),
              Text(
                isLogin ? 'Giris et' : 'Qeyd ol',
                style: TextStyle(color: Colors.white, fontSize: 32),
              ),
              SizedBox(height: 8),
              Divider(color: Colors.grey),
              SizedBox(height: 8),

              TextField(
                controller: emailController,
                style: TextStyle(color: Colors.white),
                decoration: InputDecoration(
                  fillColor: Colors.blueGrey,
                  filled: true,
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                    borderSide: BorderSide(color: Colors.white70),
                  ),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                    borderSide: BorderSide(color: Colors.grey),
                  ),
                  hintText: 'E-Posta',
                  hintStyle: TextStyle(color: Colors.white),
                ),
              ),
              SizedBox(height: 10),
              TextField(
                controller: passwordController,
                obscureText: true,
                style: TextStyle(color: Colors.white),
                decoration: InputDecoration(
                  fillColor: Colors.blueGrey,
                  filled: true,
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                    borderSide: BorderSide(color: Colors.white70),
                  ),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                    borderSide: BorderSide(color: Colors.grey),
                  ),
                  hintText: 'Parol',
                  hintStyle: TextStyle(color: Colors.white),
                ),
              ),
              SizedBox(height: 15),
              SizedBox(
                width: double.infinity,
                height: 40,

                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    foregroundColor: Colors.white,
                    backgroundColor: Colors.blue,
                  ),
                  onPressed: isLoading ? null : _authenticate,
                  child: isLoading
                      ? CircularProgressIndicator(color: Colors.white)
                      : Text(
                          isLogin ? 'Giris Et' : 'Qeydiyyatdan kec',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 22,
                            letterSpacing: 1,
                            //wordSpacing: 5,
                          ),
                        ),
                ),
              ),

              TextButton(
                onPressed: () {
                  setState(() {
                    isLogin = !isLogin;
                  });
                },
                child: Text(
                  isLogin
                      ? 'Hesabin varmi onda giris et'
                      : 'yoxdurmu onda qeydiyyatdan kec',
                  style: TextStyle(color: Colors.white),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
