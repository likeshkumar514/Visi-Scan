import 'package:get/get.dart';
import 'package:visiting_card_scanner/controllers/card_controllers.dart';
import 'package:visiting_card_scanner/views/home_view.dart';
import 'package:visiting_card_scanner/views/result_view.dart';

/// Defines all app routes using GetX navigation
class AppPages {
  static const INITIAL = '/';

  static final routes = [
    GetPage(
      name: INITIAL,
      page: () => const HomeView(),
      binding: BindingsBuilder(() {
        Get.put(CardController()); // Bind controller globally
      }),
    ),
    GetPage(name: '/result', page: () => const ResultView()),
  ];
}
