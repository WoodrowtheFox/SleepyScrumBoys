import 'package:flutter_application_1/model/sleepRecord.dart';

class SleepCalculator{
    DateTime desiredSleepTime;
    DateTime desiredWakeUpTime;
    double desiredSleepDuration;
    List<SleepRecord> sleepRecords = [];

    SleepCalculator({
      required this.desiredSleepTime,
      required this.desiredWakeUpTime,
      required this.desiredSleepDuration,
    });

    int gaugeRecordSleepQuality(SleepRecord record){
      int quality = record.sleepQuality;
      
      if(record.hadDream){
        quality += 1;
        if(record.wasNightmare){
          quality -= 2;
        }
      }
      return quality;
    }

    DateTime optimalSleepTime(){
      if(sleepRecords.isNotEmpty){
        // Sort sleep records by sleep quality and return the sleep time that matches
        // based on the desired wake up time and sleep duration
        sleepRecords.sort((a, b) => gaugeRecordSleepQuality(a).compareTo(gaugeRecordSleepQuality(b)));
        return sleepRecords.last.wakeupTime.subtract(Duration(hours: desiredSleepDuration.toInt()));
      }
      else {
        // If no sleep records, return the calculated sleep time based on desired wake up time and sleep duration
        return calculateSleepTime();
      }
    }

    DateTime optimalWakeUpTime(){
      if(sleepRecords.isNotEmpty){
        // Sort sleep records by sleep quality and return the wake up time.
        // If the wake up time is after the desired sleep time and before the desired wake up time, return that wake up time
        // otherwise return the calculated wake up time based on desired sleep duration
        sleepRecords.sort((a, b) => gaugeRecordSleepQuality(a).compareTo(gaugeRecordSleepQuality(b)));
        if(sleepRecords.last.wakeupTime.isAfter(desiredSleepTime) && (sleepRecords.last.wakeupTime.subtract(Duration(hours: desiredSleepDuration.toInt()))).isBefore(desiredSleepTime)){
          return sleepRecords.last.wakeupTime;
        }
        else{
          return desiredSleepTime.add(Duration(hours: desiredSleepDuration.toInt()));
        }
      }
      else {
        // If no sleep records, return the calculated wake up time based on desired sleep time and sleep duration
        return calculateWakeUpTime();
      }
    }

    DateTime calculateSleepTime(){
        int sleepTime = desiredWakeUpTime.hour - desiredSleepDuration.toInt();
        if(sleepTime < 0){
            sleepTime += 24;
        }
        return DateTime(desiredWakeUpTime.year, desiredWakeUpTime.month, desiredWakeUpTime.day, sleepTime, desiredWakeUpTime.minute);
    }

    DateTime calculateWakeUpTime(){
        int wakeUpTime = desiredSleepTime.hour + desiredSleepDuration.toInt();
        if(wakeUpTime >= 24){
            wakeUpTime -= 24;
        }
        return DateTime(desiredSleepTime.year, desiredSleepTime.month, desiredSleepTime.day, wakeUpTime, desiredSleepTime.minute);
    }

    double calculateSleepDuration(){
        double sleepDuration = desiredWakeUpTime.hour - desiredSleepTime.hour 
        + (desiredWakeUpTime.minute - desiredSleepTime.minute)/60;
        if(sleepDuration < 0){
            sleepDuration += 24;
        }
        return sleepDuration;
    }

}