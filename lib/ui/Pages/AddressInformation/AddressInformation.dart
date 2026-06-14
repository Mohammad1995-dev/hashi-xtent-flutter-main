import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hashi/constants/app_theme.dart';
import 'package:hashi/constants/applocal.dart';
import 'package:hashi/constants/langKeys.dart';
import 'package:hashi/local_storage/shared_prefernce_services.dart';
import 'package:hashi/main_sdk/apis/Address/model/Address_model.dart';
import 'package:hashi/main_sdk/apis/City/models/City_model.dart';
import 'package:hashi/main_sdk/apis/Country/models/Country_model.dart';
import 'package:hashi/main_sdk/apis/user/model/user_model.dart';
import 'package:hashi/main_sdk/enum/state_enum.dart';
import 'package:hashi/ui/Pages/AddressInformation/bloc/address_information_bloc.dart';
import 'package:hashi/ui/Pages/AddressInformation/bloc/address_information_event.dart';
import 'package:hashi/ui/Pages/AddressInformation/bloc/address_information_state.dart';
import 'package:hashi/ui/Widgets/customTextFieldSearch.dart';
import 'package:hashi/ui/Widgets/customTextFormField.dart';
import 'package:hashi/ui/Widgets/customWidgets.dart';
import 'package:hashi/ui/Widgets/customeElevatedButton.dart';

class AddressInformation extends StatefulWidget {
  const AddressInformation({super.key});

  @override
  State<AddressInformation> createState() => _AddressInformationState();
}

class _AddressInformationState extends State<AddressInformation> {
  TextEditingController ControllerLocation = new TextEditingController();
  TextEditingController CountryController = new TextEditingController();
  TextEditingController CityController = new TextEditingController();

