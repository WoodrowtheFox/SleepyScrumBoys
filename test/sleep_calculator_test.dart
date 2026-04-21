import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_application_1/model/sleep_calculator.dart';
import 'package:flutter_application_1/model/sleepRecord.dart';

void main() {
  test('SleepCalculator calculates sleep time correctly', () {
    SleepCalculator calculator = SleepCalculator(
      desiredSleepTime: DateTime(2023, 1, 1, 22, 0),
      desiredWakeUpTime: DateTime(2023, 1, 2, 6, 0),
      desiredSleepDuration: 8,
    );

    DateTime sleepTime = calculator.calculateSleepTime();
    expect(sleepTime.hour, 22);
    expect(sleepTime.minute, 0);
  });

  test('SleepCalculator calculates wake up time correctly', () {
    SleepCalculator calculator = SleepCalculator(
      desiredSleepTime: DateTime(2023, 1, 1, 22, 0),
      desiredWakeUpTime: DateTime(2023, 1, 2, 6, 0),
      desiredSleepDuration: 8,
    );

    DateTime wakeUpTime = calculator.calculateWakeUpTime();
    expect(wakeUpTime.hour, 6);
    expect(wakeUpTime.minute, 0);
  });

  test('SleepCalculator calculates sleep duration correctly', () {
    SleepCalculator calculator = SleepCalculator(
      desiredSleepTime: DateTime(2023, 1, 1, 22, 0),
      desiredWakeUpTime: DateTime(2023, 1, 2, 6, 0),
      desiredSleepDuration: 8,
    );

    double sleepDuration = calculator.calculateSleepDuration();
    expect(sleepDuration, 8);
  });

  test('SleepCalculator handles sleep time crossing midnight', () {
    SleepCalculator calculator = SleepCalculator(
      desiredSleepTime: DateTime(2023, 1, 1, 23, 0),
      desiredWakeUpTime: DateTime(2023, 1, 2, 7, 0),
      desiredSleepDuration: 8,
    );

    DateTime sleepTime = calculator.calculateSleepTime();
    expect(sleepTime.hour, 23);
    expect(sleepTime.minute, 0);

    DateTime wakeUpTime = calculator.calculateWakeUpTime();
    expect(wakeUpTime.hour, 7);
    expect(wakeUpTime.minute, 0);

    double sleepDuration = calculator.calculateSleepDuration();
    expect(sleepDuration, 8);
  });

  test('Adding to Sleep Records', () {
    SleepRecord record = SleepRecord(
      BedTime: DateTime(2023, 1, 1, 22, 0),
      sleepTime: DateTime(2023, 1, 1, 22, 0),
      wakeupTime: DateTime(2023, 1, 2, 6, 0),
      sleepQuality: 4,
      hadDream: true,
      wasNightmare: false,
      dreamDescription: 'Had a nice dream about flying.',
      wakeupFeeling: 5,
    );

    SleepCalculator calculator = SleepCalculator(
      desiredSleepTime: DateTime(2023, 1, 1, 22, 0),
      desiredWakeUpTime: DateTime(2023, 1, 2, 6, 0),
      desiredSleepDuration: 8,
    );

    calculator.sleepRecords.add(record);
    expect(calculator.sleepRecords.length, 1);
    expect(calculator.sleepRecords[0].dreamDescription, 'Had a nice dream about flying.');
  });

  test('Optimal Sleep Time and Wake Up Time with Records', () {
    SleepRecord record1 = SleepRecord(
      BedTime: DateTime(2023, 1, 1, 22, 0),
      sleepTime: DateTime(2023, 1, 1, 22, 30),
      wakeupTime: DateTime(2023, 1, 2, 6, 0),
      sleepQuality: 4,
      hadDream: true,
      wasNightmare: false,
      dreamDescription: 'Had a nice dream about flying.',
      wakeupFeeling: 5,
    );

    SleepRecord record2 = SleepRecord(
      BedTime: DateTime(2023, 1, 2, 23, 0),
      sleepTime: DateTime(2023, 1, 1, 22, 30),
      wakeupTime: DateTime(2023, 1, 3, 6, 0),
      sleepQuality: 3,
      hadDream: false,
      wasNightmare: false,
      dreamDescription: '',
      wakeupFeeling: 4,
    );

    SleepCalculator calculator = SleepCalculator(
      desiredSleepTime: DateTime(2023, 1, 1, 22, 0),
      desiredWakeUpTime: DateTime(2023, 1, 2, 6, 0),
      desiredSleepDuration: 8,
    );

    calculator.sleepRecords.add(record1);
    calculator.sleepRecords.add(record2);

    DateTime optimalSleepTime = calculator.optimalSleepTime();
    DateTime optimalWakeUpTime = calculator.optimalWakeUpTime();
    expect(optimalSleepTime.hour, 22);
    expect(optimalSleepTime.minute, 0);

    expect(optimalWakeUpTime.hour, 6);
    expect(optimalWakeUpTime.minute, 0);
  });
}