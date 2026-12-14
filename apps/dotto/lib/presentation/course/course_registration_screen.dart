import 'package:dotto/domain/entity/day_of_week.dart';
import 'package:dotto/domain/entity/period.dart';
import 'package:dotto/domain/entity/timetable_item.dart';
import 'package:dotto/domain/entity/timetable_semester.dart';
import 'package:dotto/extension/edge_insets_extension.dart';
import 'package:dotto/l10n/app_localizations.dart';
import 'package:dotto/l10n/app_localizations_ja.dart';
import 'package:dotto/presentation/common/use_tab_controller.dart';
import 'package:dotto/presentation/course/course_registration_state.dart';
import 'package:dotto/presentation/course/requirement_cell_style.dart';
import 'package:dotto/presentation/course/requirement_legend.dart';
import 'package:dotto/presentation/course/select_course_screen.dart';
import 'package:dotto_design_system/component/content.dart';
import 'package:dotto_design_system/component/dotto_app_bar.dart';
import 'package:dotto_design_system/style/primitive_color.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shimmer_animation/shimmer_animation.dart';

final class CourseRegistrationScreen extends HookConsumerWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(courseRegistrationStateProvider);
    final tabController = useTabController(
      initialLength: TimetableSemester.values.length,
      initialIndex: TimetableSemester.fall.index,
    );

    return Scaffold(
      appBar: DottoAppBar(
        title: Text(
          (AppLocalizations.of(context) ?? AppLocalizationsJa())
              .courseRegistration,
        ),
        // タブも下の時間割と同じ幅に揃える。
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(kTextTabBarHeight),
          child: DottoContentPadding(
            child: TabBar(
              dividerColor: Colors.transparent,
              controller: tabController,
              tabs: TimetableSemester.values
                  .map((e) => Tab(text: e.label))
                  .toList(),
            ),
          ),
        ),
      ),
      body: switch (state) {
        AsyncData(value: final timetableItemsBySemester) => TabBarView(
          controller: tabController,
          children: TimetableSemester.values
              .map(
                (e) => _PersonalWeeklyTimetable(
                  this,
                  e,
                  timetableItemsBySemester[e] ?? const <TimetableItem>[],
                ),
              )
              .toList(),
        ),
        AsyncLoading() => _CourseRegistrationSkeleton(this),
        AsyncError() => Center(
          child: Text(
            (AppLocalizations.of(context) ?? AppLocalizationsJa())
                .courseFetchError,
          ),
        ),
      },
    );
  }
}

