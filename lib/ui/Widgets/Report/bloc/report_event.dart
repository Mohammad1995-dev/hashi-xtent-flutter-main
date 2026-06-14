import 'package:flutter/widgets.dart';
import 'package:hashi/main_sdk/apis/Report/model/Report_Body_model.dart';
import 'package:hashi/main_sdk/apis/Report/model/Report_model.dart';

abstract class ReportEvent {
  const ReportEvent();
}

class SelectedReport extends ReportEvent {
  ReportModel selectedReport;
  SelectedReport(this.selectedReport);
}

class GetReports extends ReportEvent {
  GetReports();
}

class Report extends ReportEvent {
  BuildContext context;
  ReportBodyModel bodyModel;
  Report(this.bodyModel, this.context);
}
