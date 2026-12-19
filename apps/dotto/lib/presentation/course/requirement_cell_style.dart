import 'package:dotto/domain/entity/subject_requirement_type.dart';
import 'package:dotto_design_system/style/primitive_color.dart';
import 'package:dotto_design_system/style/theme_extension.dart';
import 'package:material_ui/material_ui.dart';

/// 時間割のコマの周囲の余白。
///
/// 凡例の左端をコマの左端に揃えるため、凡例と共有する。
const double timetableCellMargin = 2;

/// 必修の塗りに重ねるアクセントカラーの不透明度。
const double _requiredFillAlpha = 0.08;

/// 色分けしたコマの枠線の太さ。
const double _requirementBorderWidth = 0.5;

/// 色分けしないコマの枠線の太さ。
const double _defaultBorderWidth = 1;

/// 必修・選択ごとの時間割のコマの配色。
///
/// 凡例とコマで同じ配色を使うため、ここに集約する。
@immutable
final class RequirementCellStyle {
  const new({
    required this.fillColor,
    required this.borderColor,
    this.borderWidth = _requirementBorderWidth,
  });

  /// [requirementType] に対応する配色を返す。
  ///
  /// 区分が不明 (`null`) の場合は、色分けせず通常のコマの配色にする。
  /// 選択必修は、デザインが決まるまで選択と同じ配色にする。
  factory of(ThemeData theme, SubjectRequirementType? requirementType) {
    final colors = theme.semanticColors;
    return switch (requirementType) {
      SubjectRequirementType.required => RequirementCellStyle(
        fillColor: Color.alphaBlend(
          colors.accentPrimary.withValues(alpha: _requiredFillAlpha),
          colors.backgroundSecondary,
        ),
        borderColor: colors.accentPrimary,
      ),
      SubjectRequirementType.optional ||
      SubjectRequirementType.optionalRequired => RequirementCellStyle(
        fillColor: colors.backgroundSecondary,
        borderColor: colors.accentPrimary,
      ),
      null => const RequirementCellStyle(
        fillColor: PrimitiveColor.gray300,
        borderColor: PrimitiveColor.gray400,
        borderWidth: _defaultBorderWidth,
      ),
    };
  }

  final Color fillColor;
  final Color borderColor;
  final double borderWidth;
}
