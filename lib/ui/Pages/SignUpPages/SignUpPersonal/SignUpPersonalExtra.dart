import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hashi/constants/app_theme.dart';
import 'package:hashi/constants/applocal.dart';
import 'package:hashi/constants/assets.dart';
import 'package:hashi/constants/langKeys.dart';
import 'package:hashi/local_storage/shared_prefernce_services.dart';
import 'package:hashi/main_sdk/apis/Address/model/Address_model.dart';
import 'package:hashi/main_sdk/apis/City/models/City_model.dart';
import 'package:hashi/main_sdk/apis/Country/models/Country_model.dart';
import 'package:hashi/main_sdk/enum/state_enum.dart';
import 'package:hashi/routes.dart';
import 'package:hashi/ui/Pages/SignUpPages/SignUpPersonal/bloc/SignUpPersonal_blocs.dart';
import 'package:hashi/ui/Pages/SignUpPages/SignUpPersonal/bloc/SignUpPersonal_events.dart';
import 'package:hashi/ui/Pages/SignUpPages/SignUpPersonal/bloc/SignUpPersonal_states.dart';
import 'package:hashi/ui/Widgets/customTextFieldSearch.dart';
import 'package:hashi/ui/Widgets/customTextFormField.dart';
import 'package:hashi/ui/Widgets/customeElevatedButton.dart';

class SignUpPersonalExtra extends StatefulWidget {
  const SignUpPersonalExtra({super.key});

  @override
  State<SignUpPersonalExtra> createState() => _SignUpPersonalExtraState();
}

class _SignUpPersonalExtraState extends State<SignUpPersonalExtra> {
  TextEditingController ControllerAdress = new TextEditingController(text: "");
  TextEditingController CountryController = new TextEditingController(text: "");
  TextEditingController CityController = new TextEditingController(text: "");
  @override
  Widget build(BuildContext context) {
    String getTrans(key) {
      return getLang(context, key);
    }

    bool isArabic = LocalStorageService().language == 'ar';

    return Scaffold(
      appBar: AppBar(
        leadingWidth: 80,
        leading: IconButton(
          onPressed: () {
            Navigator.of(context).pop();
          },
          icon: SvgIcon(
            isArabic ? SvgIcons.arrowRight : SvgIcons.arrowLeft,
            size: 34,
          ),
        ),
      ),
      body: BlocProvider(
        create: (context) => SignUpPersonalBlocs()..add(GetAllCountry(1)),
        child: BlocBuilder<SignUpPersonalBlocs, SignUpPersonalStates>(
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
                    physics: BouncingScrollPhysics(),
                    padding: EdgeInsets.symmetric(horizontal: 24),
                    children: [
                      Text(
                        getTrans(LangKey.SignUp),
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w400,
                        ),
                      ),
                      Text(
                        getTrans(LangKey.Personal),
                        style: TextStyle(
                          fontSize: 30,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      SizedBox(
                        height: 32,
                      ),
                      CustomTextFieldSearch(
                        controller: CountryController,
                        data: state.countries,
                        isCountry: true,
                        loading: state.loadingCountries,
                        labelText: getLang(context, LangKey.Country),
                        errorText: _validate(state, "country_id"),
                        onGetSelectedValueFun: (val) {
                          print(val);
                          CountryModel countryModel = state.countries
                              .where((element) => isArabic
                                  ? element.name_ar == val
                                  : element.name_en == val)
                              .first;
                          state.selectedCity = null;
                          CityController.clear();
                          BlocProvider.of<SignUpPersonalBlocs>(context)
                              .add(SelectedCountry(countryModel));
                          BlocProvider.of<SignUpPersonalBlocs>(context)
                              .add(GetAllCity(1, countryModel.id ?? 0));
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
                        controller: CityController,
                        data: state.cities,
                        isCountry: true,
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
                          BlocProvider.of<SignUpPersonalBlocs>(context)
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
                        controller: ControllerAdress,
                        labelText: getTrans(LangKey.Address),
                        maxLines: 5,
                        validatorFun: (p0) {
                          return _validate(state, "address");
                        },
                      ),
                      SizedBox(
                        height: 24,
                      ),
                      CustomeElevatedButton(
                        type: 3,
                        text: getTrans(LangKey.SignUp),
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
                          LocalStorageService().loginType =
                              AppLoginType.Personal;
                          if (state.currentState == StateEnum.loading) {
                            return;
                          }
                          AddressModel addressModel = AddressModel();
                          addressModel.country_id =
                              state.selectedCountry == null
                                  ? "0"
                                  : state.selectedCountry!.id.toString();
                          addressModel.city_id = state.selectedCity == null
                              ? "0"
                              : state.selectedCity!.id.toString();
                          addressModel.address = ControllerAdress.text;
                          addressModel.lat = "41.0053702";
                          addressModel.lng = "29.3418247";
                          BlocProvider.of<SignUpPersonalBlocs>(context)
                              .add(UpdateAddress(addressModel, context));
                        },
                      ),
                    ],
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  String? _validate(SignUpPersonalStates state, String field) {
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
