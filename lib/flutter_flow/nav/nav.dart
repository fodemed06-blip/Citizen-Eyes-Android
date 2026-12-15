import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '/auth/firebase_auth/auth_util.dart';
import '/backend/backend.dart';

import '/auth/base_auth_user_provider.dart';

import '/backend/push_notifications/push_notifications_handler.dart'
    show PushNotificationsHandler;
import '/main.dart';
import '/flutter_flow/flutter_flow_util.dart';

import '/index.dart';

export 'package:go_router/go_router.dart';
export 'serialization_util.dart';

const kTransitionInfoKey = '__transition_info__';

GlobalKey<NavigatorState> appNavigatorKey = GlobalKey<NavigatorState>();

class AppStateNotifier extends ChangeNotifier {
  AppStateNotifier._();

  static AppStateNotifier? _instance;
  static AppStateNotifier get instance => _instance ??= AppStateNotifier._();

  BaseAuthUser? initialUser;
  BaseAuthUser? user;
  bool showSplashImage = true;
  String? _redirectLocation;

  /// Determines whether the app will refresh and build again when a sign
  /// in or sign out happens. This is useful when the app is launched or
  /// on an unexpected logout. However, this must be turned off when we
  /// intend to sign in/out and then navigate or perform any actions after.
  /// Otherwise, this will trigger a refresh and interrupt the action(s).
  bool notifyOnAuthChange = true;

  bool get loading => user == null || showSplashImage;
  bool get loggedIn => user?.loggedIn ?? false;
  bool get initiallyLoggedIn => initialUser?.loggedIn ?? false;
  bool get shouldRedirect => loggedIn && _redirectLocation != null;

  String getRedirectLocation() => _redirectLocation!;
  bool hasRedirect() => _redirectLocation != null;
  void setRedirectLocationIfUnset(String loc) => _redirectLocation ??= loc;
  void clearRedirectLocation() => _redirectLocation = null;

  /// Mark as not needing to notify on a sign in / out when we intend
  /// to perform subsequent actions (such as navigation) afterwards.
  void updateNotifyOnAuthChange(bool notify) => notifyOnAuthChange = notify;

  void update(BaseAuthUser newUser) {
    final shouldUpdate =
        user?.uid == null || newUser.uid == null || user?.uid != newUser.uid;
    initialUser ??= newUser;
    user = newUser;
    // Refresh the app on auth change unless explicitly marked otherwise.
    // No need to update unless the user has changed.
    if (notifyOnAuthChange && shouldUpdate) {
      notifyListeners();
    }
    // Once again mark the notifier as needing to update on auth change
    // (in order to catch sign in / out events).
    updateNotifyOnAuthChange(true);
  }

  void stopShowingSplashImage() {
    showSplashImage = false;
    notifyListeners();
  }
}

