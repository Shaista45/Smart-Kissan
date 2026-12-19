class DailyForecast {
  final String day;
  final String condition;
  final int rainProbability;
  final int tempMax;
  final int tempMin;
  final String iconCode;

  const DailyForecast({
    required this.day,
    required this.condition,
    required this.rainProbability,
    required this.tempMax,
    required this.tempMin,
    required this.iconCode,
  });

  String get tempRange => '$tempMax° / $tempMin°';

  Map<String, dynamic> toJson() => {
    'day': day,
    'condition': condition,
    'rainProbability': rainProbability,
    'tempMax': tempMax,
    'tempMin': tempMin,
    'iconCode': iconCode,
  };

  factory DailyForecast.fromJson(Map<String, dynamic> json) => DailyForecast(
    day: json['day'] as String,
    condition: json['condition'] as String,
    rainProbability: json['rainProbability'] as int,
    tempMax: json['tempMax'] as int,
    tempMin: json['tempMin'] as int,
    iconCode: json['iconCode'] as String? ?? '02d',
  );
}

class WeatherData {
  final String cityName;
  final double temperature;
  final String condition;
  final String description;
  final int humidity;
  final double windSpeedKmh;
  final int rainProbability;
  final String iconCode;
  final List<DailyForecast> forecast;

  const WeatherData({
    required this.cityName,
    required this.temperature,
    required this.condition,
    required this.description,
    required this.humidity,
    required this.windSpeedKmh,
    required this.rainProbability,
    required this.iconCode,
    required this.forecast,
  });

  Map<String, String> get farmingAdvisory {
    final bool highWind = windSpeedKmh > 15;
    final bool highRain = rainProbability > 40;

    if (highWind || highRain) {
      final List<String> reasons = [];
      if (highWind) {
        reasons.add(
          'high wind (${windSpeedKmh.round()} km/h) increases foliar spray drift',
        );
      }
      if (highRain) {
        reasons.add(
          'high rain chance ($rainProbability%) risks washing off Mancozeb or bio-fungicides',
        );
      }
      final irrigationNote = highRain
          ? 'Delay scheduled field irrigation since rainfall is expected.'
          : 'Schedule light irrigation only during calm hours.';

      return {
        'status': 'CAUTION',
        'title': 'Delay Foliar Spraying',
        'message':
            'Hold foliar fungicide spraying because ${reasons.join(' and ')}. $irrigationNote',
      };
    }

    final humidityNote = humidity >= 75
        ? ' Elevated humidity ($humidity%) favors fungal spores—scout lower maize and sorghum leaves closely.'
        : ' Standard morning or evening irrigation is safe.';

    return {
      'status': 'OPTIMAL',
      'title': 'Optimal Spraying Window',
      'message':
          'Good conditions for foliar spraying early morning (06:00–10:00 AM) or late afternoon (05:00–07:00 PM) with calm wind (${windSpeedKmh.round()} km/h) and $rainProbability% rain probability.$humidityNote',
    };
  }

  Map<String, dynamic> toJson() => {
    'cityName': cityName,
    'temperature': temperature,
    'condition': condition,
    'description': description,
    'humidity': humidity,
    'windSpeedKmh': windSpeedKmh,
    'rainProbability': rainProbability,
    'iconCode': iconCode,
    'forecast': forecast.map((f) => f.toJson()).toList(),
  };

  factory WeatherData.fromJson(Map<String, dynamic> json) => WeatherData(
    cityName: json['cityName'] as String,
    temperature: (json['temperature'] as num).toDouble(),
    condition: json['condition'] as String,
    description: json['description'] as String,
    humidity: json['humidity'] as int,
    windSpeedKmh: (json['windSpeedKmh'] as num).toDouble(),
    rainProbability: json['rainProbability'] as int,
    iconCode: json['iconCode'] as String? ?? '02d',
    forecast: (json['forecast'] as List<dynamic>)
        .map((item) => DailyForecast.fromJson(item as Map<String, dynamic>))
        .toList(),
  );

