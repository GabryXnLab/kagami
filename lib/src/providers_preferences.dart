/// Preferenze del lettore e dell'interfaccia.
library;

import 'dart:async';

import 'package:collection/collection.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'data/reader_settings.dart';
import 'l10n.dart';
import 'providers.dart';

final readerSettingsProvider = Provider<ReaderSettingsStore>(
  (ref) => ReaderSettingsStore(ref.watch(databaseProvider)),
);

/// Se aprendo una serie senza voto l'app lo chiede. Fra le impostazioni del
/// database, quindi nel backup: spenta una volta, vale su ogni telefono.
class RatingInvite extends AsyncNotifier<bool> {
  static const String _key = 'rating.quiet';

  @override
  Future<bool> build() async =>
      await ref.watch(userRepositoryProvider).readSetting(_key) != 'true';

  Future<void> set(bool value) async {
    state = AsyncData(value);
    await ref.read(userRepositoryProvider).writeSetting(_key, '${!value}');
  }
}

final ratingInviteProvider =
    AsyncNotifierProvider<RatingInvite, bool>(RatingInvite.new);

/// Il tema scelto dall'utente. Lo scuro resta il predefinito — si legge di
/// sera — ma sceglierlo deve essere possibile.
class ThemeChoice extends AsyncNotifier<ThemeMode> {
  static const String _key = 'theme.mode';

  @override
  Future<ThemeMode> build() async {
    final value = await ref.watch(userRepositoryProvider).readSetting(_key);
    return ThemeMode.values.firstWhere(
      (mode) => mode.name == value,
      orElse: () => ThemeMode.dark,
    );
  }

  Future<void> set(ThemeMode mode) async {
    state = AsyncData(mode);
    await ref.read(userRepositoryProvider).writeSetting(_key, mode.name);
  }
}

final themeModeProvider =
    AsyncNotifierProvider<ThemeChoice, ThemeMode>(ThemeChoice.new);

/// La lingua dell'interfaccia; `null` segue quella del sistema. Sta fra le
/// impostazioni del database, quindi segue il lettore su un telefono nuovo.
class AppLanguage extends AsyncNotifier<Locale?> {
  static const String _key = 'app.locale';

  @override
  Future<Locale?> build() async {
    final value = await ref.watch(userRepositoryProvider).readSetting(_key);
    return AppLocalizations.supportedLocales
        .where((locale) => locale.languageCode == value)
        .firstOrNull;
  }

  Future<void> set(Locale? locale) async {
    state = AsyncData(locale);
    await ref
        .read(userRepositoryProvider)
        .writeSetting(_key, locale?.languageCode ?? '');
  }
}

final appLanguageProvider =
    AsyncNotifierProvider<AppLanguage, Locale?>(AppLanguage.new);

/// Lettura in incognito: mentre è attiva l'app non registra né posizione, né
/// capitoli finiti, né tempo di lettura. È una scelta esplicita dell'utente,
/// quindi va ricordata: sopravvive alla chiusura dell'app.
class Incognito extends AsyncNotifier<bool> {
  static const String _key = 'reader.incognito';

  @override
  Future<bool> build() async =>
      await ref.watch(userRepositoryProvider).readSetting(_key) == 'true';

  Future<void> toggle() async {
    final value = !(state.value ?? false);
    state = AsyncData(value);
    await ref.read(userRepositoryProvider).writeSetting(_key, '$value');
  }
}

final incognitoProvider = AsyncNotifierProvider<Incognito, bool>(Incognito.new);

/// Le destinazioni della navigazione. Stanno nel grafo e non nella shell
/// perché anche le raccolte automatiche vi mandano l'utente.
enum ShellTab { home, library, social, settings }

class ShellTabNotifier extends Notifier<ShellTab> {
  @override
  ShellTab build() => ShellTab.home;

  void show(ShellTab tab) => state = tab;
}

final shellTabProvider =
    NotifierProvider<ShellTabNotifier, ShellTab>(ShellTabNotifier.new);
