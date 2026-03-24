import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_application_1/model/sleep_calculator.dart';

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
}