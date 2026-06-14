import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hashi/constants/app_theme.dart';
import 'package:hashi/constants/applocal.dart';
import 'package:hashi/constants/langKeys.dart';
import 'package:hashi/main_sdk/apis/Report/model/Report_Body_model.dart';
import 'package:hashi/main_sdk/apis/Story/models/Story_model.dart';
import 'package:hashi/main_sdk/enum/state_enum.dart';
import 'package:hashi/ui/Widgets/Report/bloc/report_bloc.dart';
import 'package:hashi/ui/Widgets/Report/bloc/report_event.dart';
import 'package:hashi/ui/Widgets/Report/bloc/report_state.dart';
import 'package:hashi/ui/Widgets/customTextFormField.dart';
import 'package:hashi/ui/Widgets/customWidgets.dart';
import 'package:hashi/ui/Widgets/customeElevatedButton.dart';

Future<dynamic> reportTypes(BuildContext context, MediaModel content) {
  TextEditingController? Captioncontroller =
      new TextEditingController(text: '');
  return showModalBottomSheet(
    isScrollControlled: true,
    useSafeArea: true,
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.only(
        topLeft: Radius.circular(10),
        topRight: Radius.circular(10),
      ),
    ),
    clipBehavior: Clip.hardEdge,
    context: context,
    builder: (context) {
      return StatefulBuilder(
        builder: (BuildContext context, StateSetter setState) {
          return Container(
            clipBehavior: Clip.hardEdge,
            padding: EdgeInsets.only(
              right: 5,
              left: 5,
              bottom: MediaQuery.of(context).viewInsets.bottom,
            ),
            // height: 360,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.horizontal(
                  left: Radius.circular(3), right: Radius.circular(3)),
            ),
            child: ListView(
              physics: BouncingScrollPhysics(),
              shrinkWrap: true,
              padding: EdgeInsets.symmetric(horizontal: 24, vertical: 12),
              children: [
                ButomModelSheetHeader(
                    context, getLang(context, LangKey.Report)),
                SizedBox(
                  height: 24,
                ),
                BlocProvider(
                  create: (context) => ReportBloc()..add(GetReports()),
                  child: BlocBuilder<ReportBloc, ReportState>(
                    builder: (context, state) {
                      if (state.currentState == StateEnum.loading)
                        return Center(
                          child: CircularProgressIndicator(
                            color: AppColors.font,
                          ),
                        );
                      else
                        return Column(
                          children: [
                            ListView.separated(
                              shrinkWrap: true,
                              physics: NeverScrollableScrollPhysics(),
                              itemBuilder: (context, index) {
                                return InkWell(
                                  overlayColor: MaterialStateProperty.all(
                                      AppColors.transparent),
                                  onTap: () {
                                    BlocProvider.of<ReportBloc>(context).add(
                                        SelectedReport(state.reports[index]));
                                  },
                                  child: Row(
                                    children: [
                                      Radio(
                                        activeColor: AppColors.secondColor,
                                        value: state.selectedReport ==
                                            state.reports[index],
                                        groupValue: true,
                                        onChanged: ((value) {}),
                                      ),
                                      SizedBox(
                                        width: 10,
                                      ),
                                      Text(
                                        state.reports[index].title ?? '',
                                        style: TextStyle(
                                          fontWeight: FontWeight.w400,
                                          fontSize: 16,
                                          color: AppColors.blackColor,
                                        ),
                                      ),
                                    ],
                                  ),
                                );
                              },
                              separatorBuilder: (context, index) {
                                return Divider(
                                  thickness: 1,
                                  height: 8,
                                );
                              },
                              itemCount: state.reports.length,
                            ),
                            SizedBox(
                              height: 12,
                            ),
                            Visibility(
                              visible: state.selectedReport != null &&
                                  state.selectedReport!.is_other!,
                              child: Column(
                                children: [
                                  CustomTextFormField(
                                    type: 1,
                                    controller: Captioncontroller,
                                    labelText: "note",
                                    maxLines: null,
                                    textInputAction: TextInputAction.newline,
                                    textInputType: TextInputType.multiline,
                                    validatorFun: (p0) {
                                      return null;
                                    },
                                  ),
                                  SizedBox(
                                    height: 14,
                                  )
                                ],
                              ),
                            ),
                            Row(
                              children: [
                                Expanded(
                                  child: CustomeElevatedButton(
                                    text: getLang(context, LangKey.Report),
                                    onPressedFun: () {
                                      if (state.selectedReport != null) {
                                        print(state.selectedReport!.title);
                                        ReportBodyModel bodyModel =
                                            ReportBodyModel();
                                        bodyModel.complaint_id = state
                                            .selectedReport!.id!
                                            .toString();
                                        bodyModel.content_id =
                                            content.id!.toString();
                                        bodyModel.note =
                                            state.selectedReport!.is_other!
                                                ? Captioncontroller.text
                                                : null;
                                        BlocProvider.of<ReportBloc>(context)
                                            .add(Report(bodyModel, context));
                                      }
                                    },
                                  ),
                                ),
                              ],
                            )
                          ],
                        );
                    },
                  ),
                ),
              ],
            ),
          );
        },
      );
    },
  );
}
