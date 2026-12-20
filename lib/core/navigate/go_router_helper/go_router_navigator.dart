import 'package:fastor_app_ui_widget/core/utils/globa/global_app.dart';
import 'package:fastor_app_ui_widget/core/utils/log/log.dart';
import 'package:fastor_app_ui_widget/custom_widget/animate_navigation/enum/app_page_animation.dart';
import 'package:flutter/material.dart';

import 'package:go_router/go_router.dart';

import 'go_router_string_utils.dart';


class GoRouterNavigator {
  ///------------------------------------------------------------ single pages helper

  ///++++++++++++++++++++++++++++++++++++++++++ push normal

  static Future push(BuildContext? context, String keyPage,
      {Object? arguments}) async {
    Log.i(
        "GoRouterNavigator - push() - keyPage: $keyPage #arguments: $arguments");
    context ??= GlobalApp.getNavigatorContext();
    if (context == null) throw Exception("context is null");
    await context.push(keyPage, extra: arguments);
  }

  static Future pushNamed(context, String keyPage, {Object? arguments}) async {
    Log.i(
        "GoRouterNavigator - pushNamed() - keyPage: $keyPage #arguments: $arguments");
    await push(context, keyPage, arguments: arguments);
  }

  static Future navigateTo(BuildContext? context, String keyPage,
      {Object? arguments}) async {
    Log.i(
        "GoRouterNavigator - navigateTo() - keyPage: $keyPage #arguments: $arguments");
    await push(context, keyPage, arguments: arguments);
  }

  ///++++++++++++++++++++++++++++++++++++++++++ replace

  static void pushAndReplacement(BuildContext? context, String keyPage,
      {Object? arguments}) {
    Log.i(
        "GoRouterNavigator - pushAndReplacement() - keyPage: $keyPage #arguments: $arguments");
    context ??= GlobalApp.getNavigatorContext();
    if (context == null) throw Exception("context is null");
    context.pushReplacement(keyPage, extra: arguments);
  }

  static void pushReplacement(BuildContext? context, String keyPage,
      {Object? arguments}) {
    Log.i(
        "GoRouterNavigator - pushReplacement() - keyPage: $keyPage #arguments: $arguments");
    context ??= GlobalApp.getNavigatorContext();
    if (context == null) throw Exception("context is null");
    context.pushReplacement(keyPage, extra: arguments);
  }

  static void pushReplacementNamed(BuildContext? context, String keyPage,
      {Object? arguments}) {
    try{
      Log.i(
          "GoRouterNavigator - pushReplacementNamed() - keyPage: $keyPage #arguments: $arguments");
      context ??= GlobalApp.getNavigatorContext();
      if (context == null) throw Exception("context is null");
      context.pushReplacement(keyPage, extra: arguments);
    }catch(e ){
      Log.i(
          "GoRouterNavigator - pushReplacementNamed() - error: $e ");
    }
  }

  static void pushNamedAndRemoveUntil(BuildContext? context, String keyPage,
      {Object? arguments}) {
    try{
      Log.i(
          "GoRouterNavigator - pushNamedAndRemoveUntil() - keyPage: $keyPage #arguments: $arguments");
      context ??= GlobalApp.getNavigatorContext();
      if (context == null) throw Exception("context is null");
      context.go(keyPage, extra: arguments);
    } catch (e){
      Log.i(
          "GoRouterNavigator - pushNamedAndRemoveUntil() - error: $e ");
    }
  }

  static const String _animQueryKey = 'anim';

  static Map<String, String> _animQuery(AppPageAnimationTypeEnum animation) => {
    _animQueryKey: animation.name,
  };

  static BuildContext _contextOrThrow(BuildContext? context) {
    context ??= GlobalApp.getNavigatorContext();
    if (context == null) throw Exception("context is null");
    return context;
  }

  static Future<T?> pushNamedWithAnim<T extends Object?>(
      BuildContext? context,
      String name, {
        Object? extra,
        AppPageAnimationTypeEnum animation = AppPageAnimationTypeEnum.fadeThrough,
      }) {
    Log.i(
        "GoRouterNavigator - pushNamedWithAnim() - name: $name #extra: $extra");
    return _contextOrThrow(context).pushNamed<T>(
      name,
      extra: extra,
      queryParameters: _animQuery(animation),
    );
  }

