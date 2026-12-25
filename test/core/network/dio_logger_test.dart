import 'package:flutter_test/flutter_test.dart';
import 'package:pretty_dio_logger/pretty_dio_logger.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:fastor_app_ui_widget/core/cache/save_app.dart';
import 'package:fastor_app_ui_widget/core/constant/env.dart';
import 'package:fastor_app_ui_widget/core/network/api_util.dart';
import 'package:fastor_app_ui_widget/core/network/logger/dio_logger_enum.dart';
import 'package:fastor_app_ui_widget/core/network/logger/temp_test_log.dart';

void main() {
  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    await SaveApp.init();
  });

  tearDown(() => env.dioLoggerEnum = DioLoggerEnum.pretty);

  List<Type> loggers({required bool isLogEnabled}) =>
      ApiUtil.getDioType(isEnableLogDioPretty: isLogEnabled)
          .interceptors
          .where((i) => i is PrettyDioLogger || i is TempTestLog)
          .map((i) => i.runtimeType)
          .toList();

  Future<void> initTwice(DioLoggerEnum logger) async {
    env.dioLoggerEnum = logger;
    await ApiUtil.instance('https://example.test/');
    await ApiUtil.instance('https://example.test/');
  }

  test('each choice attaches only its own logger, once', () async {
    await initTwice(DioLoggerEnum.pretty);
    expect(loggers(isLogEnabled: true), [PrettyDioLogger]);

    await initTwice(DioLoggerEnum.simple);
    expect(loggers(isLogEnabled: true), [TempTestLog]);

    await initTwice(DioLoggerEnum.pretty);
    expect(loggers(isLogEnabled: true), [PrettyDioLogger]);
  });

  test('a call with its logs off has no logger', () async {
    await initTwice(DioLoggerEnum.simple);
    expect(loggers(isLogEnabled: false), isEmpty);
  });
}
