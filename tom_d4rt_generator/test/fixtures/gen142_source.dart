// GEN-142 fixture: optional `dynamic` parameters without a default, the
// shape of `PlatformViewsService.initAndroidView`'s `creationParams`.

/// A function with an optional named `dynamic` parameter.
String g142Describe({dynamic creationParams}) => '$creationParams';

/// A service with static and instance members taking optional `dynamic`.
class G142Service {
  /// Creates a service.
  G142Service();

  /// The `initAndroidView` shape: a required id, an optional named `dynamic`.
  static String initView({required int id, dynamic creationParams}) =>
      '$id $creationParams';

  /// An optional positional `dynamic`.
  static String initPositional(int id, [dynamic params]) => '$id $params';

  /// An instance method with an optional named `dynamic`.
  String describe({dynamic creationParams}) => '$creationParams';
}