  double animateHeight = 220;
  double size = 10;
  double? padding;
  late UserModel? currentUser;
  @override
  void initState() {
    Future.delayed(
      const Duration(milliseconds: 40),
      () {
        setState(() {
          animateHeight = 0;
          size = 16;
          padding = 0;
        });
      },
    );
    currentUser = LocalStorageService().loadUserModel()!;
    ControllerLocation.text = currentUser!.address ?? '';
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    String getTrans(key) {
      return getLang(context, key);
    }

    padding = padding ?? MediaQuery.of(context).size.width - 80;
    bool isArabic = LocalStorageService().language == 'ar';
    return Scaffold(
      body: Stack(
        children: [
          BlocProvider(
            create: (context) =>
                AddressInformationBloc()..add(GetAllCountry(1)),
            child: BlocBuilder<AddressInformationBloc, AddressInformationState>(
              builder: (context, state) {
                if (state.selectedCountry != null) {
                  CountryController.text = isArabic
                      ? state.selectedCountry!.name_ar ?? ''
                      : state.selectedCountry!.name_en ?? '';
                }
                if (state.selectedCity != null) {
                  CityController.text = isArabic
                      ? state.selectedCity!.name_ar ?? ''
                      : state.selectedCity!.name_en ?? '';
                }
                return Column(
                  children: [
                    Expanded(
                      child: ListView(
                        padding: EdgeInsets.symmetric(horizontal: 14),
                        physics: BouncingScrollPhysics(),
                        children: [
                          SizedBox(
                            height: 135,
                          ),
                          Padding(
                            padding: const EdgeInsets.only(bottom: 14),
                            child: Container(
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.all(
                                  Radius.circular(10),
                                ),
                                color: AppColors.whiteColor,
                                boxShadow: [
                                  BoxShadow(
                                    color:
                                        AppColors.blackColor.withOpacity(0.1),
                                    blurRadius: 4,
                                    spreadRadius: 0.1,
                                    offset: Offset(0, 0),
                                  )
                                ],
                              ),
                              child: ListView(
                                padding: EdgeInsets.all(14),
                                shrinkWrap: true,
                                physics: NeverScrollableScrollPhysics(),
                                children: [
                                  CustomTextFieldSearch(
                                    isCountry: true,
                                    controller: CountryController,
                                    data: state.countries,
                                    loading: state.loadingCountries,
                                    labelText:
                                        getLang(context, LangKey.Country),
                                    errorText: _validate(state, "country_id"),
                                    onGetSelectedValueFun: (val) {
                                      print(val);
                                      CountryModel countryModel = state
                                          .countries
                                          .where((element) => isArabic
                                              ? element.name_ar == val
                                              : element.name_en == val)
                                          .first;
                                      state.selectedCity = null;
                                      CityController.clear();
                                      BlocProvider.of<AddressInformationBloc>(
                                              context)
                                          .add(SelectedCountry(countryModel));
                                      BlocProvider.of<AddressInformationBloc>(
                                              context)
                                          .add(GetAllCity(
                                              1, countryModel.id ?? 0));
                                      return val;
                                    },
                                    selectedValue: state.selectedCountry == null
                                        ? null
                                        : isArabic
                                            ? state.selectedCountry!.name_ar
                                            : state.selectedCountry!.name_en,
                                  ),
                                  SizedBox(
                                    height: 14,
                                  ),
                                  CustomTextFieldSearch(
                                    isCountry:true,
                                    controller: CityController,
                                    data: state.cities,
                                    loading: state.loadingCities,
                                    labelText: getLang(context, LangKey.City),
                                    errorText: _validate(state, "city_id"),
                                    onGetSelectedValueFun: (val) {
                                      print(val);
                                      CityModel cityModel = state.cities
                                          .where((element) => isArabic
                                              ? element.name_ar == val
                                              : element.name_en == val)
                                          .first;
                                      BlocProvider.of<AddressInformationBloc>(
                                              context)
                                          .add(SelectedCity(cityModel));
                                      return val;
                                    },
                                    selectedValue: state.selectedCity == null
                                        ? null
                                        : isArabic
                                            ? state.selectedCity!.name_ar
                                            : state.selectedCity!.name_en,
                                  ),
                                  SizedBox(
                                    height: 14,
                                  ),
                                  CustomTextFormField(
                                    controller: ControllerLocation,
                                    labelText: getTrans(LangKey.Location),
                                    validatorFun: (p0) {
                                      return _validate(state, "address");
                                    },
                                    textInputType: TextInputType.multiline,
                                    textInputAction: TextInputAction.newline,
                                    maxLines: null,
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    //SizedBox(height: MediaQuery.of(context).size.height - 550),
                    Padding(
                      padding: const EdgeInsets.all(14),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Expanded(
                            child: CustomeElevatedButton(
                              type: 3,
                              //text: getTrans(LangKey.Next),
                              text: getTrans(LangKey.UpdateAddress),
                              vPadding: 1,
                              child: state.currentState == StateEnum.loading
                                  ? SizedBox(
                                      height: 25,
                                      width: 25,
                                      child: CircularProgressIndicator(
                                        color: AppColors.whiteColor,
                                        strokeWidth: 2,
                                      ),
                                    )
                                  : null,
                              onPressedFun: () {
                                if (state.currentState == StateEnum.loading) {
                                  return;
                                }
                                AddressModel addressModel = AddressModel();
                                addressModel.country_id =
                                    state.selectedCountry == null
                                        ? "0"
                                        : state.selectedCountry!.id.toString();
                                addressModel.city_id =
                                    state.selectedCity == null
                                        ? "0"
                                        : state.selectedCity!.id.toString();
                                addressModel.address = ControllerLocation.text;
                                addressModel.lat = ControllerLocation.text;
                                addressModel.lng = ControllerLocation.text;
                                BlocProvider.of<AddressInformationBloc>(context)
                                    .add(UpdateAddress(addressModel, context));
                              },
                            ),
                          )
                        ],
                      ),
                    ),
                  ],
                );
              },
            ),
          ),
          /*
          Column(
            children: [
              SizedBox(
                height: 55,
              ),
              AnimatedContainer(
                duration: Duration(milliseconds: 300),
                height: animateHeight,
              ),
              Padding(
                padding: const EdgeInsets.all(14),
                child: SettingSubPageHeader(context, "Address informations",
                    fontSize: size, padding: padding ?? 0),
              ),
            ],
          ),
          */
          SizedBox(
            height: 133,
            child: Container(
              color: AppColors.homeBackGround,
              child: Column(
                children: [
                  SizedBox(
                    height: 55,
                  ),
                  AnimatedContainer(
                    duration: Duration(milliseconds: 300),
                    height: animateHeight,
                  ),
                  Padding(
                    padding: const EdgeInsets.all(14),
                    child: SettingSubPageHeader(
                        context, getTrans(LangKey.AddressInformations),
                        fontSize: size, padding: padding ?? 0),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  String? _validate(AddressInformationState state, String field) {
    if (state.InvalidFields != null) if (state.InvalidFields!.invalid_fields
        .where((element) => element.field == field)
        .isNotEmpty) {
      return state.InvalidFields!.invalid_fields
          .firstWhere((element) => element.field == field)
          .message;
    }
    return null;
  }
}
