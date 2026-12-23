import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

import 'common/widgets/app_frame.dart';
import 'core/data/app_store.dart';
import 'core/l10n/app_strings.dart';
import 'core/state/app_scope.dart';
import 'core/state/app_settings.dart';
import 'core/state/toast_cubit.dart';
import 'core/theme/app_theme.dart';
import 'routing/app_router.dart';
import 'routing/app_routes.dart';

class SrbApp extends StatefulWidget {
  SrbApp({
    super.key,
    required this.store,
    AppSettings? settings,
    ToastCubit? toast,
    this.initialRoute = AppRoutes.launch,
  }) : settings = settings ?? AppSettings(),
       toast = toast ?? ToastCubit();

  final AppStore store;
  final AppSettings settings;
  final ToastCubit toast;
  final String initialRoute;

  @override
  State<SrbApp> createState() => _SrbAppState();
}

class _SrbAppState extends State<SrbApp> {
  final _navigator = GlobalKey<NavigatorState>();

  @override
  void initState() {
    super.initState();
    widget.store.onSessionExpired = _onSessionExpired;
    widget.store.onNotice = _onNotice;
    widget.store.onNotificationOpened = _onNotificationOpened;
  }

  @override
  void dispose() {
    widget.store.onSessionExpired = null;
    widget.store.onNotice = null;
    widget.store.onNotificationOpened = null;
    super.dispose();
  }

  void _onSessionExpired() {
    _navigator.currentState?.pushNamedAndRemoveUntil(
      AppRoutes.phone,
      (_) => false,
    );
    widget.toast.show(AppStrings(widget.settings.isArabic).sessionExpired);
  }

  void _onNotificationOpened() {
    if (widget.store.customer == null) return;
    _navigator.currentState?.pushNamed(AppRoutes.notifications);
  }

  void _onNotice(AppNotice notice) {
    final t = AppStrings(widget.settings.isArabic);
    widget.toast.show(switch (notice) {
      AppNotice.signOutUnconfirmed => t.signOutUnconfirmed,
      AppNotice.signOutIncompleteOnDevice => t.signOutIncomplete,
      AppNotice.signInNotSaved => t.signInNotSaved,
    });
  }

  @override
  Widget build(BuildContext context) {
    return AppScope(
      store: widget.store,
      settings: widget.settings,
      toast: widget.toast,
      child: BlocBuilder<AppSettings, bool>(
        bloc: widget.settings,
        builder: (context, isArabic) => MaterialApp(
          title: 'SRB',
          debugShowCheckedModeBanner: false,
          theme: AppTheme.light,
          locale: Locale(isArabic ? 'ar' : 'en'),
          supportedLocales: const [Locale('ar'), Locale('en')],
          localizationsDelegates: const [
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          scrollBehavior: const MaterialScrollBehavior().copyWith(
            scrollbars: false,
          ),
          navigatorKey: _navigator,
          onGenerateInitialRoutes: (name) => [
            AppRouter.onGenerateRoute(RouteSettings(name: name)),
          ],
          initialRoute: widget.initialRoute,
          onGenerateRoute: AppRouter.onGenerateRoute,
          builder: (context, child) => AppFrame(child: child!),
        ),
      ),
    );
  }
}
