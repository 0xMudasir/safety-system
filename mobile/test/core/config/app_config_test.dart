import 'package:flutter_test/flutter_test.dart';
import 'package:safetysystem/core/config/app_config.dart';

const _secureAddress = 'https://api.example.org/api/v1';
const _localAddress = 'http://10.0.2.2:3000/api/v1';

const _publicToken = 'pk.test-public-token';

const _buildName = '0.1.0';
const _buildNumber = '7';

AppConfig _parse(
  String? apiBaseUrl, {
  bool isRelease = false,
  String? mapboxAccessToken = _publicToken,
  String? buildName = _buildName,
  String? buildNumber = _buildNumber,
}) => AppConfig.parse({
  ConfigKey.apiBaseUrl: ?apiBaseUrl,
  ConfigKey.mapboxAccessToken: ?mapboxAccessToken,
  ConfigKey.buildName: ?buildName,
  ConfigKey.buildNumber: ?buildNumber,
}, isRelease: isRelease);

final Matcher _refusesBackendAddress = throwsA(
  isA<ConfigException>().having((error) => error.keys, 'keys', [
    ConfigKey.apiBaseUrl,
  ]),
);

void main() {
  group('AppConfig', () {
    test('reads the backend address from the build settings', () {
      expect(
        _parse(_secureAddress, isRelease: true).apiBaseUrl,
        Uri.parse(_secureAddress),
      );
    });

    test('accepts plain HTTP in a development build, for a backend on the same computer', () {
      expect(_parse(_localAddress).apiBaseUrl, Uri.parse(_localAddress));
    });

    test('SEC-4 refuses plain HTTP in a release build', () {
      expect(
        () => _parse(_localAddress, isRelease: true),
        _refusesBackendAddress,
      );
    });

    test('stops the app when the backend address is missing', () {
      expect(() => _parse(null), _refusesBackendAddress);
    });

    for (final invalid in [
      '',
      'not an address',
      '/api/v1',
      'ftp://example.org/api/v1',
    ]) {
      test('stops the app when the backend address is "$invalid"', () {
        expect(() => _parse(invalid), _refusesBackendAddress);
      });
    }

    test('reads the Mapbox public token from the build settings (SRS 5.2)', () {
      expect(
        _parse(_secureAddress, isRelease: true).mapboxAccessToken,
        _publicToken,
      );
    });

    for (final refused in [null, '', 'pk.', 'sk.test-secret-token', 'token']) {
      test('stops the app when the Mapbox token is "$refused": only a public '
          'one may be built into the app', () {
        expect(
          () => _parse(_secureAddress, mapboxAccessToken: refused),
          throwsA(
            isA<ConfigException>().having((error) => error.keys, 'keys', [
              ConfigKey.mapboxAccessToken,
            ]),
          ),
        );
      });
    }

    test('API-03 reads the app version that the Flutter tool sets from '
        'pubspec.yaml', () {
      expect(_parse(_secureAddress).appVersion, '$_buildName+$_buildNumber');
    });

    test('stops the app when the version or build number is missing', () {
      expect(
        () => _parse(_secureAddress, buildName: null, buildNumber: ''),
        throwsA(
          isA<ConfigException>().having((error) => error.keys, 'keys', [
            ConfigKey.buildName,
            ConfigKey.buildNumber,
          ]),
        ),
      );
    });

    test('names the setting and the file to pass it in', () {
      const error = ConfigException([ConfigKey.apiBaseUrl]);

      expect(
        error.toString(),
        allOf(contains(ConfigKey.apiBaseUrl), contains('env/dev.json')),
      );
    });
  });
}
