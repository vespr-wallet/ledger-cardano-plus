import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:ledger_cardano_plus/ledger_cardano_plus.dart';
import 'package:ledger_flutter_plus/ledger_flutter_plus.dart' as sdk;
import 'package:ledger_flutter_plus/ledger_flutter_plus_dart.dart' as sdk show LedgerRawOperation;

/// Answers each command with the next of [answers], which returns the reply bytes or throws.
class _FakeConnectionManager extends Fake implements sdk.ConnectionManager {
  _FakeConnectionManager(this.answers);

  final List<List<int> Function()> answers;
  int commands = 0;

  @override
  Future<T> sendRawOperation<T>(
    sdk.LedgerDevice device,
    sdk.LedgerRawOperation<T> operation,
    sdk.LedgerTransformer? transformer,
  ) async => operation.read(sdk.ByteDataReader()..add(Uint8List.fromList(answers[commands++]())));
}

CardanoLedgerConnection _connection(_FakeConnectionManager manager) => CardanoLedgerConnection(
  connectionType: LedgerConnectionType.usb,
  ledgerConnection: sdk.LedgerConnection(
    manager,
    const sdk.LedgerDevice(
      id: 'test',
      name: 'test',
      connectionType: sdk.ConnectionType.usb,
      deviceInfo: sdk.LedgerDeviceType.nanoX,
    ),
  ),
);

void main() {
  group('lastKnownVersion', () {
    test('is the version read by an earlier call, also after a later call fails, and sends no command', () async {
      final manager = _FakeConnectionManager([
        () => [7, 1, 4, 0],
        () => List.filled(64, 0),
        () => throw DeviceLockedException(),
      ]);
      final connection = _connection(manager);
      expect(connection.lastKnownVersion, isNull);
      expect(manager.commands, 0);

      await connection.getExtendedPublicKey(request: ExtendedPublicKeyRequest.shelley(accountIndex: 0));
      expect(connection.lastKnownVersion?.versionName, '7.1.4');

      await expectLater(connection.getVersion(), throwsA(isA<DeviceLockedException>()));
      expect(connection.lastKnownVersion?.versionName, '7.1.4');
      expect(manager.commands, 3);
    });

    test('stays null when the version could not be read, and the call fails with the original error', () async {
      final connection = _connection(_FakeConnectionManager([() => throw DeviceLockedException()]));

      await expectLater(connection.getVersion(), throwsA(isA<DeviceLockedException>()));
      expect(connection.lastKnownVersion, isNull);
    });
  });
}
