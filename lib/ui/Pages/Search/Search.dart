import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hashi/constants/Share.dart';
import 'package:hashi/constants/app_theme.dart';
import 'package:hashi/constants/applocal.dart';
import 'package:hashi/constants/assets.dart';
import 'package:hashi/constants/langKeys.dart';
import 'package:hashi/local_storage/shared_prefernce_services.dart';
import 'package:hashi/main_sdk/apis/Category/models/Category_model.dart';
import 'package:hashi/main_sdk/apis/City/models/City_model.dart';
import 'package:hashi/main_sdk/apis/Country/models/Country_model.dart';
import 'package:hashi/main_sdk/apis/Search/model/Search_model.dart';
import 'package:hashi/main_sdk/apis/Story/MediaTypes.dart';
import 'package:hashi/main_sdk/apis/user/model/user_model.dart';
import 'package:hashi/main_sdk/enum/state_enum.dart';
import 'package:hashi/routes.dart';
import 'package:hashi/ui/Pages/Search/bloc/search_bloc.dart';
import 'package:hashi/ui/Pages/Search/bloc/search_event.dart';
import 'package:hashi/ui/Pages/Search/bloc/search_state.dart';
import 'package:hashi/ui/Widgets/InteractiveList/InteractiveList.dart';
import 'package:hashi/ui/Widgets/customCompanies.dart';
import 'package:hashi/ui/Widgets/customPost.dart';
import 'package:hashi/ui/Widgets/customReel.dart';
import 'package:hashi/ui/Widgets/customTextFieldSearch.dart';
import 'package:hashi/ui/Widgets/customTextFormField.dart';
import 'package:hashi/ui/Widgets/customWidgets.dart';
import 'package:hashi/ui/Widgets/customeElevatedButton.dart';

// ignore: must_be_immutable
class Search extends StatefulWidget {
  SearchArguments? arguments;
  Search({super.key, this.arguments});

  @override
  State<Search> createState() => _SearchState();
}

class _SearchState extends State<Search> {
  late final SearchBloc _bloc;
  TextEditingController? searchController;
  UserModel currentUser = LocalStorageService().loadUserModel()!;
  @override
  void initState() {
    _bloc = SearchBloc();
    searchController = new TextEditingController(
        text: widget.arguments == null ? "" : widget.arguments!.keyword);
    super.initState();
  }

