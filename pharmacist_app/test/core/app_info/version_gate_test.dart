import 'package:flutter_test/flutter_test.dart';
import 'package:pharmacist_app/core/app_info/version_gate.dart';

void main() {
  group('VersionGate.compare', () {
    test('compares segment by segment, not as strings', () {
      // The case a string comparison gets wrong, and the reason this is a
      // function rather than an operator on two strings.
      expect(VersionGate.compare('1.10.0', '1.9.9'), greaterThan(0));
      expect(VersionGate.compare('1.9.9', '1.10.0'), lessThan(0));
    });

    test('treats a missing segment as zero', () {
      expect(VersionGate.compare('1.2', '1.2.0'), 0);
      expect(VersionGate.compare('1.2.1', '1.2'), greaterThan(0));
      expect(VersionGate.compare('2', '1.9.9'), greaterThan(0));
    });

    test('ignores build metadata', () {
      // `1.2.3+57` and `1.2.3` are the same release as far as a support window
      // is concerned.
      expect(VersionGate.compare('1.2.3+57', '1.2.3'), 0);
      expect(VersionGate.compare('1.2.3-beta.1', '1.2.3'), 0);
    });

    test('an unparseable version sorts below a real one', () {
      // The safe direction: an unidentifiable build must not slip past a gate
      // that exists to stop exactly that.
      expect(VersionGate.compare('not-a-version', '1.0.0'), lessThan(0));
      expect(VersionGate.compare('1.0.0', 'not-a-version'), greaterThan(0));
      expect(VersionGate.compare('', '1.0.0'), lessThan(0));
    });

    test('two unparseable versions are equal', () {
      expect(VersionGate.compare('x', 'y'), 0);
    });
  });

  group('VersionGate.evaluate', () {
    test('forces an update below the minimum', () {
      expect(
        VersionGate.evaluate(
          installedVersion: '1.2.0',
          minimumSupportedVersion: '1.3.0',
        ),
        VersionGateDecision.forcedUpdate,
      );
    });

    test('is up to date exactly at the minimum', () {
      expect(
        VersionGate.evaluate(
          installedVersion: '1.3.0',
          minimumSupportedVersion: '1.3.0',
        ),
        VersionGateDecision.upToDate,
      );
    });

    test('offers an optional update when a newer version exists', () {
      expect(
        VersionGate.evaluate(
          installedVersion: '1.3.0',
          minimumSupportedVersion: '1.3.0',
          latestVersion: '1.4.0',
        ),
        VersionGateDecision.optionalUpdate,
      );
    });

    test('a forced update outranks an optional one', () {
      expect(
        VersionGate.evaluate(
          installedVersion: '1.0.0',
          minimumSupportedVersion: '1.3.0',
          latestVersion: '1.4.0',
        ),
        VersionGateDecision.forcedUpdate,
      );
    });

    test('is up to date when installed matches the latest', () {
      expect(
        VersionGate.evaluate(
          installedVersion: '1.4.0',
          minimumSupportedVersion: '1.3.0',
          latestVersion: '1.4.0',
        ),
        VersionGateDecision.upToDate,
      );
    });

    test('a build ahead of the latest is not prompted', () {
      // An internal build must not be nagged to downgrade.
      expect(
        VersionGate.evaluate(
          installedVersion: '1.5.0',
          minimumSupportedVersion: '1.3.0',
          latestVersion: '1.4.0',
        ),
        VersionGateDecision.upToDate,
      );
    });

    test('an unidentifiable installed version is forced to update', () {
      expect(
        VersionGate.evaluate(
          installedVersion: 'unknown',
          minimumSupportedVersion: '1.0.0',
        ),
        VersionGateDecision.forcedUpdate,
      );
    });
  });
}
