import 'package:flutter/material.dart';

import '../../../common/widgets/skeleton.dart';
import '../../../core/theme/app_dimensions.dart';

class LoadingSkeleton extends StatelessWidget {
  const LoadingSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: 'loading',
      child: const Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: AppDimensions.g16,
        children: [
          Padding(
            padding: EdgeInsets.only(top: 8),
            child: Skeleton(height: 34, widthFactor: 0.6),
          ),
          Skeleton(height: 52),
          Skeleton(height: 150),
          Skeleton(height: 190),
        ],
      ),
    );
  }
}
