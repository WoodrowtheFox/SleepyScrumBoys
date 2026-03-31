import 'package:flutter_application_1/model/caffeineModel.dart';

class CaffeineRecordPresenter {

  Future<void> addCaffeineRecord(double caffeineAmount) async {
    final CaffeineRecord record = CaffeineRecord(
      caffeineAmount: caffeineAmount
    , date: DateTime.now());
    await CaffeineRecord.addCaffeineRecord(record);

  }
}