import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../data/app_store.dart';
import '../l10n/app_strings.dart';
import '../utils/formatters.dart';
import 'app_settings.dart';
import 'toast_cubit.dart';

class AppScope extends StatelessWidget {
  const AppScope({
    super.key,
    required this.store,
    required this.settings,
    required this.toast,
    required this.child,
  });

  final AppStore store;
  final AppSettings settings;
  final ToastCubit toast;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider<AppStore>.value(value: store),
        BlocProvider<AppSettings>.value(value: settings),
        BlocProvider<ToastCubit>.value(value: toast),
      ],
      child: child,
    );
  }
}

extension AppScopeContext on BuildContext {
  AppStore get store => watch<AppStore>();
  AppSettings get settings => watch<AppSettings>();
  AppStrings get t => AppStrings(isArabic);
  AppFormatters get fmt => AppFormatters(isArabic);
  bool get isArabic => watch<AppSettings>().isArabic;

  AppStore get readStore => read<AppStore>();
  AppStrings get readT => AppStrings(read<AppSettings>().isArabic);
  AppStrings Function() get liveStrings {
    final settings = read<AppSettings>();
    return () => AppStrings(settings.isArabic);
  }

  void showToast(String message) => read<ToastCubit>().show(message);
}
