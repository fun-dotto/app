/// Realtime Database 上のバス時刻表を模したデータを返す。
///
/// [hasInvalidTrip] が true の場合、存在しないバス停を経由する便を含める。
Map<String, Object?> fakeBusSchedule({bool hasInvalidTrip = false}) => {
  'bus/stops': [
    {
      'id': 14013,
      'name': '亀田支所前',
      'route': ['55'],
    },
    {
      'id': 14023,
      'name': 'はこだて未来大学',
      'route': ['55'],
    },
    {
      'id': 1,
      'name': '選択バス停',
      'route': ['55'],
    },
  ],
  'bus/trips': {
    'to_fun': {
      'weekday': [
        {
          'route': '55',
          'stops': [
            {'id': 14013, 'time': '08:00', 'terminal': 2},
            {'id': hasInvalidTrip ? 999 : 14023, 'time': '08:30'},
          ],
        },
      ],
      'holiday': <Object>[],
    },
    'from_fun': {'weekday': <Object>[], 'holiday': <Object>[]},
  },
};