  @override
  void dispose() {
    _bloc.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    String getTrans(key) {
      return getLang(context, key);
    }

    bool isArabic = LocalStorageService().language == 'ar';
    return BlocProvider(
      create: (context) => _bloc
        ..add(ListRecentEvent(LocalStorageService().recentSearch))
        ..add(GetAllBusinessCategory())
        ..add(GetAllCountry(1))
        ..add(
          Searching(
              SearchBodyModel(
                keyword: searchController!.text.trim(),
                category_id: "",
                city_id: "",
              ),
              context),
        ),
      child: BlocBuilder<SearchBloc, SearchState>(
        builder: (context, state) {
          return Scaffold(
            appBar: AppBar(
              leadingWidth: 40,
              leading: Align(
                alignment: Alignment.centerRight,
                child: InkWell(
                  onTap: () {
                    Navigator.of(context).pop();
                  },
                  child: SvgIcon(
                    isArabic ? SvgIcons.arrowRight : SvgIcons.arrowLeft,
                    size: 30,
                  ),
                ),
              ),
              title: Text(
                getTrans(LangKey.Search),
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                ),
              ),
              centerTitle: false,
            ),
            body: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 14),
                  child: Container(
                    decoration: BoxDecoration(
                      boxShadow: [
                        BoxShadow(
                          color: AppColors.blackColor.withOpacity(0.1),
                          blurRadius: 4,
                          spreadRadius: 0.1,
                          offset: Offset(0, 4),
                        )
                      ],
                    ),
                    child: CustomTextFormField(
                      controller: searchController,
                      labelText: getTrans(LangKey.SearchHere),
                      textInputAction: TextInputAction.search,
                      suffixIcon: state.currentState == StateEnum.loading
                          ? Padding(
                              padding: const EdgeInsets.all(14),
                              child: SizedBox(
                                width: 10,
                                height: 10,
                                child: CircularProgressIndicator(
                                  color: AppColors.blackColor,
                                  strokeWidth: 2,
                                ),
                              ),
                            )
                          : Padding(
                              padding: const EdgeInsets.all(10),
                              child: InkWell(
                                onTap: () async {
                                  await showFilters(context, state, isArabic);
                                },
                                child: SvgIcon(
                                  SvgIcons.filter,
                                  size: 20,
                                ),
                              ),
                            ),
                      validatorFun: (p0) {
                        return null;
                      },
                      onFieldSubmittedFun: (val) {
                        context.read<SearchBloc>().add(
                              Searching(
                                  SearchBodyModel(
                                    keyword: (val ?? "").trim(),
                                    category_id: state.selectedBusiness == null
                                        ? ""
                                        : state.selectedBusiness!.id.toString(),
                                    country_id: state.selectedCountry == null
                                        ? ""
                                        : state.selectedCountry!.id.toString(),
                                    city_id: state.selectedCity == null
                                        ? ""
                                        : state.selectedCity!.id.toString(),
                                  ),
                                  context),
                            );
                        if (state.listRecent != null) {
                          if (state.listRecent!.contains((val ?? "").trim())) {
                            if (state.listRecent!.indexOf((val ?? "").trim()) !=
                                2) {
                              state.listRecent!.remove((val ?? "").trim());
                              if(searchController!.text!=""){
                                state.listRecent!.add((val ?? "").trim());
                              }

                            }
                          } else {
                            if(searchController!.text!=""){
                              state.listRecent!.add((val ?? "").trim());
                            }

                          }
                          while (state.listRecent!.length > 4) {
                            state.listRecent!.removeAt(0);
                          }
                          LocalStorageService().recentSearch = state.listRecent;
                        } else {
                          if(searchController!.text!=""){
                            context
                                .read<SearchBloc>()
                                .add(ListRecentEvent([(val ?? "").trim()]));
                            state.listRecent = [];
                            state.listRecent!.add((val ?? "").trim());
                            LocalStorageService().recentSearch = state.listRecent;
                          }

                        }
                        return "";
                      },
                    ),
                  ),
                ),
                state.selectedBusiness == null &&
                        state.selectedCountry == null &&
                        state.selectedCity == null
                    ? Container()
                    : Container(
                        height: 42,
                        padding:
                            const EdgeInsets.only(top: 14, right: 18, left: 18),
                        child: ListView.separated(
                          clipBehavior: Clip.none,
                          scrollDirection: Axis.horizontal,
                          physics: BouncingScrollPhysics(),
                          itemBuilder: (context, index) {
                            return (index == 0 &&
                                        state.selectedBusiness == null) ||
                                    (index == 1 &&
                                        state.selectedCountry == null) ||
                                    (index == 2 && state.selectedCity == null)
                                ? Container()
                                : Container(
                                    height: 30,
                                    decoration: BoxDecoration(
                                      color: AppColors.lightGrey1,
                                      borderRadius: BorderRadius.all(
                                        Radius.circular(15),
                                      ),
                                    ),
                                    child: Padding(
                                      padding: const EdgeInsets.symmetric(
                                          horizontal: 8),
                                      child: Row(
                                        children: [
                                          Text(
                                            index == 0
                                                ? (state.selectedBusiness!
                                                        .title ??
                                                    '')
                                                : index == 1
                                                    ? isArabic
                                                        ? (state.selectedCountry!
                                                                .name_ar ??
                                                            '')
                                                        : (state.selectedCountry!
                                                                .name_en ??
                                                            '')
                                                    : index == 2
                                                        ? isArabic
                                                            ? (state.selectedCity!
                                                                    .name_ar ??
                                                                '')
                                                            : (state.selectedCity!
                                                                    .name_en ??
                                                                '')
                                                        : "",
                                            style: TextStyle(
                                                fontSize: 14,
                                                fontWeight: FontWeight.w400,
                                                color: AppColors.darkGrey),
                                          ),
                                          SizedBox(
                                            width: 8,
                                          ),
                                          InkWell(
                                            onTap: () {
                                              clearFilter(
                                                  index, context, state);
                                            },
                                            child: SvgIcon(
                                              SvgIcons.closeBtn,
                                              size: 14,
                                            ),
                                          )
                                        ],
                                      ),
                                    ),
                                  );
                          },
                          separatorBuilder: ((context, index) {
                            return (index == 0 &&
                                        state.selectedBusiness == null) ||
                                    (index == 1 &&
                                        state.selectedCountry == null) ||
                                    (index == 2 && state.selectedCity == null)
                                ? Container()
                                : SizedBox(
                                    width: 14,
                                  );
                          }),
                          itemCount: 3,
                        ),
                      ),
                Padding(
                  padding: const EdgeInsets.only(top: 14),
                  child: Divider(
                    thickness: 1,
                    height: 0,
                  ),
                ),
                Expanded(
                  child: ListView(
                    padding: EdgeInsets.only(top: 14, bottom: 14),
                    physics: BouncingScrollPhysics(),
                    children: [
                      Padding(
                        padding: const EdgeInsets.only(bottom: 14, left: 14, right: 14),
                        child: Row(
                          children: [
                            Text(
                              getTrans(LangKey.RecentSearch),
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            Spacer(),
                            state.listRecent == null ||
                                    state.listRecent!.length == 0
                                ? SizedBox()
                                : InkWell(
                                    onTap: () {
                                      LocalStorageService().recentSearch = null;
                                      context
                                          .read<SearchBloc>()
                                          .add(ClearListRecentEvent());
                                    },
                                    child: Text(
                                      getTrans(LangKey.Clear),
                                      style: TextStyle(
                                        fontSize: 14,
                                        fontWeight: FontWeight.w600,
                                        color: AppColors.font,
                                      ),
                                    ),
                                  ),
                          ],
                        ),
                      ),
                      state.listRecent == null || state.listRecent!.length == 0
                          ? Container(
                          padding: const EdgeInsets.only(left: 14, right: 14),
                              child: Text(
                                getTrans(LangKey.NoRecentSearch),
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                  color: AppColors.darkGrey,
                                ),
                              ),
                            )
                          : ListView.separated(
                        padding: const EdgeInsets.only(left: 14, right: 14),
                              shrinkWrap: true,
                              reverse: true,
                              itemBuilder: (context, index) {
                                return InkWell(
                                  onTap: () {
                                    searchController!.text =
                                        state.listRecent![index];
                                    context.read<SearchBloc>().add(
                                          Searching(
                                              SearchBodyModel(
                                                keyword: state
                                                    .listRecent![index]
                                                    .trim(),
                                                category_id: state
                                                            .selectedBusiness ==
                                                        null
                                                    ? ""
                                                    : state.selectedBusiness!.id
                                                        .toString(),
                                                country_id: state
                                                            .selectedCountry ==
                                                        null
                                                    ? ""
                                                    : state.selectedCountry!.id
                                                        .toString(),
                                                city_id:
                                                    state.selectedCity == null
                                                        ? ""
                                                        : state.selectedCity!.id
                                                            .toString(),
                                              ),
                                              context),
                                        );
                                  },
                                  child: Text(
                                    state.listRecent![index],
                                    style: TextStyle(
                                      fontSize: 12,
                                      fontWeight: FontWeight.w600,
                                      color: AppColors.darkGrey,
                                    ),
                                  ),
                                );
                              },
                              separatorBuilder: (context, index) {
                                return SizedBox(
                                  height: 14,
                                );
                              },
                              itemCount: state.listRecent!.length,
                            ),
                      Visibility(
                        visible: state.currentState != StateEnum.loading,
                        child: Padding(
                          padding: const EdgeInsets.only(left: 14, right: 14, top: 14, bottom: 14),
                          child: Row(
                            children: [
                              Text(
                                getTrans(LangKey.Companies),
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      state.currentState == StateEnum.loading
                          ? SizedBox()
                          : state.noCompanies
                              ? NoSearchResult(
                                  getTrans(LangKey.NoCompanies),
                                )
                              : Container(
                                  height: 150, padding: const EdgeInsets.only(left: 14, right: 14, bottom: 14),
                                  child: ListView.separated(
                                    clipBehavior: Clip.none,
                                    scrollDirection: Axis.horizontal,
                                    physics: BouncingScrollPhysics(),
                                    itemBuilder: (context, index) {
                                      return InkWell(
                                          onTap: () {
                                            Navigator.pushNamed(
                                                context, Routes.profile,
                                                arguments: ProfileArguments(
                                                    userId: state
                                                        .Companies![index]
                                                        .id!));
                                          },
                                          child: CustomCompanies(
                                            userModel: state.Companies![index],
                                          ));
                                    },
                                    separatorBuilder: ((context, index) {
                                      return SizedBox(
                                        width: 14,
                                      );
                                    }),
                                    itemCount: state.Companies!.length,
                                  ),
                                ),
                      Visibility(
                        visible: state.currentState != StateEnum.loading,
                        child: Padding(
                          padding: EdgeInsets.only(top: 14, bottom: 14,left: 14, right: 14),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.start,
                            children: [
                              Text(
                                getLang(context, LangKey.Reels),
                                style: TextStyle(
                                    fontSize: 16, fontWeight: FontWeight.w600),
                              ),
                            ],
                          ),
                        ),
                      ),
                      state.currentState == StateEnum.loading
                          ? SizedBox()
                          : state.noReels
                              ? NoSearchResult(
                                  getTrans(LangKey.NoReels),
                                )
                              : Container(
                                  height: 290, padding: const EdgeInsets.only(left: 14, right: 14, bottom: 14),
                                  child: ListView.separated(
                                    clipBehavior: Clip.none,
                                    scrollDirection: Axis.horizontal,
                                    itemBuilder: (context, index) {
                                      return InkWell(
                                        onTap: () {
                                          Navigator.pushNamed(
                                              context, Routes.reelDetails,
                                              arguments: ReelsArguments(
                                                  Reels: state.Reels,
                                                  index: index, isFromProfile:  true));
                                        },
                                        child: CustomReel(
                                          reel: state.Reels![index],
                                        ),
                                      );
                                    },
                                    separatorBuilder: ((context, index) {
                                      return SizedBox(
                                        width: 14,
                                      );
                                    }),
                                    itemCount: state.Reels!.length > 10 ? 10 : state.Reels!.length,
                                  ),
                                ),
                      Visibility(
                        visible: state.currentState != StateEnum.loading,
                        child: Padding(
                          padding: EdgeInsets.only(top: 14, bottom: 14, left: 14, right: 14),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.start,
                            children: [
                              Text(
                                getTrans(LangKey.Posts),
                                style: TextStyle(
                                    fontSize: 16, fontWeight: FontWeight.w600),
                              ),
                            ],
                          ),
                        ),
                      ),
                      state.currentState == StateEnum.loading
                          ? SizedBox()
                          : state.noPosts
                              ? NoSearchResult(
                                  getTrans(LangKey.NoPosts),
                                )
                              : ListView.separated(
                                  physics: PageScrollPhysics(),
                                  shrinkWrap: true,
                                  itemCount: state.Posts!.length > 10 ? 10 : state.Posts!.length,
                                  separatorBuilder: (context, index) {
                                    return SizedBox(
                                      height: 14,
                                    );
                                  },
                                  itemBuilder: (context, index) {
                                    return CustomPost(
                                      postContent: state.Posts![index],
                                      imageCount: 1,
                                      currentUser: state.Posts![index].user,
                                      sharePost: () async {
                                        await Shares().share(
                                            state.Posts![index].share_url!);
                                      },
                                      likesList: () {
                                        if (state.Posts![index].likes_count! >
                                            0) {
                                          InteractiveList(
                                              context,
                                              currentUser,
                                              state.Posts![index],
                                              MediaTypes.post,
                                              false);
                                        }
                                      },
                                      likePost: () {
                                        if (state.Posts![index].liked!) {
                                          //unlike
                                          BlocProvider.of<SearchBloc>(context)
                                              .add(unLikePost(context,
                                                  state.Posts![index].id!));
                                        } else {
                                          //like
                                          BlocProvider.of<SearchBloc>(context)
                                              .add(likePost(context,
                                                  state.Posts![index].id!));
                                        }
                                      },
                                    );
                                  },
                                ),
                    ],
                  ),
                )
              ],
            ),
          );
        },
      ),
    );
  }

  void clearFilter(int index, BuildContext context, SearchState state) {
    switch (index) {
      case 0:
        context.read<SearchBloc>().add(ClearBusinessEvent());
        break;
      case 1:
        context.read<SearchBloc>().add(ClearCountryEvent());
        break;
      case 2:
        context.read<SearchBloc>().add(ClearCityEvent());
        break;
      default:
        break;
    }
    /*
    context.read<SearchBloc>().add(
          Searching(
              SearchBodyModel(
                keyword: searchController!.text.trim(),
                category_id: index == 0
                    ? ""
                    : state.selectedBusiness == null
                        ? ""
                        : state.selectedBusiness!.id.toString(),
                country_id: index == 1
                    ? ""
                    : state.selectedCountry == null
                        ? ""
                        : state.selectedCountry!.id.toString(),
                city_id: index == 2
                    ? ""
                    : state.selectedCity == null
                        ? ""
                        : state.selectedCity!.id.toString(),
              ),
              context),
        );
  */
  }

  Future<dynamic> showFilters(
      BuildContext context, SearchState state, bool isArabic) {
    String getTrans(key) {
      return getLang(context, key);
    }

    TextEditingController CategoryController = new TextEditingController(
        text: state.selectedBusiness == null
            ? ""
            : state.selectedBusiness!.title);
    TextEditingController CountryController = new TextEditingController(
        text: state.selectedCountry == null
            ? ""
            : isArabic
                ? state.selectedCountry!.name_ar
                : state.selectedCountry!.name_en);
    TextEditingController CityController = new TextEditingController(
        text: state.selectedCity == null
            ? ""
            : isArabic
                ? state.selectedCity!.name_ar
                : state.selectedCity!.name_en);
    return showModalBottomSheet(
      isScrollControlled: true,
      useSafeArea: true,
      context: context,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(10),
          topRight: Radius.circular(10),
        ),
      ),
      builder: (context1) {
        //CategoryModel? cat = state.selectedBusiness;
        //CountryModel? country = state.selectedCountry;
        //CityModel? city = state.selectedCity;
        return BlocProvider.value(
          value: _bloc,
          child: BlocBuilder<SearchBloc, SearchState>(
            builder: (context1, state) {
              return Container(
                clipBehavior: Clip.hardEdge,
                padding: EdgeInsets.only(
                  right: 5,
                  left: 5,
                  bottom: MediaQuery.of(context1).viewInsets.bottom,
                ),
                //height: 320,
                //width: mdw,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.horizontal(
                    left: Radius.circular(10),
                    right: Radius.circular(10),
                  ),
                  color: AppColors.whiteColor,
                ),
                child: ListView(
                  shrinkWrap: true,
                  physics: BouncingScrollPhysics(),
                  padding: EdgeInsets.all(24),
                  children: [
                    ButomModelSheetHeader(
                      context1,
                      getTrans(LangKey.Filters),
                    ),
                    SizedBox(
                      height: 14,
                    ),
                    CustomTextFieldSearch(
                      isCountry: false,
                      controller: CategoryController,
                      data: state.categories,
                      loading: state.loadingCategories,
                      labelText: getLang(context1, LangKey.Category),
                      onGetSelectedValueFun: (val) {
                        CategoryModel categoryModel = state.categories
                            .where((element) => element.title == val)
                            .first;
                        BlocProvider.of<SearchBloc>(context1)
                            .add(SelectBuisness(categoryModel));
                        return val;
                      },
                      selectedValue: state.selectedBusiness == null
                          ? null
                          : state.selectedBusiness!.title,
                        radius: 10
                    ),
                    SizedBox(
                      height: 14,
                    ),
                    CustomTextFieldSearch(
                        isCountry: true,
                        controller: CountryController,
                      data: state.countries,
                      loading: state.loadingCountries,
                      labelText: getLang(context, LangKey.Country),
                      onGetSelectedValueFun: (val) {
                        print(val);
                        CountryModel countryModel = state.countries
                            .where((element) => isArabic
                                ? element.name_ar == val
                                : element.name_en == val)
                            .first;
                        state.selectedCity = null;
                        CityController.clear();
                        BlocProvider.of<SearchBloc>(context)
                            .add(SelectedCountry(countryModel));
                        BlocProvider.of<SearchBloc>(context)
                            .add(GetAllCity(1, countryModel.id ?? 0));
                        return val;
                      },
                      selectedValue: state.selectedCountry == null
                          ? null
                          : isArabic
                              ? state.selectedCountry!.name_ar
                              : state.selectedCountry!.name_en,
                        radius: 10
                    ),
                    SizedBox(
                      height: 14,
                    ),
                    CustomTextFieldSearch(
                        isCountry: true,
                        controller: CityController,
                      data: state.cities,
                      loading: state.loadingCities,
                      labelText: getLang(context, LangKey.City),
                      onGetSelectedValueFun: (val) {
                        print(val);
                        CityModel cityModel = state.cities
                            .where((element) => isArabic
                                ? element.name_ar == val
                                : element.name_en == val)
                            .first;
                        BlocProvider.of<SearchBloc>(context)
                            .add(SelectedCity(cityModel));
                        return val;
                      },
                      selectedValue: state.selectedCity == null
                          ? null
                          : isArabic
                              ? state.selectedCity!.name_ar
                              : state.selectedCity!.name_en,
                        radius: 10
                    ),
                    SizedBox(
                      height: 24,
                    ),
                    Row(
                      children: [
                        Expanded(
                          child: CustomeElevatedButton(
                            text: getTrans(LangKey.Reset),
                            type: 3,
                            fontColor: AppColors.gradientButton1,
                            color: AppColors.whiteColor,
                            onPressedFun: () {
                              context
                                  .read<SearchBloc>()
                                  .add(ClearBusinessEvent());
                              context
                                  .read<SearchBloc>()
                                  .add(ClearCountryEvent());
                              context.read<SearchBloc>().add(ClearCityEvent());
                              /*
                              context
                                  .read<SearchBloc>()
                                  .add(NoCompaniesEvent());
                              context.read<SearchBloc>().add(NoReelsEvent());
                              context.read<SearchBloc>().add(NoPostsEvent());
                              */
                            },
                          ),
                        ),
                        SizedBox(
                          width: 14,
                        ),
                        Expanded(
                          child: CustomeElevatedButton(
                            text: getTrans(LangKey.Search),
                            onPressedFun: () {
                              context.read<SearchBloc>().add(
                                    Searching(
                                        SearchBodyModel(
                                          keyword:
                                              searchController!.text.trim(),
                                          category_id:
                                              state.selectedBusiness == null
                                                  ? ""
                                                  : state.selectedBusiness!.id
                                                      .toString(),
                                          country_id:
                                              state.selectedCountry == null
                                                  ? ""
                                                  : state.selectedCountry!.id
                                                      .toString(),
                                          city_id: state.selectedCity == null
                                              ? ""
                                              : state.selectedCity!.id
                                                  .toString(),
                                        ),
                                        context),
                                  );
                              if (state.listRecent != null) {
                                if (state.listRecent!.contains(
                                    (searchController!.text).trim())) {
                                  if (state.listRecent!.indexOf(
                                          (searchController!.text).trim()) !=
                                      2) {
                                    state.listRecent!.remove(
                                        (searchController!.text).trim());
                                    state.listRecent!
                                        .add((searchController!.text).trim());
                                  }
                                } else {
                                  state.listRecent!
                                      .add((searchController!.text).trim());
                                }
                                while (state.listRecent!.length > 4) {
                                  state.listRecent!.removeAt(0);
                                }
                                LocalStorageService().recentSearch =
                                    state.listRecent;
                              } else {
                                if(searchController!.text!=""){
                                  context.read<SearchBloc>().add(ListRecentEvent(
                                      [(searchController!.text).trim()]));
                                  state.listRecent = [];
                                  state.listRecent!
                                      .add((searchController!.text).trim());
                                  LocalStorageService().recentSearch =
                                      state.listRecent;
                                }

                              }
                              Navigator.of(context).pop();
                              //searchController!.clear();
                            },
                          ),
                        ),
                      ],
                    )
                  ],
                ),
              );
            },
          ),
        );
      },
    );
  }
}
