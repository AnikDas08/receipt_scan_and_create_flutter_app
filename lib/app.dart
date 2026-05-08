import 'package:flutter/material.dart';
import 'package:core_kit/utils/core_screen_utils.dart';
import 'package:get/get.dart';
import 'package:rizipt_receipt_app/config/dependency/dependency_injection.dart';

import 'config/corekit_config/corekit_config_impl.dart';
import 'config/getx/getx_custom_observer.dart';
import 'config/route/app_routes.dart';
import 'config/scroll_behavior/scroll_behavior.dart';
import 'config/theme/light_theme.dart';
import 'config/core/app_wrapper.dart';


import 'package:core_kit/core_kit.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';


GlobalKey<NavigatorState> navigatorKey = GlobalKey<NavigatorState>();
GlobalKey<ScaffoldMessengerState> scaffoldMessengerKey =
GlobalKey<ScaffoldMessengerState>();

class CustomScrollBehavior extends MaterialScrollBehavior {
  @override
  ScrollPhysics getScrollPhysics(BuildContext context) {
    return const BouncingScrollPhysics(); // or ClampingScrollPhysics, etc.
  }

  @override
  ScrollViewKeyboardDismissBehavior getKeyboardDismissBehavior(
      BuildContext context,
      ) {
    return ScrollViewKeyboardDismissBehavior.onDrag;
  }
}

class AutoAdvancePolicy extends WidgetOrderTraversalPolicy {
  @override
  bool inDirection(FocusNode currentNode, TraversalDirection direction) {
    currentNode.nextFocus();
    return super.inDirection(currentNode, direction);
  }
}

class MainEntryApp extends StatelessWidget {
  const MainEntryApp({super.key});

  @override
  Widget build(BuildContext context) {
    return CoreKit.builder(
      config: CorekitConfigImpl(),
      navigatorKey: navigatorKey,
      app: (corkitInitBuilder) {
        return _materialApp(corkitInitBuilder);
      },
    );
  }

  Widget _materialApp(CorkitInitBuilder builder) {
    return FocusTraversalGroup(
      policy: AutoAdvancePolicy(),
      child: GetMaterialApp(
        initialBinding: DependencyInjection(),
        scaffoldMessengerKey: scaffoldMessengerKey,
        scrollBehavior: CustomScrollBehavior(),
        navigatorObservers: [NavigationObserver()],
        debugShowCheckedModeBanner: false,
        // defaultTransition: Transition.,
        initialRoute: AppRoutes.splash,
        getPages: AppRoutes.routes,
        theme: themeData,
        //scaffoldMessengerKey: scaffoldMessengerKey,
        themeMode: ThemeMode.light,
        enableLog: true,
        defaultGlobalState: true,
        transitionDuration: const Duration(microseconds: 100),
        navigatorKey: navigatorKey,
        builder: builder,
      ),
    );
  }
}
// class MyApp extends StatelessWidget {
//   const MyApp({super.key});
//
//   @override
//   Widget build(BuildContext context) {
//     return AppWrapper(
//       child: ScreenUtilInit(
//         designSize: const Size(428, 926),
//         minTextAdapt: true,
//         splitScreenMode: true,
//
//         builder: (context, child) {
//           return GetMaterialApp(
//             debugShowCheckedModeBanner: false,
//             scrollBehavior: const AppScrollBehavior(),
//             navigatorKey: Get.key,
//             theme: themeData,
//             defaultTransition: Transition.fadeIn,
//             transitionDuration: const Duration(milliseconds: 200),
//             initialRoute: AppRoutes.splash,
//             getPages: AppRoutes.routes,
//           );
//         },
//       ),
//     );
//   }
// }