final class _CourseRegistrationSkeleton extends StatelessWidget {
  const new(this.owner);
  final CourseRegistrationScreen owner;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      physics: const AlwaysScrollableScrollPhysics(),
      child: DottoContentPadding(
        vertical: 8,
        child: Table(
          columnWidths: {
            for (final e in Period.values) e.number: const FlexColumnWidth(),
          },
          children: <TableRow>[
            TableRow(
              children: DayOfWeek.weekdays
                  .map(
                    (e) => TableCell(
                      child: Center(
                        child: Text(
                          e.label,
                          style: Theme.of(context).textTheme.labelMedium,
                        ),
                      ),
                    ),
                  )
                  .toList(),
            ),
            ...Period.values.map(
              (_) => TableRow(
                children: DayOfWeek.weekdays
                    .map((_) => _PersonalWeeklyTimetableCellSkeleton(owner))
                    .toList(),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

final class _SkeletonBox extends StatelessWidget {
  const new(this.owner, {required this.height, this.width, this.radius = 8});
  final CourseRegistrationScreen owner;
  final double height;
  final double? width;
  final double radius;
  @override
  Widget build(BuildContext context) {
    return Shimmer(
      child: Container(
        width: width,
        height: height,
        decoration: BoxDecoration(
          color: PrimitiveColor.gray300,
          borderRadius: BorderRadius.circular(radius),
        ),
      ),
    );
  }
}

final class _PersonalWeeklyTimetableCellSkeleton extends StatelessWidget {
  const new(this.owner);
  final CourseRegistrationScreen owner;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.all(timetableCellMargin),
      height: 100,
      decoration: const BoxDecoration(
        color: PrimitiveColor.gray200,
        borderRadius: BorderRadius.all(Radius.circular(4)),
      ),
      padding: const EdgeInsets.all(8),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          _SkeletonBox(owner, height: 14, width: 56, radius: 4),
          const SizedBox(height: 8),
          _SkeletonBox(owner, height: 12, width: 40, radius: 4),
        ],
      ),
    );
  }
}

final class _PersonalWeeklyTimetable extends HookConsumerWidget {
  const new(this.owner, this.semester, this.timetableItems);
  final CourseRegistrationScreen owner;
  final TimetableSemester semester;
  final List<TimetableItem> timetableItems;
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return RefreshIndicator(
      onRefresh: () =>
          ref.read(courseRegistrationStateProvider.notifier).refresh(),
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: EdgeInsets.zero.withBottomBarInset(context),
        child: DottoContentPadding(
          vertical: 8,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: 8,
            children: [
              Table(
                columnWidths: {
                  for (final e in Period.values)
                    e.number: const FlexColumnWidth(),
                },
                children: <TableRow>[
                  TableRow(
                    children: DayOfWeek.weekdays
                        .map(
                          (e) => TableCell(
                            child: Center(
                              child: Text(
                                e.label,
                                style: Theme.of(context).textTheme.labelMedium,
                              ),
                            ),
                          ),
                        )
                        .toList(),
                  ),
                  ...Period.values.map(
                    (period) => TableRow(
                      children: DayOfWeek.weekdays.map((dayOfWeek) {
                        final filteredTimetableItems = timetableItems
                            .where(
                              (item) =>
                                  item.slot?.dayOfWeek == dayOfWeek &&
                                  item.slot?.period == period,
                            )
                            .toList();
                        final filteredRegisteredTimetableItems =
                            filteredTimetableItems
                                .where(
                                  (item) => item.isAddedToTimetable ?? false,
                                )
                                .toList();
                        return _PersonalWeeklyTimetablecell(
                          owner,
                          filteredRegisteredTimetableItems,
                          onTap: () async {
                            await showModalBottomSheet<void>(
                              context: context,
                              isScrollControlled: true,
                              useSafeArea: true,
                              builder: (_) => SelectCourseScreen(
                                semester,
                                dayOfWeek,
                                period,
                                filteredTimetableItems,
                                onChanged: () async {
                                  await ref
                                      .read(
                                        courseRegistrationStateProvider
                                            .notifier,
                                      )
                                      .refresh();
                                },
                              ),
                            );
                          },
                        );
                      }).toList(),
                    ),
                  ),
                ],
              ),
              const RequirementLegend(),
            ],
          ),
        ),
      ),
    );
  }
}

final class _PersonalWeeklyTimetablecell extends StatelessWidget {
  const new(this.owner, this.registeredTimetableItems, {required this.onTap});
  final CourseRegistrationScreen owner;
  final List<TimetableItem> registeredTimetableItems;
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.all(timetableCellMargin),
        height: 100,
        child: registeredTimetableItems.isNotEmpty
            ? Column(
                children: registeredTimetableItems.map((item) {
                  final style = RequirementCellStyle.of(
                    Theme.of(context),
                    item.requirementType,
                  );
                  return Expanded(
                    child: Container(
                      width: double.infinity,
                      decoration: BoxDecoration(
                        border: Border.all(
                          color: style.borderColor,
                          width: style.borderWidth,
                        ),
                        color: style.fillColor,
                        borderRadius: const BorderRadius.all(
                          Radius.circular(4),
                        ),
                      ),
                      padding: const EdgeInsets.all(2),
                      child: Text(
                        item.subject.name,
                        textAlign: TextAlign.center,
                        style: Theme.of(context).textTheme.labelMedium,
                      ),
                    ),
                  );
                }).toList(),
              )
            : Container(
                decoration: const BoxDecoration(
                  color: PrimitiveColor.gray200,
                  borderRadius: BorderRadius.all(Radius.circular(4)),
                ),
                child: const Center(
                  child: Icon(Icons.add, color: PrimitiveColor.gray400),
                ),
              ),
      ),
    );
  }
}