  factory WeatherData.fromOpenMeteo(
    Map<String, dynamic> json, {
    String? overrideCityName,
  }) {
    final current = json['current'] as Map<String, dynamic>?;
    if (current == null || current['temperature_2m'] == null) {
      throw const FormatException('Missing current weather data from Open-Meteo');
    }

    final double temp = (current['temperature_2m'] as num).toDouble();
    final int humidity = (current['relative_humidity_2m'] as num?)?.round() ?? 0;
    final double windKmh = double.parse(
      ((current['wind_speed_10m'] as num?)?.toDouble() ?? 0.0)
          .toStringAsFixed(1),
    );
    final int currentCode = (current['weather_code'] as num?)?.round() ?? 0;
    final mappedCurrent = _mapWmoCode(currentCode);

    final resolvedCity = overrideCityName != null && overrideCityName.trim().isNotEmpty
        ? overrideCityName.trim()
        : 'Lahore, Pakistan';

    final daily = json['daily'] as Map<String, dynamic>? ?? const {};
    final times = (daily['time'] as List<dynamic>? ?? const []).cast<String>();
    final codes = daily['weather_code'] as List<dynamic>? ?? const [];
    final maxTemps = daily['temperature_2m_max'] as List<dynamic>? ?? const [];
    final minTemps = daily['temperature_2m_min'] as List<dynamic>? ?? const [];
    final rainProbs =
        daily['precipitation_probability_max'] as List<dynamic>? ?? const [];

    final int currentRainPop = rainProbs.isNotEmpty
        ? ((rainProbs.first as num?)?.round() ?? 0)
        : 0;

    final List<DailyForecast> dailyForecasts = [];
    final now = DateTime.now();

    for (int i = 0; i < times.length && i < 5; i++) {
      final dateKey = times[i];
      final parsedDate = DateTime.tryParse(dateKey);
      final dayCode = i < codes.length
          ? ((codes[i] as num?)?.round() ?? currentCode)
          : currentCode;
      final mappedDay = _mapWmoCode(dayCode);

      final int tMax = i < maxTemps.length && maxTemps[i] != null
          ? (maxTemps[i] as num).round()
          : temp.round();
      final int tMin = i < minTemps.length && minTemps[i] != null
          ? (minTemps[i] as num).round()
          : temp.round();
      final int pop = i < rainProbs.length && rainProbs[i] != null
          ? (rainProbs[i] as num).round()
          : 0;

      dailyForecasts.add(
        DailyForecast(
          day: _formatDayLabel(parsedDate, now),
          condition: mappedDay.description,
          rainProbability: pop,
          tempMax: tMax,
          tempMin: tMin,
          iconCode: mappedDay.iconCode,
        ),
      );
    }

    return WeatherData(
      cityName: resolvedCity,
      temperature: temp,
      condition: mappedCurrent.description.toUpperCase(),
      description: mappedCurrent.description,
      humidity: humidity,
      windSpeedKmh: windKmh,
      rainProbability: currentRainPop,
      iconCode: mappedCurrent.iconCode,
      forecast: dailyForecasts,
    );
  }

  static ({String description, String iconCode}) _mapWmoCode(int code) {
    switch (code) {
      case 0:
        return (description: 'Clear Sky', iconCode: '01d');
      case 1:
        return (description: 'Mainly Clear', iconCode: '01d');
      case 2:
        return (description: 'Partly Cloudy', iconCode: '02d');
      case 3:
        return (description: 'Overcast', iconCode: '04d');
      case 45:
      case 48:
        return (description: 'Fog', iconCode: '50d');
      case 51:
      case 53:
      case 55:
      case 56:
      case 57:
        return (description: 'Light Drizzle', iconCode: '09d');
      case 61:
      case 63:
      case 65:
      case 66:
      case 67:
      case 80:
      case 81:
      case 82:
        return (description: 'Rain Showers', iconCode: '10d');
      case 71:
      case 73:
      case 75:
      case 77:
      case 85:
      case 86:
        return (description: 'Snow', iconCode: '13d');
      case 95:
      case 96:
      case 99:
        return (description: 'Thunderstorm', iconCode: '11d');
      default:
        return (description: 'Clear', iconCode: '02d');
    }
  }

