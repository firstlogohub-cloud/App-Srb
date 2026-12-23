import '../app_state.dart';
import '../models/salon.dart';
import 'store_core.dart';

mixin TabActions on StoreCore {
  void setTab(AppTab value) => openTab(value);

  void setPackagesSegment(PackagesSegment value) =>
      emit(state.copyWith(packagesSegment: value));

  void setBookingsSegment(BookingsSegment value) =>
      emit(state.copyWith(bookingsSegment: value));

  void openTab(
    AppTab value, {
    PackagesSegment? packages,
    BookingsSegment? bookings,
  }) => emit(
    state.copyWith(
      tab: value,
      packagesSegment: packages,
      bookingsSegment: bookings,
    ),
  );

  void setPlanFilter(PlanKind? value) =>
      emit(state.copyWith(planFilter: () => value));
}
