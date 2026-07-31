import 'package:flutter_test/flutter_test.dart';
import 'package:a11y_lens/a11y_lens.dart';
import 'package:a11y_lens/a11y_lens_platform_interface.dart';
import 'package:a11y_lens/a11y_lens_method_channel.dart';
import 'package:plugin_platform_interface/plugin_platform_interface.dart';

class MockA11yLensPlatform
    with MockPlatformInterfaceMixin
    implements A11yLensPlatform {
  @override
  Future<String?> getPlatformVersion() => Future.value('42');
}

void main() {
  final A11yLensPlatform initialPlatform = A11yLensPlatform.instance;

  test('$MethodChannelA11yLens is the default instance', () {
    expect(initialPlatform, isInstanceOf<MethodChannelA11yLens>());
  });

  test('getPlatformVersion', () async {
    A11yLens a11yLensPlugin = A11yLens();
    MockA11yLensPlatform fakePlatform = MockA11yLensPlatform();
    A11yLensPlatform.instance = fakePlatform;

    expect(await a11yLensPlugin.getPlatformVersion(), '42');
  });
}
