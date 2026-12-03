import 'package:firebase_auth/firebase_auth.dart';
import '../../core/errors/app_failure.dart';

class AuthRepository {
  final FirebaseAuth? _auth;

  AuthRepository({FirebaseAuth? auth}) : _auth = auth;

  FirebaseAuth get _client => _auth ?? FirebaseAuth.instance;

  User? get currentUser {
    try {
      return _client.currentUser;
    } catch (_) {
      return null;
    }
  }

  Stream<User?> authStateChanges() {
    try {
      return _client.authStateChanges();
    } catch (_) {
      return const Stream<User?>.empty();
    }
  }

  Future<UserCredential> signIn(String email, String password) async {
    try {
      return await _client.signInWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );
    } on FirebaseAuthException catch (e) {
      throw AppFailure(
        kind: FailureKind.auth,
        userMessage: _mapAuthError(e.code),
      );
    } catch (_) {
      throw const AppFailure(
        kind: FailureKind.network,
        userMessage: 'Falha de conexão ao entrar.',
      );
    }
  }

  Future<UserCredential> signUp(String email, String password) async {
    try {
      return await _client.createUserWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );
    } on FirebaseAuthException catch (e) {
      throw AppFailure(
        kind: FailureKind.auth,
        userMessage: _mapAuthError(e.code),
      );
    } catch (_) {
      throw const AppFailure(
        kind: FailureKind.network,
        userMessage: 'Falha de conexão ao cadastrar.',
      );
    }
  }

  Future<void> signOut() async {
    try {
      await _client.signOut();
    } catch (_) {}
  }

  String _mapAuthError(String code) {
    switch (code) {
      case 'invalid-email':
        return 'E-mail inválido.';
      case 'user-not-found':
      case 'wrong-password':
      case 'invalid-credential':
        return 'E-mail ou senha incorretos.';
      case 'email-already-in-use':
        return 'Este e-mail já está cadastrado.';
      case 'weak-password':
        return 'A senha deve ter pelo menos 6 caracteres.';
      default:
        return 'Não foi possível autenticar ($code).';
    }
  }
}