GoRouter createRouter(AppStateNotifier appStateNotifier) => GoRouter(
      initialLocation: '/',
      debugLogDiagnostics: true,
      refreshListenable: appStateNotifier,
      navigatorKey: appNavigatorKey,
      errorBuilder: (context, state) =>
          appStateNotifier.loggedIn ? NavBarPage() : AuthentificationWidget(),
      routes: [
        FFRoute(
          name: '_initialize',
          path: '/',
          builder: (context, _) {
            if (!appStateNotifier.loggedIn) return AuthentificationWidget();
            return FutureBuilder<bool>(
              future: currentUserReference == null
                  ? Future.value(false)
                  : FirebaseFirestore.instance
                      .collection('users')
                      .doc(currentUserReference!.id)
                      .get()
                      .then((doc) =>
                          doc.data()?['has_seen_onboarding'] == true),
              builder: (context, snapshot) {
                if (!snapshot.hasData) {
                  return Container(
                    color: Colors.white,
                    child: Center(
                      child: Image.asset(
                        'assets/images/logo-png.png',
                        width: 160,
                        fit: BoxFit.contain,
                      ),
                    ),
                  );
                }
                return snapshot.data! ? NavBarPage() : OnboardingWidget();
              },
            );
          },
        ),
        FFRoute(
          name: AuthentificationWidget.routeName,
          path: AuthentificationWidget.routePath,
          builder: (context, params) => AuthentificationWidget(),
        ),
        FFRoute(
          name: OnboardingWidget.routeName,
          path: OnboardingWidget.routePath,
          requireAuth: true,
          builder: (context, params) => OnboardingWidget(),
        ),
        FFRoute(
          name: InformationProfilWidget.routeName,
          path: InformationProfilWidget.routePath,
          builder: (context, params) => InformationProfilWidget(),
        ),
        FFRoute(
          name: EditProfileWidget.routeName,
          path: EditProfileWidget.routePath,
          requireAuth: true,
          builder: (context, params) => EditProfileWidget(),
        ),
        FFRoute(
          name: MapPagemodelWidget.routeName,
          path: MapPagemodelWidget.routePath,
          requireAuth: true,
          builder: (context, params) => MapPagemodelWidget(),
        ),
        FFRoute(
          name: NewsPageWidget.routeName,
          path: NewsPageWidget.routePath,
          requireAuth: true,
          // L'onglet Actualités a été remplacé : on ouvre l'accueil.
          builder: (context, params) => NavBarPage(initialPage: 'HomePage'),
        ),
        FFRoute(
          name: CityPageWidget.routeName,
          path: CityPageWidget.routePath,
          requireAuth: true,
          // Le jeu n'est plus dans la barre (remplacé par « Mon espace ») :
          // les anciens liens vers /cityPage ouvrent l'accueil.
          builder: (context, params) => NavBarPage(initialPage: 'HomePage'),
        ),
        FFRoute(
          name: MySpacePageWidget.routeName,
          path: MySpacePageWidget.routePath,
          requireAuth: true,
          builder: (context, params) => NavBarPage(initialPage: 'MySpacePage'),
        ),
        FFRoute(
          name: ProfilePageWidget.routeName,
          path: ProfilePageWidget.routePath,
          requireAuth: true,
          builder: (context, params) => params.isEmpty
              ? NavBarPage(initialPage: 'ProfilePage')
              : ProfilePageWidget(),
        ),
        FFRoute(
          name: UpdateReportingsWidget.routeName,
          path: UpdateReportingsWidget.routePath,
          requireAuth: true,
          asyncParams: {
            'reportingsRef':
                getDoc(['reportings'], ReportingsRecord.fromSnapshot),
          },
          builder: (context, params) => UpdateReportingsWidget(
            reportingsRef: params.getParam(
              'reportingsRef',
              ParamType.Document,
            ),
            myreportingsRef: params.getParam(
              'myreportingsRef',
              ParamType.DocumentReference,
              isList: false,
              collectionNamePath: ['users', 'my_reportings'],
            ),
          ),
        ),
        FFRoute(
          name: ArticlePageWidget.routeName,
          path: ArticlePageWidget.routePath,
          requireAuth: true,
          builder: (context, params) => ArticlePageWidget(
            articleData: params.getParam(
              'articleData',
              ParamType.JSON,
            ),
          ),
        ),
        FFRoute(
          name: WebPageWidget.routeName,
          path: WebPageWidget.routePath,
          requireAuth: true,
          builder: (context, params) => WebPageWidget(
            webAdress: params.getParam(
              'webAdress',
              ParamType.String,
            ),
          ),
        ),
        FFRoute(
          name: ReportingsDetailsWidget.routeName,
          path: ReportingsDetailsWidget.routePath,
          requireAuth: true,
          builder: (context, params) => ReportingsDetailsWidget(
            refReportings: params.getParam(
              'refReportings',
              ParamType.DocumentReference,
              isList: false,
              collectionNamePath: ['reportings'],
            ),
          ),
        ),
        FFRoute(
          name: PublicProfileWidget.routeName,
          path: PublicProfileWidget.routePath,
          requireAuth: true,
          builder: (context, params) => PublicProfileWidget(
            userRef: params.getParam(
              'userRef',
              ParamType.DocumentReference,
              isList: false,
              collectionNamePath: ['users'],
            ),
          ),
        ),
        FFRoute(
          name: HomePageWidget.routeName,
          path: HomePageWidget.routePath,
          requireAuth: true,
          builder: (context, params) => params.isEmpty
              ? NavBarPage(initialPage: 'HomePage')
              : HomePageWidget(),
        ),
        FFRoute(
          name: ReportpageWidget.routeName,
          path: ReportpageWidget.routePath,
          requireAuth: true,
          asyncParams: {
            'refreport': getDoc(['reportings'], ReportingsRecord.fromSnapshot),
          },
          builder: (context, params) => ReportpageWidget(
            refreport: params.getParam(
              'refreport',
              ParamType.Document,
            ),
          ),
        ),
        FFRoute(
          name: MapPageWidget.routeName,
          path: MapPageWidget.routePath,
          requireAuth: true,
          builder: (context, params) => params.isEmpty
              ? NavBarPage(initialPage: 'MapPage')
              : MapPageWidget(),
        ),
        FFRoute(
          name: ChangepasswordWidget.routeName,
          path: ChangepasswordWidget.routePath,
          requireAuth: true,
          builder: (context, params) => ChangepasswordWidget(),
        ),
        FFRoute(
          name: RankingPageWidget.routeName,
          path: RankingPageWidget.routePath,
          requireAuth: true,
          builder: (context, params) => RankingPageWidget(
            rank: params.getParam(
              'rank',
              ParamType.int,
            ),
          ),
        ),
        FFRoute(
          name: AnnouncementCreateWidget.routeName,
          path: AnnouncementCreateWidget.routePath,
          requireAuth: true,
          builder: (context, params) => AnnouncementCreateWidget(),
        ),
        FFRoute(
          name: ReportingModerationWidget.routeName,
          path: ReportingModerationWidget.routePath,
          requireAuth: true,
          builder: (context, params) => ReportingModerationWidget(),
        ),
        FFRoute(
          name: RewardsCatalogWidget.routeName,
          path: RewardsCatalogWidget.routePath,
          requireAuth: true,
          builder: (context, params) => RewardsCatalogWidget(),
        ),
        FFRoute(
          name: AnnouncementResultsWidget.routeName,
          path: AnnouncementResultsWidget.routePath,
          requireAuth: true,
          builder: (context, params) => AnnouncementResultsWidget(
            announcementRef: params.getParam(
              'announcementRef',
              ParamType.DocumentReference,
              isList: false,
              collectionNamePath: ['announcements'],
            ),
          ),
        ),
        FFRoute(
          name: AnnouncementsListWidget.routeName,
          path: AnnouncementsListWidget.routePath,
          requireAuth: true,
          builder: (context, params) => AnnouncementsListWidget(),
        ),
        // Contenu municipal (accueil façon Neocity View).
        FFRoute(
          name: CityNewsListWidget.routeName,
          path: CityNewsListWidget.routePath,
          requireAuth: true,
          builder: (context, params) => CityNewsListWidget(),
        ),
        FFRoute(
          name: CityEventsListWidget.routeName,
          path: CityEventsListWidget.routePath,
          requireAuth: true,
          builder: (context, params) => CityEventsListWidget(),
        ),
        FFRoute(
          name: CityThemePageWidget.routeName,
          path: CityThemePageWidget.routePath,
          requireAuth: true,
          builder: (context, params) => CityThemePageWidget(
            theme: params.getParam('theme', ParamType.String),
          ),
        ),
        FFRoute(
          name: CityMobilityPageWidget.routeName,
          path: CityMobilityPageWidget.routePath,
          requireAuth: true,
          builder: (context, params) => const CityMobilityPageWidget(),
        ),
        FFRoute(
          name: CitySportPageWidget.routeName,
          path: CitySportPageWidget.routePath,
          requireAuth: true,
          builder: (context, params) => const CitySportPageWidget(),
        ),
        FFRoute(
          name: CityYouthPageWidget.routeName,
          path: CityYouthPageWidget.routePath,
          requireAuth: true,
          builder: (context, params) => const CityYouthPageWidget(),
        ),
        FFRoute(
          name: CityCulturePageWidget.routeName,
          path: CityCulturePageWidget.routePath,
          requireAuth: true,
          builder: (context, params) => const CityCulturePageWidget(),
        ),
        FFRoute(
          name: CityAdminPageWidget.routeName,
          path: CityAdminPageWidget.routePath,
          requireAuth: true,
          builder: (context, params) => const CityAdminPageWidget(),
        ),
        FFRoute(
          name: CityContentDetailWidget.routeName,
          path: CityContentDetailWidget.routePath,
          requireAuth: true,
          builder: (context, params) => CityContentDetailWidget(
            kind: params.getParam('kind', ParamType.String),
            docId: params.getParam('docId', ParamType.String),
          ),
        ),
        FFRoute(
          name: AnnouncementResponseWidget.routeName,
          path: AnnouncementResponseWidget.routePath,
          requireAuth: true,
          builder: (context, params) => AnnouncementResponseWidget(
            announcementRef: params.getParam(
              'announcementRef',
              ParamType.DocumentReference,
              isList: false,
              collectionNamePath: ['announcements'],
            ),
          ),
        ),
      ].map((r) => r.toRoute(appStateNotifier)).toList(),
    );

