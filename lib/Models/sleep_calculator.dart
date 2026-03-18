import 'package:flutter/material.dart';

class SleepCalculator{
    TimeOfDay desiredSleepTime;
    TimeOfDay desiredWakeUpTime;
    double desiredSleepDuration;

    SleepCalculator({
      required this.desiredSleepTime,
      required this.desiredWakeUpTime,
      required this.desiredSleepDuration
      });

    TimeOfDay calculateSleepTime(){
        int sleepTime = desiredWakeUpTime.hour - desiredSleepDuration.toInt();
        if(sleepTime < 0){
            sleepTime += 24;
        }
        return TimeOfDay(hour: sleepTime, minute: desiredWakeUpTime.minute);
    }

    TimeOfDay calculateWakeUpTime(){
        int wakeUpTime = desiredSleepTime.hour + desiredSleepDuration.toInt();
        if(wakeUpTime >= 24){
            wakeUpTime -= 24;
        }
        return TimeOfDay(hour: wakeUpTime, minute: desiredSleepTime.minute);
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