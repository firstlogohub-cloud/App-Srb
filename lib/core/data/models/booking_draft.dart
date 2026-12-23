import '../../../features/bookings/data/booking_models.dart';
import 'booking.dart';

enum BookingMode { create, reschedule }

class BookingDraft {
  const BookingDraft({
    required this.mode,
    required this.step,
    this.selected = const [],
    this.packageServiceIds = const [],
    this.staffId,
    this.day = 0,
    this.time,
    this.busy = false,
    this.error,
    this.quote,
    this.availability,
    this.loadingSlots = false,
    this.slotsError,
    this.original,
    this.done,
  });

  final BookingMode mode;
  final int step;
  final List<int> selected;
  final List<int> packageServiceIds;
  final int? staffId;
  final int day;
  final DateTime? time;
  final bool busy;
  final String? error;
  final QuoteDto? quote;
  final AvailabilityDto? availability;
  final bool loadingSlots;
  final String? slotsError;
  final Booking? original;
  final Booking? done;

  List<int> get selectedFromPackage =>
      selected.where(packageServiceIds.contains).toList();

  List<int> get selectedPaid =>
      selected.where((id) => !packageServiceIds.contains(id)).toList();

  bool get isReschedule => mode == BookingMode.reschedule;

  BookingDraft copyWith({
    int? step,
    List<int>? selected,
    int? Function()? staffId,
    int? day,
    DateTime? Function()? time,
    bool? busy,
    String? Function()? error,
    QuoteDto? Function()? quote,
    AvailabilityDto? Function()? availability,
    bool? loadingSlots,
    String? Function()? slotsError,
    Booking? done,
  }) => BookingDraft(
    mode: mode,
    step: step ?? this.step,
    selected: selected ?? this.selected,
    packageServiceIds: packageServiceIds,
    staffId: staffId != null ? staffId() : this.staffId,
    day: day ?? this.day,
    time: time != null ? time() : this.time,
    busy: busy ?? this.busy,
    error: error != null ? error() : this.error,
    quote: quote != null ? quote() : this.quote,
    availability: availability != null ? availability() : this.availability,
    loadingSlots: loadingSlots ?? this.loadingSlots,
    slotsError: slotsError != null ? slotsError() : this.slotsError,
    original: original,
    done: done ?? this.done,
  );
}
