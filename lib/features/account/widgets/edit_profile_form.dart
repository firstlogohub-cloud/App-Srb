import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../common/widgets/app_text_field.dart';
import '../../../common/widgets/error_text.dart';
import '../../../common/widgets/labeled_section.dart';
import '../../../core/state/app_scope.dart';
import '../../../core/theme/app_dimensions.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/utils/formatters.dart';
import '../state/edit_profile_cubit.dart';
import '../../../common/widgets/app_dropdown.dart';
import '../../../common/widgets/link_button.dart';
import '../../../common/widgets/read_only_field.dart';
import '../../../core/constants/cities.dart';
import '../../../routing/app_navigator.dart';
import 'birth_date_field.dart';

class EditProfileForm extends StatelessWidget {
  const EditProfileForm({super.key});

  @override
  Widget build(BuildContext context) {
    final cubit = context.watch<EditProfileCubit>();
    final t = context.t;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AppDimensions.g16,
      children: [
        LabeledSection(
          label: t.nameL,
          children: [
            AppTextField(
              controller: cubit.name,
              onChanged: (_) => cubit.clearError(),
              autofillHints: const [AutofillHints.name],
            ),
          ],
        ),
        LabeledSection(
          label: t.emailL,
          children: [
            AppTextField(
              controller: cubit.email,
              onChanged: (_) => cubit.clearError(),
              hint: 'name@example.com',
              keyboardType: TextInputType.emailAddress,
              textDirection: TextDirection.ltr,
              autofillHints: const [AutofillHints.email],
            ),
          ],
        ),
        LabeledSection(
          label: t.countryL,
          children: [ReadOnlyField(Cities.country.of(context.isArabic))],
        ),
        LabeledSection(
          label: t.cityL,
          children: [
            AppDropdown<String>(
              items: [
                for (final (id, name) in Cities.values)
                  (id, name.of(context.isArabic)),
              ],
              value: cubit.state.city.isEmpty ? null : cubit.state.city,
              hint: t.cityPick,
              onChanged: cubit.selectCity,
            ),
          ],
        ),
        LabeledSection(
          label: t.birthL,
          children: [
            BirthDateField(
              value: cubit.state.birthDate,
              onPicked: cubit.pickBirthDate,
            ),
          ],
        ),
        LabeledSection(
          label: t.phoneL,
          gap: AppDimensions.g4,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    AppFormatters.ltr(
                      AppFormatters.phone(context.store.customer?.phone ?? ''),
                    ),
                    style: AppTextStyles.bodyBold,
                  ),
                ),
                LinkButton(
                  label: t.changePhone,
                  onPressed: () => AppNavigator.openChangePhone(context),
                ),
              ],
            ),
          ],
        ),
        if (cubit.state.error case final error?) ErrorText(error),
      ],
    );
  }
}
