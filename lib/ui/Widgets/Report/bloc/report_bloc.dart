import 'package:bloc/bloc.dart';
import 'package:flutter/material.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:hashi/main_sdk/apis/Report/model/Report_model.dart';
import 'package:hashi/main_sdk/apis/Report/services/ReportApis.dart';
import 'package:hashi/main_sdk/apis/core/models/common/message_model.dart';
import 'package:hashi/main_sdk/apis/core/models/common/result_class.dart';
import 'package:hashi/main_sdk/enum/state_enum.dart';
import 'package:hashi/ui/Widgets/Report/bloc/report_event.dart';
import 'package:hashi/ui/Widgets/Report/bloc/report_state.dart';

class ReportBloc extends Bloc<ReportEvent, ReportState> {
  ReportBloc() : super(ReportState()) {
    on<SelectedReport>(_selectedReportEvent);
    on<GetReports>(_getReportsEvent);
    on<Report>(_Report);
  }

  void _selectedReportEvent(
      SelectedReport event, Emitter<ReportState> emit) async {
    emit(state.copyWith(selectedReport: event.selectedReport));
  }

  void _getReportsEvent(GetReports event, Emitter<ReportState> emit) async {
    emit(state.copyWith(currentState: StateEnum.loading));
    ResponseState<MessageModel> _response = await ReportApi().getReport();
    if (_response is SuccessState) {
      SuccessState<MessageModel> _res = _response as SuccessState<MessageModel>;
      if (_res.data.status) {
        List<ReportModel> Reports = [];
        for (var i = 0; i < _res.data.data['content'].length; i++) {
          Reports.add(ReportModel.fromJson(_res.data.data['content'][i]));
        }
        emit(state.copyWith(reports: Reports, currentState: StateEnum.start));
      } else {
        Fluttertoast.showToast(msg: _res.data.message);
      }
    } else if (_response is ErrorState) {
      ErrorState<MessageModel> _res = _response as ErrorState<MessageModel>;
      Fluttertoast.showToast(msg: _res.errorMessage.error!.message);
    }
  }

  void _Report(Report event, Emitter<ReportState> emit) async {
    emit(state.copyWith(ReportingState: StateEnum.loading));
    ResponseState<MessageModel> _response =
        await ReportApi().Report(event.bodyModel);
    if (_response is SuccessState) {
      SuccessState<MessageModel> _res = _response as SuccessState<MessageModel>;
      if (_res.data.status) {
        emit(state.copyWith(ReportingState: StateEnum.Success));
        Navigator.pop(event.context);
        Fluttertoast.showToast(msg: _res.data.message);
      } else {
        Fluttertoast.showToast(msg: _res.data.message);
      }
    } else if (_response is ErrorState) {
      ErrorState<MessageModel> _res = _response as ErrorState<MessageModel>;
      Fluttertoast.showToast(msg: _res.errorMessage.error!.message);
    }
  }
}
