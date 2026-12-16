import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_ar.dart';
import 'app_localizations_de.dart';
import 'app_localizations_en.dart';
import 'app_localizations_es.dart';
import 'app_localizations_fr.dart';
import 'app_localizations_hi.dart';
import 'app_localizations_id.dart';
import 'app_localizations_it.dart';
import 'app_localizations_ja.dart';
import 'app_localizations_ko.dart';
import 'app_localizations_nl.dart';
import 'app_localizations_pl.dart';
import 'app_localizations_pt.dart';
import 'app_localizations_ru.dart';
import 'app_localizations_sv.dart';
import 'app_localizations_tr.dart';
import 'app_localizations_zh.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'generated/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('ar'),
    Locale('de'),
    Locale('en'),
    Locale('es'),
    Locale('fr'),
    Locale('hi'),
    Locale('id'),
    Locale('it'),
    Locale('ja'),
    Locale('ko'),
    Locale('nl'),
    Locale('pl'),
    Locale('pt'),
    Locale('ru'),
    Locale('sv'),
    Locale('tr'),
    Locale('zh'),
  ];

  /// No description provided for @appTitle.
  ///
  /// In en, this message translates to:
  /// **'Focus: Study Mate'**
  String get appTitle;

  /// No description provided for @tabFocus.
  ///
  /// In en, this message translates to:
  /// **'Focus'**
  String get tabFocus;

  /// No description provided for @tabWorld.
  ///
  /// In en, this message translates to:
  /// **'My World'**
  String get tabWorld;

  /// No description provided for @tabStats.
  ///
  /// In en, this message translates to:
  /// **'Stats'**
  String get tabStats;

  /// No description provided for @tabSettings.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get tabSettings;

  /// No description provided for @phaseFocus.
  ///
  /// In en, this message translates to:
  /// **'Focus'**
  String get phaseFocus;

  /// No description provided for @phaseShortBreak.
  ///
  /// In en, this message translates to:
  /// **'Short break'**
  String get phaseShortBreak;

  /// No description provided for @phaseLongBreak.
  ///
  /// In en, this message translates to:
  /// **'Long break'**
  String get phaseLongBreak;

  /// No description provided for @start.
  ///
  /// In en, this message translates to:
  /// **'Start'**
  String get start;

  /// No description provided for @pause.
  ///
  /// In en, this message translates to:
  /// **'Pause'**
  String get pause;

  /// No description provided for @resume.
  ///
  /// In en, this message translates to:
  /// **'Resume'**
  String get resume;

  /// No description provided for @giveUp.
  ///
  /// In en, this message translates to:
  /// **'Give up'**
  String get giveUp;

  /// No description provided for @skipBreak.
  ///
  /// In en, this message translates to:
  /// **'Skip break'**
  String get skipBreak;

  /// No description provided for @pausesLeft.
  ///
  /// In en, this message translates to:
  /// **'{count} pauses left'**
  String pausesLeft(int count);

  /// No description provided for @noPausesLeft.
  ///
  /// In en, this message translates to:
  /// **'No pauses left, you\'ve got this!'**
  String get noPausesLeft;

  /// No description provided for @pausedHint.
  ///
  /// In en, this message translates to:
  /// **'Paused. Come back within {minutes} min or the newest thing in your world will wilt.'**
  String pausedHint(int minutes);

  /// No description provided for @growing.
  ///
  /// In en, this message translates to:
  /// **'Growing: {name}'**
  String growing(String name);

  /// No description provided for @giveUpTitle.
  ///
  /// In en, this message translates to:
  /// **'Give up this session?'**
  String get giveUpTitle;

  /// No description provided for @giveUpBody.
  ///
  /// In en, this message translates to:
  /// **'The newest thing in your world will wilt a little. One completed session brings it back.'**
  String get giveUpBody;

  /// No description provided for @giveUpGraceBody.
  ///
  /// In en, this message translates to:
  /// **'You just started, nothing will wilt.'**
  String get giveUpGraceBody;

  /// No description provided for @keepGoing.
  ///
  /// In en, this message translates to:
  /// **'Keep going'**
  String get keepGoing;

  /// No description provided for @giveUpConfirm.
  ///
  /// In en, this message translates to:
  /// **'Give up'**
  String get giveUpConfirm;

  /// No description provided for @sessionDoneTitle.
  ///
  /// In en, this message translates to:
  /// **'Session complete!'**
  String get sessionDoneTitle;

  /// No description provided for @rewardMinutes.
  ///
  /// In en, this message translates to:
  /// **'+{minutes} min studied'**
  String rewardMinutes(int minutes);

  /// No description provided for @rewardCoins.
  ///
  /// In en, this message translates to:
  /// **'+{coins} coins'**
  String rewardCoins(int coins);

  /// No description provided for @newLevelUnlocked.
  ///
  /// In en, this message translates to:
  /// **'New unlocked: {name}'**
  String newLevelUnlocked(String name);

  /// No description provided for @revived.
  ///
  /// In en, this message translates to:
  /// **'Everything that wilted is fresh again ✨'**
  String get revived;

  /// No description provided for @wiltedTitle.
  ///
  /// In en, this message translates to:
  /// **'Your newest piece got a little worn'**
  String get wiltedTitle;

  /// No description provided for @notWiltedTitle.
  ///
  /// In en, this message translates to:
  /// **'Session ended'**
  String get notWiltedTitle;

  /// No description provided for @pauseTooLongTitle.
  ///
  /// In en, this message translates to:
  /// **'The pause was too long'**
  String get pauseTooLongTitle;

  /// No description provided for @breakDoneTitle.
  ///
  /// In en, this message translates to:
  /// **'Break\'s over'**
  String get breakDoneTitle;

  /// No description provided for @breakDoneBody.
  ///
  /// In en, this message translates to:
  /// **'Ready for another focus session?'**
  String get breakDoneBody;

  /// No description provided for @startBreak.
  ///
  /// In en, this message translates to:
  /// **'Start break'**
  String get startBreak;

  /// No description provided for @startFocus.
  ///
  /// In en, this message translates to:
  /// **'Start focus'**
  String get startFocus;

  /// No description provided for @ok.
  ///
  /// In en, this message translates to:
  /// **'OK'**
  String get ok;

  /// No description provided for @notifFocusTitle.
  ///
  /// In en, this message translates to:
  /// **'Focus session complete 🎉'**
  String get notifFocusTitle;

  /// No description provided for @notifFocusBody.
  ///
  /// In en, this message translates to:
  /// **'Session complete, something new joined your world. Time for a break!'**
  String get notifFocusBody;

  /// No description provided for @notifBreakTitle.
  ///
  /// In en, this message translates to:
  /// **'Break\'s over'**
  String get notifBreakTitle;

  /// No description provided for @notifBreakBody.
  ///
  /// In en, this message translates to:
  /// **'Let\'s grow something new.'**
  String get notifBreakBody;

  /// No description provided for @motivationDone0.
  ///
  /// In en, this message translates to:
  /// **'Great job, one step closer! 🌟'**
  String get motivationDone0;

  /// No description provided for @motivationDone1.
  ///
  /// In en, this message translates to:
  /// **'Your world thanks you 🌍'**
  String get motivationDone1;

  /// No description provided for @motivationDone2.
  ///
  /// In en, this message translates to:
  /// **'Focus looks good on you ✨'**
  String get motivationDone2;

  /// No description provided for @motivationDone3.
  ///
  /// In en, this message translates to:
  /// **'Little sessions, big dreams 💪'**
  String get motivationDone3;

  /// No description provided for @motivationDone4.
  ///
  /// In en, this message translates to:
  /// **'You showed up, that\'s what matters 💛'**
  String get motivationDone4;

  /// No description provided for @motivationWilt0.
  ///
  /// In en, this message translates to:
  /// **'You were halfway there 💫 One more session?'**
  String get motivationWilt0;

  /// No description provided for @motivationWilt1.
  ///
  /// In en, this message translates to:
  /// **'Everyone needs a pause. Come back when you\'re ready 💛'**
  String get motivationWilt1;

  /// No description provided for @motivationWilt2.
  ///
  /// In en, this message translates to:
  /// **'No worries, it\'ll shine again with the next session 🌸'**
  String get motivationWilt2;

  /// No description provided for @motivationWilt3.
  ///
  /// In en, this message translates to:
  /// **'Tomorrow\'s you will thank today\'s you for trying again ✨'**
  String get motivationWilt3;

  /// No description provided for @motivationWilt4.
  ///
  /// In en, this message translates to:
  /// **'Small steps still count. Let\'s try a shorter one? 🐢'**
  String get motivationWilt4;

  /// No description provided for @chooseThemeTitle.
  ///
  /// In en, this message translates to:
  /// **'Choose your world'**
  String get chooseThemeTitle;

  /// No description provided for @chooseThemeBody.
  ///
  /// In en, this message translates to:
  /// **'What would you like to grow while you study? You can switch any time.'**
  String get chooseThemeBody;

  /// No description provided for @continueBtn.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get continueBtn;

  /// No description provided for @coins.
  ///
  /// In en, this message translates to:
  /// **'{coins} coins'**
  String coins(int coins);

  /// No description provided for @themeMinutes.
  ///
  /// In en, this message translates to:
  /// **'{minutes} min in this world'**
  String themeMinutes(int minutes);

  /// No description provided for @changeTheme.
  ///
  /// In en, this message translates to:
  /// **'Change world'**
  String get changeTheme;

  /// No description provided for @levels.
  ///
  /// In en, this message translates to:
  /// **'Levels'**
  String get levels;

  /// No description provided for @myCollection.
  ///
  /// In en, this message translates to:
  /// **'My collection'**
  String get myCollection;

  /// No description provided for @emptyCollection.
  ///
  /// In en, this message translates to:
  /// **'Complete a focus session to grow your first one!'**
  String get emptyCollection;

  /// No description provided for @unlockWithTime.
  ///
  /// In en, this message translates to:
  /// **'Unlocks at {minutes} min'**
  String unlockWithTime(int minutes);

  /// No description provided for @buyFor.
  ///
  /// In en, this message translates to:
  /// **'{price} 🪙'**
  String buyFor(int price);

  /// No description provided for @selected.
  ///
  /// In en, this message translates to:
  /// **'Selected'**
  String get selected;

  /// No description provided for @select.
  ///
  /// In en, this message translates to:
  /// **'Select'**
  String get select;

  /// No description provided for @notEnoughCoins.
  ///
  /// In en, this message translates to:
  /// **'Not enough coins yet, keep studying!'**
  String get notEnoughCoins;

  /// No description provided for @unlocked.
  ///
  /// In en, this message translates to:
  /// **'Unlocked: {name}'**
  String unlocked(String name);

  /// No description provided for @statsToday.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get statsToday;

  /// No description provided for @statsWeek.
  ///
  /// In en, this message translates to:
  /// **'This week'**
  String get statsWeek;

  /// No description provided for @statsTotal.
  ///
  /// In en, this message translates to:
  /// **'Total'**
  String get statsTotal;

  /// No description provided for @statsStreak.
  ///
  /// In en, this message translates to:
  /// **'Streak'**
  String get statsStreak;

  /// No description provided for @statsLongest.
  ///
  /// In en, this message translates to:
  /// **'Best streak'**
  String get statsLongest;

  /// No description provided for @statsSessions.
  ///
  /// In en, this message translates to:
  /// **'Sessions'**
  String get statsSessions;

  /// No description provided for @minutesShort.
  ///
  /// In en, this message translates to:
  /// **'{minutes} min'**
  String minutesShort(int minutes);

  /// No description provided for @days.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 day} other{{count} days}}'**
  String days(int count);

  /// No description provided for @last7Days.
  ///
  /// In en, this message translates to:
  /// **'Last 7 days'**
  String get last7Days;

  /// No description provided for @settingsTimer.
  ///
  /// In en, this message translates to:
  /// **'Timer'**
  String get settingsTimer;

  /// No description provided for @focusMinutes.
  ///
  /// In en, this message translates to:
  /// **'Focus length'**
  String get focusMinutes;

  /// No description provided for @shortBreakMinutes.
  ///
  /// In en, this message translates to:
  /// **'Short break'**
  String get shortBreakMinutes;

  /// No description provided for @longBreakMinutes.
  ///
  /// In en, this message translates to:
  /// **'Long break'**
  String get longBreakMinutes;

  /// No description provided for @longBreakEvery.
  ///
  /// In en, this message translates to:
  /// **'Long break after'**
  String get longBreakEvery;

  /// No description provided for @sessionsCount.
  ///
  /// In en, this message translates to:
  /// **'{count} sessions'**
  String sessionsCount(int count);

  /// No description provided for @settingsAppearance.
  ///
  /// In en, this message translates to:
  /// **'Appearance'**
  String get settingsAppearance;

  /// No description provided for @themeSystem.
  ///
  /// In en, this message translates to:
  /// **'System'**
  String get themeSystem;

  /// No description provided for @themeLight.
  ///
  /// In en, this message translates to:
  /// **'Light'**
  String get themeLight;

  /// No description provided for @themeDark.
  ///
  /// In en, this message translates to:
  /// **'Dark'**
  String get themeDark;

  /// No description provided for @settingsLanguage.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get settingsLanguage;

  /// No description provided for @languageSystem.
  ///
  /// In en, this message translates to:
  /// **'Device language'**
  String get languageSystem;

  /// No description provided for @settingsAppliesNext.
  ///
  /// In en, this message translates to:
  /// **'Timer changes apply to the next session.'**
  String get settingsAppliesNext;

  /// No description provided for @loading.
  ///
  /// In en, this message translates to:
  /// **'Loading…'**
  String get loading;

  /// No description provided for @errorGeneric.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong. Please try again.'**
  String get errorGeneric;

  /// No description provided for @semanticTimer.
  ///
  /// In en, this message translates to:
  /// **'{minutes} minutes {seconds} seconds left'**
  String semanticTimer(int minutes, int seconds);

  /// No description provided for @studyInThisWorld.
  ///
  /// In en, this message translates to:
  /// **'Study in this world'**
  String get studyInThisWorld;

  /// No description provided for @currentWorld.
  ///
  /// In en, this message translates to:
  /// **'You are here'**
  String get currentWorld;

  /// No description provided for @lockedDuringSession.
  ///
  /// In en, this message translates to:
  /// **'Can\'t change this during a session.'**
  String get lockedDuringSession;

  /// No description provided for @buildThis.
  ///
  /// In en, this message translates to:
  /// **'Build this'**
  String get buildThis;

  /// No description provided for @buildingNext.
  ///
  /// In en, this message translates to:
  /// **'Next to build'**
  String get buildingNext;

  /// No description provided for @underConstruction.
  ///
  /// In en, this message translates to:
  /// **'Under construction'**
  String get underConstruction;

  /// No description provided for @builtTimes.
  ///
  /// In en, this message translates to:
  /// **'Built {count} times'**
  String builtTimes(int count);

  /// No description provided for @notBuiltYet.
  ///
  /// In en, this message translates to:
  /// **'Not built yet. Build it with a focus session!'**
  String get notBuiltYet;

  /// No description provided for @openedOn.
  ///
  /// In en, this message translates to:
  /// **'Opened: {date}'**
  String openedOn(String date);

  /// No description provided for @minutesOnBuilding.
  ///
  /// In en, this message translates to:
  /// **'You studied {minutes} min on this'**
  String minutesOnBuilding(int minutes);

  /// No description provided for @wiltedBuilding.
  ///
  /// In en, this message translates to:
  /// **'A bit run-down. The next session repairs it.'**
  String get wiltedBuilding;

  /// No description provided for @lockedNeeds.
  ///
  /// In en, this message translates to:
  /// **'Opens after {minutes} min or for {price} coins'**
  String lockedNeeds(int minutes, int price);

  /// No description provided for @reduceMotion.
  ///
  /// In en, this message translates to:
  /// **'Reduce motion'**
  String get reduceMotion;

  /// No description provided for @reduceMotionBody.
  ///
  /// In en, this message translates to:
  /// **'Turns off world animations'**
  String get reduceMotionBody;

  /// No description provided for @worldSceneLabel.
  ///
  /// In en, this message translates to:
  /// **'{name}: {built} of {total} earned'**
  String worldSceneLabel(String name, int built, int total);

  /// No description provided for @tapThemeToChange.
  ///
  /// In en, this message translates to:
  /// **'Tap to change world'**
  String get tapThemeToChange;

  /// No description provided for @ambientSound.
  ///
  /// In en, this message translates to:
  /// **'Ambient sound'**
  String get ambientSound;

  /// No description provided for @ambientSoundBody.
  ///
  /// In en, this message translates to:
  /// **'A low hum in space, bubbles and water under the sea'**
  String get ambientSoundBody;

  /// No description provided for @themeRetired.
  ///
  /// In en, this message translates to:
  /// **'The \"{name}\" world was retired. We moved you to {next}; your coins and minutes are safe.'**
  String themeRetired(String name, String next);

  /// No description provided for @panelExpand.
  ///
  /// In en, this message translates to:
  /// **'Expand panel'**
  String get panelExpand;

  /// No description provided for @panelCollapse.
  ///
  /// In en, this message translates to:
  /// **'Shrink panel'**
  String get panelCollapse;

  /// No description provided for @realSeasons.
  ///
  /// In en, this message translates to:
  /// **'Real seasons'**
  String get realSeasons;

  /// No description provided for @realSeasonsBody.
  ///
  /// In en, this message translates to:
  /// **'The orchard follows the season on the calendar'**
  String get realSeasonsBody;

  /// No description provided for @plantedOn.
  ///
  /// In en, this message translates to:
  /// **'Planted: {date}'**
  String plantedOn(String date);

  /// No description provided for @treesOf.
  ///
  /// In en, this message translates to:
  /// **'{count} trees of this fruit'**
  String treesOf(int count);

  /// No description provided for @zoneOpened.
  ///
  /// In en, this message translates to:
  /// **'A new area opened!'**
  String get zoneOpened;

  /// No description provided for @greetingIstanbul.
  ///
  /// In en, this message translates to:
  /// **'Merhaba'**
  String get greetingIstanbul;

  /// No description provided for @factIstanbul.
  ///
  /// In en, this message translates to:
  /// **'Istanbul is the only major city spread across two continents.'**
  String get factIstanbul;

  /// No description provided for @greetingParis.
  ///
  /// In en, this message translates to:
  /// **'Bonjour'**
  String get greetingParis;

  /// No description provided for @factParis.
  ///
  /// In en, this message translates to:
  /// **'The Eiffel Tower grows about 15 cm in the summer heat.'**
  String get factParis;

  /// No description provided for @greetingRome.
  ///
  /// In en, this message translates to:
  /// **'Ciao'**
  String get greetingRome;

  /// No description provided for @factRome.
  ///
  /// In en, this message translates to:
  /// **'Thousands of euros in coins are thrown into the Trevi Fountain every day.'**
  String get factRome;

  /// No description provided for @greetingTokyo.
  ///
  /// In en, this message translates to:
  /// **'Konnichiwa'**
  String get greetingTokyo;

  /// No description provided for @factTokyo.
  ///
  /// In en, this message translates to:
  /// **'Tokyo is the most populous metropolitan area in the world.'**
  String get factTokyo;

  /// No description provided for @greetingCairo.
  ///
  /// In en, this message translates to:
  /// **'Marhaba'**
  String get greetingCairo;

  /// No description provided for @factCairo.
  ///
  /// In en, this message translates to:
  /// **'The Pyramids of Giza are the only Wonder of the Ancient World still standing.'**
  String get factCairo;

  /// No description provided for @greetingNewYork.
  ///
  /// In en, this message translates to:
  /// **'Hello'**
  String get greetingNewYork;

  /// No description provided for @factNewYork.
  ///
  /// In en, this message translates to:
  /// **'More than 800 languages are spoken in New York.'**
  String get factNewYork;

  /// No description provided for @greetingRio.
  ///
  /// In en, this message translates to:
  /// **'Olá'**
  String get greetingRio;

  /// No description provided for @factRio.
  ///
  /// In en, this message translates to:
  /// **'Christ the Redeemer was completed in 1931.'**
  String get factRio;

  /// No description provided for @greetingSydney.
  ///
  /// In en, this message translates to:
  /// **'G\'day'**
  String get greetingSydney;

  /// No description provided for @factSydney.
  ///
  /// In en, this message translates to:
  /// **'The Opera House roof is covered by more than a million tiles.'**
  String get factSydney;

  /// No description provided for @passport.
  ///
  /// In en, this message translates to:
  /// **'Passport'**
  String get passport;

  /// No description provided for @passportHint.
  ///
  /// In en, this message translates to:
  /// **'Every session flies to a city and adds a stamp.'**
  String get passportHint;

  /// No description provided for @localTime.
  ///
  /// In en, this message translates to:
  /// **'Local time {time}'**
  String localTime(String time);

  /// No description provided for @visitedOn.
  ///
  /// In en, this message translates to:
  /// **'Visited: {date}'**
  String visitedOn(String date);

  /// No description provided for @minutesInCity.
  ///
  /// In en, this message translates to:
  /// **'You studied {minutes} min here'**
  String minutesInCity(int minutes);

  /// No description provided for @notVisitedYet.
  ///
  /// In en, this message translates to:
  /// **'Not visited yet'**
  String get notVisitedYet;

  /// No description provided for @backToMap.
  ///
  /// In en, this message translates to:
  /// **'Back to the map'**
  String get backToMap;

  /// No description provided for @flyingTo.
  ///
  /// In en, this message translates to:
  /// **'Flying to: {name}'**
  String flyingTo(String name);

  /// No description provided for @mapPacific.
  ///
  /// In en, this message translates to:
  /// **'Pacific Ocean'**
  String get mapPacific;

  /// No description provided for @mapAtlantic.
  ///
  /// In en, this message translates to:
  /// **'Atlantic Ocean'**
  String get mapAtlantic;

  /// No description provided for @mapIndian.
  ///
  /// In en, this message translates to:
  /// **'Indian Ocean'**
  String get mapIndian;

  /// No description provided for @mapArctic.
  ///
  /// In en, this message translates to:
  /// **'Arctic Ocean'**
  String get mapArctic;

  /// No description provided for @mapSouthern.
  ///
  /// In en, this message translates to:
  /// **'Southern Ocean'**
  String get mapSouthern;

  /// No description provided for @mapNorthAmerica.
  ///
  /// In en, this message translates to:
  /// **'North America'**
  String get mapNorthAmerica;

  /// No description provided for @mapSouthAmerica.
  ///
  /// In en, this message translates to:
  /// **'South America'**
  String get mapSouthAmerica;

  /// No description provided for @mapEurope.
  ///
  /// In en, this message translates to:
  /// **'Europe'**
  String get mapEurope;

  /// No description provided for @mapAfrica.
  ///
  /// In en, this message translates to:
  /// **'Africa'**
  String get mapAfrica;

  /// No description provided for @mapAsia.
  ///
  /// In en, this message translates to:
  /// **'Asia'**
  String get mapAsia;

  /// No description provided for @mapOceania.
  ///
  /// In en, this message translates to:
  /// **'Oceania'**
  String get mapOceania;

  /// No description provided for @mapAntarctica.
  ///
  /// In en, this message translates to:
  /// **'Antarctica'**
  String get mapAntarctica;

  /// No description provided for @passportCityStamps.
  ///
  /// In en, this message translates to:
  /// **'City stamps'**
  String get passportCityStamps;

  /// No description provided for @passportSpecialStamps.
  ///
  /// In en, this message translates to:
  /// **'Special stamps'**
  String get passportSpecialStamps;

  /// No description provided for @passportSpecialHint.
  ///
  /// In en, this message translates to:
  /// **'Earned by how you travel. Tap one to see how.'**
  String get passportSpecialHint;

  /// No description provided for @stampLocked.
  ///
  /// In en, this message translates to:
  /// **'Not earned yet'**
  String get stampLocked;

  /// No description provided for @stampEarnedOn.
  ///
  /// In en, this message translates to:
  /// **'Earned on {date}'**
  String stampEarnedOn(String date);

  /// No description provided for @newSpecialStamp.
  ///
  /// In en, this message translates to:
  /// **'New special stamp: {name}'**
  String newSpecialStamp(String name);

  /// No description provided for @statFlights.
  ///
  /// In en, this message translates to:
  /// **'Flights'**
  String get statFlights;

  /// No description provided for @statDistance.
  ///
  /// In en, this message translates to:
  /// **'Distance'**
  String get statDistance;

  /// No description provided for @statCities.
  ///
  /// In en, this message translates to:
  /// **'Cities'**
  String get statCities;

  /// No description provided for @statContinents.
  ///
  /// In en, this message translates to:
  /// **'Continents'**
  String get statContinents;

  /// No description provided for @kmShort.
  ///
  /// In en, this message translates to:
  /// **'{km} km'**
  String kmShort(String km);

  /// No description provided for @stampFirstFlight.
  ///
  /// In en, this message translates to:
  /// **'First Flight'**
  String get stampFirstFlight;

  /// No description provided for @stampFirstFlightHow.
  ///
  /// In en, this message translates to:
  /// **'Fly to a new city for the first time.'**
  String get stampFirstFlightHow;

  /// No description provided for @stampEurope.
  ///
  /// In en, this message translates to:
  /// **'Europe'**
  String get stampEurope;

  /// No description provided for @stampEuropeHow.
  ///
  /// In en, this message translates to:
  /// **'Study in a European city.'**
  String get stampEuropeHow;

  /// No description provided for @stampAsia.
  ///
  /// In en, this message translates to:
  /// **'Asia'**
  String get stampAsia;

  /// No description provided for @stampAsiaHow.
  ///
  /// In en, this message translates to:
  /// **'Study in an Asian city.'**
  String get stampAsiaHow;

  /// No description provided for @stampAfrica.
  ///
  /// In en, this message translates to:
  /// **'Africa'**
  String get stampAfrica;

  /// No description provided for @stampAfricaHow.
  ///
  /// In en, this message translates to:
  /// **'Study in an African city.'**
  String get stampAfricaHow;

  /// No description provided for @stampNorthAmerica.
  ///
  /// In en, this message translates to:
  /// **'North America'**
  String get stampNorthAmerica;

  /// No description provided for @stampNorthAmericaHow.
  ///
  /// In en, this message translates to:
  /// **'Study in a North American city.'**
  String get stampNorthAmericaHow;

  /// No description provided for @stampSouthAmerica.
  ///
  /// In en, this message translates to:
  /// **'South America'**
  String get stampSouthAmerica;

  /// No description provided for @stampSouthAmericaHow.
  ///
  /// In en, this message translates to:
  /// **'Study in a South American city.'**
  String get stampSouthAmericaHow;

  /// No description provided for @stampOceania.
  ///
  /// In en, this message translates to:
  /// **'Oceania'**
  String get stampOceania;

  /// No description provided for @stampOceaniaHow.
  ///
  /// In en, this message translates to:
  /// **'Study in a city in Oceania.'**
  String get stampOceaniaHow;

  /// No description provided for @stampEquator.
  ///
  /// In en, this message translates to:
  /// **'Equator Crossing'**
  String get stampEquator;

  /// No description provided for @stampEquatorHow.
  ///
  /// In en, this message translates to:
  /// **'Fly from one hemisphere to the other.'**
  String get stampEquatorHow;

  /// No description provided for @stampLongHaul.
  ///
  /// In en, this message translates to:
  /// **'Long Haul'**
  String get stampLongHaul;

  /// No description provided for @stampLongHaulHow.
  ///
  /// In en, this message translates to:
  /// **'Make a single flight of 8,000 km or more.'**
  String get stampLongHaulHow;

  /// No description provided for @stampNightLanding.
  ///
  /// In en, this message translates to:
  /// **'Night Landing'**
  String get stampNightLanding;

  /// No description provided for @stampNightLandingHow.
  ///
  /// In en, this message translates to:
  /// **'Land in a city when it is night there.'**
  String get stampNightLandingHow;

  /// No description provided for @stampHomecoming.
  ///
  /// In en, this message translates to:
  /// **'Homecoming'**
  String get stampHomecoming;

  /// No description provided for @stampHomecomingHow.
  ///
  /// In en, this message translates to:
  /// **'Fly back to Istanbul after a trip.'**
  String get stampHomecomingHow;

  /// No description provided for @stampExplorer.
  ///
  /// In en, this message translates to:
  /// **'Explorer'**
  String get stampExplorer;

  /// No description provided for @stampExplorerHow.
  ///
  /// In en, this message translates to:
  /// **'Fly 10,000 km in total.'**
  String get stampExplorerHow;

  /// No description provided for @stampAroundTheWorld.
  ///
  /// In en, this message translates to:
  /// **'Around the World'**
  String get stampAroundTheWorld;

  /// No description provided for @stampAroundTheWorldHow.
  ///
  /// In en, this message translates to:
  /// **'Fly 40,075 km in total, once around the equator.'**
  String get stampAroundTheWorldHow;

  /// No description provided for @stampFrequentFlyer.
  ///
  /// In en, this message translates to:
  /// **'Frequent Flyer'**
  String get stampFrequentFlyer;

  /// No description provided for @stampFrequentFlyerHow.
  ///
  /// In en, this message translates to:
  /// **'Take 10 flights.'**
  String get stampFrequentFlyerHow;

  /// No description provided for @stampGoldFlyer.
  ///
  /// In en, this message translates to:
  /// **'Gold Flyer'**
  String get stampGoldFlyer;

  /// No description provided for @stampGoldFlyerHow.
  ///
  /// In en, this message translates to:
  /// **'Take 25 flights.'**
  String get stampGoldFlyerHow;

  /// No description provided for @stampWorldTour.
  ///
  /// In en, this message translates to:
  /// **'World Tour Complete'**
  String get stampWorldTour;

  /// No description provided for @stampWorldTourHow.
  ///
  /// In en, this message translates to:
  /// **'Visit every city on the tour.'**
  String get stampWorldTourHow;

  /// No description provided for @tabTogether.
  ///
  /// In en, this message translates to:
  /// **'Together'**
  String get tabTogether;

  /// No description provided for @togetherTitle.
  ///
  /// In en, this message translates to:
  /// **'Study together'**
  String get togetherTitle;

  /// No description provided for @togetherSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Focus at the same time as your friends. Rooms open only with an invite code.'**
  String get togetherSubtitle;

  /// No description provided for @cafeCardTitle.
  ///
  /// In en, this message translates to:
  /// **'Study at the café'**
  String get cafeCardTitle;

  /// No description provided for @cafeCardBody.
  ///
  /// In en, this message translates to:
  /// **'You set the focus, break and rounds'**
  String get cafeCardBody;

  /// No description provided for @roomRounds.
  ///
  /// In en, this message translates to:
  /// **'Rounds'**
  String get roomRounds;

  /// No description provided for @flightCardTitle.
  ///
  /// In en, this message translates to:
  /// **'Fly together'**
  String get flightCardTitle;

  /// No description provided for @flightCardBody.
  ///
  /// In en, this message translates to:
  /// **'Pick a route and fly together'**
  String get flightCardBody;

  /// No description provided for @joinWithCode.
  ///
  /// In en, this message translates to:
  /// **'Join with an invite code'**
  String get joinWithCode;

  /// No description provided for @codeHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. K7P2QM'**
  String get codeHint;

  /// No description provided for @join.
  ///
  /// In en, this message translates to:
  /// **'Join'**
  String get join;

  /// No description provided for @codeNotFound.
  ///
  /// In en, this message translates to:
  /// **'No open room with that code, or it is full.'**
  String get codeNotFound;

  /// No description provided for @demoNote.
  ///
  /// In en, this message translates to:
  /// **'Preview: the others are sample friends for now. Real rooms arrive with accounts.'**
  String get demoNote;

  /// No description provided for @myTable.
  ///
  /// In en, this message translates to:
  /// **'My table'**
  String get myTable;

  /// No description provided for @inviteCode.
  ///
  /// In en, this message translates to:
  /// **'Invite code'**
  String get inviteCode;

  /// No description provided for @codeCopied.
  ///
  /// In en, this message translates to:
  /// **'Code copied'**
  String get codeCopied;

  /// No description provided for @startTogether.
  ///
  /// In en, this message translates to:
  /// **'Everyone\'s ready, start'**
  String get startTogether;

  /// No description provided for @waitingHost.
  ///
  /// In en, this message translates to:
  /// **'Waiting for the host to start…'**
  String get waitingHost;

  /// No description provided for @roomFocus.
  ///
  /// In en, this message translates to:
  /// **'Focus'**
  String get roomFocus;

  /// No description provided for @roomBreak.
  ///
  /// In en, this message translates to:
  /// **'Break'**
  String get roomBreak;

  /// No description provided for @roomLayover.
  ///
  /// In en, this message translates to:
  /// **'Layover'**
  String get roomLayover;

  /// No description provided for @roomLeave.
  ///
  /// In en, this message translates to:
  /// **'Leave'**
  String get roomLeave;

  /// No description provided for @roomLeaveTitle.
  ///
  /// In en, this message translates to:
  /// **'Leave the room?'**
  String get roomLeaveTitle;

  /// No description provided for @roomLeaveBody.
  ///
  /// In en, this message translates to:
  /// **'The others keep going; only your newest plant wilts.'**
  String get roomLeaveBody;

  /// No description provided for @flightLeaveTitle.
  ///
  /// In en, this message translates to:
  /// **'Parachute out?'**
  String get flightLeaveTitle;

  /// No description provided for @flightLeaveBody.
  ///
  /// In en, this message translates to:
  /// **'The plane flies on; only your newest plant wilts.'**
  String get flightLeaveBody;

  /// No description provided for @stay.
  ///
  /// In en, this message translates to:
  /// **'Stay'**
  String get stay;

  /// No description provided for @roomDoneTitle.
  ///
  /// In en, this message translates to:
  /// **'You did it together!'**
  String get roomDoneTitle;

  /// No description provided for @roomDoneBody.
  ///
  /// In en, this message translates to:
  /// **'{minutes} min of focus, {coins} coins earned.'**
  String roomDoneBody(Object minutes, Object coins);

  /// No description provided for @landedIn.
  ///
  /// In en, this message translates to:
  /// **'Landed in {city}! 🛬'**
  String landedIn(Object city);

  /// No description provided for @seatsLeft.
  ///
  /// In en, this message translates to:
  /// **'{count} seats left'**
  String seatsLeft(Object count);

  /// No description provided for @planFrom.
  ///
  /// In en, this message translates to:
  /// **'From'**
  String get planFrom;

  /// No description provided for @planTo.
  ///
  /// In en, this message translates to:
  /// **'To'**
  String get planTo;

  /// No description provided for @planSummary.
  ///
  /// In en, this message translates to:
  /// **'{km} km · {minutes} min focus'**
  String planSummary(Object km, Object minutes);

  /// No description provided for @planLegs.
  ///
  /// In en, this message translates to:
  /// **'{count} legs, 10-min layovers between'**
  String planLegs(Object count);

  /// No description provided for @createFlight.
  ///
  /// In en, this message translates to:
  /// **'Create the flight'**
  String get createFlight;

  /// No description provided for @openTable.
  ///
  /// In en, this message translates to:
  /// **'Open a table'**
  String get openTable;

  /// No description provided for @memberLeft.
  ///
  /// In en, this message translates to:
  /// **'left'**
  String get memberLeft;

  /// No description provided for @you.
  ///
  /// In en, this message translates to:
  /// **'You'**
  String get you;

  /// No description provided for @passportGroupStamps.
  ///
  /// In en, this message translates to:
  /// **'Group flight stamps'**
  String get passportGroupStamps;

  /// No description provided for @passportGroupHint.
  ///
  /// In en, this message translates to:
  /// **'Every city you land in with friends stamps your passport.'**
  String get passportGroupHint;

  /// No description provided for @newCityStamp.
  ///
  /// In en, this message translates to:
  /// **'{city} was stamped in your passport!'**
  String newCityStamp(Object city);

  /// No description provided for @statsCalendar.
  ///
  /// In en, this message translates to:
  /// **'Last 12 weeks'**
  String get statsCalendar;

  /// No description provided for @statsHours.
  ///
  /// In en, this message translates to:
  /// **'What time of day?'**
  String get statsHours;

  /// No description provided for @statsBestDay.
  ///
  /// In en, this message translates to:
  /// **'Best day'**
  String get statsBestDay;

  /// No description provided for @statsAverage.
  ///
  /// In en, this message translates to:
  /// **'Daily average'**
  String get statsAverage;

  /// No description provided for @statsLess.
  ///
  /// In en, this message translates to:
  /// **'Less'**
  String get statsLess;

  /// No description provided for @statsMore.
  ///
  /// In en, this message translates to:
  /// **'More'**
  String get statsMore;

  /// No description provided for @statsEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'No stats yet'**
  String get statsEmptyTitle;

  /// No description provided for @statsEmptyBody.
  ///
  /// In en, this message translates to:
  /// **'Finish your first focus session and your streak, charts and calendar will show up here.'**
  String get statsEmptyBody;

  /// No description provided for @statsStreakHint.
  ///
  /// In en, this message translates to:
  /// **'Longest streak: {count} days'**
  String statsStreakHint(int count);

  /// No description provided for @statsKeepGoing.
  ///
  /// In en, this message translates to:
  /// **'One session today keeps your streak alive!'**
  String get statsKeepGoing;

  /// No description provided for @statsStreakToday.
  ///
  /// In en, this message translates to:
  /// **'You studied today, the streak goes on'**
  String get statsStreakToday;

  /// No description provided for @statsDayValue.
  ///
  /// In en, this message translates to:
  /// **'{day}: {minutes} min'**
  String statsDayValue(String day, int minutes);

  /// No description provided for @statsHourValue.
  ///
  /// In en, this message translates to:
  /// **'{hour}:00 · {minutes} min'**
  String statsHourValue(int hour, int minutes);

  /// No description provided for @introSkip.
  ///
  /// In en, this message translates to:
  /// **'Skip'**
  String get introSkip;

  /// No description provided for @introNext.
  ///
  /// In en, this message translates to:
  /// **'Next'**
  String get introNext;

  /// No description provided for @introStart.
  ///
  /// In en, this message translates to:
  /// **'Let\'s begin'**
  String get introStart;

  /// No description provided for @intro1Title.
  ///
  /// In en, this message translates to:
  /// **'Focus, and your world grows'**
  String get intro1Title;

  /// No description provided for @intro1Body.
  ///
  /// In en, this message translates to:
  /// **'Every focus session adds something to your world: a tree, an animal, a building, a city.'**
  String get intro1Body;

  /// No description provided for @intro2Title.
  ///
  /// In en, this message translates to:
  /// **'A gentle nudge'**
  String get intro2Title;

  /// No description provided for @intro2Body.
  ///
  /// In en, this message translates to:
  /// **'Give up halfway and only your newest plant wilts. Finish your next session and it comes back to life.'**
  String get intro2Body;

  /// No description provided for @intro3Title.
  ///
  /// In en, this message translates to:
  /// **'Study together'**
  String get intro3Title;

  /// No description provided for @intro3Body.
  ///
  /// In en, this message translates to:
  /// **'Focus with friends at one café table or on one flight, on one shared timer.'**
  String get intro3Body;

  /// No description provided for @roomNameTitle.
  ///
  /// In en, this message translates to:
  /// **'Name your room'**
  String get roomNameTitle;

  /// No description provided for @roomNameHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. Reading room'**
  String get roomNameHint;

  /// No description provided for @roomPresetReading.
  ///
  /// In en, this message translates to:
  /// **'Reading room'**
  String get roomPresetReading;

  /// No description provided for @roomPresetExam.
  ///
  /// In en, this message translates to:
  /// **'Exam prep'**
  String get roomPresetExam;

  /// No description provided for @roomPresetCode.
  ///
  /// In en, this message translates to:
  /// **'Coding'**
  String get roomPresetCode;

  /// No description provided for @roomPresetLanguage.
  ///
  /// In en, this message translates to:
  /// **'Language practice'**
  String get roomPresetLanguage;

  /// No description provided for @roomPresetQuiet.
  ///
  /// In en, this message translates to:
  /// **'Quiet study'**
  String get roomPresetQuiet;

  /// No description provided for @roomCreate.
  ///
  /// In en, this message translates to:
  /// **'Open room'**
  String get roomCreate;

  /// No description provided for @friendsTitle.
  ///
  /// In en, this message translates to:
  /// **'Friends'**
  String get friendsTitle;

  /// No description provided for @friendsEmpty.
  ///
  /// In en, this message translates to:
  /// **'No friends yet. Add someone with their friend code.'**
  String get friendsEmpty;

  /// No description provided for @addFriend.
  ///
  /// In en, this message translates to:
  /// **'Add friend'**
  String get addFriend;

  /// No description provided for @myFriendCode.
  ///
  /// In en, this message translates to:
  /// **'Your friend code'**
  String get myFriendCode;

  /// No description provided for @myFriendCodeBody.
  ///
  /// In en, this message translates to:
  /// **'Send this code to a friend so they can add you.'**
  String get myFriendCodeBody;

  /// No description provided for @friendCodeHint.
  ///
  /// In en, this message translates to:
  /// **'Your friend\'s code'**
  String get friendCodeHint;

  /// No description provided for @friendAdded.
  ///
  /// In en, this message translates to:
  /// **'{name} is now your friend 🎉'**
  String friendAdded(String name);

  /// No description provided for @friendNotFound.
  ///
  /// In en, this message translates to:
  /// **'That code is invalid, or this person is already on your list.'**
  String get friendNotFound;

  /// No description provided for @friendOnline.
  ///
  /// In en, this message translates to:
  /// **'Online'**
  String get friendOnline;

  /// No description provided for @friendOffline.
  ///
  /// In en, this message translates to:
  /// **'Offline'**
  String get friendOffline;

  /// No description provided for @friendInRoom.
  ///
  /// In en, this message translates to:
  /// **'Studying · {room}'**
  String friendInRoom(String room);

  /// No description provided for @removeFriend.
  ///
  /// In en, this message translates to:
  /// **'Remove friend'**
  String get removeFriend;

  /// No description provided for @poke.
  ///
  /// In en, this message translates to:
  /// **'Poke'**
  String get poke;

  /// No description provided for @sendCoffee.
  ///
  /// In en, this message translates to:
  /// **'Send a coffee'**
  String get sendCoffee;

  /// No description provided for @pokeSent.
  ///
  /// In en, this message translates to:
  /// **'You poked {name} 👉'**
  String pokeSent(String name);

  /// No description provided for @pokeWait.
  ///
  /// In en, this message translates to:
  /// **'Give it a moment, you just poked {name}.'**
  String pokeWait(String name);

  /// No description provided for @coffeeSent.
  ///
  /// In en, this message translates to:
  /// **'Coffee sent to {name} ☕'**
  String coffeeSent(String name);

  /// No description provided for @eventPoke.
  ///
  /// In en, this message translates to:
  /// **'{name} poked you 👉'**
  String eventPoke(String name);

  /// No description provided for @eventCoffee.
  ///
  /// In en, this message translates to:
  /// **'{name} sent you a coffee ☕'**
  String eventCoffee(String name);

  /// No description provided for @eventJoinedRoom.
  ///
  /// In en, this message translates to:
  /// **'{name} entered “{room}”'**
  String eventJoinedRoom(String name, String room);

  /// No description provided for @eventFriendAdded.
  ///
  /// In en, this message translates to:
  /// **'You and {name} are now friends'**
  String eventFriendAdded(String name);

  /// No description provided for @eventMyPoke.
  ///
  /// In en, this message translates to:
  /// **'You poked {name}'**
  String eventMyPoke(String name);

  /// No description provided for @eventMyCoffee.
  ///
  /// In en, this message translates to:
  /// **'You sent {name} a coffee'**
  String eventMyCoffee(String name);

  /// No description provided for @activityTitle.
  ///
  /// In en, this message translates to:
  /// **'Activity'**
  String get activityTitle;

  /// No description provided for @activityEmpty.
  ///
  /// In en, this message translates to:
  /// **'Nothing yet. Why not poke a friend?'**
  String get activityEmpty;

  /// No description provided for @pokeBack.
  ///
  /// In en, this message translates to:
  /// **'Poke back'**
  String get pokeBack;

  /// No description provided for @justNow.
  ///
  /// In en, this message translates to:
  /// **'just now'**
  String get justNow;

  /// No description provided for @minutesAgo.
  ///
  /// In en, this message translates to:
  /// **'{minutes} min ago'**
  String minutesAgo(int minutes);

  /// No description provided for @hoursAgo.
  ///
  /// In en, this message translates to:
  /// **'{hours} h ago'**
  String hoursAgo(int hours);

  /// No description provided for @roomSoundOn.
  ///
  /// In en, this message translates to:
  /// **'Turn ambience on'**
  String get roomSoundOn;

  /// No description provided for @roomSoundOff.
  ///
  /// In en, this message translates to:
  /// **'Turn ambience off'**
  String get roomSoundOff;

  /// No description provided for @seatsSummary.
  ///
  /// In en, this message translates to:
  /// **'{count} studying'**
  String seatsSummary(int count);

  /// No description provided for @colorTheme.
  ///
  /// In en, this message translates to:
  /// **'Colour theme'**
  String get colorTheme;

  /// No description provided for @paletteSage.
  ///
  /// In en, this message translates to:
  /// **'Sage'**
  String get paletteSage;

  /// No description provided for @paletteLavender.
  ///
  /// In en, this message translates to:
  /// **'Lavender'**
  String get paletteLavender;

  /// No description provided for @paletteOcean.
  ///
  /// In en, this message translates to:
  /// **'Ocean'**
  String get paletteOcean;

  /// No description provided for @paletteRose.
  ///
  /// In en, this message translates to:
  /// **'Rose'**
  String get paletteRose;

  /// No description provided for @paletteAmber.
  ///
  /// In en, this message translates to:
  /// **'Amber'**
  String get paletteAmber;

  /// No description provided for @myCharacter.
  ///
  /// In en, this message translates to:
  /// **'My character'**
  String get myCharacter;

  /// No description provided for @editCharacter.
  ///
  /// In en, this message translates to:
  /// **'Edit your character'**
  String get editCharacter;

  /// No description provided for @editCharacterBody.
  ///
  /// In en, this message translates to:
  /// **'Pick your hair, clothes and accessories; this is how you look in the café and on the plane.'**
  String get editCharacterBody;

  /// No description provided for @characterRandom.
  ///
  /// In en, this message translates to:
  /// **'Surprise me'**
  String get characterRandom;

  /// No description provided for @tabSkin.
  ///
  /// In en, this message translates to:
  /// **'Skin'**
  String get tabSkin;

  /// No description provided for @tabHair.
  ///
  /// In en, this message translates to:
  /// **'Hair'**
  String get tabHair;

  /// No description provided for @tabClothes.
  ///
  /// In en, this message translates to:
  /// **'Clothes'**
  String get tabClothes;

  /// No description provided for @tabAccessories.
  ///
  /// In en, this message translates to:
  /// **'Accessories'**
  String get tabAccessories;

  /// No description provided for @skinTone.
  ///
  /// In en, this message translates to:
  /// **'Skin tone'**
  String get skinTone;

  /// No description provided for @hairStyle.
  ///
  /// In en, this message translates to:
  /// **'Hairstyle'**
  String get hairStyle;

  /// No description provided for @hairColor.
  ///
  /// In en, this message translates to:
  /// **'Hair colour'**
  String get hairColor;

  /// No description provided for @topColor.
  ///
  /// In en, this message translates to:
  /// **'Top'**
  String get topColor;

  /// No description provided for @legsColor.
  ///
  /// In en, this message translates to:
  /// **'Trousers'**
  String get legsColor;

  /// No description provided for @headItem.
  ///
  /// In en, this message translates to:
  /// **'On your head'**
  String get headItem;

  /// No description provided for @faceItem.
  ///
  /// In en, this message translates to:
  /// **'On your face'**
  String get faceItem;

  /// No description provided for @accessoryColor.
  ///
  /// In en, this message translates to:
  /// **'Accessory colour'**
  String get accessoryColor;

  /// No description provided for @optionNone.
  ///
  /// In en, this message translates to:
  /// **'None'**
  String get optionNone;

  /// No description provided for @hairShort.
  ///
  /// In en, this message translates to:
  /// **'Short'**
  String get hairShort;

  /// No description provided for @hairLong.
  ///
  /// In en, this message translates to:
  /// **'Long'**
  String get hairLong;

  /// No description provided for @hairBun.
  ///
  /// In en, this message translates to:
  /// **'Bun'**
  String get hairBun;

  /// No description provided for @hairCurly.
  ///
  /// In en, this message translates to:
  /// **'Curly'**
  String get hairCurly;

  /// No description provided for @hairBob.
  ///
  /// In en, this message translates to:
  /// **'Bob'**
  String get hairBob;

  /// No description provided for @hairPonytail.
  ///
  /// In en, this message translates to:
  /// **'Ponytail'**
  String get hairPonytail;

  /// No description provided for @hairNone.
  ///
  /// In en, this message translates to:
  /// **'Bald'**
  String get hairNone;

  /// No description provided for @itemCap.
  ///
  /// In en, this message translates to:
  /// **'Cap'**
  String get itemCap;

  /// No description provided for @itemBeanie.
  ///
  /// In en, this message translates to:
  /// **'Beanie'**
  String get itemBeanie;

  /// No description provided for @itemHeadphones.
  ///
  /// In en, this message translates to:
  /// **'Headphones'**
  String get itemHeadphones;

  /// No description provided for @itemBow.
  ///
  /// In en, this message translates to:
  /// **'Bow'**
  String get itemBow;

  /// No description provided for @itemGlasses.
  ///
  /// In en, this message translates to:
  /// **'Glasses'**
  String get itemGlasses;

  /// No description provided for @itemSunglasses.
  ///
  /// In en, this message translates to:
  /// **'Sunglasses'**
  String get itemSunglasses;

  /// No description provided for @itemBeard.
  ///
  /// In en, this message translates to:
  /// **'Beard'**
  String get itemBeard;

  /// No description provided for @focusSoundTitle.
  ///
  /// In en, this message translates to:
  /// **'Focus sound'**
  String get focusSoundTitle;

  /// No description provided for @focusSoundWorld.
  ///
  /// In en, this message translates to:
  /// **'World\'s own sound'**
  String get focusSoundWorld;

  /// No description provided for @soundOff.
  ///
  /// In en, this message translates to:
  /// **'Off'**
  String get soundOff;

  /// No description provided for @soundNature.
  ///
  /// In en, this message translates to:
  /// **'Nature and noise'**
  String get soundNature;

  /// No description provided for @soundMusic.
  ///
  /// In en, this message translates to:
  /// **'Music'**
  String get soundMusic;

  /// No description provided for @soundRain.
  ///
  /// In en, this message translates to:
  /// **'Rain'**
  String get soundRain;

  /// No description provided for @soundForest.
  ///
  /// In en, this message translates to:
  /// **'Forest'**
  String get soundForest;

  /// No description provided for @soundOcean.
  ///
  /// In en, this message translates to:
  /// **'Ocean waves'**
  String get soundOcean;

  /// No description provided for @soundFire.
  ///
  /// In en, this message translates to:
  /// **'Fireplace'**
  String get soundFire;

  /// No description provided for @soundSpace.
  ///
  /// In en, this message translates to:
  /// **'Space'**
  String get soundSpace;

  /// No description provided for @soundBrown.
  ///
  /// In en, this message translates to:
  /// **'Brown noise'**
  String get soundBrown;

  /// No description provided for @soundCafe.
  ///
  /// In en, this message translates to:
  /// **'Café'**
  String get soundCafe;

  /// No description provided for @soundCabin.
  ///
  /// In en, this message translates to:
  /// **'Plane cabin'**
  String get soundCabin;

  /// No description provided for @soundPiano.
  ///
  /// In en, this message translates to:
  /// **'Calm piano'**
  String get soundPiano;

  /// No description provided for @soundPad.
  ///
  /// In en, this message translates to:
  /// **'Ambient'**
  String get soundPad;

  /// No description provided for @showWorld.
  ///
  /// In en, this message translates to:
  /// **'Show my world'**
  String get showWorld;

  /// No description provided for @backToFocus.
  ///
  /// In en, this message translates to:
  /// **'Back to focus'**
  String get backToFocus;

  /// No description provided for @settingsFocusMode.
  ///
  /// In en, this message translates to:
  /// **'Focus mode'**
  String get settingsFocusMode;

  /// No description provided for @focusFullscreen.
  ///
  /// In en, this message translates to:
  /// **'Full-screen focus'**
  String get focusFullscreen;

  /// No description provided for @focusFullscreenBody.
  ///
  /// In en, this message translates to:
  /// **'Sessions open full screen with the timer and what you are growing'**
  String get focusFullscreenBody;

  /// No description provided for @strictMode.
  ///
  /// In en, this message translates to:
  /// **'Strict mode'**
  String get strictMode;

  /// No description provided for @strictModeBody.
  ///
  /// In en, this message translates to:
  /// **'Leaving the app during focus ends the session'**
  String get strictModeBody;

  /// No description provided for @strictGrace.
  ///
  /// In en, this message translates to:
  /// **'Time allowed outside the app'**
  String get strictGrace;

  /// No description provided for @strictGraceValue.
  ///
  /// In en, this message translates to:
  /// **'{seconds} s'**
  String strictGraceValue(int seconds);

  /// No description provided for @strictFailedTitle.
  ///
  /// In en, this message translates to:
  /// **'Session ended'**
  String get strictFailedTitle;

  /// No description provided for @strictFailedBody.
  ///
  /// In en, this message translates to:
  /// **'You left the app in strict mode, so this session didn\'t count. Your newest piece got a little worn.'**
  String get strictFailedBody;

  /// No description provided for @strictNotifTitle.
  ///
  /// In en, this message translates to:
  /// **'Come back to Focus: Study Mate!'**
  String get strictNotifTitle;

  /// No description provided for @strictNotifBody.
  ///
  /// In en, this message translates to:
  /// **'Strict mode is on: come back within {seconds} seconds or the session ends.'**
  String strictNotifBody(int seconds);

  /// No description provided for @strictLocked.
  ///
  /// In en, this message translates to:
  /// **'Leaving the app is turned off until the session ends.'**
  String get strictLocked;

  /// No description provided for @inviteFriend.
  ///
  /// In en, this message translates to:
  /// **'Invite a friend'**
  String get inviteFriend;

  /// No description provided for @inviteMessage.
  ///
  /// In en, this message translates to:
  /// **'Let\'s focus together on Focus: Study Mate! Add me with my friend code: {code}'**
  String inviteMessage(String code);

  /// No description provided for @messageFriend.
  ///
  /// In en, this message translates to:
  /// **'Message'**
  String get messageFriend;

  /// No description provided for @chatHint.
  ///
  /// In en, this message translates to:
  /// **'Write a message…'**
  String get chatHint;

  /// No description provided for @chatSend.
  ///
  /// In en, this message translates to:
  /// **'Send'**
  String get chatSend;

  /// No description provided for @chatEmpty.
  ///
  /// In en, this message translates to:
  /// **'Say hi to {name} 👋'**
  String chatEmpty(String name);

  /// No description provided for @eventMessage.
  ///
  /// In en, this message translates to:
  /// **'{name} sent you a message 💬'**
  String eventMessage(String name);

  /// No description provided for @quick1.
  ///
  /// In en, this message translates to:
  /// **'Let\'s study! 📚'**
  String get quick1;

  /// No description provided for @quick2.
  ///
  /// In en, this message translates to:
  /// **'What are you working on?'**
  String get quick2;

  /// No description provided for @quick3.
  ///
  /// In en, this message translates to:
  /// **'Break time? ☕'**
  String get quick3;

  /// No description provided for @quick4.
  ///
  /// In en, this message translates to:
  /// **'You\'ve got this! 💪'**
  String get quick4;

  /// No description provided for @reply1.
  ///
  /// In en, this message translates to:
  /// **'Sure, I\'m in! 📚'**
  String get reply1;

  /// No description provided for @reply2.
  ///
  /// In en, this message translates to:
  /// **'Maths right now, nearly done.'**
  String get reply2;

  /// No description provided for @reply3.
  ///
  /// In en, this message translates to:
  /// **'Thanks, you too! 💪'**
  String get reply3;

  /// No description provided for @reply4.
  ///
  /// In en, this message translates to:
  /// **'After this session, coffee? ☕'**
  String get reply4;

  /// No description provided for @parachuteBye.
  ///
  /// In en, this message translates to:
  /// **'See you on the ground! 🪂'**
  String get parachuteBye;

  /// No description provided for @parachuteCost.
  ///
  /// In en, this message translates to:
  /// **'Focus left halfway: your newest piece got a little worn 🥀'**
  String get parachuteCost;

  /// No description provided for @visitWorld.
  ///
  /// In en, this message translates to:
  /// **'Visit their world'**
  String get visitWorld;

  /// No description provided for @leaveHeart.
  ///
  /// In en, this message translates to:
  /// **'Leave a heart'**
  String get leaveHeart;

  /// No description provided for @heartSent.
  ///
  /// In en, this message translates to:
  /// **'Heart sent! ❤️'**
  String get heartSent;

  /// No description provided for @leaderboard.
  ///
  /// In en, this message translates to:
  /// **'Leaderboard'**
  String get leaderboard;

  /// No description provided for @rankWeek.
  ///
  /// In en, this message translates to:
  /// **'This week'**
  String get rankWeek;

  /// No description provided for @rankMonth.
  ///
  /// In en, this message translates to:
  /// **'This month'**
  String get rankMonth;

  /// No description provided for @rankAll.
  ///
  /// In en, this message translates to:
  /// **'All time'**
  String get rankAll;

  /// No description provided for @playerLevel.
  ///
  /// In en, this message translates to:
  /// **'Level {level}'**
  String playerLevel(int level);

  /// No description provided for @levelToNext.
  ///
  /// In en, this message translates to:
  /// **'{minutes} min to the next level'**
  String levelToNext(int minutes);

  /// No description provided for @rankYou.
  ///
  /// In en, this message translates to:
  /// **'You'**
  String get rankYou;

  /// No description provided for @rankPlace.
  ///
  /// In en, this message translates to:
  /// **'You are #{place}'**
  String rankPlace(int place);

  /// No description provided for @rankBehind.
  ///
  /// In en, this message translates to:
  /// **'{minutes} min to pass {name}'**
  String rankBehind(int minutes, String name);

  /// No description provided for @rankLeading.
  ///
  /// In en, this message translates to:
  /// **'You\'re in the lead! Keep it up 🏆'**
  String get rankLeading;

  /// No description provided for @weeklyChampion.
  ///
  /// In en, this message translates to:
  /// **'You were last week\'s champion! 🏆'**
  String get weeklyChampion;

  /// No description provided for @weeklyPodium.
  ///
  /// In en, this message translates to:
  /// **'You came #{place} last week! 🎉'**
  String weeklyPodium(int place);

  /// No description provided for @weeklyRecap.
  ///
  /// In en, this message translates to:
  /// **'A new week has begun'**
  String get weeklyRecap;

  /// No description provided for @weeklyMinutes.
  ///
  /// In en, this message translates to:
  /// **'Last week you focused for {minutes} min.'**
  String weeklyMinutes(int minutes);

  /// No description provided for @weeklyPrize.
  ///
  /// In en, this message translates to:
  /// **'+{coins} 🪙 prize'**
  String weeklyPrize(int coins);

  /// No description provided for @weeklyGo.
  ///
  /// In en, this message translates to:
  /// **'Show them again this week 💪'**
  String get weeklyGo;

  /// No description provided for @weeklyNice.
  ///
  /// In en, this message translates to:
  /// **'Great!'**
  String get weeklyNice;

  /// No description provided for @overtaken.
  ///
  /// In en, this message translates to:
  /// **'{name} just passed you on the leaderboard! Start a focus to win it back 🔥'**
  String overtaken(String name);

  /// No description provided for @heldNotices.
  ///
  /// In en, this message translates to:
  /// **'{count} notifications arrived while you focused'**
  String heldNotices(int count);

  /// No description provided for @seeAll.
  ///
  /// In en, this message translates to:
  /// **'See'**
  String get seeAll;

  /// No description provided for @greetingLondon.
  ///
  /// In en, this message translates to:
  /// **'Hello'**
  String get greetingLondon;

  /// No description provided for @factLondon.
  ///
  /// In en, this message translates to:
  /// **'Big Ben is actually the name of the great bell inside the clock tower.'**
  String get factLondon;

  /// No description provided for @greetingMoscow.
  ///
  /// In en, this message translates to:
  /// **'Privet'**
  String get greetingMoscow;

  /// No description provided for @factMoscow.
  ///
  /// In en, this message translates to:
  /// **'St Basil\'s Cathedral has nine chapels, each topped by its own dome.'**
  String get factMoscow;

  /// No description provided for @greetingDubai.
  ///
  /// In en, this message translates to:
  /// **'Marhaba'**
  String get greetingDubai;

  /// No description provided for @factDubai.
  ///
  /// In en, this message translates to:
  /// **'The Burj Khalifa is the tallest building in the world, at 828 metres.'**
  String get factDubai;

  /// No description provided for @greetingAgra.
  ///
  /// In en, this message translates to:
  /// **'Namaste'**
  String get greetingAgra;

  /// No description provided for @factAgra.
  ///
  /// In en, this message translates to:
  /// **'The Taj Mahal\'s white marble seems to change colour from dawn to dusk.'**
  String get factAgra;

  /// No description provided for @greetingBeijing.
  ///
  /// In en, this message translates to:
  /// **'Nǐ hǎo'**
  String get greetingBeijing;

  /// No description provided for @factBeijing.
  ///
  /// In en, this message translates to:
  /// **'The Temple of Heaven was built without a single nail.'**
  String get factBeijing;

  /// No description provided for @greetingCapeTown.
  ///
  /// In en, this message translates to:
  /// **'Howzit'**
  String get greetingCapeTown;

  /// No description provided for @factCapeTown.
  ///
  /// In en, this message translates to:
  /// **'Table Mountain is one of the oldest mountains on Earth.'**
  String get factCapeTown;

  /// No description provided for @greetingAntarctica.
  ///
  /// In en, this message translates to:
  /// **'Brrr!'**
  String get greetingAntarctica;

  /// No description provided for @factAntarctica.
  ///
  /// In en, this message translates to:
  /// **'Antarctica holds about 70% of all the fresh water on Earth.'**
  String get factAntarctica;

  /// No description provided for @greetingMachuPicchu.
  ///
  /// In en, this message translates to:
  /// **'Hola'**
  String get greetingMachuPicchu;

  /// No description provided for @factMachuPicchu.
  ///
  /// In en, this message translates to:
  /// **'Machu Picchu was built by the Incas without using mortar.'**
  String get factMachuPicchu;

  /// No description provided for @greetingMexico.
  ///
  /// In en, this message translates to:
  /// **'¡Hola!'**
  String get greetingMexico;

  /// No description provided for @factMexico.
  ///
  /// In en, this message translates to:
  /// **'At the equinox, a shadow serpent slides down Chichén Itzá\'s stairs.'**
  String get factMexico;

  /// No description provided for @greetingSanFrancisco.
  ///
  /// In en, this message translates to:
  /// **'Hey there'**
  String get greetingSanFrancisco;

  /// No description provided for @factSanFrancisco.
  ///
  /// In en, this message translates to:
  /// **'The Golden Gate Bridge is painted a colour called International Orange.'**
  String get factSanFrancisco;

  /// No description provided for @stampAntarctica.
  ///
  /// In en, this message translates to:
  /// **'Antarctica'**
  String get stampAntarctica;

  /// No description provided for @stampAntarcticaHow.
  ///
  /// In en, this message translates to:
  /// **'Study in Antarctica.'**
  String get stampAntarcticaHow;

  /// No description provided for @friendFocusing.
  ///
  /// In en, this message translates to:
  /// **'Focusing · {minutes} min today'**
  String friendFocusing(int minutes);

  /// No description provided for @friendOnlineToday.
  ///
  /// In en, this message translates to:
  /// **'Online · {minutes} min today'**
  String friendOnlineToday(int minutes);

  /// No description provided for @socialSignInTitle.
  ///
  /// In en, this message translates to:
  /// **'Study with your friends'**
  String get socialSignInTitle;

  /// No description provided for @socialSignInBody.
  ///
  /// In en, this message translates to:
  /// **'Sign in to add friends and see who is focusing.'**
  String get socialSignInBody;

  /// No description provided for @signInWithApple.
  ///
  /// In en, this message translates to:
  /// **'Sign in with Apple'**
  String get signInWithApple;

  /// No description provided for @signInFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not sign in. Please try again.'**
  String get signInFailed;

  /// No description provided for @nicknameTitle.
  ///
  /// In en, this message translates to:
  /// **'How should friends see you?'**
  String get nicknameTitle;

  /// No description provided for @nicknameHint.
  ///
  /// In en, this message translates to:
  /// **'Nickname'**
  String get nicknameHint;

  /// No description provided for @nicknameSave.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get nicknameSave;

  /// No description provided for @accountMenu.
  ///
  /// In en, this message translates to:
  /// **'Account'**
  String get accountMenu;

  /// No description provided for @signOut.
  ///
  /// In en, this message translates to:
  /// **'Sign out'**
  String get signOut;

  /// No description provided for @deleteAccount.
  ///
  /// In en, this message translates to:
  /// **'Delete account'**
  String get deleteAccount;

  /// No description provided for @deleteAccountBody.
  ///
  /// In en, this message translates to:
  /// **'Your account, friend list and everything you sent will be deleted for good. Your garden and stats stay on this phone.'**
  String get deleteAccountBody;

  /// No description provided for @deleteAccountDone.
  ///
  /// In en, this message translates to:
  /// **'Your account was deleted.'**
  String get deleteAccountDone;

  /// No description provided for @actionFailed.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong. Please try again.'**
  String get actionFailed;

  /// No description provided for @blockFriend.
  ///
  /// In en, this message translates to:
  /// **'Block'**
  String get blockFriend;

  /// No description provided for @blockFriendBody.
  ///
  /// In en, this message translates to:
  /// **'They will be removed and can no longer add you or send you anything.'**
  String get blockFriendBody;

  /// No description provided for @reportFriend.
  ///
  /// In en, this message translates to:
  /// **'Report'**
  String get reportFriend;

  /// No description provided for @reportSent.
  ///
  /// In en, this message translates to:
  /// **'Thanks, we will look into it.'**
  String get reportSent;

  /// No description provided for @renovate.
  ///
  /// In en, this message translates to:
  /// **'Arrange'**
  String get renovate;

  /// No description provided for @renovatePick.
  ///
  /// In en, this message translates to:
  /// **'Tap something to move it'**
  String get renovatePick;

  /// No description provided for @renovatePlace.
  ///
  /// In en, this message translates to:
  /// **'Now tap where {name} should go'**
  String renovatePlace(String name);

  /// No description provided for @renovateCantGo.
  ///
  /// In en, this message translates to:
  /// **'That can\'t go there'**
  String get renovateCantGo;

  /// No description provided for @renovateUnlockFirst.
  ///
  /// In en, this message translates to:
  /// **'Unlock it first'**
  String get renovateUnlockFirst;

  /// No description provided for @renovateDone.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get renovateDone;

  /// No description provided for @renovateReset.
  ///
  /// In en, this message translates to:
  /// **'Reset'**
  String get renovateReset;

  /// No description provided for @deskLaptop.
  ///
  /// In en, this message translates to:
  /// **'Laptop'**
  String get deskLaptop;

  /// No description provided for @deskNotebook.
  ///
  /// In en, this message translates to:
  /// **'Notebook'**
  String get deskNotebook;

  /// No description provided for @deskTablet.
  ///
  /// In en, this message translates to:
  /// **'Tablet'**
  String get deskTablet;

  /// No description provided for @deskBook.
  ///
  /// In en, this message translates to:
  /// **'Book'**
  String get deskBook;

  /// No description provided for @pickSeat.
  ///
  /// In en, this message translates to:
  /// **'Tap an empty chair to sit there'**
  String get pickSeat;

  /// No description provided for @greetingMecca.
  ///
  /// In en, this message translates to:
  /// **'As-salamu alaykum'**
  String get greetingMecca;

  /// No description provided for @factMecca.
  ///
  /// In en, this message translates to:
  /// **'Every year millions of pilgrims walk around the Kaaba, at the heart of the Grand Mosque.'**
  String get factMecca;

  /// No description provided for @charDone.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get charDone;

  /// No description provided for @charCancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get charCancel;

  /// No description provided for @customColor.
  ///
  /// In en, this message translates to:
  /// **'Any colour'**
  String get customColor;

  /// No description provided for @outfitStyle.
  ///
  /// In en, this message translates to:
  /// **'Outfit'**
  String get outfitStyle;

  /// No description provided for @hairSpiky.
  ///
  /// In en, this message translates to:
  /// **'Spiky'**
  String get hairSpiky;

  /// No description provided for @hairBraids.
  ///
  /// In en, this message translates to:
  /// **'Braids'**
  String get hairBraids;

  /// No description provided for @hairAfro.
  ///
  /// In en, this message translates to:
  /// **'Afro'**
  String get hairAfro;

  /// No description provided for @hairMohawk.
  ///
  /// In en, this message translates to:
  /// **'Mohawk'**
  String get hairMohawk;

  /// No description provided for @hairWavy.
  ///
  /// In en, this message translates to:
  /// **'Wavy'**
  String get hairWavy;

  /// No description provided for @itemBeret.
  ///
  /// In en, this message translates to:
  /// **'Beret'**
  String get itemBeret;

  /// No description provided for @itemBandana.
  ///
  /// In en, this message translates to:
  /// **'Bandana'**
  String get itemBandana;

  /// No description provided for @itemFlower.
  ///
  /// In en, this message translates to:
  /// **'Flower'**
  String get itemFlower;

  /// No description provided for @itemCrown.
  ///
  /// In en, this message translates to:
  /// **'Crown'**
  String get itemCrown;

  /// No description provided for @itemRoundGlasses.
  ///
  /// In en, this message translates to:
  /// **'Round glasses'**
  String get itemRoundGlasses;

  /// No description provided for @itemMustache.
  ///
  /// In en, this message translates to:
  /// **'Mustache'**
  String get itemMustache;

  /// No description provided for @itemEarrings.
  ///
  /// In en, this message translates to:
  /// **'Earrings'**
  String get itemEarrings;

  /// No description provided for @itemFreckles.
  ///
  /// In en, this message translates to:
  /// **'Freckles'**
  String get itemFreckles;

  /// No description provided for @outfitHoodie.
  ///
  /// In en, this message translates to:
  /// **'Hoodie'**
  String get outfitHoodie;

  /// No description provided for @outfitCollar.
  ///
  /// In en, this message translates to:
  /// **'Shirt'**
  String get outfitCollar;

  /// No description provided for @outfitJacket.
  ///
  /// In en, this message translates to:
  /// **'Jacket'**
  String get outfitJacket;

  /// No description provided for @outfitTie.
  ///
  /// In en, this message translates to:
  /// **'Tie'**
  String get outfitTie;

  /// No description provided for @outfitScarf.
  ///
  /// In en, this message translates to:
  /// **'Scarf'**
  String get outfitScarf;

  /// No description provided for @townBuild.
  ///
  /// In en, this message translates to:
  /// **'Build'**
  String get townBuild;

  /// No description provided for @townHintPick.
  ///
  /// In en, this message translates to:
  /// **'Pick something, then tap a square'**
  String get townHintPick;

  /// No description provided for @townHintPlace.
  ///
  /// In en, this message translates to:
  /// **'Tap where {name} goes'**
  String townHintPlace(Object name);

  /// No description provided for @townHintPaint.
  ///
  /// In en, this message translates to:
  /// **'Tap squares to paint, again to clear'**
  String get townHintPaint;

  /// No description provided for @townHintSelected.
  ///
  /// In en, this message translates to:
  /// **'Turn it, remove it, or tap a new square to move it'**
  String get townHintSelected;

  /// No description provided for @townTabBuildings.
  ///
  /// In en, this message translates to:
  /// **'Buildings'**
  String get townTabBuildings;

  /// No description provided for @townTabDecor.
  ///
  /// In en, this message translates to:
  /// **'Nature'**
  String get townTabDecor;

  /// No description provided for @townTabGround.
  ///
  /// In en, this message translates to:
  /// **'Ground'**
  String get townTabGround;

  /// No description provided for @townRoad.
  ///
  /// In en, this message translates to:
  /// **'Road'**
  String get townRoad;

  /// No description provided for @townWater.
  ///
  /// In en, this message translates to:
  /// **'Pond'**
  String get townWater;

  /// No description provided for @townErase.
  ///
  /// In en, this message translates to:
  /// **'Eraser'**
  String get townErase;

  /// No description provided for @townTurn.
  ///
  /// In en, this message translates to:
  /// **'Turn'**
  String get townTurn;

  /// No description provided for @townRemove.
  ///
  /// In en, this message translates to:
  /// **'Remove'**
  String get townRemove;

  /// No description provided for @townOnMap.
  ///
  /// In en, this message translates to:
  /// **'On the map'**
  String get townOnMap;

  /// No description provided for @townToPlace.
  ///
  /// In en, this message translates to:
  /// **'Place it'**
  String get townToPlace;

  /// No description provided for @openWithCoins.
  ///
  /// In en, this message translates to:
  /// **'Choose it to open: {coins} coins'**
  String openWithCoins(Object coins);

  /// No description provided for @decorTree.
  ///
  /// In en, this message translates to:
  /// **'Tree'**
  String get decorTree;

  /// No description provided for @decorPine.
  ///
  /// In en, this message translates to:
  /// **'Pine'**
  String get decorPine;

  /// No description provided for @decorFlowers.
  ///
  /// In en, this message translates to:
  /// **'Flowers'**
  String get decorFlowers;

  /// No description provided for @decorFence.
  ///
  /// In en, this message translates to:
  /// **'Fence'**
  String get decorFence;

  /// No description provided for @decorRock.
  ///
  /// In en, this message translates to:
  /// **'Rock'**
  String get decorRock;

  /// No description provided for @decorKennel.
  ///
  /// In en, this message translates to:
  /// **'Kennel'**
  String get decorKennel;

  /// No description provided for @decorDock.
  ///
  /// In en, this message translates to:
  /// **'Jetty'**
  String get decorDock;

  /// Focus screen button that opens the world page to renovate or build.
  ///
  /// In en, this message translates to:
  /// **'Edit my world'**
  String get editWorld;

  /// No description provided for @openRoom.
  ///
  /// In en, this message translates to:
  /// **'Open a room'**
  String get openRoom;

  /// No description provided for @openRoomBody.
  ///
  /// In en, this message translates to:
  /// **'Focus at the same time as your friends'**
  String get openRoomBody;

  /// No description provided for @liveNow.
  ///
  /// In en, this message translates to:
  /// **'Now'**
  String get liveNow;

  /// No description provided for @openRooms.
  ///
  /// In en, this message translates to:
  /// **'Open rooms'**
  String get openRooms;

  /// No description provided for @noOpenRooms.
  ///
  /// In en, this message translates to:
  /// **'No open rooms right now. Open the first table!'**
  String get noOpenRooms;

  /// No description provided for @sitNext.
  ///
  /// In en, this message translates to:
  /// **'Sit with them'**
  String get sitNext;

  /// No description provided for @roomPeople.
  ///
  /// In en, this message translates to:
  /// **'{count} people'**
  String roomPeople(Object count);

  /// No description provided for @inviteEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'Better together'**
  String get inviteEmptyTitle;

  /// No description provided for @inviteEmptyBody.
  ///
  /// In en, this message translates to:
  /// **'Invite a friend and study at the same table.'**
  String get inviteEmptyBody;

  /// No description provided for @weeklyGoalTitle.
  ///
  /// In en, this message translates to:
  /// **'Weekly group goal'**
  String get weeklyGoalTitle;

  /// No description provided for @weeklyGoalBody.
  ///
  /// In en, this message translates to:
  /// **'{done} / {goal} h together'**
  String weeklyGoalBody(Object done, Object goal);

  /// No description provided for @weeklyGoalDone.
  ///
  /// In en, this message translates to:
  /// **'Goal reached! +{coins} 🪙'**
  String weeklyGoalDone(Object coins);

  /// No description provided for @shareRoom.
  ///
  /// In en, this message translates to:
  /// **'Share'**
  String get shareRoom;

  /// No description provided for @shareRoomMessage.
  ///
  /// In en, this message translates to:
  /// **'Come to my table on Focus: Study Mate! Invite code: {code}'**
  String shareRoomMessage(Object code);

  /// No description provided for @togetherBonus.
  ///
  /// In en, this message translates to:
  /// **'+{coins} 🪙 together bonus'**
  String togetherBonus(Object coins);

  /// No description provided for @togetherBonusHint.
  ///
  /// In en, this message translates to:
  /// **'Sessions finished with a friend earn +25% coins'**
  String get togetherBonusHint;

  /// No description provided for @jointStreak.
  ///
  /// In en, this message translates to:
  /// **'{count}-day streak together'**
  String jointStreak(Object count);

  /// No description provided for @settingsAbout.
  ///
  /// In en, this message translates to:
  /// **'About'**
  String get settingsAbout;

  /// No description provided for @privacyPolicy.
  ///
  /// In en, this message translates to:
  /// **'Privacy policy'**
  String get privacyPolicy;

  /// No description provided for @adPrivacy.
  ///
  /// In en, this message translates to:
  /// **'Ad privacy choices'**
  String get adPrivacy;

  /// No description provided for @supportPage.
  ///
  /// In en, this message translates to:
  /// **'Support'**
  String get supportPage;

  /// No description provided for @roomSignInTitle.
  ///
  /// In en, this message translates to:
  /// **'Sign in to study together'**
  String get roomSignInTitle;

  /// No description provided for @roomSignInBody.
  ///
  /// In en, this message translates to:
  /// **'Sign in to study in the same room as your friends. Or join as a guest with just a name, no account needed.'**
  String get roomSignInBody;

  /// No description provided for @roomNeedsNickname.
  ///
  /// In en, this message translates to:
  /// **'Pick your nickname on the Together tab first.'**
  String get roomNeedsNickname;

  /// No description provided for @signInWithGoogle.
  ///
  /// In en, this message translates to:
  /// **'Sign in with Google'**
  String get signInWithGoogle;

  /// No description provided for @orGuest.
  ///
  /// In en, this message translates to:
  /// **'or join without an account'**
  String get orGuest;

  /// No description provided for @guestNameHint.
  ///
  /// In en, this message translates to:
  /// **'Your name in the room'**
  String get guestNameHint;

  /// No description provided for @continueAsGuest.
  ///
  /// In en, this message translates to:
  /// **'Continue as guest'**
  String get continueAsGuest;

  /// No description provided for @faceMood.
  ///
  /// In en, this message translates to:
  /// **'Expression'**
  String get faceMood;

  /// No description provided for @moodSmile.
  ///
  /// In en, this message translates to:
  /// **'Smile'**
  String get moodSmile;

  /// No description provided for @moodGrin.
  ///
  /// In en, this message translates to:
  /// **'Grin'**
  String get moodGrin;

  /// No description provided for @moodWink.
  ///
  /// In en, this message translates to:
  /// **'Wink'**
  String get moodWink;

  /// No description provided for @moodSurprised.
  ///
  /// In en, this message translates to:
  /// **'Surprised'**
  String get moodSurprised;

  /// No description provided for @moodSleepy.
  ///
  /// In en, this message translates to:
  /// **'Sleepy'**
  String get moodSleepy;

  /// No description provided for @moodCalm.
  ///
  /// In en, this message translates to:
  /// **'Calm'**
  String get moodCalm;

  /// No description provided for @widgetPaused.
  ///
  /// In en, this message translates to:
  /// **'Paused'**
  String get widgetPaused;

  /// No description provided for @widgetIdle.
  ///
  /// In en, this message translates to:
  /// **'Ready to focus?'**
  String get widgetIdle;

  /// No description provided for @widgetStreak.
  ///
  /// In en, this message translates to:
  /// **'{n}-day streak'**
  String widgetStreak(int n);

  /// Button: unlock an item by watching a rewarded video ad.
  ///
  /// In en, this message translates to:
  /// **'Watch a video to unlock'**
  String get watchToUnlock;

  /// No description provided for @adNotReady.
  ///
  /// In en, this message translates to:
  /// **'The video isn\'t ready yet. Try again in a moment.'**
  String get adNotReady;

  /// No description provided for @coinAdTitle.
  ///
  /// In en, this message translates to:
  /// **'Free coins'**
  String get coinAdTitle;

  /// No description provided for @coinAdBody.
  ///
  /// In en, this message translates to:
  /// **'Watch a short video and get {coins} coins. You can do this once every 3 hours.'**
  String coinAdBody(int coins);

  /// No description provided for @coinAdWatch.
  ///
  /// In en, this message translates to:
  /// **'Watch video'**
  String get coinAdWatch;

  /// No description provided for @coinAdDone.
  ///
  /// In en, this message translates to:
  /// **'+{coins} coins!'**
  String coinAdDone(int coins);

  /// No description provided for @nameNotAllowed.
  ///
  /// In en, this message translates to:
  /// **'This name is not allowed. Please choose another.'**
  String get nameNotAllowed;

  /// No description provided for @termsOfUse.
  ///
  /// In en, this message translates to:
  /// **'Terms of use'**
  String get termsOfUse;

  /// No description provided for @signInAgree.
  ///
  /// In en, this message translates to:
  /// **'By continuing you agree to the Terms of Use and Privacy Policy.'**
  String get signInAgree;

  /// No description provided for @soundCredits.
  ///
  /// In en, this message translates to:
  /// **'Sound credits'**
  String get soundCredits;

  /// No description provided for @soundCreditsNote.
  ///
  /// In en, this message translates to:
  /// **'Recordings used in the focus sounds, trimmed and looped for the app. Tap one to open its source.'**
  String get soundCreditsNote;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) => <String>[
    'ar',
    'de',
    'en',
    'es',
    'fr',
    'hi',
    'id',
    'it',
    'ja',
    'ko',
    'nl',
    'pl',
    'pt',
    'ru',
    'sv',
    'tr',
    'zh',
  ].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'ar':
      return AppLocalizationsAr();
    case 'de':
      return AppLocalizationsDe();
    case 'en':
      return AppLocalizationsEn();
    case 'es':
      return AppLocalizationsEs();
    case 'fr':
      return AppLocalizationsFr();
    case 'hi':
      return AppLocalizationsHi();
    case 'id':
      return AppLocalizationsId();
    case 'it':
      return AppLocalizationsIt();
    case 'ja':
      return AppLocalizationsJa();
    case 'ko':
      return AppLocalizationsKo();
    case 'nl':
      return AppLocalizationsNl();
    case 'pl':
      return AppLocalizationsPl();
    case 'pt':
      return AppLocalizationsPt();
    case 'ru':
      return AppLocalizationsRu();
    case 'sv':
      return AppLocalizationsSv();
    case 'tr':
      return AppLocalizationsTr();
    case 'zh':
      return AppLocalizationsZh();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
