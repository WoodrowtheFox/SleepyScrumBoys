import '../model/notification_model.dart';

class NotificationPresenter {
  Future<void> scheduleBedtimeNotification(DateTime bedTime) async {
    await NotificationModel.scheduleNotification(bedTime);  // Delegate the scheduling of the notification to the NotificationModel 
  }
  static Future<void> initializeFCM() async {
    await NotificationModel.initializeFCM();
}
}