[![build](https://github.com/felangel/bloc/actions/workflows/main.yaml/badge.svg)](https://github.com/felangel/bloc/actions)

# flutter_weather

Search for a city, refresh the weather, and switch between Celsius and Fahrenheit. The example uses a `HydratedCubit` to restore weather state across app restarts.

## Run on the web

Use a Flutter SDK that meets the [workspace SDK constraint](../../pubspec.yaml) and has Chrome available as a web target. From the root of the cloned repository, run:

```sh
flutter pub get
cd examples/flutter_weather
flutter run -d chrome
```

To see state restoration in action, search for a city, switch temperature units, then reload the same browser tab.

## Follow the state changes

- [main.dart](lib/main.dart) initializes hydrated storage before starting the app.
- [WeatherCubit](lib/weather/cubit/weather_cubit.dart) handles city searches, refreshes, and unit changes.
- [weather_repository](packages/weather_repository) provides weather data using the [Open-Meteo client](packages/open_meteo_api).
