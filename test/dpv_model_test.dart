import 'package:flutter_test/flutter_test.dart';
import 'package:dpvcontrol_flutter/models/dpv_model.dart';

void main() {
  test('battery percentage calculation', () {
    final model = DPVModel(batteryVoltage: 48.0);
    expect(model.batteryPercentage, closeTo(50.0, 0.01));
  });

  test('speed calculation from rpm', () {
    final model = DPVModel(rpm: 3000);
    expect(model.speed, closeTo(3.0, 0.001));
  });

  test('copyWith returns updated instance', () {
    final model = DPVModel(status: 'old', rpm: 1000);
    final copy = model.copyWith(status: 'new', rpm: 2000);
    expect(copy.status, 'new');
    expect(copy.rpm, 2000);
    expect(copy.status, isNot(equals(model.status)));
  });
}
