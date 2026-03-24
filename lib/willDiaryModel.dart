import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class Diary {
  final String date;

  Diary({required this.date});

  static Future<List<Diary>> fetchDiaries() async {
    final userId = auth.currentUser?.uid;
    if (userId == null) return [];

  }

}