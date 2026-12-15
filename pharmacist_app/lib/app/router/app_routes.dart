/// Every route path and name in the application.
///
/// Declared as constants so navigation calls and deep links from push
/// notifications cannot drift apart from the router definition.
///
/// The splash route and the four shell destinations are declared. Feature
/// screens are not built yet, so the shell branches hold placeholders; each
/// feature replaces its branch's page when it adds its screens, and a detail
/// screen is declared outside the shell so it opens without the bar.
abstract final class AppRoutes {
  static const String splashPath = '/';
  static const String splashName = 'splash';

  static const String homePath = '/home';
  static const String homeName = 'home';
  static const String cartPath = '/cart';
  static const String cartName = 'cart';
  static const String requestsPath = '/requests';
  static const String requestsName = 'requests';
  static const String accountPath = '/account';
  static const String accountName = 'account';

  static const String warehouseDetailsName = 'warehouseDetails';

  /// One warehouse with its credit card and products.
  static String warehouseDetailsPath(String warehouseId) =>
      '/warehouses/$warehouseId';

  static const String creditRequestName = 'creditRequest';

  /// The credit activation form for one warehouse.
  static String creditRequestPath(String warehouseId) =>
      '/warehouses/$warehouseId/credit-request';
}
