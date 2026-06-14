import 'package:hashi/main_sdk/apis/Report/model/Report_model.dart';
import 'package:hashi/main_sdk/enum/state_enum.dart';

class ReportState {
  ReportModel? selectedReport;
  List<ReportModel> reports;
  StateEnum currentState;
  StateEnum ReportingState;
  ReportState({
    this.selectedReport = null,
    this.reports = const [],
    this.currentState = StateEnum.start,
    this.ReportingState = StateEnum.start,
  });

  ReportState copyWith({
    ReportModel? selectedReport,
    List<ReportModel>? reports,
    StateEnum? currentState,
    StateEnum? ReportingState,
  }) {
    return ReportState(
      selectedReport: selectedReport ?? this.selectedReport,
      reports: reports ?? this.reports,
      currentState: currentState ?? this.currentState,
      ReportingState: ReportingState ?? this.ReportingState,
    );
  }
}
