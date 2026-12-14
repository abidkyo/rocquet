import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:rocquet/core/context_extension.dart';

// ---------------------------------------------------------------------------

void main() {
  group('BuildContext.textScaleLerp', () {
    testWidgets('returns from at the minimum text scale', (tester) async {
      expect(await _lerpAt(tester, 1), 56);
    });

    testWidgets('interpolates linearly between the bounds', (tester) async {
      expect(await _lerpAt(tester, 1.5), 64);
    });

    testWidgets('returns to at the maximum text scale', (tester) async {
      expect(await _lerpAt(tester, 2), 72);
    });

    testWidgets('clamps below the minimum text scale', (tester) async {
      expect(await _lerpAt(tester, 0.5), 56);
    });

    testWidgets('clamps above the maximum text scale', (tester) async {
      expect(await _lerpAt(tester, 3), 72);
    });

    testWidgets('treats no scaling as the minimum', (tester) async {
      expect(await _lerpAt(tester, null), 56);
    });
  });
}

/// Returns the lerped value for the given text scale.
///
/// A null [scale] uses [TextScaler.noScaling].
Future<double> _lerpAt(WidgetTester tester, double? scale) async {
  late double result;

  await tester.pumpWidget(
    MediaQuery(
      data: MediaQueryData(
        textScaler: scale == null
            ? TextScaler.noScaling
            : TextScaler.linear(scale),
      ),
      child: Builder(
        builder: (context) {
          result = context.textScaleLerp(from: 56, to: 72);
          return const SizedBox.shrink();
        },
      ),
    ),
  );

  return result;
}
