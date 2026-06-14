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
import 'package:hashi/ui/Pages/SignUpPages/SignUpBusiness/bloc/SignUpBuisness_blocs.dart';
import 'package:hashi/ui/Pages/SignUpPages/SignUpBusiness/bloc/SignUpBuisness_events.dart';
import 'package:hashi/ui/Pages/SignUpPages/SignUpBusiness/bloc/SignUpBuisness_states.dart';
import 'package:hashi/ui/Widgets/customTextFieldSearch.dart';
import 'package:hashi/ui/Widgets/customTextFormField.dart';
import 'package:hashi/ui/Widgets/customeElevatedButton.dart';

class SignUpBusinessExtra extends StatefulWidget {
  const SignUpBusinessExtra({super.key});

  @override
  State<SignUpBusinessExtra> createState() => _SignUpBusinessExtraState();
}

class _SignUpBusinessExtraState extends State<SignUpBusinessExtra> {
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
        create: (context) => SignUpBuisnessBlocs()..add(GetAllCountry(1)),
        child: BlocBuilder<SignUpBuisnessBlocs, SignUpBuisnessStates>(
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
                            fontSize: 16, fontWeight: FontWeight.w400),
                      ),
                      Text(
                        getTrans(LangKey.Business),
                        style: TextStyle(
                            fontSize: 30, fontWeight: FontWeight.w700),
                      ),
                      SizedBox(
                        height: 32,
                      ),
                      CustomTextFieldSearch(
                        controller: CountryController,
                        data: state.countries,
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
                          BlocProvider.of<SignUpBuisnessBlocs>(context)
                              .add(SelectedCountry(countryModel));
                          BlocProvider.of<SignUpBuisnessBlocs>(context)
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
                          BlocProvider.of<SignUpBuisnessBlocs>(context)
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
                        height: 140,
                      ),
                      Row(
                        children: [
                          Expanded(
                            child: CustomeElevatedButton(
                              type: 3,
                              //text: getTrans(LangKey.Next),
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
                                if (state.currentState == StateEnum.loading) {
                                  return;
                                }
                                FocusScope.of(context).unfocus();

                                AddressModel addressModel = AddressModel();
                                addressModel.country_id =
                                    state.selectedCountry == null
                                        ? "0"
                                        : state.selectedCountry!.id.toString();
                                addressModel.city_id =
                                    state.selectedCity == null
                                        ? "0"
                                        : state.selectedCity!.id.toString();
                                addressModel.address = ControllerAdress.text;
                                BlocProvider.of<SignUpBuisnessBlocs>(context)
                                    .add(UpdateAddress(addressModel, context));
                              },
                            ),
                          ),
                        ],
                      )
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

  String? _validate(SignUpBuisnessStates state, String field) {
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