  factory WeatherData.fromOpenWeather(
    Map<String, dynamic> currentJson,
    Map<String, dynamic> forecastJson, {
    String? overrideCityName,
  }) {
    final main = currentJson['main'] as Map<String, dynamic>? ?? const {};
    final wind = currentJson['wind'] as Map<String, dynamic>? ?? const {};
    final weatherList = currentJson['weather'] as List<dynamic>? ?? const [];
    final firstWeather = weatherList.isNotEmpty
        ? weatherList.first as Map<String, dynamic>
        : const <String, dynamic>{};

    final double temp = (main['temp'] as num?)?.toDouble() ?? 0.0;
    final int humidity = (main['humidity'] as num?)?.round() ?? 0;
    final double windMs = (wind['speed'] as num?)?.toDouble() ?? 0.0;
    final double windKmh = double.parse((windMs * 3.6).toStringAsFixed(1));

    final String rawDesc = (firstWeather['description'] as String?) ?? 'Clear';
    final String condition = rawDesc.toUpperCase();
    final String description = _titleCase(rawDesc);
    final String iconCode = (firstWeather['icon'] as String?) ?? '02d';

    final sys = currentJson['sys'] as Map<String, dynamic>? ?? const {};
    final apiCity = currentJson['name'] as String?;
    final apiCountry = sys['country'] as String?;
    final resolvedCity = overrideCityName != null && overrideCityName.isNotEmpty
        ? overrideCityName
        : (apiCity != null && apiCity.isNotEmpty
              ? (apiCountry != null && apiCountry.isNotEmpty
                    ? '$apiCity, $apiCountry'
                    : apiCity)
              : 'Lahore, Pakistan');

    final rawList = forecastJson['list'] as List<dynamic>? ?? const [];
    int currentRainPop = 0;
    if (rawList.isNotEmpty) {
      final firstItem = rawList.first as Map<String, dynamic>;
      currentRainPop = (((firstItem['pop'] as num?)?.toDouble() ?? 0.0) * 100)
          .round();
    }

    final Map<String, List<Map<String, dynamic>>> byDay = {};
    for (final raw in rawList) {
      final item = raw as Map<String, dynamic>;
      final dtTxt = item['dt_txt'] as String? ?? '';
      if (dtTxt.length < 10) continue;
      final dateKey = dtTxt.substring(0, 10);
      byDay.putIfAbsent(dateKey, () => []).add(item);
    }

    final sortedKeys = byDay.keys.toList()..sort();
    final List<DailyForecast> dailyForecasts = [];
    final now = DateTime.now();

    for (final key in sortedKeys.take(5)) {
      final items = byDay[key]!;
      Map<String, dynamic> midday = items.first;
      int bestHourDiff = 24;
      double minTemp = 999;
      double maxTemp = -999;
      int maxPop = 0;

      for (final entry in items) {
        final itemMain = entry['main'] as Map<String, dynamic>? ?? const {};
        final tMin = (itemMain['temp_min'] as num?)?.toDouble() ?? temp;
        final tMax = (itemMain['temp_max'] as num?)?.toDouble() ?? temp;
        if (tMin < minTemp) minTemp = tMin;
        if (tMax > maxTemp) maxTemp = tMax;

        final pop = (((entry['pop'] as num?)?.toDouble() ?? 0.0) * 100).round();
        if (pop > maxPop) maxPop = pop;

        final dtTxt = entry['dt_txt'] as String? ?? '';
        if (dtTxt.length >= 13) {
          final hour = int.tryParse(dtTxt.substring(11, 13)) ?? 12;
          final diff = (hour - 12).abs();
          if (diff < bestHourDiff) {
            bestHourDiff = diff;
            midday = entry;
          }
        }
      }

      final midWeatherList = midday['weather'] as List<dynamic>? ?? const [];
      final midWeather = midWeatherList.isNotEmpty
          ? midWeatherList.first as Map<String, dynamic>
          : const <String, dynamic>{};
      final midDesc = _titleCase(
        (midWeather['description'] as String?) ?? 'Clear',
      );
      final midIcon = (midWeather['icon'] as String?) ?? '02d';

      final parsedDate = DateTime.tryParse(key);
      final dayLabel = _formatDayLabel(parsedDate, now);

      dailyForecasts.add(
        DailyForecast(
          day: dayLabel,
          condition: midDesc,
          rainProbability: maxPop,
          tempMax: maxTemp.round(),
          tempMin: minTemp.round(),
          iconCode: midIcon,
        ),
      );
    }

    return WeatherData(
      cityName: resolvedCity,
      temperature: temp,
      condition: condition,
      description: description,
      humidity: humidity,
      windSpeedKmh: windKmh,
      rainProbability: currentRainPop,
      iconCode: iconCode,
      forecast: dailyForecasts,
    );
  }

  static String _formatDayLabel(DateTime? date, DateTime now) {
    if (date == null) return 'Day';
    final today = DateTime(now.year, now.month, now.day);
    final target = DateTime(date.year, date.month, date.day);
    final diff = target.difference(today).inDays;
    if (diff == 0) return 'Today';
    if (diff == 1) return 'Tomorrow';
    const weekdays = [
      'Monday',
      'Tuesday',
      'Wednesday',
      'Thursday',
      'Friday',
      'Saturday',
      'Sunday',
    ];
    return weekdays[date.weekday - 1];
  }

  static String _titleCase(String input) {
    if (input.isEmpty) return input;
    return input
        .split(' ')
        .where((w) => w.isNotEmpty)
        .map((w) => w[0].toUpperCase() + w.substring(1).toLowerCase())
        .join(' ');
  }
}