  static void pushReplacementNamedWithAnim(
      BuildContext? context,
      String name, {
        Object? extra,
        AppPageAnimationTypeEnum animation = AppPageAnimationTypeEnum.fadeThrough,
      }) {
    Log.i(
        "GoRouterNavigator - pushReplacementNamedWithAnim() - name: $name #extra: $extra");
    _contextOrThrow(context).pushReplacementNamed(
      name,
      extra: extra,
      queryParameters: _animQuery(animation),
    );
  }

  static void goNamedWithAnim(
      BuildContext? context,
      String name, {
        Object? extra,
        AppPageAnimationTypeEnum animation = AppPageAnimationTypeEnum.fadeThrough,
      }) {
    Log.i("GoRouterNavigator - goNamedWithAnim() - name: $name #extra: $extra");
    _contextOrThrow(context).goNamed(
      name,
      extra: extra,
      queryParameters: _animQuery(animation),
    );
  }

  /// Use in a route's `pageBuilder`: animates only when the route was opened
  /// through one of the `*WithAnim` methods above (with the
  /// [AppPageAnimationTypeEnum] passed there), otherwise it is go_router's default
  /// page.
  static Page<void> pageWithAnim(
      GoRouterState state,
      Widget child, {
        required Decoration backdrop,
      }) {
    final name = state.name ?? state.path;
    final arguments = <String, String>{
      ...state.pathParameters,
      ...state.uri.queryParameters,
    };
    final animation = AppPageAnimationTypeEnum.fromName(
      state.uri.queryParameters[_animQueryKey],
    );
    if (animation == null) {
      return MaterialPage<void>(
        key: state.pageKey,
        name: name,
        arguments: arguments,
        restorationId: state.pageKey.value,
        child: child,
      );
    }
    return animation.buildPage(
      key: state.pageKey,
      name: name,
      arguments: arguments,
      restorationId: state.pageKey.value,
      backdrop: backdrop,
      child: child,
    );
  }

  ///----------------------------------------------------------- back

  static void  handleBack(BuildContext context, String nameWhenFailed) {
    if (context.canPop()) {
      context.pop();
    } else {
      context.go(nameWhenFailed);
    }
  }

  static void handleBackWithAnim(
      BuildContext context,
      String nameWhenFailed, {
        AppPageAnimationTypeEnum animation = AppPageAnimationTypeEnum.fadeThrough,
      }) {
    if (context.canPop()) {
      context.pop();
    } else {
      goNamedWithAnim(context, nameWhenFailed, animation: animation);
    }
  }
  ///------------------------------------------------------------ stack shell pages helper

  static goBranchInShell(
      {required GlobalKey<StatefulNavigationShellState>? shellGlobalKey,
      required int index}) {
    Log.i(
        "GoRouterNavigator - goBranchInShell() - index: $index /shellGlobalKey: ${shellGlobalKey != null ? 'provided' : 'null'}");

    /// first priority
    if (shellGlobalKey != null && shellGlobalKey!.currentState != null) {
      shellGlobalKey.currentState!.goBranch(index);
      return;
    }

    /// second  priority
    var context = GlobalApp.getNavigatorContext();
    if (context == null) return;
    final shell = StatefulNavigationShell.maybeOf(context);
    if (shell != null) {
      shell.goBranch(index);
    }
  }

  static subPageMakePathAppended(
      {required GlobalKey<StatefulNavigationShellState>? shellGlobalKey,
      required String subPageKey}) {
    Log.i("GoRouterNavigator - pushInShell() - keyPage: $subPageKey ");
    if (shellGlobalKey == null) return;
    // _printShellInformation(shellGlobalKey!);
    var path = _getShellPath(shellGlobalKey);
    var context = _getShellContext(shellGlobalKey);
    String fullPath = path + subPageKey;
    // Log.i("GoRouterNavigator - pushInShell() - fullPath: $fullPath ");
    GoRouter.of(context).go(fullPath);
  }

