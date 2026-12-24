import 'package:dotto/domain/entity/subject_requirement_type.dart';
import 'package:dotto/l10n/app_localizations.dart';
import 'package:dotto/l10n/app_localizations_ja.dart';
import 'package:dotto/presentation/course/requirement_cell_style.dart';
import 'package:material_ui/material_ui.dart';

/// 時間割の必修・選択の色分けを説明する凡例。
final class RequirementLegend extends StatelessWidget {
  const new({super.key});

  static const double _swatchSize = 17;
  static const double _swatchRadius = 4;
  static const double _itemSpacing = 8;
  static const double _swatchLabelSpacing = 4;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context) ?? AppLocalizationsJa();
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: timetableCellMargin),
      child: Row(
        spacing: _itemSpacing,
        children: [
          _RequirementLegendItem(
            requirementType: SubjectRequirementType.required,
            label: l10n.courseRequirementRequired,
          ),
          _RequirementLegendItem(
            requirementType: SubjectRequirementType.optional,
            label: l10n.courseRequirementOptional,
          ),
        ],
      ),
    );
  }
}

final class _RequirementLegendItem extends StatelessWidget {
  const new({required this.requirementType, required this.label});

  final SubjectRequirementType requirementType;
  final String label;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final style = RequirementCellStyle.of(theme, requirementType);
    return Row(
      spacing: RequirementLegend._swatchLabelSpacing,
      children: [
        Container(
          width: RequirementLegend._swatchSize,
          height: RequirementLegend._swatchSize,
          decoration: BoxDecoration(
            color: style.fillColor,
            border: Border.all(
              color: style.borderColor,
              width: style.borderWidth,
            ),
            borderRadius: BorderRadius.circular(
              RequirementLegend._swatchRadius,
            ),
          ),
        ),
        Text(label, style: theme.textTheme.labelMedium),
      ],
    );
  }
}
