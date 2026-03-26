import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_database/firebase_database.dart';

class NutritionRecord {
  final double satietyScale; //how filling the meal was on a scale of 1-10
  final double qualityScale; //quality of nutrition on a scale of 1-10
  final bool wasHighFat; //whether the meal was high in fat or not
  final bool wasHighSugar; //whether the meal was high in sugar or not
  final bool wasHighProtein; //whether the meal was high in protein or not
  final DateTime date; //Date and time of nutrition record

  //The user will record the satiety, nutrition quality, and sugar, protein, and fat contents
  //so that the calculator can consider more variables when giving a recommendation for the following
  //day. All of the above impact sleep quality and the app can recommend eating earlier or
  //eating less fat/sugar/protein at dinner, etc.


  NutritionRecord({required this.satietyScale, required this.qualityScale, 
  required this.date, required this.wasHighFat, required this.wasHighSugar, required this.wasHighProtein});

  static final _db = FirebaseDatabase.instance.ref();
  static final _auth = FirebaseAuth.instance;

   factory NutritionRecord.fromMap(Map<String, dynamic> map){
        return NutritionRecord(
            satietyScale: map['satietyScale'],
            qualityScale: map['qualityScale'],
            date: (map['date'] as Timestamp).toDate(),
            wasHighFat: map['wasHighFat'],
            wasHighSugar: map['wasHighSugar'],
            wasHighProtein: map['wasHighProtein']
        );
    }

  static Future<void> addNutritionRecord(NutritionRecord record) async {
    final user = FirebaseAuth.instance.currentUser;
    if (user != null) {
      await FirebaseFirestore.instance.collection('users')
      .doc(user.uid).collection('nutritionRecords').add(<String, dynamic>{});({
        'satietyScale' : record.satietyScale,
        'qualityScale' : record.qualityScale,
        'date' : record.date,
        'wasHighFat' : record.wasHighFat,
        'wasHighSugar' : record.wasHighSugar,
        'wasHighProtein' : record.wasHighProtein,
      });
    
      final newRef = _db.child('nutritionRecords/${user.uid}').push();
      await newRef.set({
      'satietyScale': record.satietyScale,
      'qualityScale': record.qualityScale,
      'date': record.date,
      'wasHighFat': record.wasHighFat,
      'wasHighSugar': record.wasHighSugar,
      'wasHighProtein': record.wasHighProtein,
    });
    }
  }

  static Future<List<NutritionRecord>> fetchNutritionRecords() async {
  final userID = _auth.currentUser?.uid;
  if (userID == null) return [];

  final snapshot = await _db.child('nutritionRecords/$userID').get();
  final List<NutritionRecord> nutritionRecords = [];

  if (snapshot.exists) {
    final data = Map<String, dynamic>.from(snapshot.value as Map);
    data.forEach((key, value) {
      nutritionRecords.add(NutritionRecord(
        satietyScale: value['satietyScale'],
        qualityScale: value['qualityScale'],
        date: value['date'],
        wasHighFat: value['wasHighFat'],
        wasHighSugar: value['wasHighSugar'],
        wasHighProtein: value['wasHighProtein']
      ));
    });
  }
  return nutritionRecords;
}

}