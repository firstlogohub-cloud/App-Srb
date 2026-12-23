import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../core/data/app_store.dart';
import '../../core/state/app_scope.dart';
import '../../core/state/toast_cubit.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_dimensions.dart';
import '../../core/theme/app_radius.dart';
import '../../core/theme/app_shadows.dart';
import 'offline_bar.dart';
import 'toast_view.dart';

class AppFrame extends StatelessWidget {
  const AppFrame({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final content = _Chrome(child: child);
        if (constraints.maxWidth <= AppDimensions.frameBreakpoint) {
          return content;
        }
        return _DeviceFrame(maxHeight: constraints.maxHeight, child: content);
      },
    );
  }
}

class _Chrome extends StatelessWidget {
  const _Chrome({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final offline = context.select<AppStore, bool>((store) => store.offline);
    final toast = context.watch<ToastCubit>().state;
    return ColoredBox(
      color: AppColors.background,
      child: Stack(
        children: [
          Column(
            children: [
              if (offline) OfflineBar(message: context.t.offline),
              Expanded(
                child: offline
                    ? MediaQuery.removePadding(
                        context: context,
                        removeTop: true,
                        child: child,
                      )
                    : child,
              ),
            ],
          ),
          if (toast != null) ToastView(message: toast),
        ],
      ),
    );
  }
}

class _DeviceFrame extends StatelessWidget {
  const _DeviceFrame({required this.maxHeight, required this.child});

  final double maxHeight;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final height = (maxHeight - 52).clamp(0.0, AppDimensions.frameHeight);
    const size = AppDimensions.frameWidth;
    return ColoredBox(
      color: AppColors.desktopBackdrop,
      child: Center(
        child: Container(
          width: size,
          height: height,
          decoration: BoxDecoration(
            borderRadius: AppRadius.all(AppRadius.r38),
            boxShadow: [
              ...AppShadows.device,
              const BoxShadow(
                color: AppColors.deviceRing,
                spreadRadius: AppDimensions.frameRing,
              ),
            ],
          ),
          child: ClipRRect(
            borderRadius: AppRadius.all(AppRadius.r38),
            child: MediaQuery(
              data: MediaQuery.of(context).copyWith(
                size: Size(size, height),
                padding: EdgeInsets.zero,
                viewPadding: EdgeInsets.zero,
              ),
              child: child,
            ),
          ),
        ),
      ),
    );
  }
}