  static subPageMakeSecondPageAfterMain(
      {required GlobalKey<StatefulNavigationShellState>? shellGlobalKey,
      required String subPageKey}) {
    Log.i(
        "GoRouterNavigator - subPageMakeSecondPageAfterMain() - keyPage: $subPageKey ");
    if (shellGlobalKey == null) return;
    // _printShellInformation(shellGlobalKey!);
    String pathFirstPage = _getShellPathFirstPage(shellGlobalKey);
    var context = _getShellContext(shellGlobalKey);
    String fullPath = pathFirstPage + subPageKey;
    Log.i(
        "GoRouterNavigator - subPageMakeSecondPageAfterMain() - fullPath: $fullPath ");
    GoRouter.of(context).go(fullPath);
  }

  ///-----------*------------------------------------------------- shell heper utils

  static _printShellInformation(
    GlobalKey<StatefulNavigationShellState> shellGlobalKey,
  ) {
    final shellState = shellGlobalKey.currentState;
    if (shellState == null) {
      Log.i(
          'GoRouterNavigator - _printShellInformation() - ❌ Shell state is null');
      return;
    }
    final BuildContext? branchContext = shellState.context;
    if (branchContext == null) {
      Log.i(
          'GoRouterNavigator -  _printShellInformation() - ❌ Branch context is null');
      return;
    }
    final uri = GoRouterState.of(branchContext).uri;
    Log.i('GoRouterNavigator - _printShellInformation()  - ' +
        '''
        🧭 Shell Information
        -------------------
        • Current branch index : ${shellState.currentIndex}
        • restorationId : ${shellState.restorationId}
        • Current location     : ${uri.toString()}
        • Path                 : ${uri.path}
        • Query params         : ${uri.queryParameters}
        ''');
  }

  static String _getShellPathFirstPage(
    GlobalKey<StatefulNavigationShellState> shellGlobalKey,
  ) {
    final shellState = shellGlobalKey.currentState;

    if (shellState == null) {
      Log.i('GoRouterNavigator - _getShellPath() - ❌ Shell state is null');
      return "";
    }

    final BuildContext? branchContext = shellState.context;

    if (branchContext == null) {
      Log.i('GoRouterNavigator - _getShellPath() - ❌ Branch context is null');
      return "";
    }

    final uri = GoRouterState.of(branchContext).uri;
    // Log.i('GoRouterNavigator - _getShellPath() - uri.path: ${uri.path}');
    return uri.path.toString().firstPage;
  }

  static String _getShellPath(
    GlobalKey<StatefulNavigationShellState> shellGlobalKey,
  ) {
    final shellState = shellGlobalKey.currentState;

    if (shellState == null) {
      Log.i('GoRouterNavigator - _getShellPath() - ❌ Shell state is null');
      return "";
    }

    final BuildContext? branchContext = shellState.context;

    if (branchContext == null) {
      Log.i('GoRouterNavigator - _getShellPath() - ❌ Branch context is null');
      return "";
    }

    final uri = GoRouterState.of(branchContext).uri;
    // Log.i('GoRouterNavigator - _getShellPath() - uri.path: ${uri.path}');
    return uri.path;
  }

  static BuildContext _getShellContext(
    GlobalKey<StatefulNavigationShellState> shellGlobalKey,
  ) {
    final shellState = shellGlobalKey.currentState;
    if (shellState == null) {
      Log.i('GoRouterNavigator - _getShellContext() - ❌ Shell state is null');
      return GlobalApp.getNavigatorContext()!;
    }
    return shellState.context;
  }

  ///------------------------------------------------------------- utils
  static String removeAllSlashes(String value) {
    return value.replaceAll('/', '');
  }

  /// True when this context's page is on the root navigator (above the
  /// bottom-nav shell), e.g. request details / chat. Home-branch routes must
  /// not be pushed from there (go_router builds a second shell and the back
  /// gesture crashes), so the `*RootScreen` copies are used instead.
  static bool   isAboveBottomNavShell(BuildContext context ) {
    final root = rootNavigatorKey.currentState;
    return root != null && Navigator.maybeOf(context ) == root;
  }

}
