import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_database/firebase_database.dart';
import 'daily_model.dart';

class NutritionRecord {
  final double satietyScale; //how filling the meal was on a scale of 1-10
  final double qualityScale; //quality of nutrition on a scale of 1-10
  final bool wasHighFat; //whether the meal was high in fat or not
  final bool wasHighSugar; //whether the meal was high in sugar or not
  final bool wasHighProtein; //whether the meal was high in protein or not
  final DateTime? date; //Date and time of nutrition record

  //The user will record the satiety, nutrition quality, and sugar, protein, and fat contents
  //so that the calculator can consider more variables when giving a recommendation for the following
  //day. All of the above impact sleep quality and the app can recommend eating earlier or
  //eating less fat/sugar/protein at dinner, etc.


  NutritionRecord({required this.satietyScale, required this.qualityScale, 
  required this.date, required this.wasHighFat, required this.wasHighSugar, required this.wasHighProtein});

  static final _firestore = FirebaseFirestore.instance;
  static final _auth = FirebaseAuth.instance;

  static Future<void> addNutritionRecord(NutritionRecord record) async {
    final userID = _auth.currentUser?.uid;
    if(userID == null) return;

    final dailyRef = await DailyModel.getOrCreateDailyDoc(record.date ?? DateTime.now());
    await _firestore.collection('nutritionRecords').add({
      'userID' : userID,
      'date': record.date ?? DateTime.now(),
      'satietyScale': record.satietyScale,
      'qualityScale': record.qualityScale,
      'wasHighFat' : record.wasHighFat,
      'wasHighSugar': record.wasHighSugar,
      'wasHighProtein' : record.wasHighProtein,
      'dailyID' : dailyRef.id,
    });
  }

  static Future<List<NutritionRecord>> fetchNutritionRecords() async {
  final userId = _auth.currentUser?.uid;
    if (userId == null) return [];

    final snapshot = await _firestore
      .collection('nutritionRecords')
      .where('userID', isEqualTo: userId)
      .get();

    return snapshot.docs.map((doc) {
      final data = doc.data();
      return NutritionRecord(
        date: (data['date'] as Timestamp?)?.toDate(),
        satietyScale: data['satietyScale'] ?? 0.0,
        qualityScale: data['qualityScale'] ?? 0.0,
        wasHighFat: data['wasHighFat'] ?? false,
        wasHighSugar: data['wasHighSugar'] ?? false,
        wasHighProtein: data['wasHighProtein'] ?? false,
      );
    }).toList();
}
 static Future<void> deleteNutritionRecord(NutritionRecord record) async {
    var result = await _firestore
    .collection('nutritionRecords')
    .where('date', isEqualTo: record.date)
    .limit(1)
    .get();

    for (var doc in result.docs) {
      await doc.reference.delete();
    }
  }
}