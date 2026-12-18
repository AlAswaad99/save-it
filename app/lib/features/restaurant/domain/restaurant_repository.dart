import 'package:save_it/features/restaurant/domain/restaurant_page.dart';

abstract class RestaurantRepository {
  Future<RestaurantPageData> load(String restaurantId);
}
