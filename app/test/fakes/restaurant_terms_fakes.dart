import 'package:save_it/features/business/account/data/restaurant_terms.dart';

class MemoryRestaurantTerms implements RestaurantTerms {
  MemoryRestaurantTerms(this.name);

  final String name;
  var accepted = false;

  @override
  Future<void> accept() async {
    accepted = true;
  }

  @override
  Future<String> restaurantName() async => name;
}
