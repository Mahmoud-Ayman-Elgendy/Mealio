import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

// Email + password form, used by both Login and Register screens.
class AuthForm extends StatefulWidget {
  final bool register;
  final Widget footer;
  const AuthForm({super.key, required this.register, required this.footer});

  @override
  State<AuthForm> createState() => _AuthFormState();
}

class _AuthFormState extends State<AuthForm> {
  final email = TextEditingController();
  final password = TextEditingController();
  bool busy = false;

  Future<void> submit() async {
    setState(() => busy = true);
    try {
      final auth = FirebaseAuth.instance;
      if (widget.register) {
        await auth.createUserWithEmailAndPassword(
            email: email.text.trim(), password: password.text);
        // go back to the root, it shows Home because we are signed in now
        if (mounted) Navigator.popUntil(context, (r) => r.isFirst);
      } else {
        await auth.signInWithEmailAndPassword(
            email: email.text.trim(), password: password.text);
      }
    } on FirebaseAuthException catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(e.message ?? e.code)));
      }
    }
    if (mounted) setState(() => busy = false);
  }

  @override
  Widget build(BuildContext context) {
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 400),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: email,
                keyboardType: TextInputType.emailAddress,
                decoration: const InputDecoration(labelText: 'Email'),
              ),
              TextField(
                controller: password,
                obscureText: true,
                decoration:
                    const InputDecoration(labelText: 'Password (min 6)'),
              ),
              const SizedBox(height: 20),
              busy
                  ? const CircularProgressIndicator()
                  : ElevatedButton(
                      onPressed: submit,
                      child: Text(widget.register ? 'Register' : 'Login'),
                    ),
              widget.footer,
            ],
          ),
        ),
      ),
    );
  }
}
