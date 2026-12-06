import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../models/user_model.dart';

class AuthController {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final CollectionReference _usersCollection =
      FirebaseFirestore.instance.collection('users');

  User? get currentUser => _auth.currentUser;

  /// Register with Email & Password and save user profile + role to Firestore
  Future<UserModel> register({
    required String fullName,
    required String email,
    required String phone,
    required String password,
    String role = 'renter',
  }) async {
    try {
      final credential = await _auth.createUserWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );

      final uid = credential.user!.uid;
      await credential.user!.updateDisplayName(fullName.trim());

      final user = UserModel(
        id: uid,
        fullName: fullName.trim(),
        email: email.trim(),
        phone: phone.trim(),
        role: role,
        createdAt: DateTime.now(),
      );

      await _usersCollection.doc(uid).set(user.toMap());
      return user;
    } on FirebaseAuthException catch (e) {
      throw _mapAuthError(e.code);
    }
  }

  /// Login with Email (or look up email by phone number in Firestore 'users')
  Future<User?> login({
    required String identifier,
    required String password,
  }) async {
    try {
      String email = identifier.trim();

      // If user typed a phone number instead of email, look up their email
      if (!email.contains('@')) {
        final query = await _usersCollection
            .where('phone', isEqualTo: email)
            .limit(1)
            .get();
        if (query.docs.isEmpty) {
          throw 'រកមិនឃើញគណនីជាមួយលេខទូរសព្ទនេះទេ';
        }
        email = (query.docs.first.data() as Map<String, dynamic>)['email'] ?? '';
      }

      final credential = await _auth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );
      return credential.user;
    } on FirebaseAuthException catch (e) {
      throw _mapAuthError(e.code);
    }
  }

  Future<void> sendPasswordReset(String email) async {
    try {
      await _auth.sendPasswordResetEmail(email: email.trim());
    } on FirebaseAuthException catch (e) {
      throw _mapAuthError(e.code);
    }
  }

  Future<void> logout() async {
    await _auth.signOut();
  }

  String _mapAuthError(String code) {
    switch (code) {
      case 'user-not-found':
      case 'invalid-credential':
        return 'អ៊ីមែល ឬពាក្យសម្ងាត់មិនត្រឹមត្រូវ';
      case 'wrong-password':
        return 'ពាក្យសម្ងាត់មិនត្រឹមត្រូវ';
      case 'email-already-in-use':
        return 'អ៊ីមែលនេះត្រូវបានប្រើប្រាស់រួចហើយ';
      case 'invalid-email':
        return 'ទម្រង់អ៊ីមែលមិនត្រឹមត្រូវ';
      case 'weak-password':
        return 'ពាក្យសម្ងាត់ត្រូវមានយ៉ាងតិច ៦ តួអក្សរ';
      case 'operation-not-allowed':
      case 'configuration-not-found':
      case 'unknown':
        return 'សូមបើកដំណើរការ Email/Password នៅក្នុង Firebase Console -> Authentication ជាមុនសិន';
      default:
        return 'មានបញ្ហា៖ $code';
    }
  }
}