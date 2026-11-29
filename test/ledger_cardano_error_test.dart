import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
// Only the public library: apps must be able to catch DeviceBusyException without a src/ import.
import 'package:ledger_cardano_plus/ledger_cardano_plus.dart';

void main() {
  test('0x6901 maps to DeviceBusyException', () {
    final error = LedgerCardanoResponseCodeException.fromLedgerStatusCode(0x6901);

    expect(error, isA<DeviceBusyException>());
    expect(error.statusCode, 0x6901);
    expect(error.toString(), 'Device is busy (status: 0x6901)');
  });

  test('a 0x6901 reply fails the operation with DeviceBusyException', () async {
    const transformer = CardanoTransformer(LedgerConnectionType.usb);

    await expectLater(
      transformer.onTransform([
        Uint8List.fromList([0x69, 0x01]),
      ]),
      throwsA(isA<DeviceBusyException>()),
    );
  });

  test('other unknown codes still map to UnknownResponseCodeException', () {
    final error = LedgerCardanoResponseCodeException.fromLedgerStatusCode(0x6902);

    expect(error, isA<UnknownResponseCodeException>());
    expect(error.statusCode, 0x6902);
  });
}
