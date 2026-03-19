import 'package:flutter_test/flutter_test.dart';
import 'package:flutter/material.dart';
import 'package:flutter_application_1/Models/sleep_calculator.dart';

void main() {
  test('SleepCalculator calculates sleep time correctly', () {
    SleepCalculator calculator = SleepCalculator(
      desiredSleepTime: TimeOfDay(hour: 22, minute: 0),
      desiredWakeUpTime: TimeOfDay(hour: 6, minute: 0),
      desiredSleepDuration: 8,
    );

    TimeOfDay sleepTime = calculator.calculateSleepTime();
    expect(sleepTime.hour, 22);
    expect(sleepTime.minute, 0);
  });

  test('SleepCalculator calculates wake up time correctly', () {
    SleepCalculator calculator = SleepCalculator(
      desiredSleepTime: TimeOfDay(hour: 22, minute: 0),
      desiredWakeUpTime: TimeOfDay(hour: 6, minute: 0),
      desiredSleepDuration: 8,
    );

    TimeOfDay wakeUpTime = calculator.calculateWakeUpTime();
    expect(wakeUpTime.hour, 6);
    expect(wakeUpTime.minute, 0);
  });

  test('SleepCalculator calculates sleep duration correctly', () {
    SleepCalculator calculator = SleepCalculator(
      desiredSleepTime: TimeOfDay(hour: 22, minute: 0),
      desiredWakeUpTime: TimeOfDay(hour: 6, minute: 0),
      desiredSleepDuration: 8,
    );

    double sleepDuration = calculator.calculateSleepDuration();
    expect(sleepDuration, 8);
  });
}