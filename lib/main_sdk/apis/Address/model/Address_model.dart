class AddressModel {
  String? country_id;
  String? city_id;
  String? address;
  String? lat;
  String? lng;
  AddressModel({
    this.country_id,
    this.city_id,
    this.address,
    this.lat,
    this.lng,
  });

  Map<String, dynamic> toMap() => {
        "country_id": country_id,
        "city_id": city_id,
        "address": address,
        "lat": lat,
        "lng": lng,
      }..removeWhere((key, value) => value == null);

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data["country_id"] = country_id!;
    data["city_id"] = city_id!;
    data["address"] = address!;
    data["lat"] = lat!;
    data["lng"] = lng!;
    return data;
  }
}
