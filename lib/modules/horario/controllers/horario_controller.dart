import 'package:get/get.dart';

import '../../../shared/data/school_repository.dart';
import '../../../shared/models/lesson.dart';
import '../../../shared/models/period.dart';
import '../../../utils/app_clock.dart';
import '../../../utils/date_formatter.dart';

class HorarioController extends GetxController {
  final SchoolRepository _repo = Get.find();

  late final Rx<DateTime> selectedDay;
  final classFilter = RxnString();
  final expanded = <String>{}.obs;

  @override
  void onInit() {
    super.onInit();
    final now = AppClock.now();
    selectedDay = (now.weekday <= DateTime.friday
            ? DateFormatter.dateOnly(now)
            : _repo.weekOf(now).first)
        .obs;
  }

  DateTime get now => AppClock.now();

  List<DateTime> get days => _repo.weekOf(now);

  List<Period> get periods => _repo.periods;

  bool get isToday => DateFormatter.isSameDay(selectedDay.value, now);

  List<Lesson> lessonsFor(Period period) => _repo
      .lessonsForPeriod(selectedDay.value, period)
      .where((l) => classFilter.value == null || l.className == classFilter.value)
      .toList();

  PeriodState stateOf(Period period) =>
      _repo.stateOf(selectedDay.value, period, now);

  String keyFor(Period period) =>
      '${DateFormatter.key(selectedDay.value)}-${period.index}';

  bool isExpanded(Period period) => expanded.contains(keyFor(period));

  void selectDay(DateTime day) => selectedDay.value = day;

  void selectClass(String? cls) => classFilter.value = cls;

  void toggle(Period period) {
    final key = keyFor(period);
    if (!expanded.remove(key)) expanded.add(key);
  }
}
