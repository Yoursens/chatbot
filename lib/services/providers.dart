import 'dart:async';
import 'dart:io';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart';
import 'package:path/path.dart' as p;
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart' as auth;
import '../models/models.dart' as model;
import 'database_helper.dart';
import 'auth_service.dart';

class AuthProvider extends ChangeNotifier {
  final AuthService _authService = AuthService();
  model.User? _currentUser;
  bool _isLoading = false;

  model.User? get currentUser => _currentUser;
  bool get isLoading => _isLoading;
  bool get isLoggedIn => _currentUser != null || _authService.currentUser != null;

  AuthProvider() {
    _checkCurrentUser();
  }

  void _checkCurrentUser() {
    final firebaseUser = _authService.currentUser;
    if (firebaseUser != null) {
      _currentUser = model.User(
        id: firebaseUser.uid,
        name: firebaseUser.displayName ?? 'User',
        email: firebaseUser.email ?? '',
        avatarUrl: firebaseUser.photoURL,
      );
    }
  }

  Future<bool> login(String email, String password) async {
    _isLoading = true;
    notifyListeners();
    // For demo purposes, we're still using the local mock login
    // In a real app, you'd use Firebase email/password auth
    await Future.delayed(const Duration(seconds: 2));
    if (email.isNotEmpty && password.length >= 6) {
      _currentUser = model.User(
        id: 'user_001',
        name: email.split('@').first.capitalize(),
        email: email,
      );
      _isLoading = false;
      notifyListeners();
      return true;
    }
    _isLoading = false;
    notifyListeners();
    return false;
  }

  Future<bool> signInWithGoogle() async {
    _isLoading = true;
    notifyListeners();
    final userCredential = await _authService.signInWithGoogle();
    if (userCredential != null) {
      _checkCurrentUser();
      _isLoading = false;
      notifyListeners();
      return true;
    }
    _isLoading = false;
    notifyListeners();
    return false;
  }

  Future<bool> signInWithApple() async {
    _isLoading = true;
    notifyListeners();
    final userCredential = await _authService.signInWithApple();
    if (userCredential != null) {
      _checkCurrentUser();
      _isLoading = false;
      notifyListeners();
      return true;
    }
    _isLoading = false;
    notifyListeners();
    return false;
  }

  Future<void> logout() async {
    await _authService.signOut();
    _currentUser = null;
    notifyListeners();
  }
}

class ChatProvider extends ChangeNotifier {
  List<model.ChatSession> _sessions = [];
  model.ChatSession? _activeSession;
  bool _isTyping = false;
  final ImagePicker _picker = ImagePicker();
  
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final auth.FirebaseAuth _firebaseAuth = auth.FirebaseAuth.instance;

  List<model.ChatSession> get sessions => _sessions;
  model.ChatSession? get activeSession => _activeSession;
  bool get isTyping => _isTyping;

  ChatProvider() {
    _loadSessions();
  }

  Future<void> _loadSessions() async {
    _sessions = await DatabaseHelper.instance.getSessions();
    if (_sessions.isNotEmpty) {
      _activeSession = _sessions.first;
    }
    notifyListeners();
  }

  Future<void> createNewSession() async {
    final session = model.ChatSession(title: 'New Chat');
    await DatabaseHelper.instance.insertSession(session);
    
    if (_firebaseAuth.currentUser != null) {
      await _firestore.collection('users').doc(_firebaseAuth.currentUser!.uid)
          .collection('sessions').doc(session.id).set(session.toMap());
      
      _logAction('Create Session', 'New chat session created: ${session.id}');
    }

    _sessions.insert(0, session);
    _activeSession = session;
    notifyListeners();
  }

  void selectSession(model.ChatSession session) {
    _activeSession = session;
    notifyListeners();
  }

  Future<void> deleteSession(String id) async {
    await DatabaseHelper.instance.deleteSession(id);
    _sessions.removeWhere((s) => s.id == id);
    if (_activeSession?.id == id) {
      _activeSession = _sessions.isNotEmpty ? _sessions.first : null;
    }
    notifyListeners();
  }

  Future<void> sendImage() async {
    final XFile? image = await _picker.pickImage(source: ImageSource.gallery);
    if (image == null) return;

    if (_activeSession == null) await createNewSession();

    final directory = await getApplicationDocumentsDirectory();
    final fileName = p.basename(image.path);
    final savedImage = await File(image.path).copy('${directory.path}/$fileName');

    final userMsg = model.ChatMessage(
      content: 'Sent an image',
      imagePath: savedImage.path,
      role: model.MessageRole.user,
    );
    
    await _addMessage(userMsg);
    
    _isTyping = true;
    notifyListeners();

    await Future.delayed(const Duration(seconds: 1));
    final botMsg = model.ChatMessage(
      content: "I've received your image! I'll keep it in our chat history. How would you like me to assist you with it?",
      role: model.MessageRole.assistant,
    );
    await _addMessage(botMsg);
    
    _isTyping = false;
    notifyListeners();
  }

  Future<void> sendMessage(String content) async {
    if (_activeSession == null) await createNewSession();

    final userMsg = model.ChatMessage(content: content, role: model.MessageRole.user);
    await _addMessage(userMsg);

    if (_activeSession!.messages.length == 1) {
      _activeSession!.title = content.length > 30 ? '${content.substring(0, 30)}…' : content;
      await DatabaseHelper.instance.insertSession(_activeSession!);
    }

    _isTyping = true;
    notifyListeners();

    await Future.delayed(Duration(milliseconds: 1200 + Random().nextInt(800)));

    final reply = _generateContextualReply(content, _activeSession!);
    final botMsg = model.ChatMessage(content: reply, role: model.MessageRole.assistant);
    await _addMessage(botMsg);
    
    _isTyping = false;
    notifyListeners();
  }

  Future<void> _addMessage(model.ChatMessage message) async {
    _activeSession!.messages.add(message);
    _activeSession!.updatedAt = DateTime.now();
    
    await DatabaseHelper.instance.insertMessage(_activeSession!.id, message);
    
    if (_firebaseAuth.currentUser != null) {
      final userRef = _firestore.collection('users').doc(_firebaseAuth.currentUser!.uid);
      final sessionRef = userRef.collection('sessions').doc(_activeSession!.id);
      
      await sessionRef.collection('messages').doc(message.id).set(message.toMap(_activeSession!.id));
      await sessionRef.update({'updatedAt': DateTime.now().toIso8601String()});
      
      _logAction('Send Message', 'Message sent in session: ${_activeSession!.id}');
    }

    notifyListeners();
  }

  Future<void> _logAction(String action, String details) async {
    if (_firebaseAuth.currentUser != null) {
      await _firestore.collection('logs').add({
        'user_id': _firebaseAuth.currentUser!.uid,
        'email': _firebaseAuth.currentUser!.email,
        'action': action,
        'details': details,
        'timestamp': FieldValue.serverTimestamp(),
      });
    }
  }

  String _generateContextualReply(String input, model.ChatSession session) {
    final lower = input.toLowerCase();
    bool aboutProject = session.metadata == 'project' || lower.contains('project') || lower.contains('solve');
    
    if (aboutProject) {
        if (session.metadata != 'project') {
            session.metadata = 'project';
            DatabaseHelper.instance.insertSession(session);
        }
        return "I've noted that for your project in the cloud. How else can I help you solve this?";
    }
    
    return "I understand. I've backed this up to your account. What else is on your mind?";
  }
}

extension StringExtension on String {
  String capitalize() {
    if (isEmpty) return this;
    return '${this[0].toUpperCase()}${substring(1)}';
  }
}
