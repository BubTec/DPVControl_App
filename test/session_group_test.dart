import 'package:dpvcontrol_app/models/dpv_status.dart';
import 'package:flutter_test/flutter_test.dart';

DpvSession _file(String name, String number, String split,
        {bool current = false, int start = 0, int end = 0, int rows = 0}) =>
    DpvSession.fromJson({
      'filename': name,
      'displayName': name,
      'sessionNumber': number,
      'splitInfo': split,
      'isCurrent': current,
      'startMs': start,
      'endMs': end,
      'durationSeconds': (end - start) ~/ 1000,
      'datapoints': rows,
    });

void main() {
  test('joins parts to one session with total duration', () {
    final groups = DpvSessionGroup.group([
      _file('session_0003.bin', '0003', '', current: true, start: 1000, end: 61000, rows: 5),
      _file('session_0002-01.bin', '0002', '01', start: 4215000, end: 8410000, rows: 819),
      _file('session_0002.bin', '0002', '', start: 12000, end: 4210000, rows: 819),
      _file('session_0001-02.bin', '0001', '02', start: 1000, end: 1000, rows: 1),
    ]);

    expect(groups.map((g) => g.key), ['0003', '0002', '0001']);
    expect(groups[0].label, 'Session 0003 (Live)');
    expect(groups[1].parts.map((p) => p.filename),
        ['session_0002.bin', 'session_0002-01.bin']);
    expect(groups[1].datapoints, 1638);
    expect(groups[1].label, 'Session 0002 · 2 h 19 min');
    expect(groups[1].csvName, 'session_0002.csv');
    expect(groups[2].label, 'Session 0001 · < 1 min (gekürzt)');
  });

  test('formats durations like the web UI', () {
    expect(formatSessionDuration(45), '45 s');
    expect(formatSessionDuration(720), '12 min');
    expect(formatSessionDuration(7500), '2 h 05 min');
  });

  test('older firmware without statistics keeps all parts', () {
    final groups = DpvSessionGroup.group([
      DpvSession.fromJson({
        'filename': 'session_0004.bin',
        'sessionNumber': '0004',
        'splitInfo': '',
        'isCurrent': false,
      }),
    ]);
    expect(groups.single.hasData, isTrue);
    expect(groups.single.label, 'Session 0004');
  });
}