extension NavParamExtensions on Map<String, String?> {
  Map<String, String> get withoutNulls => Map.fromEntries(
        entries
            .where((e) => e.value != null)
            .map((e) => MapEntry(e.key, e.value!)),
      );
}

extension NavigationExtensions on BuildContext {
  void goNamedAuth(
    String name,
    bool mounted, {
    Map<String, String> pathParameters = const <String, String>{},
    Map<String, String> queryParameters = const <String, String>{},
    Object? extra,
    bool ignoreRedirect = false,
  }) =>
      !mounted || GoRouter.of(this).shouldRedirect(ignoreRedirect)
          ? null
          : goNamed(
              name,
              pathParameters: pathParameters,
              queryParameters: queryParameters,
              extra: extra,
            );

  void pushNamedAuth(
    String name,
    bool mounted, {
    Map<String, String> pathParameters = const <String, String>{},
    Map<String, String> queryParameters = const <String, String>{},
    Object? extra,
    bool ignoreRedirect = false,
  }) =>
      !mounted || GoRouter.of(this).shouldRedirect(ignoreRedirect)
          ? null
          : pushNamed(
              name,
              pathParameters: pathParameters,
              queryParameters: queryParameters,
              extra: extra,
            );

  void safePop() {
    // If there is only one route on the stack, navigate to the initial
    // page instead of popping.
    if (canPop()) {
      pop();
    } else {
      go('/');
    }
  }
}

