enum UserPreferenceKeys {
  apiEnvironmentOverride(key: 'apiEnvironmentOverride', type: String),
  // 廃止予定
  personalTimetableListKey(key: 'personalTimetableListKey2026', type: String),
  // 廃止予定
  personalTimetableLastUpdateKey(
    key: 'personalTimetableLastUpdateKey',
    type: int,
  ),
  isAppTutorialComplete(key: 'isAppTutorialCompleted', type: bool),
  myBusStop(key: 'myBusStop', type: String),
  busLastDirectionIsTo(key: 'busLastDirectionIsTo', type: bool),
  timetablePeriodStyle(key: 'timetablePeriodStyle', type: String),
  notificationPromptLastShownAt(
    key: 'notificationPromptLastShownAt',
    type: int,
  );

  new({required this.key, required this.type});

  final String key;
  final Type type;
}
