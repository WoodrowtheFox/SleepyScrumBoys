import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class StressEntry{
    final String? docID;
    final double stressLevel; //variable for recording level of stress in day up to this point
    final DateTime date = DateTime.now();

    StressEntry({this.docID, required this.stressLevel, date});


    factory StressEntry.fromMap(Map<String, dynamic> map, String docid){
        return StressEntry(
            docID : docid,
            stressLevel: map['stresslevel'],
            date: (map['date'] as Timestamp).toDate(),
        );
    }

    static final _firestore = FirebaseFirestore.instance;
    static final _auth = FirebaseAuth.instance;
    
    static Future<List<StressEntry>> fetchEntries() async {
    final userID = _auth.currentUser?.uid;
    
    if (userID == null) return [];

    final snapshot = await _firestore
        .collection('stressentry')
        .where('userID', isEqualTo: userID)
        .get();

    return snapshot.docs.map((doc) {
      return StressEntry.fromMap(doc.data(), doc.id);
      }).toList();
  }
  static Future<void> addEntry(StressEntry stress) async {
    final userId = _auth.currentUser?.uid;
    if (userId == null) return;

    await _firestore.collection('stressentry').add({
      'userID' : userId,
      'date': stress.date,
      'stresslevel': stress.stressLevel,
    });
  }
  static Future<void> deleteentry(StressEntry entry) async {
    if (entry.docID != null) {
    await _firestore.collection('stressentry').doc(entry.docID).delete();
  }
  }
}