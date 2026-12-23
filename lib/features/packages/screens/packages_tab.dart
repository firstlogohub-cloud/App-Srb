import 'package:flutter/material.dart';

import '../../../common/widgets/segmented_tabs.dart';
import '../../../core/data/app_store.dart';
import '../../../core/state/app_scope.dart';
import '../../../core/theme/app_dimensions.dart';
import '../../../core/theme/app_text_styles.dart';
import '../widgets/my_packages_list.dart';
import '../widgets/salon_plans_list.dart';

class PackagesTab extends StatelessWidget {
  const PackagesTab({super.key});

  @override
  Widget build(BuildContext context) {
    final t = context.t;
    final store = context.store;
    final segment = store.packagesSegment;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AppDimensions.g16,
      children: [
        Padding(
          padding: const EdgeInsets.only(top: 6),
          child: Text(t.tPkgs, style: AppTextStyles.h1),
        ),
        SegmentedTabs(
          labels: [t.myPkgs, t.salonPkgs],
          selected: segment.index,
          onChanged: (i) => store.setPackagesSegment(PackagesSegment.values[i]),
        ),
        if (segment == PackagesSegment.mine)
          const MyPackagesList()
        else
          const SalonPlansList(),
      ],
    );
  }
}
