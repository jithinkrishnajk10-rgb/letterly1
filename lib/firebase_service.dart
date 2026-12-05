
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class FirebaseService {
  final FirebaseFirestore _firestore =
      FirebaseFirestore.instance;

  final FirebaseAuth _auth = FirebaseAuth.instance;

  Future<String> getUserId() async {
    User? user = _auth.currentUser;

    if (user == null) {
      UserCredential result =
      await _auth.signInAnonymously();

      user = result.user;
    }

    if (user == null) {
      throw Exception('Unable to authenticate user');
    }

    return user.uid;
  }

  Future<String> saveLetter({
    required String to,
    required String from,
    required String rollNumber,
    required String subject,
    required String keywords,
    required String generatedLetter,
  }) async {
    try {
      final String userId = await getUserId();

      DocumentReference document =
      await _firestore.collection('letters').add({
        'userId': userId,
        'to': to,
        'from': from,
        'rollNumber': rollNumber,
        'subject': subject,
        'keywords': keywords,
        'generatedLetter': generatedLetter,
        'createdAt': FieldValue.serverTimestamp(),
      });

      return document.id;
    } catch (e) {
      throw Exception('Failed to save letter: $e');
    }
  }

  Future<List<Map<String, dynamic>>> getLetters() async {
    final String userId = await getUserId();

    QuerySnapshot snapshot = await _firestore
        .collection('letters')
        .where('userId', isEqualTo: userId)
        .get();

    return snapshot.docs.map((doc) {
      return {
        'id': doc.id,
        ...doc.data() as Map<String, dynamic>,
      };
    }).toList();
  }
}