extension GoRouterExtensions on GoRouter {
  AppStateNotifier get appState => AppStateNotifier.instance;
  void prepareAuthEvent([bool ignoreRedirect = false]) =>
      appState.hasRedirect() && !ignoreRedirect
          ? null
          : appState.updateNotifyOnAuthChange(false);
  bool shouldRedirect(bool ignoreRedirect) =>
      !ignoreRedirect && appState.hasRedirect();
  void clearRedirectLocation() => appState.clearRedirectLocation();
  void setRedirectLocationIfUnset(String location) =>
      appState.updateNotifyOnAuthChange(false);
}

extension _GoRouterStateExtensions on GoRouterState {
  Map<String, dynamic> get extraMap =>
      extra != null ? extra as Map<String, dynamic> : {};
  Map<String, dynamic> get allParams => <String, dynamic>{}
    ..addAll(pathParameters)
    ..addAll(uri.queryParameters)
    ..addAll(extraMap);
  TransitionInfo get transitionInfo => extraMap.containsKey(kTransitionInfoKey)
      ? extraMap[kTransitionInfoKey] as TransitionInfo
      : TransitionInfo.appDefault();
}

class FFParameters {
  FFParameters(this.state, [this.asyncParams = const {}]);

  final GoRouterState state;
  final Map<String, Future<dynamic> Function(String)> asyncParams;

  Map<String, dynamic> futureParamValues = {};

  // Parameters are empty if the params map is empty or if the only parameter
  // present is the special extra parameter reserved for the transition info.
  bool get isEmpty =>
      state.allParams.isEmpty ||
      (state.allParams.length == 1 &&
          state.extraMap.containsKey(kTransitionInfoKey));
  bool isAsyncParam(MapEntry<String, dynamic> param) =>
      asyncParams.containsKey(param.key) && param.value is String;
  bool get hasFutures => state.allParams.entries.any(isAsyncParam);
  Future<bool> completeFutures() => Future.wait(
        state.allParams.entries.where(isAsyncParam).map(
          (param) async {
            final doc = await asyncParams[param.key]!(param.value)
                .onError((_, __) => null);
            if (doc != null) {
              futureParamValues[param.key] = doc;
              return true;
            }
            return false;
          },
        ),
      ).onError((_, __) => [false]).then((v) => v.every((e) => e));

