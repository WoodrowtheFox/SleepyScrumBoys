
class SleepCalculator{
    DateTime desiredSleepTime;
    DateTime desiredWakeUpTime;
    double desiredSleepDuration;

    SleepCalculator({
      required this.desiredSleepTime,
      required this.desiredWakeUpTime,
      required this.desiredSleepDuration,
    });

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