import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'auth_event.dart';
import 'auth_state.dart';
import '../../products/models/user_model.dart';

class AuthBloc extends Bloc<AuthEvent, AuthState> {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  AuthBloc() : super(AuthInitial()) {
    on<CheckAuthStatusEvent>(_onCheckAuthStatus);
    on<SignInEvent>(_onSignIn);
    on<SignUpEvent>(_onSignUp);
    on<SignOutEvent>(_onSignOut);
    on<UpdateProfileEvent>(_onUpdateProfile);
  }

  Future<void> _onCheckAuthStatus(
    CheckAuthStatusEvent event,
    Emitter<AuthState> emit,
  ) async {
    try {
      final user = _auth.currentUser;
      if (user != null) {
        final userDoc = await _firestore.collection('users').doc(user.uid).get();
        if (userDoc.exists) {
          final userModel = UserModel.fromFirestore(userDoc);
          emit(AuthAuthenticated(userModel));
        } else {
          emit(AuthUnauthenticated());
        }
      } else {
        emit(AuthUnauthenticated());
      }
    } catch (e) {
      emit(AuthError('Erreur de vérification: ${e.toString()}'));
    }
  }

  Future<void> _onSignIn(
    SignInEvent event,
    Emitter<AuthState> emit,
  ) async {
    emit(AuthLoading());
    try {
      final userCredential = await _auth.signInWithEmailAndPassword(
        email: event.email,
        password: event.password,
      );

      final userDoc = await _firestore
          .collection('users')
          .doc(userCredential.user!.uid)
          .get();

      if (userDoc.exists) {
        final userModel = UserModel.fromFirestore(userDoc);
        emit(AuthAuthenticated(userModel));
      } else {
        emit(const AuthError('Utilisateur non trouvé'));
      }
    } on FirebaseAuthException catch (e) {
      String message = 'Erreur de connexion';
      if (e.code == 'user-not-found') {
        message = 'Aucun utilisateur trouvé avec cet email';
      } else if (e.code == 'wrong-password') {
        message = 'Mot de passe incorrect';
      } else if (e.code == 'invalid-email') {
        message = 'Email invalide';
      }
      emit(AuthError(message));
    } catch (e) {
      emit(AuthError('Erreur: ${e.toString()}'));
    }
  }

  Future<void> _onSignUp(
    SignUpEvent event,
    Emitter<AuthState> emit,
  ) async {
    emit(AuthLoading());
    try {
      final userCredential = await _auth.createUserWithEmailAndPassword(
        email: event.email,
        password: event.password,
      );

      final now = DateTime.now();
      final userModel = UserModel(
        id: userCredential.user!.uid,
        email: event.email,
        name: event.name,
        phone: event.phone,
        role: event.role,
        createdAt: now,
        updatedAt: now,
        isVerified: false,
      );

      await _firestore
          .collection('users')
          .doc(userCredential.user!.uid)
          .set(userModel.toFirestore());

      emit(AuthAuthenticated(userModel));
    } on FirebaseAuthException catch (e) {
      String message = 'Erreur d\'inscription';
      if (e.code == 'weak-password') {
        message = 'Le mot de passe est trop faible';
      } else if (e.code == 'email-already-in-use') {
        message = 'Cet email est déjà utilisé';
      } else if (e.code == 'invalid-email') {
        message = 'Email invalide';
      }
      emit(AuthError(message));
    } catch (e) {
      emit(AuthError('Erreur: ${e.toString()}'));
    }
  }

  Future<void> _onSignOut(
    SignOutEvent event,
    Emitter<AuthState> emit,
  ) async {
    try {
      await _auth.signOut();
      emit(AuthUnauthenticated());
    } catch (e) {
      emit(AuthError('Erreur de déconnexion: ${e.toString()}'));
    }
  }

  Future<void> _onUpdateProfile(
    UpdateProfileEvent event,
    Emitter<AuthState> emit,
  ) async {
    if (state is! AuthAuthenticated) return;

    try {
      final currentUser = (state as AuthAuthenticated).user;
      final updates = <String, dynamic>{
        'updatedAt': Timestamp.now(),
      };

      if (event.name != null) updates['name'] = event.name;
      if (event.phone != null) updates['phone'] = event.phone;
      if (event.address != null) updates['address'] = event.address;
      if (event.photoUrl != null) updates['photoUrl'] = event.photoUrl;

      await _firestore.collection('users').doc(currentUser.id).update(updates);

      final updatedDoc = await _firestore.collection('users').doc(currentUser.id).get();
      final updatedUser = UserModel.fromFirestore(updatedDoc);

      emit(AuthAuthenticated(updatedUser));
    } catch (e) {
      emit(AuthError('Erreur de mise à jour: ${e.toString()}'));
    }
  }
}
