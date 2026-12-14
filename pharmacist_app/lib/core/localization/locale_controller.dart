import 'dart:ui';

import 'package:flutter_bloc/flutter_bloc.dart';

import '../logging/app_logger.dart';
import '../storage/key_value_storage_service.dart';
import '../storage/storage_keys.dart';
import 'app_localization_config.dart';

/// Owns the language the app is displayed in.
///
/// It is the single source of truth for the locale: `PharmacistApp` rebuilds
/// from it, and the `Accept-Language` header is read from it, so a language
/// switched in the app changes both the interface and the language the backend
/// answers in. Two sources would let those drift, and the pharmacist would see
/// an Arabic screen full of English server messages.
///
/// The choice is persisted, because a pharmacist who picked English should not
/// have to pick it again after every cold start.
class LocaleController extends Cubit<Locale> {
  LocaleController(this._storage, this._logger)
    : super(AppLocalizationConfig.fallbackLocale);

  final KeyValueStorageService _storage;
  final AppLogger _logger;

  /// Reads the stored choice. Call once, before the first frame.
  ///
  /// With nothing stored the state stays at the fallback, and the device locale
  /// is applied by `localeResolutionCallback`: the user has expressed no
  /// preference, so the system's is the right one to honour.
  void restore() {
    final code = _storage.readString(StorageKeys.localeCode);
    if (code == null || code.isEmpty) {
      return;
    }
    final locale = Locale(code);
    if (!AppLocalizationConfig.isSupported(locale)) {
      _logger.warning('Stored locale "$code" is no longer supported');
      return;
    }
    emit(locale);
  }

  /// Switches the language and remembers it.
  ///
  /// The emit comes first: the interface must turn over on the tap even if
  /// writing to preferences fails, and a failed write is a lost preference
  /// rather than a broken screen.
  Future<void> change(Locale locale) async {
    if (!AppLocalizationConfig.isSupported(locale)) {
      _logger.warning('Ignored a switch to unsupported locale "$locale"');
      return;
    }
    if (locale.languageCode == state.languageCode) {
      return;
    }

    emit(Locale(locale.languageCode));

    try {
      await _storage.writeString(StorageKeys.localeCode, locale.languageCode);
    } on Object catch (error, stackTrace) {
      _logger.error(
        'Could not persist the chosen language',
        error: error,
        stackTrace: stackTrace,
      );
    }
  }

  /// The value for the `Accept-Language` header.
  String get languageTag => state.languageCode;

  /// Whether the current language lays out right to left.
  bool get isRightToLeft => AppLocalizationConfig.isRightToLeft(state);
}
