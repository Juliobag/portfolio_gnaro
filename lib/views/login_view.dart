import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../services/auth_service.dart';
import '../services/database_service.dart';
import '../utils/migration_helper.dart';

class LoginView extends StatefulWidget {
  const LoginView({super.key});

  @override
  State<LoginView> createState() => _LoginViewState();
}

class _LoginViewState extends State<LoginView> {
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _isLoading = false;

  Future<void> _login() async {
    setState(() => _isLoading = true);
    final auth = context.read<AuthService>();
    
    try {
      final result = await auth.signIn(_emailController.text, _passwordController.text);
      if (mounted) {
        setState(() => _isLoading = false);
        if (result != null) {
          Navigator.pop(context);
        }
      }
    } on FirebaseAuthException catch (e) {
      if (mounted) {
        setState(() => _isLoading = false);
        String message = "Erreur de connexion";
        
        switch (e.code) {
          case 'user-not-found':
            message = "Aucun utilisateur trouvé pour cet e-mail.";
            break;
          case 'wrong-password':
            message = "Mot de passe incorrect.";
            break;
          case 'invalid-email':
            message = "L'adresse e-mail n'est pas valide.";
            break;
          case 'user-disabled':
            message = "Ce compte utilisateur a été désactivé.";
            break;
          default:
            message = "Erreur : ${e.message ?? e.code}";
        }
        
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(message)),
        );
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isLoading = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Une erreur inattendue est survenue : $e")),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    
    return Scaffold(
      appBar: AppBar(title: const Text("ADMINISTRATION")),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(32.0),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 400),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                TextField(
                  controller: _emailController,
                  decoration: const InputDecoration(labelText: "Email"),
                  keyboardType: TextInputType.emailAddress,
                ),
                const SizedBox(height: 16),
                TextField(
                  controller: _passwordController,
                  decoration: const InputDecoration(labelText: "Mot de passe"),
                  obscureText: true,
                ),
                const SizedBox(height: 32),
                _isLoading
                    ? const CircularProgressIndicator()
                    : ElevatedButton(
                        onPressed: _login,
                        child: const Text("SE CONNECTER"),
                      ),
                const SizedBox(height: 50),
                TextButton(
                  onPressed: () async {
                    final db = context.read<DatabaseService>();
                    await MigrationHelper.migrateToFirestore(db);
                    if (mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text("Migration terminée. Consultez les logs.")),
                      );
                    }
                  },
                  child: const Text("MIGRER LES DONNÉES INITIALES (Admin)", style: TextStyle(fontSize: 10, color: Colors.grey)),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
