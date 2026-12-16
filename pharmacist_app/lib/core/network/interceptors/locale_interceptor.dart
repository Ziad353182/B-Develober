import 'package:dio/dio.dart';

/// Sends `Accept-Language` on every request.
///
/// The language is read through a callback rather than captured at
/// construction. The app lets the pharmacist switch language without
/// restarting, and a value captured once would keep asking the backend for
/// Arabic after the interface turned English — producing a screen in one
/// language with server messages in the other. Reading it per request means the
/// switch takes effect on the very next call.
///
/// The callback is `LocaleController.languageTag`, which is also what the
/// interface renders from, so the two cannot disagree.
class LocaleInterceptor extends Interceptor {
  const LocaleInterceptor(this._languageTag);

  /// Returns the current language tag, for example `ar` or `en`.
  final String Function() _languageTag;

  static const String headerName = 'Accept-Language';

  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    // A caller that set the header explicitly knows something this does not.
    options.headers.putIfAbsent(headerName, _languageTag);
    handler.next(options);
  }
}
