import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:mobile_app/core/services/weather_service.dart';
import 'package:mobile_app/models/weather_model.dart';

class _FakeDioAdapter implements HttpClientAdapter {
  final ResponseBody Function(RequestOptions options) handler;

  _FakeDioAdapter(this.handler);

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<List<int>>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    return handler(options);
  }

  @override
  void close({bool force = false}) {}
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('WeatherData.fromOpenMeteo parses live payload accurately', () {
    final samplePayload = <String, dynamic>{
      'timezone': 'Asia/Karachi',
      'current': {
        'temperature_2m': 15.5,
        'relative_humidity_2m': 68,
        'wind_speed_10m': 3.6,
        'weather_code': 1,
      },
      'daily': {
        'time': ['2026-12-19', '2026-12-20'],
        'weather_code': [3, 61],
        'temperature_2m_max': [18.6, 17.2],
        'temperature_2m_min': [10.2, 9.4],
        'precipitation_probability_max': [2, 70],
      },
    };

    final weather = WeatherData.fromOpenMeteo(
      samplePayload,
      overrideCityName: 'Lahore, Pakistan',
    );

    expect(weather.temperature, 15.5);
    expect(weather.humidity, 68);
    expect(weather.windSpeedKmh, 3.6);
    expect(weather.condition, 'MAINLY CLEAR');
    expect(weather.description, 'Mainly Clear');
    expect(weather.rainProbability, 2);
    expect(weather.forecast, hasLength(2));
    expect(weather.forecast[0].condition, 'Overcast');
    expect(weather.forecast[1].condition, 'Rain Showers');
    expect(weather.forecast[1].rainProbability, 70);
  });

  test('WeatherService calls Open-Meteo and does not swallow errors with 28C mock', () async {
    SharedPreferences.setMockInitialValues({});

    final dio = Dio(BaseOptions(baseUrl: 'https://api.open-meteo.com/v1'));
    late Uri capturedUri;
    dio.httpClientAdapter = _FakeDioAdapter((options) {
      capturedUri = options.uri;
      return ResponseBody.fromString(
        '{"current":{"temperature_2m":19.2,"relative_humidity_2m":54,"wind_speed_10m":7.5,"weather_code":0},"daily":{"time":["2026-12-19"],"weather_code":[0],"temperature_2m_max":[22.0],"temperature_2m_min":[11.0],"precipitation_probability_max":[5]}}',
        200,
        headers: {
          Headers.contentTypeHeader: ['application/json'],
        },
      );
    });

    final service = WeatherService(dio: dio);
    final result = await service.fetchWeather(
      lat: 31.5204,
      lon: 74.3587,
      cityName: 'Lahore, Pakistan',
    );

    expect(capturedUri.host, 'api.open-meteo.com');
    expect(capturedUri.path, '/v1/forecast');
    expect(capturedUri.queryParameters['current'], contains('temperature_2m'));
    expect(capturedUri.queryParameters['current'], contains('weather_code'));
    expect(result.temperature, 19.2);
    expect(result.humidity, 54);
    expect(result.windSpeedKmh, 7.5);
    expect(result.condition, 'CLEAR SKY');

    final failingDio = Dio(BaseOptions(baseUrl: 'https://api.open-meteo.com/v1'));
    failingDio.httpClientAdapter = _FakeDioAdapter((options) {
      throw DioException(
        requestOptions: options,
        type: DioExceptionType.connectionError,
        message: 'Simulated offline error',
      );
    });

    final failingService = WeatherService(dio: failingDio);
    await expectLater(
      failingService.fetchWeather(lat: 31.5204, lon: 74.3587),
      throwsA(isA<DioException>()),
    );
  });
}