  dynamic getParam<T>(
    String paramName,
    ParamType type, {
    bool isList = false,
    List<String>? collectionNamePath,
    StructBuilder<T>? structBuilder,
  }) {
    if (futureParamValues.containsKey(paramName)) {
      return futureParamValues[paramName];
    }
    if (!state.allParams.containsKey(paramName)) {
      return null;
    }
    final param = state.allParams[paramName];
    // Got parameter from `extras`, so just directly return it.
    if (param is! String) {
      return param;
    }
    // Return serialized value.
    return deserializeParam<T>(
      param,
      type,
      isList,
      collectionNamePath: collectionNamePath,
      structBuilder: structBuilder,
    );
  }
}

class FFRoute {
  const FFRoute({
    required this.name,
    required this.path,
    required this.builder,
    this.requireAuth = false,
    this.asyncParams = const {},
    this.routes = const [],
  });

  final String name;
  final String path;
  final bool requireAuth;
  final Map<String, Future<dynamic> Function(String)> asyncParams;
  final Widget Function(BuildContext, FFParameters) builder;
  final List<GoRoute> routes;

  GoRoute toRoute(AppStateNotifier appStateNotifier) => GoRoute(
        name: name,
        path: path,
        redirect: (context, state) {
          if (appStateNotifier.shouldRedirect) {
            final redirectLocation = appStateNotifier.getRedirectLocation();
            appStateNotifier.clearRedirectLocation();
            return redirectLocation;
          }

          if (requireAuth && !appStateNotifier.loggedIn) {
            appStateNotifier.setRedirectLocationIfUnset(state.uri.toString());
            return '/authentification';
          }
          return null;
        },
        pageBuilder: (context, state) {
          fixStatusBarOniOS16AndBelow(context);
          final ffParams = FFParameters(state, asyncParams);
          final page = ffParams.hasFutures
              ? FutureBuilder(
                  future: ffParams.completeFutures(),
                  builder: (context, _) => builder(context, ffParams),
                )
              : builder(context, ffParams);
          final child = appStateNotifier.loading
              ? isWeb
                  ? Container()
                  : Container(
                      color: Colors.white,
                      child: Center(
                        child: Image.asset(
                          'assets/images/logo-png.png',
                          width: 230.0,
                          fit: BoxFit.contain,
                        ),
                      ),
                    )
              : PushNotificationsHandler(child: page);

          final transitionInfo = state.transitionInfo;
          return transitionInfo.hasTransition
              ? CustomTransitionPage(
                  key: state.pageKey,
                  name: state.name,
                  child: child,
                  transitionDuration: transitionInfo.duration,
                  transitionsBuilder:
                      (context, animation, secondaryAnimation, child) =>
                          PageTransition(
                    type: transitionInfo.transitionType,
                    duration: transitionInfo.duration,
                    reverseDuration: transitionInfo.duration,
                    alignment: transitionInfo.alignment,
                    child: child,
                  ).buildTransitions(
                    context,
                    animation,
                    secondaryAnimation,
                    child,
                  ),
                )
              : MaterialPage(
                  key: state.pageKey, name: state.name, child: child);
        },
        routes: routes,
      );
}

class TransitionInfo {
  const TransitionInfo({
    required this.hasTransition,
    this.transitionType = PageTransitionType.fade,
    this.duration = const Duration(milliseconds: 300),
    this.alignment,
  });

  final bool hasTransition;
  final PageTransitionType transitionType;
  final Duration duration;
  final Alignment? alignment;

  static TransitionInfo appDefault() => TransitionInfo(hasTransition: false);
}

class RootPageContext {
  const RootPageContext(this.isRootPage, [this.errorRoute]);
  final bool isRootPage;
  final String? errorRoute;

  static bool isInactiveRootPage(BuildContext context) {
    final rootPageContext = context.read<RootPageContext?>();
    final isRootPage = rootPageContext?.isRootPage ?? false;
    final location = GoRouterState.of(context).uri.toString();
    return isRootPage &&
        location != '/' &&
        location != rootPageContext?.errorRoute;
  }

  static Widget wrap(Widget child, {String? errorRoute}) => Provider.value(
        value: RootPageContext(true, errorRoute),
        child: child,
      );
}

extension GoRouterLocationExtension on GoRouter {
  String getCurrentLocation() {
    final RouteMatch lastMatch = routerDelegate.currentConfiguration.last;
    final RouteMatchList matchList = lastMatch is ImperativeRouteMatch
        ? lastMatch.matches
        : routerDelegate.currentConfiguration;
    return matchList.uri.toString();
  }
}
