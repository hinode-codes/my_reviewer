import 'package:get_it/get_it.dart';

import 'shared_locators.dart';

final getItBackground = GetIt.instance;

Future<void> setupBackgroundLocator() async {
  setupCoreLocators(getItBackground, isBackgroundIsolate: true);

  await getItBackground.allReady();
}
