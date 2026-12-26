import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_pt.dart';
import 'app_localizations_th.dart';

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
    Locale('en'),
    Locale('pt'),
    Locale('th'),
  ];

  /// No description provided for @logIn.
  ///
  /// In en, this message translates to:
  /// **'Log in'**
  String get logIn;

  /// No description provided for @legalTerms.
  ///
  /// In en, this message translates to:
  /// **'Terms of Service'**
  String get legalTerms;

  /// No description provided for @legalPrivacy.
  ///
  /// In en, this message translates to:
  /// **'Privacy Policy'**
  String get legalPrivacy;

  /// No description provided for @legalAcceptancePrompt.
  ///
  /// In en, this message translates to:
  /// **'Review and accept the current documents.'**
  String get legalAcceptancePrompt;

  /// No description provided for @legalRead.
  ///
  /// In en, this message translates to:
  /// **'Read in full'**
  String get legalRead;

  /// No description provided for @legalAccept.
  ///
  /// In en, this message translates to:
  /// **'Accept'**
  String get legalAccept;

  /// No description provided for @legalReadDocument.
  ///
  /// In en, this message translates to:
  /// **'Read {document} in full'**
  String legalReadDocument(String document);

  /// No description provided for @legalAcceptDocument.
  ///
  /// In en, this message translates to:
  /// **'Accept {document}'**
  String legalAcceptDocument(String document);

  /// No description provided for @legalStatusChecking.
  ///
  /// In en, this message translates to:
  /// **'Checking document acceptance'**
  String get legalStatusChecking;

  /// No description provided for @legalStatusUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Could not check document acceptance.'**
  String get legalStatusUnavailable;

  /// No description provided for @legalAcceptFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not save acceptance. Please try again.'**
  String get legalAcceptFailed;

  /// No description provided for @legalRetry.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get legalRetry;

  /// No description provided for @logOut.
  ///
  /// In en, this message translates to:
  /// **'Log out'**
  String get logOut;

  /// No description provided for @newChat.
  ///
  /// In en, this message translates to:
  /// **'New chat'**
  String get newChat;

  /// No description provided for @temporaryChat.
  ///
  /// In en, this message translates to:
  /// **'Temporary chat'**
  String get temporaryChat;

  /// No description provided for @chats.
  ///
  /// In en, this message translates to:
  /// **'Chats'**
  String get chats;

  /// No description provided for @memory.
  ///
  /// In en, this message translates to:
  /// **'Memory'**
  String get memory;

  /// No description provided for @personas.
  ///
  /// In en, this message translates to:
  /// **'Personas'**
  String get personas;

  /// No description provided for @usage.
  ///
  /// In en, this message translates to:
  /// **'Usage'**
  String get usage;

  /// No description provided for @timing.
  ///
  /// In en, this message translates to:
  /// **'Timing'**
  String get timing;

  /// No description provided for @stats.
  ///
  /// In en, this message translates to:
  /// **'Statistics'**
  String get stats;

  /// No description provided for @events.
  ///
  /// In en, this message translates to:
  /// **'Events'**
  String get events;

  /// No description provided for @newPersona.
  ///
  /// In en, this message translates to:
  /// **'New persona'**
  String get newPersona;

  /// No description provided for @details.
  ///
  /// In en, this message translates to:
  /// **'Details'**
  String get details;

  /// No description provided for @close.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get close;

  /// No description provided for @notFoundTitle.
  ///
  /// In en, this message translates to:
  /// **'Page not found'**
  String get notFoundTitle;

  /// No description provided for @notFoundMessage.
  ///
  /// In en, this message translates to:
  /// **'This path or item does not exist.'**
  String get notFoundMessage;

  /// No description provided for @goToChats.
  ///
  /// In en, this message translates to:
  /// **'Go to chats'**
  String get goToChats;

  /// No description provided for @signingIn.
  ///
  /// In en, this message translates to:
  /// **'Signing you in …'**
  String get signingIn;

  /// No description provided for @noChatsYet.
  ///
  /// In en, this message translates to:
  /// **'No chats yet'**
  String get noChatsYet;

  /// No description provided for @output.
  ///
  /// In en, this message translates to:
  /// **'Output'**
  String get output;

  /// No description provided for @product.
  ///
  /// In en, this message translates to:
  /// **'Product'**
  String get product;

  /// No description provided for @howItWorks.
  ///
  /// In en, this message translates to:
  /// **'How it works'**
  String get howItWorks;

  /// No description provided for @engineering.
  ///
  /// In en, this message translates to:
  /// **'Engineering'**
  String get engineering;

  /// No description provided for @faq.
  ///
  /// In en, this message translates to:
  /// **'FAQ'**
  String get faq;

  /// No description provided for @language.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get language;

  /// No description provided for @themeSwitch.
  ///
  /// In en, this message translates to:
  /// **'Theme'**
  String get themeSwitch;

  /// No description provided for @menu.
  ///
  /// In en, this message translates to:
  /// **'Menu'**
  String get menu;

  /// No description provided for @heroLabel.
  ///
  /// In en, this message translates to:
  /// **'AI chat workspace'**
  String get heroLabel;

  /// No description provided for @heroTitle.
  ///
  /// In en, this message translates to:
  /// **'Chat with your memory, files and the web'**
  String get heroTitle;

  /// No description provided for @heroLead.
  ///
  /// In en, this message translates to:
  /// **'Cortex answers with a local model and shows each step: memory, files, web sources and thinking.'**
  String get heroLead;

  /// No description provided for @startChat.
  ///
  /// In en, this message translates to:
  /// **'Start a chat'**
  String get startChat;

  /// No description provided for @heroInstallCli.
  ///
  /// In en, this message translates to:
  /// **'Install the Cortex CLI'**
  String get heroInstallCli;

  /// No description provided for @heroCopyCommand.
  ///
  /// In en, this message translates to:
  /// **'Copy command'**
  String get heroCopyCommand;

  /// No description provided for @example.
  ///
  /// In en, this message translates to:
  /// **'Example'**
  String get example;

  /// No description provided for @demoMemoryPrompt.
  ///
  /// In en, this message translates to:
  /// **'What did I decide about the usage balancer?'**
  String get demoMemoryPrompt;

  /// No description provided for @demoFastPrompt.
  ///
  /// In en, this message translates to:
  /// **'What is the latest stable Rust version?'**
  String get demoFastPrompt;

  /// No description provided for @demoDeepPrompt.
  ///
  /// In en, this message translates to:
  /// **'Compare SQLite and PostgreSQL for a small web app.'**
  String get demoDeepPrompt;

  /// No description provided for @demoThinkPrompt.
  ///
  /// In en, this message translates to:
  /// **'A train leaves at 09:40 and arrives at 13:05. How many minutes?'**
  String get demoThinkPrompt;

  /// No description provided for @demoMemoryAnswer.
  ///
  /// In en, this message translates to:
  /// **'You decided on a fair share per user over 24 hours, with a base weight of 1 for new users.'**
  String get demoMemoryAnswer;

  /// No description provided for @demoFastAnswer.
  ///
  /// In en, this message translates to:
  /// **'The answer comes from the pages read now, and each source is listed below the answer.'**
  String get demoFastAnswer;

  /// No description provided for @demoDeepAnswer.
  ///
  /// In en, this message translates to:
  /// **'For one small app with few writers, SQLite is simpler; for many writers at the same time, PostgreSQL is safer.'**
  String get demoDeepAnswer;

  /// No description provided for @demoThinkAnswer.
  ///
  /// In en, this message translates to:
  /// **'The trip takes 205 minutes.'**
  String get demoThinkAnswer;

  /// No description provided for @demoReplay.
  ///
  /// In en, this message translates to:
  /// **'Replay'**
  String get demoReplay;

  /// No description provided for @stepSecurity.
  ///
  /// In en, this message translates to:
  /// **'Security check OK'**
  String get stepSecurity;

  /// No description provided for @stepMemorySearch.
  ///
  /// In en, this message translates to:
  /// **'Searching your memory'**
  String get stepMemorySearch;

  /// No description provided for @stepMemoriesFound.
  ///
  /// In en, this message translates to:
  /// **'Memories found'**
  String get stepMemoriesFound;

  /// No description provided for @stepQueries.
  ///
  /// In en, this message translates to:
  /// **'Preparing search queries'**
  String get stepQueries;

  /// No description provided for @stepWebSearch.
  ///
  /// In en, this message translates to:
  /// **'Searching the web'**
  String get stepWebSearch;

  /// No description provided for @stepPageRead.
  ///
  /// In en, this message translates to:
  /// **'Reading the web page'**
  String get stepPageRead;

  /// No description provided for @stepThinking.
  ///
  /// In en, this message translates to:
  /// **'Thinking step'**
  String get stepThinking;

  /// No description provided for @stepAnswer.
  ///
  /// In en, this message translates to:
  /// **'Writing the answer'**
  String get stepAnswer;

  /// No description provided for @sources.
  ///
  /// In en, this message translates to:
  /// **'Sources'**
  String get sources;

  /// No description provided for @whatTitle.
  ///
  /// In en, this message translates to:
  /// **'What it does'**
  String get whatTitle;

  /// No description provided for @cliTitle.
  ///
  /// In en, this message translates to:
  /// **'Cortex CLI: command-line tool'**
  String get cliTitle;

  /// No description provided for @cliIntro.
  ///
  /// In en, this message translates to:
  /// **'Command-line tool for Linux, macOS and native Android Termux. Choose your operating system and CPU architecture.'**
  String get cliIntro;

  /// No description provided for @cliSourceTitle.
  ///
  /// In en, this message translates to:
  /// **'Build from source'**
  String get cliSourceTitle;

  /// No description provided for @cliSourceDetail.
  ///
  /// In en, this message translates to:
  /// **'Requires Rust 1.91.1 or newer with Cargo. These commands install cortex from its source checkout.'**
  String get cliSourceDetail;

  /// No description provided for @cliLinuxPrerequisite.
  ///
  /// In en, this message translates to:
  /// **'Building from source on Linux also requires the ALSA and D-Bus development libraries and pkg-config. macOS uses Keychain.'**
  String get cliLinuxPrerequisite;

  /// No description provided for @cliSignIn.
  ///
  /// In en, this message translates to:
  /// **'Sign in to Asodya in your browser with cortex login.'**
  String get cliSignIn;

  /// No description provided for @cliProviderNote.
  ///
  /// In en, this message translates to:
  /// **'Asodya sign-in does not provide external AI provider access. Provider credentials are configured separately.'**
  String get cliProviderNote;

  /// No description provided for @cliInstallTitle.
  ///
  /// In en, this message translates to:
  /// **'Install with the release installer'**
  String get cliInstallTitle;

  /// No description provided for @cliInstallDetail.
  ///
  /// In en, this message translates to:
  /// **'For Linux, macOS or native Termux on x86_64 or ARM64. This command installs the latest stable CLI release.'**
  String get cliInstallDetail;

  /// No description provided for @cliReleaseStatus.
  ///
  /// In en, this message translates to:
  /// **'The CLI is available. The installer selects the latest stable release for your platform.'**
  String get cliReleaseStatus;

  /// No description provided for @androidInstallTitle.
  ///
  /// In en, this message translates to:
  /// **'Cortex Android app (APK)'**
  String get androidInstallTitle;

  /// No description provided for @androidInstallDetail.
  ///
  /// In en, this message translates to:
  /// **'Install Cortex on Android phones and tablets.'**
  String get androidInstallDetail;

  /// No description provided for @androidReleaseStatus.
  ///
  /// In en, this message translates to:
  /// **'The Android APK download link is unavailable. Try again later.'**
  String get androidReleaseStatus;

  /// No description provided for @androidDownload.
  ///
  /// In en, this message translates to:
  /// **'Download for Android'**
  String get androidDownload;

  /// No description provided for @androidInstallHelp.
  ///
  /// In en, this message translates to:
  /// **'Installation help'**
  String get androidInstallHelp;

  /// No description provided for @androidHelpTitle.
  ///
  /// In en, this message translates to:
  /// **'Install Cortex on Android'**
  String get androidHelpTitle;

  /// No description provided for @androidHelpDetail.
  ///
  /// In en, this message translates to:
  /// **'Download the signed APK from this page. Open the downloaded file and follow Android’s prompts. Keep Google Play Protect on. If Android asks to allow installs from your browser or files app, allow only the trusted app you used to download Cortex.'**
  String get androidHelpDetail;

  /// No description provided for @androidOfficialHelp.
  ///
  /// In en, this message translates to:
  /// **'Android safety and install help'**
  String get androidOfficialHelp;

  /// No description provided for @cliCopy.
  ///
  /// In en, this message translates to:
  /// **'Copy commands'**
  String get cliCopy;

  /// No description provided for @cliReadme.
  ///
  /// In en, this message translates to:
  /// **'CLI README'**
  String get cliReadme;

  /// No description provided for @cliReleases.
  ///
  /// In en, this message translates to:
  /// **'Upstream CLI release page'**
  String get cliReleases;

  /// No description provided for @whatMemory.
  ///
  /// In en, this message translates to:
  /// **'Chat with memory'**
  String get whatMemory;

  /// No description provided for @whatMemoryText.
  ///
  /// In en, this message translates to:
  /// **'Cortex finds up to 5 of your memories that match the question and shows which ones it used.'**
  String get whatMemoryText;

  /// No description provided for @whatWeb.
  ///
  /// In en, this message translates to:
  /// **'Web research'**
  String get whatWeb;

  /// No description provided for @whatWebText.
  ///
  /// In en, this message translates to:
  /// **'Fast, medium or deep: more queries and more pages for harder questions, with every source shown.'**
  String get whatWebText;

  /// No description provided for @whatFiles.
  ///
  /// In en, this message translates to:
  /// **'Files'**
  String get whatFiles;

  /// No description provided for @whatFilesText.
  ///
  /// In en, this message translates to:
  /// **'PDF (with OCR for scanned pages), DOC and DOCX with tables, CSV, Markdown and text, audio and video up to 10 minutes, and images.'**
  String get whatFilesText;

  /// No description provided for @whatThinking.
  ///
  /// In en, this message translates to:
  /// **'Thinking'**
  String get whatThinking;

  /// No description provided for @whatThinkingText.
  ///
  /// In en, this message translates to:
  /// **'Plan, work and check steps before the final answer, at most 2 rounds, and you can stop thinking at any time.'**
  String get whatThinkingText;

  /// No description provided for @pipelineTitle.
  ///
  /// In en, this message translates to:
  /// **'How one request works'**
  String get pipelineTitle;

  /// No description provided for @stageAccept.
  ///
  /// In en, this message translates to:
  /// **'Accept'**
  String get stageAccept;

  /// No description provided for @stageGather.
  ///
  /// In en, this message translates to:
  /// **'Gather'**
  String get stageGather;

  /// No description provided for @stageAssemble.
  ///
  /// In en, this message translates to:
  /// **'Assemble'**
  String get stageAssemble;

  /// No description provided for @stageThink.
  ///
  /// In en, this message translates to:
  /// **'Think'**
  String get stageThink;

  /// No description provided for @stageAnswer.
  ///
  /// In en, this message translates to:
  /// **'Answer'**
  String get stageAnswer;

  /// No description provided for @stageSave.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get stageSave;

  /// No description provided for @stageAcceptText.
  ///
  /// In en, this message translates to:
  /// **'Size and token checks, then the security check.'**
  String get stageAcceptText;

  /// No description provided for @stageGatherText.
  ///
  /// In en, this message translates to:
  /// **'Files, memory and web at the same time.'**
  String get stageGatherText;

  /// No description provided for @stageAssembleText.
  ///
  /// In en, this message translates to:
  /// **'Fills the 8192-token context in a fixed order.'**
  String get stageAssembleText;

  /// No description provided for @stageThinkText.
  ///
  /// In en, this message translates to:
  /// **'Optional plan, work and check.'**
  String get stageThinkText;

  /// No description provided for @stageAnswerText.
  ///
  /// In en, this message translates to:
  /// **'One model call, streamed token by token.'**
  String get stageAnswerText;

  /// No description provided for @stageSaveText.
  ///
  /// In en, this message translates to:
  /// **'History, memory, usage and the run record.'**
  String get stageSaveText;

  /// No description provided for @pipelineDescription.
  ///
  /// In en, this message translates to:
  /// **'Diagram of the six stages of one request: Accept, Gather with files, memory and web in parallel, Assemble, Think, Answer and Save.'**
  String get pipelineDescription;

  /// No description provided for @pause.
  ///
  /// In en, this message translates to:
  /// **'Pause'**
  String get pause;

  /// No description provided for @play.
  ///
  /// In en, this message translates to:
  /// **'Play'**
  String get play;

  /// No description provided for @memoryTitle.
  ///
  /// In en, this message translates to:
  /// **'Memory with Hippocampus'**
  String get memoryTitle;

  /// No description provided for @memoryScope.
  ///
  /// In en, this message translates to:
  /// **'Every memory has a scope: workspace, app and user. A search never leaves the scope.'**
  String get memoryScope;

  /// No description provided for @memorySearch.
  ///
  /// In en, this message translates to:
  /// **'Word search and semantic search are merged with Reciprocal Rank Fusion (RRF).'**
  String get memorySearch;

  /// No description provided for @memoryPersonas.
  ///
  /// In en, this message translates to:
  /// **'Personas: the person you are, a bot voice for a chat, and people you name in a question.'**
  String get memoryPersonas;

  /// No description provided for @memoryRepo.
  ///
  /// In en, this message translates to:
  /// **'Hippocampus repository'**
  String get memoryRepo;

  /// No description provided for @scopeDescription.
  ///
  /// In en, this message translates to:
  /// **'Tree of a memory scope: a workspace holds apps, and an app holds users.'**
  String get scopeDescription;

  /// No description provided for @graphDescription.
  ///
  /// In en, this message translates to:
  /// **'Example memory graph: memories linked to tags, entities and files.'**
  String get graphDescription;

  /// No description provided for @webTitle.
  ///
  /// In en, this message translates to:
  /// **'Web research'**
  String get webTitle;

  /// No description provided for @webMode.
  ///
  /// In en, this message translates to:
  /// **'Mode'**
  String get webMode;

  /// No description provided for @webQueries.
  ///
  /// In en, this message translates to:
  /// **'Queries'**
  String get webQueries;

  /// No description provided for @webPages.
  ///
  /// In en, this message translates to:
  /// **'Pages'**
  String get webPages;

  /// No description provided for @webDepth.
  ///
  /// In en, this message translates to:
  /// **'Link depth'**
  String get webDepth;

  /// No description provided for @webTime.
  ///
  /// In en, this message translates to:
  /// **'Time limit'**
  String get webTime;

  /// No description provided for @webFast.
  ///
  /// In en, this message translates to:
  /// **'Fast'**
  String get webFast;

  /// No description provided for @webMedium.
  ///
  /// In en, this message translates to:
  /// **'Medium'**
  String get webMedium;

  /// No description provided for @webDeep.
  ///
  /// In en, this message translates to:
  /// **'Deep'**
  String get webDeep;

  /// No description provided for @webFastPages.
  ///
  /// In en, this message translates to:
  /// **'5'**
  String get webFastPages;

  /// No description provided for @webMediumPages.
  ///
  /// In en, this message translates to:
  /// **'5 per level'**
  String get webMediumPages;

  /// No description provided for @webMethod.
  ///
  /// In en, this message translates to:
  /// **'Pages are cut into chunks of about 500 tokens and ranked with BM25 and RRF. Web text uses no embeddings, and sources stay apart from your memory.'**
  String get webMethod;

  /// No description provided for @seconds.
  ///
  /// In en, this message translates to:
  /// **'{n} s'**
  String seconds(int n);

  /// No description provided for @liveTitle.
  ///
  /// In en, this message translates to:
  /// **'Live control'**
  String get liveTitle;

  /// No description provided for @liveSteps.
  ///
  /// In en, this message translates to:
  /// **'Live steps: every stage and step is streamed as it happens.'**
  String get liveSteps;

  /// No description provided for @liveReconnect.
  ///
  /// In en, this message translates to:
  /// **'Reconnect: the answer keeps running on the server, and you can come back to it.'**
  String get liveReconnect;

  /// No description provided for @liveStop.
  ///
  /// In en, this message translates to:
  /// **'Stop: you can stop an answer at any time.'**
  String get liveStop;

  /// No description provided for @liveStopThinking.
  ///
  /// In en, this message translates to:
  /// **'Stop thinking: go to the final answer with the notes so far.'**
  String get liveStopThinking;

  /// No description provided for @engTitle.
  ///
  /// In en, this message translates to:
  /// **'Engineering'**
  String get engTitle;

  /// No description provided for @codeTitle.
  ///
  /// In en, this message translates to:
  /// **'Real code'**
  String get codeTitle;

  /// No description provided for @codeRrf.
  ///
  /// In en, this message translates to:
  /// **'Reciprocal Rank Fusion of web search lists'**
  String get codeRrf;

  /// No description provided for @codeGather.
  ///
  /// In en, this message translates to:
  /// **'Files, memory and web gathered at the same time'**
  String get codeGather;

  /// No description provided for @codeNames.
  ///
  /// In en, this message translates to:
  /// **'Tag search inside one scope'**
  String get codeNames;

  /// No description provided for @researchTitle.
  ///
  /// In en, this message translates to:
  /// **'Research basis'**
  String get researchTitle;

  /// No description provided for @securityTitle.
  ///
  /// In en, this message translates to:
  /// **'Security and privacy'**
  String get securityTitle;

  /// No description provided for @securityShield.
  ///
  /// In en, this message translates to:
  /// **'Every input passes a security check with fixed rules and a classifier before anything is saved.'**
  String get securityShield;

  /// No description provided for @securityIsolation.
  ///
  /// In en, this message translates to:
  /// **'Each user sees only their own chats, files and memories, inside each app.'**
  String get securityIsolation;

  /// No description provided for @securityLogs.
  ///
  /// In en, this message translates to:
  /// **'Logs and run records hold no chat text.'**
  String get securityLogs;

  /// No description provided for @faqLoginQ.
  ///
  /// In en, this message translates to:
  /// **'Do I need an account?'**
  String get faqLoginQ;

  /// No description provided for @faqLoginA.
  ///
  /// In en, this message translates to:
  /// **'Yes. You log in with your Asodya account before the first chat.'**
  String get faqLoginA;

  /// No description provided for @faqModelQ.
  ///
  /// In en, this message translates to:
  /// **'Which model answers?'**
  String get faqModelQ;

  /// No description provided for @faqModelA.
  ///
  /// In en, this message translates to:
  /// **'A local text model, and a local vision model when you send an image.'**
  String get faqModelA;

  /// No description provided for @faqDataQ.
  ///
  /// In en, this message translates to:
  /// **'Where does my data live?'**
  String get faqDataQ;

  /// No description provided for @faqDataA.
  ///
  /// In en, this message translates to:
  /// **'On Asodya machines: chats in the database, memories in Hippocampus and files in FSM.'**
  String get faqDataA;

  /// No description provided for @faqTempQ.
  ///
  /// In en, this message translates to:
  /// **'What is a temporary chat?'**
  String get faqTempQ;

  /// No description provided for @faqTempA.
  ///
  /// In en, this message translates to:
  /// **'A chat that is not saved: it ends after one hour or when you close it, and it creates no memory.'**
  String get faqTempA;

  /// No description provided for @faqLangQ.
  ///
  /// In en, this message translates to:
  /// **'Which languages?'**
  String get faqLangQ;

  /// No description provided for @faqLangA.
  ///
  /// In en, this message translates to:
  /// **'The app is in English, Portuguese and Thai.'**
  String get faqLangA;

  /// No description provided for @finalLine.
  ///
  /// In en, this message translates to:
  /// **'Ask your first question.'**
  String get finalLine;

  /// No description provided for @version.
  ///
  /// In en, this message translates to:
  /// **'Version {v}'**
  String version(String v);

  /// No description provided for @logoDescription.
  ///
  /// In en, this message translates to:
  /// **'Cortex logo'**
  String get logoDescription;

  /// No description provided for @chatGreeting.
  ///
  /// In en, this message translates to:
  /// **'What do you want to know?'**
  String get chatGreeting;

  /// No description provided for @composerHint.
  ///
  /// In en, this message translates to:
  /// **'Message Cortex'**
  String get composerHint;

  /// No description provided for @attach.
  ///
  /// In en, this message translates to:
  /// **'Attach files'**
  String get attach;

  /// No description provided for @attachmentPickerError.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t open the file picker. Please try again.'**
  String get attachmentPickerError;

  /// No description provided for @webLabel.
  ///
  /// In en, this message translates to:
  /// **'Web'**
  String get webLabel;

  /// No description provided for @webOff.
  ///
  /// In en, this message translates to:
  /// **'Off'**
  String get webOff;

  /// No description provided for @memoryToggle.
  ///
  /// In en, this message translates to:
  /// **'Memory'**
  String get memoryToggle;

  /// No description provided for @topicHint.
  ///
  /// In en, this message translates to:
  /// **'Topic (optional)'**
  String get topicHint;

  /// No description provided for @thinkingToggle.
  ///
  /// In en, this message translates to:
  /// **'Thinking'**
  String get thinkingToggle;

  /// No description provided for @personaPicker.
  ///
  /// In en, this message translates to:
  /// **'Bot persona'**
  String get personaPicker;

  /// No description provided for @noPersona.
  ///
  /// In en, this message translates to:
  /// **'No persona'**
  String get noPersona;

  /// No description provided for @send.
  ///
  /// In en, this message translates to:
  /// **'Send'**
  String get send;

  /// No description provided for @stop.
  ///
  /// In en, this message translates to:
  /// **'Stop'**
  String get stop;

  /// No description provided for @stopThinking.
  ///
  /// In en, this message translates to:
  /// **'Stop thinking'**
  String get stopThinking;

  /// No description provided for @usuallyAbout.
  ///
  /// In en, this message translates to:
  /// **'Usually about {n} s'**
  String usuallyAbout(int n);

  /// No description provided for @elapsed.
  ///
  /// In en, this message translates to:
  /// **'{n} s'**
  String elapsed(int n);

  /// No description provided for @stagesTimeline.
  ///
  /// In en, this message translates to:
  /// **'Stages'**
  String get stagesTimeline;

  /// No description provided for @thinkingSection.
  ///
  /// In en, this message translates to:
  /// **'Thinking'**
  String get thinkingSection;

  /// No description provided for @rolePlan.
  ///
  /// In en, this message translates to:
  /// **'Plan'**
  String get rolePlan;

  /// No description provided for @roleWork.
  ///
  /// In en, this message translates to:
  /// **'Work'**
  String get roleWork;

  /// No description provided for @roleCheck.
  ///
  /// In en, this message translates to:
  /// **'Check'**
  String get roleCheck;

  /// No description provided for @roleNotes.
  ///
  /// In en, this message translates to:
  /// **'Notes'**
  String get roleNotes;

  /// No description provided for @roundN.
  ///
  /// In en, this message translates to:
  /// **'round {n}'**
  String roundN(int n);

  /// No description provided for @usedMemories.
  ///
  /// In en, this message translates to:
  /// **'Used {n} memories'**
  String usedMemories(int n);

  /// No description provided for @copy.
  ///
  /// In en, this message translates to:
  /// **'Copy'**
  String get copy;

  /// No description provided for @copied.
  ///
  /// In en, this message translates to:
  /// **'Copied'**
  String get copied;

  /// No description provided for @retry.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get retry;

  /// No description provided for @jumpToLatest.
  ///
  /// In en, this message translates to:
  /// **'Jump to latest'**
  String get jumpToLatest;

  /// No description provided for @reconnecting.
  ///
  /// In en, this message translates to:
  /// **'Reconnecting...'**
  String get reconnecting;

  /// No description provided for @rename.
  ///
  /// In en, this message translates to:
  /// **'Rename'**
  String get rename;

  /// No description provided for @pin.
  ///
  /// In en, this message translates to:
  /// **'Pin'**
  String get pin;

  /// No description provided for @unpin.
  ///
  /// In en, this message translates to:
  /// **'Unpin'**
  String get unpin;

  /// No description provided for @delete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get delete;

  /// No description provided for @cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// No description provided for @save.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get save;

  /// No description provided for @deleteChatTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete this chat?'**
  String get deleteChatTitle;

  /// No description provided for @deleteChatMessage.
  ///
  /// In en, this message translates to:
  /// **'The chat and its memories are deleted. This cannot be undone.'**
  String get deleteChatMessage;

  /// No description provided for @tokenCounter.
  ///
  /// In en, this message translates to:
  /// **'{n} of {max} tokens'**
  String tokenCounter(int n, int max);

  /// No description provided for @overLimit.
  ///
  /// In en, this message translates to:
  /// **'The message is over the input limit.'**
  String get overLimit;

  /// No description provided for @uploading.
  ///
  /// In en, this message translates to:
  /// **'Uploading'**
  String get uploading;

  /// No description provided for @statsLine.
  ///
  /// In en, this message translates to:
  /// **'{time} · {s} s · {input} in, {output} out tokens'**
  String statsLine(String time, String s, int input, int output);

  /// No description provided for @statsTimingLine.
  ///
  /// In en, this message translates to:
  /// **'{time} · {s} s'**
  String statsTimingLine(String time, String s);

  /// No description provided for @statsDurationLine.
  ///
  /// In en, this message translates to:
  /// **'Duration: {s} s'**
  String statsDurationLine(Object s);

  /// No description provided for @cancelledLine.
  ///
  /// In en, this message translates to:
  /// **'Stopped'**
  String get cancelledLine;

  /// No description provided for @steps_web_queries.
  ///
  /// In en, this message translates to:
  /// **'Preparing search queries'**
  String get steps_web_queries;

  /// No description provided for @steps_queue_wait.
  ///
  /// In en, this message translates to:
  /// **'Waiting for the model'**
  String get steps_queue_wait;

  /// No description provided for @steps_model_load.
  ///
  /// In en, this message translates to:
  /// **'Loading the model'**
  String get steps_model_load;

  /// No description provided for @steps_model_ready.
  ///
  /// In en, this message translates to:
  /// **'The model is ready'**
  String get steps_model_ready;

  /// No description provided for @steps_security_ok.
  ///
  /// In en, this message translates to:
  /// **'Security check OK'**
  String get steps_security_ok;

  /// No description provided for @steps_file_read_page.
  ///
  /// In en, this message translates to:
  /// **'Reading the file page'**
  String get steps_file_read_page;

  /// No description provided for @steps_file_ocr_page.
  ///
  /// In en, this message translates to:
  /// **'Reading the page image'**
  String get steps_file_ocr_page;

  /// No description provided for @steps_file_transcribe.
  ///
  /// In en, this message translates to:
  /// **'Transcribing audio'**
  String get steps_file_transcribe;

  /// No description provided for @steps_memory_search.
  ///
  /// In en, this message translates to:
  /// **'Searching your memory'**
  String get steps_memory_search;

  /// No description provided for @steps_memory_found.
  ///
  /// In en, this message translates to:
  /// **'Memories found'**
  String get steps_memory_found;

  /// No description provided for @steps_web_search.
  ///
  /// In en, this message translates to:
  /// **'Searching the web'**
  String get steps_web_search;

  /// No description provided for @steps_web_page_read.
  ///
  /// In en, this message translates to:
  /// **'Reading the web page'**
  String get steps_web_page_read;

  /// No description provided for @steps_chunks_selected.
  ///
  /// In en, this message translates to:
  /// **'Text parts selected'**
  String get steps_chunks_selected;

  /// No description provided for @steps_thinking_step.
  ///
  /// In en, this message translates to:
  /// **'Thinking step'**
  String get steps_thinking_step;

  /// No description provided for @steps_thinking_stopped.
  ///
  /// In en, this message translates to:
  /// **'Thinking stopped by the user'**
  String get steps_thinking_stopped;

  /// No description provided for @temporaryBanner.
  ///
  /// In en, this message translates to:
  /// **'Temporary chat: not saved, lost when you refresh.'**
  String get temporaryBanner;

  /// No description provided for @justNow.
  ///
  /// In en, this message translates to:
  /// **'Just now'**
  String get justNow;

  /// No description provided for @minutesAgo.
  ///
  /// In en, this message translates to:
  /// **'{n} min ago'**
  String minutesAgo(int n);

  /// No description provided for @hoursAgo.
  ///
  /// In en, this message translates to:
  /// **'{n} h ago'**
  String hoursAgo(int n);

  /// No description provided for @daysAgo.
  ///
  /// In en, this message translates to:
  /// **'{n} d ago'**
  String daysAgo(int n);

  /// No description provided for @running.
  ///
  /// In en, this message translates to:
  /// **'Running'**
  String get running;

  /// No description provided for @chatActions.
  ///
  /// In en, this message translates to:
  /// **'Chat actions'**
  String get chatActions;

  /// No description provided for @deleteFailed.
  ///
  /// In en, this message translates to:
  /// **'The chat was not deleted.'**
  String get deleteFailed;

  /// No description provided for @chatsLoadFailed.
  ///
  /// In en, this message translates to:
  /// **'Chats could not be loaded.'**
  String get chatsLoadFailed;

  /// No description provided for @graphView.
  ///
  /// In en, this message translates to:
  /// **'Graph'**
  String get graphView;

  /// No description provided for @listView.
  ///
  /// In en, this message translates to:
  /// **'List'**
  String get listView;

  /// No description provided for @depthLabel.
  ///
  /// In en, this message translates to:
  /// **'Depth'**
  String get depthLabel;

  /// No description provided for @limitLabel.
  ///
  /// In en, this message translates to:
  /// **'Limit'**
  String get limitLabel;

  /// No description provided for @legendMemory.
  ///
  /// In en, this message translates to:
  /// **'Memory'**
  String get legendMemory;

  /// No description provided for @legendTag.
  ///
  /// In en, this message translates to:
  /// **'Tag'**
  String get legendTag;

  /// No description provided for @legendEntity.
  ///
  /// In en, this message translates to:
  /// **'Entity'**
  String get legendEntity;

  /// No description provided for @legendFile.
  ///
  /// In en, this message translates to:
  /// **'File'**
  String get legendFile;

  /// No description provided for @noMemories.
  ///
  /// In en, this message translates to:
  /// **'No memories yet'**
  String get noMemories;

  /// No description provided for @memoryLoadFailed.
  ///
  /// In en, this message translates to:
  /// **'Memory could not be loaded.'**
  String get memoryLoadFailed;

  /// No description provided for @memoryNotFound.
  ///
  /// In en, this message translates to:
  /// **'This memory was not found.'**
  String get memoryNotFound;

  /// No description provided for @superseded.
  ///
  /// In en, this message translates to:
  /// **'Superseded'**
  String get superseded;

  /// No description provided for @detailsLabel.
  ///
  /// In en, this message translates to:
  /// **'Details'**
  String get detailsLabel;

  /// No description provided for @linkedFiles.
  ///
  /// In en, this message translates to:
  /// **'Files'**
  String get linkedFiles;

  /// No description provided for @linkedMemories.
  ///
  /// In en, this message translates to:
  /// **'Linked memories'**
  String get linkedMemories;

  /// No description provided for @typeChat.
  ///
  /// In en, this message translates to:
  /// **'Chat'**
  String get typeChat;

  /// No description provided for @typeFile.
  ///
  /// In en, this message translates to:
  /// **'File'**
  String get typeFile;

  /// No description provided for @typeNote.
  ///
  /// In en, this message translates to:
  /// **'Note'**
  String get typeNote;

  /// No description provided for @graphTruncated.
  ///
  /// In en, this message translates to:
  /// **'Only part of the graph is shown. Raise the limit to see more.'**
  String get graphTruncated;

  /// No description provided for @memoryGraphDescription.
  ///
  /// In en, this message translates to:
  /// **'Memory graph. The list view shows the same nodes as text.'**
  String get memoryGraphDescription;

  /// No description provided for @legendPersona.
  ///
  /// In en, this message translates to:
  /// **'Persona'**
  String get legendPersona;

  /// No description provided for @linkedPersonas.
  ///
  /// In en, this message translates to:
  /// **'Linked personas'**
  String get linkedPersonas;

  /// No description provided for @searchPersonas.
  ///
  /// In en, this message translates to:
  /// **'Search personas'**
  String get searchPersonas;

  /// No description provided for @allPersonaTypes.
  ///
  /// In en, this message translates to:
  /// **'All types'**
  String get allPersonaTypes;

  /// No description provided for @personType.
  ///
  /// In en, this message translates to:
  /// **'Person'**
  String get personType;

  /// No description provided for @botType.
  ///
  /// In en, this message translates to:
  /// **'Bot'**
  String get botType;

  /// No description provided for @you.
  ///
  /// In en, this message translates to:
  /// **'You'**
  String get you;

  /// No description provided for @noPersonas.
  ///
  /// In en, this message translates to:
  /// **'No personas yet. A persona tells Cortex about a person or a bot.'**
  String get noPersonas;

  /// No description provided for @personasLoadFailed.
  ///
  /// In en, this message translates to:
  /// **'Personas could not be loaded.'**
  String get personasLoadFailed;

  /// No description provided for @personaFormFailed.
  ///
  /// In en, this message translates to:
  /// **'The persona form could not be loaded.'**
  String get personaFormFailed;

  /// No description provided for @personaSaveFailed.
  ///
  /// In en, this message translates to:
  /// **'The persona could not be saved. Check the marked fields.'**
  String get personaSaveFailed;

  /// No description provided for @editPersona.
  ///
  /// In en, this message translates to:
  /// **'Edit persona'**
  String get editPersona;

  /// No description provided for @personaType.
  ///
  /// In en, this message translates to:
  /// **'Type'**
  String get personaType;

  /// No description provided for @personaName.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get personaName;

  /// No description provided for @personaAliases.
  ///
  /// In en, this message translates to:
  /// **'Aliases'**
  String get personaAliases;

  /// No description provided for @personaIsSelf.
  ///
  /// In en, this message translates to:
  /// **'This persona is you'**
  String get personaIsSelf;

  /// No description provided for @personaRequiredLegend.
  ///
  /// In en, this message translates to:
  /// **'* Required field'**
  String get personaRequiredLegend;

  /// No description provided for @personaSaved.
  ///
  /// In en, this message translates to:
  /// **'Persona saved'**
  String get personaSaved;

  /// No description provided for @deletePersona.
  ///
  /// In en, this message translates to:
  /// **'Delete persona'**
  String get deletePersona;

  /// No description provided for @deletePersonaConfirm.
  ///
  /// In en, this message translates to:
  /// **'Delete this persona and its attributes?'**
  String get deletePersonaConfirm;

  /// No description provided for @personaFieldRequired.
  ///
  /// In en, this message translates to:
  /// **'This field is required.'**
  String get personaFieldRequired;

  /// No description provided for @personaFieldUnknown.
  ///
  /// In en, this message translates to:
  /// **'This field is not in the stored schema.'**
  String get personaFieldUnknown;

  /// No description provided for @personaFieldType.
  ///
  /// In en, this message translates to:
  /// **'Use the type shown for this field.'**
  String get personaFieldType;

  /// No description provided for @personaFieldInvalid.
  ///
  /// In en, this message translates to:
  /// **'Check this field.'**
  String get personaFieldInvalid;

  /// No description provided for @addPersonaItem.
  ///
  /// In en, this message translates to:
  /// **'Add item'**
  String get addPersonaItem;

  /// No description provided for @removePersonaItem.
  ///
  /// In en, this message translates to:
  /// **'Remove item'**
  String get removePersonaItem;

  /// No description provided for @choosePersonaDate.
  ///
  /// In en, this message translates to:
  /// **'Choose a date'**
  String get choosePersonaDate;

  /// No description provided for @clear.
  ///
  /// In en, this message translates to:
  /// **'Clear'**
  String get clear;

  /// No description provided for @personaYes.
  ///
  /// In en, this message translates to:
  /// **'Yes'**
  String get personaYes;

  /// No description provided for @personaNo.
  ///
  /// In en, this message translates to:
  /// **'No'**
  String get personaNo;

  /// No description provided for @personaInteger.
  ///
  /// In en, this message translates to:
  /// **'Whole number'**
  String get personaInteger;

  /// No description provided for @personaNumber.
  ///
  /// In en, this message translates to:
  /// **'Number'**
  String get personaNumber;

  /// No description provided for @personaActionFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not complete the action. Try again.'**
  String get personaActionFailed;

  /// No description provided for @usageLoadFailed.
  ///
  /// In en, this message translates to:
  /// **'Usage could not be loaded.'**
  String get usageLoadFailed;

  /// No description provided for @notAvailableYet.
  ///
  /// In en, this message translates to:
  /// **'Not available yet'**
  String get notAvailableYet;

  /// No description provided for @usageWindow.
  ///
  /// In en, this message translates to:
  /// **'Your usage in the last {hours} hours'**
  String usageWindow(int hours);

  /// No description provided for @usageInputTokens.
  ///
  /// In en, this message translates to:
  /// **'Input tokens'**
  String get usageInputTokens;

  /// No description provided for @usageOutputTokens.
  ///
  /// In en, this message translates to:
  /// **'Output tokens'**
  String get usageOutputTokens;

  /// No description provided for @usageTotalTokens.
  ///
  /// In en, this message translates to:
  /// **'Total tokens'**
  String get usageTotalTokens;

  /// No description provided for @usageImages.
  ///
  /// In en, this message translates to:
  /// **'Images'**
  String get usageImages;

  /// No description provided for @usageAudio.
  ///
  /// In en, this message translates to:
  /// **'Audio items'**
  String get usageAudio;

  /// No description provided for @usagePriority.
  ///
  /// In en, this message translates to:
  /// **'Your priority'**
  String get usagePriority;

  /// No description provided for @usagePriorityHelp.
  ///
  /// In en, this message translates to:
  /// **'The next model call goes to the waiting user with the lowest token use divided by their weight. A call that has started will finish.'**
  String get usagePriorityHelp;

  /// No description provided for @usageWeight.
  ///
  /// In en, this message translates to:
  /// **'Weight'**
  String get usageWeight;

  /// No description provided for @usageAccountAge.
  ///
  /// In en, this message translates to:
  /// **'Account age part'**
  String get usageAccountAge;

  /// No description provided for @usageFrequency.
  ///
  /// In en, this message translates to:
  /// **'Sign-in frequency part'**
  String get usageFrequency;

  /// No description provided for @usageAccountDays.
  ///
  /// In en, this message translates to:
  /// **'Account age in days'**
  String get usageAccountDays;

  /// No description provided for @usageSignInDays.
  ///
  /// In en, this message translates to:
  /// **'Days with a sign-in in the last 90 days'**
  String get usageSignInDays;

  /// No description provided for @usageWeightFormula.
  ///
  /// In en, this message translates to:
  /// **'Weight = 1 + account age part + sign-in frequency part.'**
  String get usageWeightFormula;

  /// No description provided for @usageKind.
  ///
  /// In en, this message translates to:
  /// **'{mode}, {thinking}'**
  String usageKind(String mode, String thinking);

  /// No description provided for @usageThinkingOn.
  ///
  /// In en, this message translates to:
  /// **'thinking on'**
  String get usageThinkingOn;

  /// No description provided for @usageThinkingOff.
  ///
  /// In en, this message translates to:
  /// **'thinking off'**
  String get usageThinkingOff;

  /// No description provided for @usageSeconds.
  ///
  /// In en, this message translates to:
  /// **'{value} s'**
  String usageSeconds(String value);

  /// No description provided for @usageTimingHelp.
  ///
  /// In en, this message translates to:
  /// **'Average of the last 20 completed answers for each kind. Failed and cancelled answers are excluded.'**
  String get usageTimingHelp;

  /// No description provided for @usageEmpty.
  ///
  /// In en, this message translates to:
  /// **'No usage records yet'**
  String get usageEmpty;

  /// No description provided for @usageMetric.
  ///
  /// In en, this message translates to:
  /// **'Measure'**
  String get usageMetric;

  /// No description provided for @usageRuns.
  ///
  /// In en, this message translates to:
  /// **'Total answers'**
  String get usageRuns;

  /// No description provided for @usageAverageTime.
  ///
  /// In en, this message translates to:
  /// **'Average time'**
  String get usageAverageTime;

  /// No description provided for @usageAverageInput.
  ///
  /// In en, this message translates to:
  /// **'Average input tokens'**
  String get usageAverageInput;

  /// No description provided for @usageAverageOutput.
  ///
  /// In en, this message translates to:
  /// **'Average output tokens'**
  String get usageAverageOutput;

  /// No description provided for @usageAverageTotal.
  ///
  /// In en, this message translates to:
  /// **'Average total tokens'**
  String get usageAverageTotal;

  /// No description provided for @usageSuccessRate.
  ///
  /// In en, this message translates to:
  /// **'Success rate'**
  String get usageSuccessRate;

  /// No description provided for @usageRequest.
  ///
  /// In en, this message translates to:
  /// **'Request ID'**
  String get usageRequest;

  /// No description provided for @usageOutput.
  ///
  /// In en, this message translates to:
  /// **'Output ID'**
  String get usageOutput;

  /// No description provided for @usageUser.
  ///
  /// In en, this message translates to:
  /// **'User'**
  String get usageUser;

  /// No description provided for @usageModel.
  ///
  /// In en, this message translates to:
  /// **'Model'**
  String get usageModel;

  /// No description provided for @usageRole.
  ///
  /// In en, this message translates to:
  /// **'Role'**
  String get usageRole;

  /// No description provided for @usageStarted.
  ///
  /// In en, this message translates to:
  /// **'Started'**
  String get usageStarted;

  /// No description provided for @usageFinished.
  ///
  /// In en, this message translates to:
  /// **'Finished'**
  String get usageFinished;

  /// No description provided for @usageNoUser.
  ///
  /// In en, this message translates to:
  /// **'No user'**
  String get usageNoUser;

  /// No description provided for @loadMore.
  ///
  /// In en, this message translates to:
  /// **'Load more'**
  String get loadMore;

  /// No description provided for @pagePrevious.
  ///
  /// In en, this message translates to:
  /// **'Previous'**
  String get pagePrevious;

  /// No description provided for @pageNext.
  ///
  /// In en, this message translates to:
  /// **'Next'**
  String get pageNext;

  /// No description provided for @pageNumber.
  ///
  /// In en, this message translates to:
  /// **'Page {page}'**
  String pageNumber(int page);

  /// No description provided for @loading.
  ///
  /// In en, this message translates to:
  /// **'Loading'**
  String get loading;

  /// No description provided for @process1001.
  ///
  /// In en, this message translates to:
  /// **'The route was not found'**
  String get process1001;

  /// No description provided for @process1002.
  ///
  /// In en, this message translates to:
  /// **'The method is not allowed'**
  String get process1002;

  /// No description provided for @process1003.
  ///
  /// In en, this message translates to:
  /// **'The request data is not valid'**
  String get process1003;

  /// No description provided for @process1004.
  ///
  /// In en, this message translates to:
  /// **'The JSON body is not valid'**
  String get process1004;

  /// No description provided for @process1005.
  ///
  /// In en, this message translates to:
  /// **'The x-uuid header is required'**
  String get process1005;

  /// No description provided for @process1006.
  ///
  /// In en, this message translates to:
  /// **'The content type is not supported'**
  String get process1006;

  /// No description provided for @process1007.
  ///
  /// In en, this message translates to:
  /// **'The request body is too large'**
  String get process1007;

  /// No description provided for @process1008.
  ///
  /// In en, this message translates to:
  /// **'The server could not complete the request'**
  String get process1008;

  /// No description provided for @process1009.
  ///
  /// In en, this message translates to:
  /// **'The app_id is not allowed'**
  String get process1009;

  /// No description provided for @process1010.
  ///
  /// In en, this message translates to:
  /// **'The server is under heavy load. Try later'**
  String get process1010;

  /// No description provided for @process1011.
  ///
  /// In en, this message translates to:
  /// **'The local call queue failed'**
  String get process1011;

  /// No description provided for @process1012.
  ///
  /// In en, this message translates to:
  /// **'The local model call failed'**
  String get process1012;

  /// No description provided for @process1201.
  ///
  /// In en, this message translates to:
  /// **'The input is over the token limit'**
  String get process1201;

  /// No description provided for @process1013.
  ///
  /// In en, this message translates to:
  /// **'The usage data is not available'**
  String get process1013;

  /// No description provided for @process1014.
  ///
  /// In en, this message translates to:
  /// **'Are you kidding me, clown?'**
  String get process1014;

  /// No description provided for @process1015.
  ///
  /// In en, this message translates to:
  /// **'The input security check is not available'**
  String get process1015;

  /// No description provided for @process1016.
  ///
  /// In en, this message translates to:
  /// **'The chat was not found'**
  String get process1016;

  /// No description provided for @process1017.
  ///
  /// In en, this message translates to:
  /// **'The chat history could not be loaded or changed'**
  String get process1017;

  /// No description provided for @process1018.
  ///
  /// In en, this message translates to:
  /// **'The output was not found'**
  String get process1018;

  /// No description provided for @process1019.
  ///
  /// In en, this message translates to:
  /// **'The exchange memory could not be saved'**
  String get process1019;

  /// No description provided for @process1020.
  ///
  /// In en, this message translates to:
  /// **'Web search is not available'**
  String get process1020;

  /// No description provided for @process1021.
  ///
  /// In en, this message translates to:
  /// **'The web page timed out'**
  String get process1021;

  /// No description provided for @process1022.
  ///
  /// In en, this message translates to:
  /// **'The web page is over the size limit'**
  String get process1022;

  /// No description provided for @process1023.
  ///
  /// In en, this message translates to:
  /// **'The web page is not HTML'**
  String get process1023;

  /// No description provided for @process1024.
  ///
  /// In en, this message translates to:
  /// **'The web page could not be read'**
  String get process1024;

  /// No description provided for @process1025.
  ///
  /// In en, this message translates to:
  /// **'The web page has no readable main text'**
  String get process1025;

  /// No description provided for @process1026.
  ///
  /// In en, this message translates to:
  /// **'The web time limit was reached'**
  String get process1026;

  /// No description provided for @process1027.
  ///
  /// In en, this message translates to:
  /// **'The web page limit was reached'**
  String get process1027;

  /// No description provided for @process1028.
  ///
  /// In en, this message translates to:
  /// **'The web crawl rules could not be loaded'**
  String get process1028;

  /// No description provided for @process1029.
  ///
  /// In en, this message translates to:
  /// **'Memory could not be loaded'**
  String get process1029;

  /// No description provided for @process1030.
  ///
  /// In en, this message translates to:
  /// **'The file type is not supported. Use PDF, DOC, DOCX, TXT, MD, CSV, an image, audio or video.'**
  String get process1030;

  /// No description provided for @process1031.
  ///
  /// In en, this message translates to:
  /// **'The file is over the size limit'**
  String get process1031;

  /// No description provided for @process1032.
  ///
  /// In en, this message translates to:
  /// **'The file text could not be read'**
  String get process1032;

  /// No description provided for @process1033.
  ///
  /// In en, this message translates to:
  /// **'The file is over the OCR page limit'**
  String get process1033;

  /// No description provided for @process1034.
  ///
  /// In en, this message translates to:
  /// **'The file image text could not be read'**
  String get process1034;

  /// No description provided for @process1035.
  ///
  /// In en, this message translates to:
  /// **'Temporary chat storage is not available'**
  String get process1035;

  /// No description provided for @process1036.
  ///
  /// In en, this message translates to:
  /// **'The thinking time limit was reached'**
  String get process1036;

  /// No description provided for @process1037.
  ///
  /// In en, this message translates to:
  /// **'The live log stream is for the LAN'**
  String get process1037;

  /// No description provided for @process1038.
  ///
  /// In en, this message translates to:
  /// **'Telemetry data could not be loaded'**
  String get process1038;

  /// No description provided for @process1039.
  ///
  /// In en, this message translates to:
  /// **'The memory graph node was not found'**
  String get process1039;

  /// No description provided for @process1040.
  ///
  /// In en, this message translates to:
  /// **'The file was not saved'**
  String get process1040;

  /// No description provided for @process1041.
  ///
  /// In en, this message translates to:
  /// **'The file was not found'**
  String get process1041;

  /// No description provided for @process1042.
  ///
  /// In en, this message translates to:
  /// **'The output events are not available'**
  String get process1042;

  /// No description provided for @process1043.
  ///
  /// In en, this message translates to:
  /// **'The output is not running'**
  String get process1043;

  /// No description provided for @process1044.
  ///
  /// In en, this message translates to:
  /// **'The chat memories could not be deleted'**
  String get process1044;

  /// No description provided for @process1045.
  ///
  /// In en, this message translates to:
  /// **'The persona was not found'**
  String get process1045;

  /// No description provided for @process1046.
  ///
  /// In en, this message translates to:
  /// **'The persona data is not valid'**
  String get process1046;

  /// No description provided for @process1047.
  ///
  /// In en, this message translates to:
  /// **'Personas could not be loaded or changed'**
  String get process1047;

  /// No description provided for @process1048.
  ///
  /// In en, this message translates to:
  /// **'The audio is over the 10 minute limit'**
  String get process1048;

  /// No description provided for @process1049.
  ///
  /// In en, this message translates to:
  /// **'The audio could not be transcribed'**
  String get process1049;

  /// No description provided for @process1050.
  ///
  /// In en, this message translates to:
  /// **'The file worker did not answer'**
  String get process1050;

  /// No description provided for @process1051.
  ///
  /// In en, this message translates to:
  /// **'The remote session was not found'**
  String get process1051;

  /// No description provided for @process1052.
  ///
  /// In en, this message translates to:
  /// **'The remote session belongs to another user'**
  String get process1052;

  /// No description provided for @process1053.
  ///
  /// In en, this message translates to:
  /// **'The approval request was already answered'**
  String get process1053;

  /// No description provided for @process1054.
  ///
  /// In en, this message translates to:
  /// **'The remote session store is not available'**
  String get process1054;

  /// No description provided for @process1055.
  ///
  /// In en, this message translates to:
  /// **'The web source blocked access'**
  String get process1055;

  /// No description provided for @process1056.
  ///
  /// In en, this message translates to:
  /// **'The web source rate limit was reached'**
  String get process1056;

  /// No description provided for @process1057.
  ///
  /// In en, this message translates to:
  /// **'The child run or action was not found'**
  String get process1057;

  /// No description provided for @process1058.
  ///
  /// In en, this message translates to:
  /// **'The child run or action is no longer pending'**
  String get process1058;

  /// No description provided for @process1059.
  ///
  /// In en, this message translates to:
  /// **'The selected model profile is unavailable'**
  String get process1059;

  /// No description provided for @process1060.
  ///
  /// In en, this message translates to:
  /// **'The output event journal is unavailable'**
  String get process1060;

  /// No description provided for @process1061.
  ///
  /// In en, this message translates to:
  /// **'The tool turn reached its execution deadline'**
  String get process1061;

  /// No description provided for @process1062.
  ///
  /// In en, this message translates to:
  /// **'The active tool call stopped reporting progress'**
  String get process1062;

  /// No description provided for @process1063.
  ///
  /// In en, this message translates to:
  /// **'No speech could be detected in the audio'**
  String get process1063;

  /// No description provided for @process1064.
  ///
  /// In en, this message translates to:
  /// **'The Remote conversation binding changed; refresh and retry'**
  String get process1064;

  /// No description provided for @process1065.
  ///
  /// In en, this message translates to:
  /// **'The remote command expired before acknowledgement'**
  String get process1065;

  /// No description provided for @process1066.
  ///
  /// In en, this message translates to:
  /// **'Administrator access is required'**
  String get process1066;

  /// No description provided for @process1067.
  ///
  /// In en, this message translates to:
  /// **'The Android release was not found'**
  String get process1067;

  /// No description provided for @process1068.
  ///
  /// In en, this message translates to:
  /// **'The Android release version or active state conflicts with an existing release'**
  String get process1068;

  /// No description provided for @process1069.
  ///
  /// In en, this message translates to:
  /// **'The model repeated tool actions without new progress'**
  String get process1069;

  /// No description provided for @process1070.
  ///
  /// In en, this message translates to:
  /// **'OpenRouter refused provider credentials or model access'**
  String get process1070;

  /// No description provided for @process1071.
  ///
  /// In en, this message translates to:
  /// **'The OpenRouter account has insufficient credits'**
  String get process1071;

  /// No description provided for @process1072.
  ///
  /// In en, this message translates to:
  /// **'OpenRouter rate limited this request; retry later'**
  String get process1072;

  /// No description provided for @process1073.
  ///
  /// In en, this message translates to:
  /// **'OpenRouter is temporarily unavailable'**
  String get process1073;

  /// No description provided for @process1074.
  ///
  /// In en, this message translates to:
  /// **'The provider returned an incomplete or invalid response'**
  String get process1074;

  /// No description provided for @process1075.
  ///
  /// In en, this message translates to:
  /// **'The selected OpenRouter model is unavailable or does not support this request'**
  String get process1075;

  /// No description provided for @process1076.
  ///
  /// In en, this message translates to:
  /// **'The provider reached its output limit; the partial answer is incomplete and no tool request from that response was executed'**
  String get process1076;

  /// No description provided for @process1077.
  ///
  /// In en, this message translates to:
  /// **'Earlier history could not be fully summarized; original messages are retained and context coverage may be incomplete'**
  String get process1077;

  /// No description provided for @processUnknown.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong ({number}).'**
  String processUnknown(int number);

  /// No description provided for @processGeneric.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong. Try again.'**
  String get processGeneric;

  /// No description provided for @networkOffline.
  ///
  /// In en, this message translates to:
  /// **'You are offline. Check your connection and retry.'**
  String get networkOffline;

  /// No description provided for @stepUnknown.
  ///
  /// In en, this message translates to:
  /// **'Working'**
  String get stepUnknown;

  /// No description provided for @statusStarted.
  ///
  /// In en, this message translates to:
  /// **'Started'**
  String get statusStarted;

  /// No description provided for @statusDone.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get statusDone;

  /// No description provided for @statusFailed.
  ///
  /// In en, this message translates to:
  /// **'Failed'**
  String get statusFailed;

  /// No description provided for @statusCancelled.
  ///
  /// In en, this message translates to:
  /// **'Cancelled'**
  String get statusCancelled;

  /// No description provided for @statusSkipped.
  ///
  /// In en, this message translates to:
  /// **'Skipped'**
  String get statusSkipped;

  /// No description provided for @expandThinking.
  ///
  /// In en, this message translates to:
  /// **'Expand thinking'**
  String get expandThinking;

  /// No description provided for @collapseThinking.
  ///
  /// In en, this message translates to:
  /// **'Collapse thinking'**
  String get collapseThinking;

  /// No description provided for @noPersonaMatches.
  ///
  /// In en, this message translates to:
  /// **'No personas match these filters'**
  String get noPersonaMatches;

  /// No description provided for @account.
  ///
  /// In en, this message translates to:
  /// **'Account'**
  String get account;

  /// No description provided for @settings.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settings;

  /// No description provided for @appearance.
  ///
  /// In en, this message translates to:
  /// **'Appearance'**
  String get appearance;

  /// No description provided for @systemChoice.
  ///
  /// In en, this message translates to:
  /// **'System'**
  String get systemChoice;

  /// No description provided for @lightChoice.
  ///
  /// In en, this message translates to:
  /// **'Light'**
  String get lightChoice;

  /// No description provided for @darkChoice.
  ///
  /// In en, this message translates to:
  /// **'Dark'**
  String get darkChoice;

  /// No description provided for @browserPreferenceNote.
  ///
  /// In en, this message translates to:
  /// **'These choices are saved in this browser.'**
  String get browserPreferenceNote;

  /// No description provided for @collapseSidebar.
  ///
  /// In en, this message translates to:
  /// **'Collapse sidebar'**
  String get collapseSidebar;

  /// No description provided for @expandSidebar.
  ///
  /// In en, this message translates to:
  /// **'Expand sidebar'**
  String get expandSidebar;

  /// No description provided for @languageEnglish.
  ///
  /// In en, this message translates to:
  /// **'English'**
  String get languageEnglish;

  /// No description provided for @languagePortugueseBrazil.
  ///
  /// In en, this message translates to:
  /// **'Português (Brasil)'**
  String get languagePortugueseBrazil;

  /// No description provided for @languageThai.
  ///
  /// In en, this message translates to:
  /// **'ไทย'**
  String get languageThai;

  /// No description provided for @chatDisclaimer.
  ///
  /// In en, this message translates to:
  /// **'Cortex can make mistakes. Check important facts.'**
  String get chatDisclaimer;

  /// No description provided for @copyFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not copy. Select the text and try again.'**
  String get copyFailed;

  /// No description provided for @answerStarted.
  ///
  /// In en, this message translates to:
  /// **'Answer started'**
  String get answerStarted;

  /// No description provided for @answerComplete.
  ///
  /// In en, this message translates to:
  /// **'Answer complete'**
  String get answerComplete;

  /// No description provided for @thoughtFor.
  ///
  /// In en, this message translates to:
  /// **'Thought for {seconds} s'**
  String thoughtFor(Object seconds);

  /// No description provided for @codeLabel.
  ///
  /// In en, this message translates to:
  /// **'Code'**
  String get codeLabel;

  /// No description provided for @composerOptions.
  ///
  /// In en, this message translates to:
  /// **'Options'**
  String get composerOptions;

  /// No description provided for @modelPicker.
  ///
  /// In en, this message translates to:
  /// **'Model'**
  String get modelPicker;

  /// No description provided for @modelChoice.
  ///
  /// In en, this message translates to:
  /// **'Model · {name}'**
  String modelChoice(String name);

  /// No description provided for @modelUnavailableSelection.
  ///
  /// In en, this message translates to:
  /// **'Unavailable profile: {id}'**
  String modelUnavailableSelection(String id);

  /// No description provided for @modelUnavailableMessage.
  ///
  /// In en, this message translates to:
  /// **'The selected model is unavailable. Choose an available profile to continue.'**
  String get modelUnavailableMessage;

  /// No description provided for @modelCatalogUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Model profiles could not be loaded. Try again before sending.'**
  String get modelCatalogUnavailable;

  /// No description provided for @modelVisionPrepass.
  ///
  /// In en, this message translates to:
  /// **'Cortex vision summarizes images before this text profile responds.'**
  String get modelVisionPrepass;

  /// No description provided for @modelNoVision.
  ///
  /// In en, this message translates to:
  /// **'This profile does not support image attachments.'**
  String get modelNoVision;

  /// No description provided for @attachmentTimeout.
  ///
  /// In en, this message translates to:
  /// **'The upload took too long. Retry the file.'**
  String get attachmentTimeout;

  /// No description provided for @composerEmptyReason.
  ///
  /// In en, this message translates to:
  /// **'Write a message before sending.'**
  String get composerEmptyReason;

  /// No description provided for @composerUploadReason.
  ///
  /// In en, this message translates to:
  /// **'Wait for the file upload to finish.'**
  String get composerUploadReason;

  /// No description provided for @graphZoomIn.
  ///
  /// In en, this message translates to:
  /// **'Zoom in'**
  String get graphZoomIn;

  /// No description provided for @graphZoomOut.
  ///
  /// In en, this message translates to:
  /// **'Zoom out'**
  String get graphZoomOut;

  /// No description provided for @graphFit.
  ///
  /// In en, this message translates to:
  /// **'Fit graph'**
  String get graphFit;

  /// No description provided for @graphSearch.
  ///
  /// In en, this message translates to:
  /// **'Search memories'**
  String get graphSearch;

  /// No description provided for @graphNoLinks.
  ///
  /// In en, this message translates to:
  /// **'These memories have no links yet'**
  String get graphNoLinks;

  /// No description provided for @graphMissingNode.
  ///
  /// In en, this message translates to:
  /// **'This node is not in the current result.'**
  String get graphMissingNode;

  /// No description provided for @openChat.
  ///
  /// In en, this message translates to:
  /// **'Open chat'**
  String get openChat;

  /// No description provided for @showInGraph.
  ///
  /// In en, this message translates to:
  /// **'Show in memory graph'**
  String get showInGraph;

  /// No description provided for @exampleChat.
  ///
  /// In en, this message translates to:
  /// **'Planning chat'**
  String get exampleChat;

  /// No description provided for @exampleMemoryOne.
  ///
  /// In en, this message translates to:
  /// **'Plan the next steps'**
  String get exampleMemoryOne;

  /// No description provided for @exampleMemoryTwo.
  ///
  /// In en, this message translates to:
  /// **'Compare the options'**
  String get exampleMemoryTwo;

  /// No description provided for @exampleTag.
  ///
  /// In en, this message translates to:
  /// **'Planning'**
  String get exampleTag;

  /// No description provided for @exampleFile.
  ///
  /// In en, this message translates to:
  /// **'Plan document'**
  String get exampleFile;

  /// No description provided for @exampleEntity.
  ///
  /// In en, this message translates to:
  /// **'Project'**
  String get exampleEntity;

  /// No description provided for @graphBack.
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get graphBack;

  /// No description provided for @personasPurpose.
  ///
  /// In en, this message translates to:
  /// **'People and bot voices used in your chats.'**
  String get personasPurpose;

  /// No description provided for @personaIdentity.
  ///
  /// In en, this message translates to:
  /// **'Identity'**
  String get personaIdentity;

  /// No description provided for @personaSchemaFields.
  ///
  /// In en, this message translates to:
  /// **'Schema fields'**
  String get personaSchemaFields;

  /// No description provided for @engIntro.
  ///
  /// In en, this message translates to:
  /// **'Cortex is a chat application with a Flutter web client and a Rust API. Cortex runs the request pipeline; Hippocampus owns scoped memories, personas and file records. The gateway authenticates each request before it reaches the API.'**
  String get engIntro;

  /// No description provided for @engContextTitle.
  ///
  /// In en, this message translates to:
  /// **'System context'**
  String get engContextTitle;

  /// No description provided for @engContainersTitle.
  ///
  /// In en, this message translates to:
  /// **'Inside the system'**
  String get engContainersTitle;

  /// No description provided for @engPipelineTitle.
  ///
  /// In en, this message translates to:
  /// **'The request pipeline'**
  String get engPipelineTitle;

  /// No description provided for @engDecisionsTitle.
  ///
  /// In en, this message translates to:
  /// **'Engineering decisions'**
  String get engDecisionsTitle;

  /// No description provided for @engContextAlt.
  ///
  /// In en, this message translates to:
  /// **'The user reaches Cortex through the gateway. Cortex calls the memory service and the model runtime. Hippocampus uses file storage. Cortex and Hippocampus persist their own data.'**
  String get engContextAlt;

  /// No description provided for @engContainersAlt.
  ///
  /// In en, this message translates to:
  /// **'The Flutter web client calls the gateway, which authenticates and forwards requests to the Rust Cortex API. The API calls Hippocampus and the model runtime. PostgreSQL stores chats and memory metadata. Hippocampus stores documents in CouchDB. Valkey keeps the Cortex event journal and cached context.'**
  String get engContainersAlt;

  /// No description provided for @engContextWord.
  ///
  /// In en, this message translates to:
  /// **'Context'**
  String get engContextWord;

  /// No description provided for @engDecisionWord.
  ///
  /// In en, this message translates to:
  /// **'Decision'**
  String get engDecisionWord;

  /// No description provided for @engResultWord.
  ///
  /// In en, this message translates to:
  /// **'Result'**
  String get engResultWord;

  /// No description provided for @engSource.
  ///
  /// In en, this message translates to:
  /// **'View source'**
  String get engSource;

  /// No description provided for @engUser.
  ///
  /// In en, this message translates to:
  /// **'User'**
  String get engUser;

  /// No description provided for @engCortex.
  ///
  /// In en, this message translates to:
  /// **'Cortex'**
  String get engCortex;

  /// No description provided for @engGateway.
  ///
  /// In en, this message translates to:
  /// **'Gateway'**
  String get engGateway;

  /// No description provided for @engMemoryService.
  ///
  /// In en, this message translates to:
  /// **'Hippocampus'**
  String get engMemoryService;

  /// No description provided for @engModelRuntime.
  ///
  /// In en, this message translates to:
  /// **'Model runtime'**
  String get engModelRuntime;

  /// No description provided for @engFileStorage.
  ///
  /// In en, this message translates to:
  /// **'File storage'**
  String get engFileStorage;

  /// No description provided for @engDatabases.
  ///
  /// In en, this message translates to:
  /// **'Databases'**
  String get engDatabases;

  /// No description provided for @engApps.
  ///
  /// In en, this message translates to:
  /// **'Cortex and Hippocampus'**
  String get engApps;

  /// No description provided for @engFrontend.
  ///
  /// In en, this message translates to:
  /// **'Frontend'**
  String get engFrontend;

  /// No description provided for @engApi.
  ///
  /// In en, this message translates to:
  /// **'Cortex API'**
  String get engApi;

  /// No description provided for @engPostgres.
  ///
  /// In en, this message translates to:
  /// **'Relational data'**
  String get engPostgres;

  /// No description provided for @engDocumentStore.
  ///
  /// In en, this message translates to:
  /// **'Document store'**
  String get engDocumentStore;

  /// No description provided for @engCache.
  ///
  /// In en, this message translates to:
  /// **'Event journal and cache'**
  String get engCache;

  /// No description provided for @engSends.
  ///
  /// In en, this message translates to:
  /// **'Sends requests'**
  String get engSends;

  /// No description provided for @engForwards.
  ///
  /// In en, this message translates to:
  /// **'Authenticates and forwards'**
  String get engForwards;

  /// No description provided for @engRecalls.
  ///
  /// In en, this message translates to:
  /// **'Recalls and saves'**
  String get engRecalls;

  /// No description provided for @engGenerates.
  ///
  /// In en, this message translates to:
  /// **'Requests answers'**
  String get engGenerates;

  /// No description provided for @engPersists.
  ///
  /// In en, this message translates to:
  /// **'Persists data'**
  String get engPersists;

  /// No description provided for @engStoresDocs.
  ///
  /// In en, this message translates to:
  /// **'Stores documents'**
  String get engStoresDocs;

  /// No description provided for @engCaches.
  ///
  /// In en, this message translates to:
  /// **'Stores events and context'**
  String get engCaches;

  /// No description provided for @engStoresFiles.
  ///
  /// In en, this message translates to:
  /// **'Stores files'**
  String get engStoresFiles;

  /// No description provided for @engFrontendRole.
  ///
  /// In en, this message translates to:
  /// **'Shows chats and memory views.'**
  String get engFrontendRole;

  /// No description provided for @engGatewayRole.
  ///
  /// In en, this message translates to:
  /// **'Authenticates and forwards requests.'**
  String get engGatewayRole;

  /// No description provided for @engApiRole.
  ///
  /// In en, this message translates to:
  /// **'Runs the six request stages.'**
  String get engApiRole;

  /// No description provided for @engMemoryRole.
  ///
  /// In en, this message translates to:
  /// **'Owns scoped memories and personas.'**
  String get engMemoryRole;

  /// No description provided for @engModelRole.
  ///
  /// In en, this message translates to:
  /// **'Runs local language models.'**
  String get engModelRole;

  /// No description provided for @engPostgresRole.
  ///
  /// In en, this message translates to:
  /// **'Stores chats and memory metadata.'**
  String get engPostgresRole;

  /// No description provided for @engDocumentRole.
  ///
  /// In en, this message translates to:
  /// **'Stores memory documents.'**
  String get engDocumentRole;

  /// No description provided for @engCacheRole.
  ///
  /// In en, this message translates to:
  /// **'Keeps events for replay and caches context.'**
  String get engCacheRole;

  /// No description provided for @engAcceptDetail.
  ///
  /// In en, this message translates to:
  /// **'Checks input, scope and limits.'**
  String get engAcceptDetail;

  /// No description provided for @engGatherDetail.
  ///
  /// In en, this message translates to:
  /// **'Reads files, memory and web sources at the same time.'**
  String get engGatherDetail;

  /// No description provided for @engAssembleDetail.
  ///
  /// In en, this message translates to:
  /// **'Builds the context within its budget.'**
  String get engAssembleDetail;

  /// No description provided for @engThinkDetail.
  ///
  /// In en, this message translates to:
  /// **'Runs the requested thinking step.'**
  String get engThinkDetail;

  /// No description provided for @engAnswerDetail.
  ///
  /// In en, this message translates to:
  /// **'Streams the answer and its events.'**
  String get engAnswerDetail;

  /// No description provided for @engSaveDetail.
  ///
  /// In en, this message translates to:
  /// **'Stores the finished answer and its exchange memory.'**
  String get engSaveDetail;

  /// No description provided for @engRustTitle.
  ///
  /// In en, this message translates to:
  /// **'Rust backends'**
  String get engRustTitle;

  /// No description provided for @engRustContext.
  ///
  /// In en, this message translates to:
  /// **'The pipeline has distinct stages and failure states.'**
  String get engRustContext;

  /// No description provided for @engRustDecision.
  ///
  /// In en, this message translates to:
  /// **'Use Rust and explicit stage types for both backends.'**
  String get engRustDecision;

  /// No description provided for @engRustResult.
  ///
  /// In en, this message translates to:
  /// **'The stage contract can be checked by the compiler and tests.'**
  String get engRustResult;

  /// No description provided for @engJournalTitle.
  ///
  /// In en, this message translates to:
  /// **'Reconnect with an event journal'**
  String get engJournalTitle;

  /// No description provided for @engJournalContext.
  ///
  /// In en, this message translates to:
  /// **'A browser can lose its connection while an answer runs.'**
  String get engJournalContext;

  /// No description provided for @engJournalDecision.
  ///
  /// In en, this message translates to:
  /// **'Store numbered events and read after the last known event.'**
  String get engJournalDecision;

  /// No description provided for @engJournalResult.
  ///
  /// In en, this message translates to:
  /// **'A client can resume the stream within the journal retention window.'**
  String get engJournalResult;

  /// No description provided for @engGatherTitle.
  ///
  /// In en, this message translates to:
  /// **'Gather sources together'**
  String get engGatherTitle;

  /// No description provided for @engGatherContext.
  ///
  /// In en, this message translates to:
  /// **'Files, memory and web reads do not depend on each other.'**
  String get engGatherContext;

  /// No description provided for @engGatherDecision.
  ///
  /// In en, this message translates to:
  /// **'Start the three source jobs together in Gather.'**
  String get engGatherDecision;

  /// No description provided for @engGatherResult.
  ///
  /// In en, this message translates to:
  /// **'One source does not need to wait for another to start.'**
  String get engGatherResult;

  /// No description provided for @engMemoryTitle.
  ///
  /// In en, this message translates to:
  /// **'One memory per finished answer'**
  String get engMemoryTitle;

  /// No description provided for @engMemoryContext.
  ///
  /// In en, this message translates to:
  /// **'A finished answer must remain useful for later recall.'**
  String get engMemoryContext;

  /// No description provided for @engMemoryDecision.
  ///
  /// In en, this message translates to:
  /// **'Save the exchange directly, with its input title and chat link.'**
  String get engMemoryDecision;

  /// No description provided for @engMemoryResult.
  ///
  /// In en, this message translates to:
  /// **'The save uses no extra model call and keeps its memory assignment.'**
  String get engMemoryResult;

  /// No description provided for @engResearchContext.
  ///
  /// In en, this message translates to:
  /// **'Context and retrieval'**
  String get engResearchContext;

  /// No description provided for @engResearchPrompts.
  ///
  /// In en, this message translates to:
  /// **'Prompts and output format'**
  String get engResearchPrompts;

  /// No description provided for @engResearchReasoning.
  ///
  /// In en, this message translates to:
  /// **'Reasoning and verification'**
  String get engResearchReasoning;

  /// No description provided for @engTechFlutter.
  ///
  /// In en, this message translates to:
  /// **'Flutter web'**
  String get engTechFlutter;

  /// No description provided for @engTechHTTP.
  ///
  /// In en, this message translates to:
  /// **'HTTP'**
  String get engTechHTTP;

  /// No description provided for @engTechRust.
  ///
  /// In en, this message translates to:
  /// **'Rust'**
  String get engTechRust;

  /// No description provided for @engTechOllama.
  ///
  /// In en, this message translates to:
  /// **'Ollama'**
  String get engTechOllama;

  /// No description provided for @engTechPostgreSQL.
  ///
  /// In en, this message translates to:
  /// **'PostgreSQL'**
  String get engTechPostgreSQL;

  /// No description provided for @engTechCouchDB.
  ///
  /// In en, this message translates to:
  /// **'CouchDB'**
  String get engTechCouchDB;

  /// No description provided for @engTechValkey.
  ///
  /// In en, this message translates to:
  /// **'Valkey'**
  String get engTechValkey;

  /// No description provided for @settingsGeneral.
  ///
  /// In en, this message translates to:
  /// **'General'**
  String get settingsGeneral;

  /// No description provided for @themeDescription.
  ///
  /// In en, this message translates to:
  /// **'Use the system theme, the light theme or the dark theme.'**
  String get themeDescription;

  /// No description provided for @languageDescription.
  ///
  /// In en, this message translates to:
  /// **'Select the language of Cortex.'**
  String get languageDescription;

  /// No description provided for @pinnedChats.
  ///
  /// In en, this message translates to:
  /// **'Pinned'**
  String get pinnedChats;

  /// No description provided for @recentChats.
  ///
  /// In en, this message translates to:
  /// **'Recent'**
  String get recentChats;

  /// No description provided for @aiNote.
  ///
  /// In en, this message translates to:
  /// **'AI-generated content may be incorrect'**
  String get aiNote;

  /// No description provided for @memSummary.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Cortex keeps 1 memory} other{Cortex keeps {count} memories}} ({size}) from {chats}, {files} and {people}.'**
  String memSummary(
    int count,
    String size,
    String chats,
    String files,
    String people,
  );

  /// No description provided for @memNewest.
  ///
  /// In en, this message translates to:
  /// **'The newest is from {date}.'**
  String memNewest(String date);

  /// No description provided for @memCardCount.
  ///
  /// In en, this message translates to:
  /// **'Memories'**
  String get memCardCount;

  /// No description provided for @memCardSize.
  ///
  /// In en, this message translates to:
  /// **'Size'**
  String get memCardSize;

  /// No description provided for @memCardAdded.
  ///
  /// In en, this message translates to:
  /// **'Added in the last 7 days'**
  String get memCardAdded;

  /// No description provided for @memCardUsed.
  ///
  /// In en, this message translates to:
  /// **'Used in answers in the last 7 days'**
  String get memCardUsed;

  /// No description provided for @memByMonth.
  ///
  /// In en, this message translates to:
  /// **'By month'**
  String get memByMonth;

  /// No description provided for @memFacetSource.
  ///
  /// In en, this message translates to:
  /// **'Source'**
  String get memFacetSource;

  /// No description provided for @memFacetPeriod.
  ///
  /// In en, this message translates to:
  /// **'Period'**
  String get memFacetPeriod;

  /// No description provided for @memSourceAll.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get memSourceAll;

  /// No description provided for @memSourceChats.
  ///
  /// In en, this message translates to:
  /// **'Chats'**
  String get memSourceChats;

  /// No description provided for @memSourceFiles.
  ///
  /// In en, this message translates to:
  /// **'Files'**
  String get memSourceFiles;

  /// No description provided for @memSourceNotes.
  ///
  /// In en, this message translates to:
  /// **'Saved notes'**
  String get memSourceNotes;

  /// No description provided for @memSourcePeople.
  ///
  /// In en, this message translates to:
  /// **'People'**
  String get memSourcePeople;

  /// No description provided for @memSourceTopics.
  ///
  /// In en, this message translates to:
  /// **'Topics'**
  String get memSourceTopics;

  /// No description provided for @memPeriodToday.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get memPeriodToday;

  /// No description provided for @memPeriod7.
  ///
  /// In en, this message translates to:
  /// **'Last 7 days'**
  String get memPeriod7;

  /// No description provided for @memPeriod30.
  ///
  /// In en, this message translates to:
  /// **'Last 30 days'**
  String get memPeriod30;

  /// No description provided for @memPeriodAll.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get memPeriodAll;

  /// No description provided for @memSearch.
  ///
  /// In en, this message translates to:
  /// **'Search memories'**
  String get memSearch;

  /// No description provided for @memClearAll.
  ///
  /// In en, this message translates to:
  /// **'Clear all'**
  String get memClearAll;

  /// No description provided for @memFilters.
  ///
  /// In en, this message translates to:
  /// **'Filters'**
  String get memFilters;

  /// No description provided for @memRemoveFilter.
  ///
  /// In en, this message translates to:
  /// **'Remove filter'**
  String get memRemoveFilter;

  /// No description provided for @memToday.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get memToday;

  /// No description provided for @memYesterday.
  ///
  /// In en, this message translates to:
  /// **'Yesterday'**
  String get memYesterday;

  /// No description provided for @memLineChat.
  ///
  /// In en, this message translates to:
  /// **'Chat: {title}, {time}'**
  String memLineChat(String title, String time);

  /// No description provided for @memLineFile.
  ///
  /// In en, this message translates to:
  /// **'File: {title}, {time}'**
  String memLineFile(String title, String time);

  /// No description provided for @memLineNote.
  ///
  /// In en, this message translates to:
  /// **'Saved note, {time}'**
  String memLineNote(String time);

  /// No description provided for @memUsedTimes.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Used 1 time} other{Used {count} times}}'**
  String memUsedTimes(int count);

  /// No description provided for @memSimilar.
  ///
  /// In en, this message translates to:
  /// **'{count} similar'**
  String memSimilar(int count);

  /// No description provided for @memShowSimilar.
  ///
  /// In en, this message translates to:
  /// **'Show the similar memories'**
  String get memShowSimilar;

  /// No description provided for @memGroupCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 memory} other{{count} memories}}'**
  String memGroupCount(int count);

  /// No description provided for @memBackToGroups.
  ///
  /// In en, this message translates to:
  /// **'All groups'**
  String get memBackToGroups;

  /// No description provided for @memCreated.
  ///
  /// In en, this message translates to:
  /// **'Created'**
  String get memCreated;

  /// No description provided for @memUpdated.
  ///
  /// In en, this message translates to:
  /// **'Updated'**
  String get memUpdated;

  /// No description provided for @memSize.
  ///
  /// In en, this message translates to:
  /// **'Size'**
  String get memSize;

  /// No description provided for @memSizeWords.
  ///
  /// In en, this message translates to:
  /// **'{size}, {words} words'**
  String memSizeWords(String size, int words);

  /// No description provided for @memUsedCount.
  ///
  /// In en, this message translates to:
  /// **'Used in answers'**
  String get memUsedCount;

  /// No description provided for @memLastUsed.
  ///
  /// In en, this message translates to:
  /// **'Last used'**
  String get memLastUsed;

  /// No description provided for @memNever.
  ///
  /// In en, this message translates to:
  /// **'Never'**
  String get memNever;

  /// No description provided for @memKeeps.
  ///
  /// In en, this message translates to:
  /// **'What Cortex keeps'**
  String get memKeeps;

  /// No description provided for @memShowAll.
  ///
  /// In en, this message translates to:
  /// **'Show all'**
  String get memShowAll;

  /// No description provided for @memShowLess.
  ///
  /// In en, this message translates to:
  /// **'Show less'**
  String get memShowLess;

  /// No description provided for @memConnects.
  ///
  /// In en, this message translates to:
  /// **'How it connects'**
  String get memConnects;

  /// No description provided for @memUsedIn.
  ///
  /// In en, this message translates to:
  /// **'Used in these answers'**
  String get memUsedIn;

  /// No description provided for @memNoUse.
  ///
  /// In en, this message translates to:
  /// **'Cortex has not used this memory in an answer yet.'**
  String get memNoUse;

  /// No description provided for @memShowPicture.
  ///
  /// In en, this message translates to:
  /// **'Show connections as a picture'**
  String get memShowPicture;

  /// No description provided for @memHidePicture.
  ///
  /// In en, this message translates to:
  /// **'Hide the picture'**
  String get memHidePicture;

  /// No description provided for @memOpenChat.
  ///
  /// In en, this message translates to:
  /// **'Open chat'**
  String get memOpenChat;

  /// No description provided for @memDelete.
  ///
  /// In en, this message translates to:
  /// **'Delete memory'**
  String get memDelete;

  /// No description provided for @memDeleteTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete this memory?'**
  String get memDeleteTitle;

  /// No description provided for @memDeleteMessage.
  ///
  /// In en, this message translates to:
  /// **'Cortex will not use this memory again. You cannot undo this.'**
  String get memDeleteMessage;

  /// No description provided for @memConnChat.
  ///
  /// In en, this message translates to:
  /// **'From the chat {label}'**
  String memConnChat(String label);

  /// No description provided for @memConnFile.
  ///
  /// In en, this message translates to:
  /// **'From the file {label}'**
  String memConnFile(String label);

  /// No description provided for @memConnPerson.
  ///
  /// In en, this message translates to:
  /// **'Mentions {label}'**
  String memConnPerson(String label);

  /// No description provided for @memConnTopic.
  ///
  /// In en, this message translates to:
  /// **'Topic: {label}'**
  String memConnTopic(String label);

  /// No description provided for @memConnSupersedes.
  ///
  /// In en, this message translates to:
  /// **'Replaces {label}'**
  String memConnSupersedes(String label);

  /// No description provided for @memConnCorrects.
  ///
  /// In en, this message translates to:
  /// **'Corrects {label}'**
  String memConnCorrects(String label);

  /// No description provided for @memConnDerived.
  ///
  /// In en, this message translates to:
  /// **'Comes from {label}'**
  String memConnDerived(String label);

  /// No description provided for @memConnSupports.
  ///
  /// In en, this message translates to:
  /// **'Supports {label}'**
  String memConnSupports(String label);

  /// No description provided for @memConnContradicts.
  ///
  /// In en, this message translates to:
  /// **'Contradicts {label}'**
  String memConnContradicts(String label);

  /// No description provided for @memConnPartOf.
  ///
  /// In en, this message translates to:
  /// **'Part of {label}'**
  String memConnPartOf(String label);

  /// No description provided for @memConnRelated.
  ///
  /// In en, this message translates to:
  /// **'Related to {label}'**
  String memConnRelated(String label);

  /// No description provided for @memConnSameTitle.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 other memory has the same title} other{{count} other memories have the same title}}'**
  String memConnSameTitle(int count);

  /// No description provided for @memEmpty.
  ///
  /// In en, this message translates to:
  /// **'Cortex has no memories yet. Memories are saved when you chat with memory on.'**
  String get memEmpty;

  /// No description provided for @memStartChat.
  ///
  /// In en, this message translates to:
  /// **'Start a chat'**
  String get memStartChat;

  /// No description provided for @memTruncated.
  ///
  /// In en, this message translates to:
  /// **'Showing the newest 2000 memories'**
  String get memTruncated;

  /// No description provided for @memNoResults.
  ///
  /// In en, this message translates to:
  /// **'No memories match these filters.'**
  String get memNoResults;

  /// No description provided for @memLoadMore.
  ///
  /// In en, this message translates to:
  /// **'Show more'**
  String get memLoadMore;

  /// No description provided for @memTypeConversation.
  ///
  /// In en, this message translates to:
  /// **'Conversation'**
  String get memTypeConversation;

  /// No description provided for @memTypeNote.
  ///
  /// In en, this message translates to:
  /// **'Saved note'**
  String get memTypeNote;

  /// No description provided for @memTypeFile.
  ///
  /// In en, this message translates to:
  /// **'File'**
  String get memTypeFile;

  /// No description provided for @memDetails.
  ///
  /// In en, this message translates to:
  /// **'Memory details'**
  String get memDetails;

  /// No description provided for @memChats.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 chat} other{{count} chats}}'**
  String memChats(int count);

  /// No description provided for @memFiles.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 file} other{{count} files}}'**
  String memFiles(int count);

  /// No description provided for @memPeople.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 person} other{{count} people}}'**
  String memPeople(int count);

  /// No description provided for @personaPeople.
  ///
  /// In en, this message translates to:
  /// **'People'**
  String get personaPeople;

  /// No description provided for @personaBots.
  ///
  /// In en, this message translates to:
  /// **'Bots'**
  String get personaBots;

  /// No description provided for @personaUsedIn.
  ///
  /// In en, this message translates to:
  /// **'Used in'**
  String get personaUsedIn;

  /// No description provided for @personaMentions.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{No memory mentions this persona yet.} =1{1 memory mentions this persona.} other{{count} memories mention this persona.}}'**
  String personaMentions(int count);

  /// No description provided for @personaEdit.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get personaEdit;

  /// No description provided for @personaSelect.
  ///
  /// In en, this message translates to:
  /// **'Select a persona to see the details.'**
  String get personaSelect;

  /// No description provided for @personaBack.
  ///
  /// In en, this message translates to:
  /// **'All personas'**
  String get personaBack;

  /// No description provided for @usageKindColumn.
  ///
  /// In en, this message translates to:
  /// **'Kind of answer'**
  String get usageKindColumn;

  /// No description provided for @inspectionAction.
  ///
  /// In en, this message translates to:
  /// **'Inspect answer'**
  String get inspectionAction;

  /// No description provided for @inspectionExit.
  ///
  /// In en, this message translates to:
  /// **'Exit inspection'**
  String get inspectionExit;

  /// No description provided for @inspectionAverage.
  ///
  /// In en, this message translates to:
  /// **'Average certainty'**
  String get inspectionAverage;

  /// No description provided for @inspectionLowest.
  ///
  /// In en, this message translates to:
  /// **'Lowest certainty'**
  String get inspectionLowest;

  /// No description provided for @inspectionForks.
  ///
  /// In en, this message translates to:
  /// **'Forks · next →'**
  String get inspectionForks;

  /// No description provided for @inspectionTokens.
  ///
  /// In en, this message translates to:
  /// **'Tokens'**
  String get inspectionTokens;

  /// No description provided for @inspectionInfo.
  ///
  /// In en, this message translates to:
  /// **'These values come from the probabilities the model recorded while writing this answer. Links show words that appeared earlier in the text. They are not the model\'s internal attention.'**
  String get inspectionInfo;

  /// No description provided for @inspectionHint.
  ///
  /// In en, this message translates to:
  /// **'Move the pointer over the text'**
  String get inspectionHint;

  /// No description provided for @inspectionHintTouch.
  ///
  /// In en, this message translates to:
  /// **'Drag your finger over the text'**
  String get inspectionHintTouch;

  /// No description provided for @inspectionLoading.
  ///
  /// In en, this message translates to:
  /// **'Loading recorded predictions…'**
  String get inspectionLoading;

  /// No description provided for @inspectionReadFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not load prediction data.'**
  String get inspectionReadFailed;

  /// No description provided for @inspectionNoData.
  ///
  /// In en, this message translates to:
  /// **'No prediction data was recorded for this answer.'**
  String get inspectionNoData;

  /// No description provided for @inspectionUnsupported.
  ///
  /// In en, this message translates to:
  /// **'This model did not provide prediction data.'**
  String get inspectionUnsupported;

  /// No description provided for @inspectionUnverified.
  ///
  /// In en, this message translates to:
  /// **'Prediction data could not be verified.'**
  String get inspectionUnverified;

  /// No description provided for @inspectionCursorLabel.
  ///
  /// In en, this message translates to:
  /// **'Answer cursor'**
  String get inspectionCursorLabel;

  /// No description provided for @inspectionCursorValue.
  ///
  /// In en, this message translates to:
  /// **'{word}, certainty {value}'**
  String inspectionCursorValue(String word, String value);

  /// No description provided for @inspectionRailLine.
  ///
  /// In en, this message translates to:
  /// **'line'**
  String get inspectionRailLine;

  /// No description provided for @inspectionRailTokens.
  ///
  /// In en, this message translates to:
  /// **'tokens'**
  String get inspectionRailTokens;

  /// No description provided for @inspectionRailCertainty.
  ///
  /// In en, this message translates to:
  /// **'certainty'**
  String get inspectionRailCertainty;

  /// No description provided for @inspectionLineTip.
  ///
  /// In en, this message translates to:
  /// **'Line {line} · certainty {value} · lowest: “{word}” {lowest}{forks, plural, =0{} =1{ · 1 fork} other{ · {forks} forks}}'**
  String inspectionLineTip(
    int line,
    String value,
    String word,
    String lowest,
    num forks,
  );

  /// No description provided for @inspectionChose.
  ///
  /// In en, this message translates to:
  /// **'The model chose “{word}” with {value}.'**
  String inspectionChose(String word, String value);

  /// No description provided for @inspectionInstead.
  ///
  /// In en, this message translates to:
  /// **'Instead of “{word}” ({value}), the model also considered “{other}” with {otherValue}.'**
  String inspectionInstead(
    String word,
    String value,
    String other,
    String otherValue,
  );

  /// No description provided for @inspectionRest.
  ///
  /// In en, this message translates to:
  /// **'Other options add up to {value}.'**
  String inspectionRest(String value);

  /// No description provided for @inspectionFork.
  ///
  /// In en, this message translates to:
  /// **'Fork: the second option was close'**
  String get inspectionFork;

  /// No description provided for @inspectionChosenTag.
  ///
  /// In en, this message translates to:
  /// **'chosen'**
  String get inspectionChosenTag;

  /// No description provided for @inspectionRadarLabel.
  ///
  /// In en, this message translates to:
  /// **'Recorded alternatives'**
  String get inspectionRadarLabel;

  /// No description provided for @inspectionContinue.
  ///
  /// In en, this message translates to:
  /// **'Continue with “{word}”'**
  String inspectionContinue(String word);

  /// No description provided for @inspectionContinued.
  ///
  /// In en, this message translates to:
  /// **'Continued from “{word}”'**
  String inspectionContinued(String word);

  /// No description provided for @remoteSessionsTitle.
  ///
  /// In en, this message translates to:
  /// **'Remote sessions'**
  String get remoteSessionsTitle;

  /// No description provided for @remoteSessionsDescription.
  ///
  /// In en, this message translates to:
  /// **'Control CLI sessions connected to your Asodya account.'**
  String get remoteSessionsDescription;

  /// No description provided for @remoteRefresh.
  ///
  /// In en, this message translates to:
  /// **'Refresh sessions'**
  String get remoteRefresh;

  /// No description provided for @remoteNoSessionsTitle.
  ///
  /// In en, this message translates to:
  /// **'No CLI sessions yet'**
  String get remoteNoSessionsTitle;

  /// No description provided for @remoteNoSessionsBody.
  ///
  /// In en, this message translates to:
  /// **'Turn on remote control in Cortex CLI to see a session here.'**
  String get remoteNoSessionsBody;

  /// No description provided for @remoteSelectSessionTitle.
  ///
  /// In en, this message translates to:
  /// **'Select a CLI session'**
  String get remoteSelectSessionTitle;

  /// No description provided for @remoteSelectSessionBody.
  ///
  /// In en, this message translates to:
  /// **'Choose a session on the left to view progress and send prompts.'**
  String get remoteSelectSessionBody;

  /// No description provided for @remoteOpenSession.
  ///
  /// In en, this message translates to:
  /// **'Open session'**
  String get remoteOpenSession;

  /// No description provided for @remoteOnline.
  ///
  /// In en, this message translates to:
  /// **'Online'**
  String get remoteOnline;

  /// No description provided for @remoteOffline.
  ///
  /// In en, this message translates to:
  /// **'Offline'**
  String get remoteOffline;

  /// No description provided for @remoteLastSeen.
  ///
  /// In en, this message translates to:
  /// **'Last seen {time}'**
  String remoteLastSeen(String time);

  /// No description provided for @remoteBackToSessions.
  ///
  /// In en, this message translates to:
  /// **'All sessions'**
  String get remoteBackToSessions;

  /// No description provided for @remoteProgress.
  ///
  /// In en, this message translates to:
  /// **'Progress'**
  String get remoteProgress;

  /// No description provided for @remoteAnswer.
  ///
  /// In en, this message translates to:
  /// **'Answer'**
  String get remoteAnswer;

  /// No description provided for @remoteApprovals.
  ///
  /// In en, this message translates to:
  /// **'Approval requests'**
  String get remoteApprovals;

  /// No description provided for @remoteApprovalDescription.
  ///
  /// In en, this message translates to:
  /// **'Choose whether the CLI may continue with this action.'**
  String get remoteApprovalDescription;

  /// No description provided for @remoteApprove.
  ///
  /// In en, this message translates to:
  /// **'Approve'**
  String get remoteApprove;

  /// No description provided for @remoteDeny.
  ///
  /// In en, this message translates to:
  /// **'Deny'**
  String get remoteDeny;

  /// No description provided for @remoteNoApprovals.
  ///
  /// In en, this message translates to:
  /// **'No pending approvals'**
  String get remoteNoApprovals;

  /// No description provided for @remotePromptHint.
  ///
  /// In en, this message translates to:
  /// **'Message this session'**
  String get remotePromptHint;

  /// No description provided for @remoteSendPrompt.
  ///
  /// In en, this message translates to:
  /// **'Send prompt'**
  String get remoteSendPrompt;

  /// No description provided for @remoteAttachImage.
  ///
  /// In en, this message translates to:
  /// **'Attach image'**
  String get remoteAttachImage;

  /// No description provided for @remoteRemoveAttachment.
  ///
  /// In en, this message translates to:
  /// **'Remove {name}'**
  String remoteRemoveAttachment(String name);

  /// No description provided for @remoteCancelTurn.
  ///
  /// In en, this message translates to:
  /// **'Cancel turn'**
  String get remoteCancelTurn;

  /// No description provided for @remoteCancelPending.
  ///
  /// In en, this message translates to:
  /// **'Cancellation requested; waiting for CLI status.'**
  String get remoteCancelPending;

  /// No description provided for @remoteCancelled.
  ///
  /// In en, this message translates to:
  /// **'Turn cancelled.'**
  String get remoteCancelled;

  /// No description provided for @remotePromptSent.
  ///
  /// In en, this message translates to:
  /// **'Prompt sent to the CLI session.'**
  String get remotePromptSent;

  /// No description provided for @remotePromptQueued.
  ///
  /// In en, this message translates to:
  /// **'Prompt queued. The CLI session is offline.'**
  String get remotePromptQueued;

  /// No description provided for @remoteCommandExpired.
  ///
  /// In en, this message translates to:
  /// **'The command expired before the CLI received it.'**
  String get remoteCommandExpired;

  /// No description provided for @remoteReconnecting.
  ///
  /// In en, this message translates to:
  /// **'Reconnecting to the event stream…'**
  String get remoteReconnecting;

  /// No description provided for @remoteSessionExpired.
  ///
  /// In en, this message translates to:
  /// **'This session is no longer available.'**
  String get remoteSessionExpired;

  /// No description provided for @remoteRequestFailed.
  ///
  /// In en, this message translates to:
  /// **'The request failed. Check your connection and try again.'**
  String get remoteRequestFailed;

  /// No description provided for @remotePreparingImage.
  ///
  /// In en, this message translates to:
  /// **'Uploading selected image…'**
  String get remotePreparingImage;

  /// No description provided for @remoteNoEvents.
  ///
  /// In en, this message translates to:
  /// **'Progress and answers will appear here.'**
  String get remoteNoEvents;

  /// No description provided for @remoteArtifact.
  ///
  /// In en, this message translates to:
  /// **'Session file: {name}'**
  String remoteArtifact(String name);

  /// No description provided for @remoteArtifactPreview.
  ///
  /// In en, this message translates to:
  /// **'Preview image'**
  String get remoteArtifactPreview;

  /// No description provided for @remoteArtifactExpand.
  ///
  /// In en, this message translates to:
  /// **'View image larger'**
  String get remoteArtifactExpand;

  /// No description provided for @remoteArtifactExpired.
  ///
  /// In en, this message translates to:
  /// **'This file is no longer available.'**
  String get remoteArtifactExpired;

  /// No description provided for @remoteArtifactMissingFile.
  ///
  /// In en, this message translates to:
  /// **'Image preview is unavailable because this event has no saved file reference.'**
  String get remoteArtifactMissingFile;

  /// No description provided for @remoteArtifactNotImage.
  ///
  /// In en, this message translates to:
  /// **'This file is not a supported image.'**
  String get remoteArtifactNotImage;

  /// No description provided for @remoteArtifactTooLarge.
  ///
  /// In en, this message translates to:
  /// **'This image is too large to preview.'**
  String get remoteArtifactTooLarge;

  /// No description provided for @remoteTurnWaiting.
  ///
  /// In en, this message translates to:
  /// **'Waiting for the CLI'**
  String get remoteTurnWaiting;

  /// No description provided for @remoteTurnPrompt.
  ///
  /// In en, this message translates to:
  /// **'Prompt'**
  String get remoteTurnPrompt;

  /// No description provided for @remoteTurnRunning.
  ///
  /// In en, this message translates to:
  /// **'Working'**
  String get remoteTurnRunning;

  /// No description provided for @remoteTurnComplete.
  ///
  /// In en, this message translates to:
  /// **'Completed'**
  String get remoteTurnComplete;

  /// No description provided for @remoteTurnIncomplete.
  ///
  /// In en, this message translates to:
  /// **'The CLI stream ended before it reported a result.'**
  String get remoteTurnIncomplete;

  /// No description provided for @remoteTurnNotActive.
  ///
  /// In en, this message translates to:
  /// **'The CLI is no longer running this turn. Its final result is unavailable.'**
  String get remoteTurnNotActive;

  /// No description provided for @remoteCancelStatusUnknown.
  ///
  /// In en, this message translates to:
  /// **'Could not confirm cancellation. Try cancelling again.'**
  String get remoteCancelStatusUnknown;

  /// No description provided for @remoteTurnStatusUnknown.
  ///
  /// In en, this message translates to:
  /// **'Status unknown'**
  String get remoteTurnStatusUnknown;

  /// No description provided for @remoteTurnFailed.
  ///
  /// In en, this message translates to:
  /// **'The CLI could not complete this turn.'**
  String get remoteTurnFailed;

  /// No description provided for @remoteTurnProgressNotice.
  ///
  /// In en, this message translates to:
  /// **'Notice {number}'**
  String remoteTurnProgressNotice(int number);

  /// No description provided for @remoteProgressCommandReceived.
  ///
  /// In en, this message translates to:
  /// **'The CLI received the command.'**
  String get remoteProgressCommandReceived;

  /// No description provided for @remoteProgressActionCancelled.
  ///
  /// In en, this message translates to:
  /// **'An action was cancelled.'**
  String get remoteProgressActionCancelled;

  /// No description provided for @remoteProgressCancelRequested.
  ///
  /// In en, this message translates to:
  /// **'Cancellation requested.'**
  String get remoteProgressCancelRequested;

  /// No description provided for @remoteProgressCancelFailed.
  ///
  /// In en, this message translates to:
  /// **'Cancellation failed.'**
  String get remoteProgressCancelFailed;

  /// No description provided for @remoteProgressCancelPending.
  ///
  /// In en, this message translates to:
  /// **'Cancellation is pending.'**
  String get remoteProgressCancelPending;

  /// No description provided for @heroDemoLabel.
  ///
  /// In en, this message translates to:
  /// **'Recorded example: real model data, no live call'**
  String get heroDemoLabel;

  /// No description provided for @heroDemoQuestion.
  ///
  /// In en, this message translates to:
  /// **'Write a two-sentence story about a girl named Mira who finds an old map under a fig tree.'**
  String get heroDemoQuestion;

  /// No description provided for @nativeWelcomeTitle.
  ///
  /// In en, this message translates to:
  /// **'Welcome to Cortex'**
  String get nativeWelcomeTitle;

  /// No description provided for @nativeWelcomeBody.
  ///
  /// In en, this message translates to:
  /// **'Chat and work with your memory and personas in one workspace.'**
  String get nativeWelcomeBody;

  /// No description provided for @nativeSignIn.
  ///
  /// In en, this message translates to:
  /// **'Sign in with your Asodya account'**
  String get nativeSignIn;

  /// No description provided for @nativeMatchCode.
  ///
  /// In en, this message translates to:
  /// **'Confirm this code on the browser sign-in page'**
  String get nativeMatchCode;

  /// No description provided for @nativeBrowserOpened.
  ///
  /// In en, this message translates to:
  /// **'Finish signing in in your browser, then return here.'**
  String get nativeBrowserOpened;

  /// No description provided for @nativeFinishLogin.
  ///
  /// In en, this message translates to:
  /// **'Finish login'**
  String get nativeFinishLogin;

  /// No description provided for @nativeCancelLogin.
  ///
  /// In en, this message translates to:
  /// **'Cancel login'**
  String get nativeCancelLogin;

  /// No description provided for @nativeLoginChecking.
  ///
  /// In en, this message translates to:
  /// **'Checking login status…'**
  String get nativeLoginChecking;

  /// No description provided for @nativeLoginNotFinished.
  ///
  /// In en, this message translates to:
  /// **'Login is not finished yet. Complete it in the browser, then check again.'**
  String get nativeLoginNotFinished;

  /// No description provided for @nativeLoginExpired.
  ///
  /// In en, this message translates to:
  /// **'This login expired. Start again.'**
  String get nativeLoginExpired;

  /// No description provided for @nativeLoginRefused.
  ///
  /// In en, this message translates to:
  /// **'Login refused because the browser and app are on different networks. Start again on the same network.'**
  String get nativeLoginRefused;

  /// No description provided for @nativeLoginCancelled.
  ///
  /// In en, this message translates to:
  /// **'This login was cancelled. Start again when ready.'**
  String get nativeLoginCancelled;

  /// No description provided for @nativeLoginUsed.
  ///
  /// In en, this message translates to:
  /// **'This login cannot be used again. Start again.'**
  String get nativeLoginUsed;

  /// No description provided for @nativeLoginError.
  ///
  /// In en, this message translates to:
  /// **'Could not finish login. Check your connection and try again.'**
  String get nativeLoginError;

  /// No description provided for @nativeLoginStartError.
  ///
  /// In en, this message translates to:
  /// **'Could not open sign-in. Please try again.'**
  String get nativeLoginStartError;

  /// No description provided for @nativeLoggedIn.
  ///
  /// In en, this message translates to:
  /// **'Logged in'**
  String get nativeLoggedIn;

  /// No description provided for @nativeLoggedInFrom.
  ///
  /// In en, this message translates to:
  /// **'Logged in from {location}'**
  String nativeLoggedInFrom(String location);

  /// No description provided for @voiceStart.
  ///
  /// In en, this message translates to:
  /// **'Dictate a message'**
  String get voiceStart;

  /// No description provided for @voiceStop.
  ///
  /// In en, this message translates to:
  /// **'Stop recording'**
  String get voiceStop;

  /// No description provided for @voiceCancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel voice input'**
  String get voiceCancel;

  /// No description provided for @voiceRecording.
  ///
  /// In en, this message translates to:
  /// **'Recording'**
  String get voiceRecording;

  /// No description provided for @voiceTranscribing.
  ///
  /// In en, this message translates to:
  /// **'Transcribing'**
  String get voiceTranscribing;

  /// No description provided for @voicePermission.
  ///
  /// In en, this message translates to:
  /// **'Allow microphone access to record your voice.'**
  String get voicePermission;

  /// No description provided for @voiceSettings.
  ///
  /// In en, this message translates to:
  /// **'Allow microphone access in Android Settings.'**
  String get voiceSettings;

  /// No description provided for @voiceCaptureFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not record audio. Try again.'**
  String get voiceCaptureFailed;

  /// No description provided for @voiceTranscriptionFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not transcribe this recording. Retry or record again.'**
  String get voiceTranscriptionFailed;

  /// No description provided for @voiceTranscriptReady.
  ///
  /// In en, this message translates to:
  /// **'Voice added to your draft. Review it before sending.'**
  String get voiceTranscriptReady;

  /// No description provided for @remoteHistoryTitle.
  ///
  /// In en, this message translates to:
  /// **'CLI conversations'**
  String get remoteHistoryTitle;

  /// No description provided for @remoteActiveSessions.
  ///
  /// In en, this message translates to:
  /// **'Devices'**
  String get remoteActiveSessions;

  /// No description provided for @remoteHistoryOlder.
  ///
  /// In en, this message translates to:
  /// **'Load earlier messages'**
  String get remoteHistoryOlder;

  /// No description provided for @remoteHistoryFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not load conversation history.'**
  String get remoteHistoryFailed;

  /// No description provided for @remoteHistoryReadOnly.
  ///
  /// In en, this message translates to:
  /// **'Start or resume this conversation in Cortex CLI to control it from this device.'**
  String get remoteHistoryReadOnly;

  /// No description provided for @remoteCopyResumeCommand.
  ///
  /// In en, this message translates to:
  /// **'Copy resume command'**
  String get remoteCopyResumeCommand;

  /// No description provided for @remoteHistoryLoading.
  ///
  /// In en, this message translates to:
  /// **'Loading conversation…'**
  String get remoteHistoryLoading;

  /// No description provided for @remoteTranscriptUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Live answer unavailable. Retry to reconnect.'**
  String get remoteTranscriptUnavailable;

  /// No description provided for @remotePromptStatusUnknown.
  ///
  /// In en, this message translates to:
  /// **'Could not confirm delivery. Check the conversation before sending again.'**
  String get remotePromptStatusUnknown;

  /// No description provided for @remoteChooseConversation.
  ///
  /// In en, this message translates to:
  /// **'Choose a conversation'**
  String get remoteChooseConversation;

  /// No description provided for @remoteChooseConversationBody.
  ///
  /// In en, this message translates to:
  /// **'Open a saved CLI conversation or a connected device.'**
  String get remoteChooseConversationBody;

  /// No description provided for @remoteResumeOnDevice.
  ///
  /// In en, this message translates to:
  /// **'Resume on a device'**
  String get remoteResumeOnDevice;

  /// No description provided for @remoteResuming.
  ///
  /// In en, this message translates to:
  /// **'Resuming conversation…'**
  String get remoteResuming;

  /// No description provided for @remoteResumeUnsupported.
  ///
  /// In en, this message translates to:
  /// **'Update Cortex CLI on this device to resume from your phone.'**
  String get remoteResumeUnsupported;

  /// No description provided for @remoteResumeBusy.
  ///
  /// In en, this message translates to:
  /// **'This CLI is working. Wait for the current turn before resuming another conversation.'**
  String get remoteResumeBusy;

  /// No description provided for @remoteShowWork.
  ///
  /// In en, this message translates to:
  /// **'Show work'**
  String get remoteShowWork;

  /// No description provided for @remoteHideWork.
  ///
  /// In en, this message translates to:
  /// **'Hide work'**
  String get remoteHideWork;

  /// No description provided for @remoteConversationDeletedNotice.
  ///
  /// In en, this message translates to:
  /// **'Conversation deleted from another device.'**
  String get remoteConversationDeletedNotice;

  /// No description provided for @composerMaxFilesNotice.
  ///
  /// In en, this message translates to:
  /// **'You can attach up to 10 files per message.'**
  String get composerMaxFilesNotice;

  /// No description provided for @effortLabel.
  ///
  /// In en, this message translates to:
  /// **'Effort'**
  String get effortLabel;

  /// No description provided for @effortLow.
  ///
  /// In en, this message translates to:
  /// **'Low'**
  String get effortLow;

  /// No description provided for @effortMedium.
  ///
  /// In en, this message translates to:
  /// **'Medium'**
  String get effortMedium;

  /// No description provided for @effortHigh.
  ///
  /// In en, this message translates to:
  /// **'High'**
  String get effortHigh;

  /// No description provided for @memoryScopeOff.
  ///
  /// In en, this message translates to:
  /// **'Off'**
  String get memoryScopeOff;

  /// No description provided for @memoryScopeLocal.
  ///
  /// In en, this message translates to:
  /// **'This chat'**
  String get memoryScopeLocal;

  /// No description provided for @memoryScopeGlobal.
  ///
  /// In en, this message translates to:
  /// **'All memory'**
  String get memoryScopeGlobal;

  /// No description provided for @settingDefaultMark.
  ///
  /// In en, this message translates to:
  /// **'{choice} (default)'**
  String settingDefaultMark(String choice);

  /// No description provided for @useAccountDefaults.
  ///
  /// In en, this message translates to:
  /// **'Use account defaults'**
  String get useAccountDefaults;

  /// No description provided for @chatSettingsNotSaved.
  ///
  /// In en, this message translates to:
  /// **'The chat settings were not saved. Change the setting again to retry.'**
  String get chatSettingsNotSaved;

  /// No description provided for @settingsChats.
  ///
  /// In en, this message translates to:
  /// **'Chats'**
  String get settingsChats;

  /// No description provided for @chatDefaultsTitle.
  ///
  /// In en, this message translates to:
  /// **'Defaults for new chats'**
  String get chatDefaultsTitle;

  /// No description provided for @chatDefaultsIntro.
  ///
  /// In en, this message translates to:
  /// **'A new chat starts with these settings. In a chat, the Options menu changes the settings of that chat only.'**
  String get chatDefaultsIntro;

  /// No description provided for @chatDefaultsEffortHint.
  ///
  /// In en, this message translates to:
  /// **'Low answers fast. High plans, checks and reads more sources.'**
  String get chatDefaultsEffortHint;

  /// No description provided for @chatDefaultsMemoryHint.
  ///
  /// In en, this message translates to:
  /// **'This chat searches only the memories of the chat. All memory searches every chat.'**
  String get chatDefaultsMemoryHint;

  /// No description provided for @chatDefaultsWebHint.
  ///
  /// In en, this message translates to:
  /// **'Off answers without the internet. Medium and deep read more pages.'**
  String get chatDefaultsWebHint;

  /// No description provided for @chatDefaultsThinkingHint.
  ///
  /// In en, this message translates to:
  /// **'Shows the thinking steps before the final answer.'**
  String get chatDefaultsThinkingHint;

  /// No description provided for @chatDefaultsCliUpdateHint.
  ///
  /// In en, this message translates to:
  /// **'Cortex CLI installs a new release when it starts.'**
  String get chatDefaultsCliUpdateHint;

  /// No description provided for @cliAutoUpdate.
  ///
  /// In en, this message translates to:
  /// **'CLI automatic updates'**
  String get cliAutoUpdate;

  /// No description provided for @chatDefaultsLoadFailed.
  ///
  /// In en, this message translates to:
  /// **'The chat defaults could not be loaded.'**
  String get chatDefaultsLoadFailed;

  /// No description provided for @chatDefaultsSaveFailed.
  ///
  /// In en, this message translates to:
  /// **'The change was not saved. Try again.'**
  String get chatDefaultsSaveFailed;

  /// No description provided for @nativeStorageUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Secure sign-in storage is unavailable. Retry.'**
  String get nativeStorageUnavailable;

  /// No description provided for @nativeRestoreUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Could not restore saved sign-in. Retry or discard the saved sign-in.'**
  String get nativeRestoreUnavailable;

  /// No description provided for @nativeRestoreRetry.
  ///
  /// In en, this message translates to:
  /// **'Retry sign-in setup'**
  String get nativeRestoreRetry;

  /// No description provided for @nativeRestoreDiscard.
  ///
  /// In en, this message translates to:
  /// **'Discard saved sign-in'**
  String get nativeRestoreDiscard;

  /// No description provided for @appleInstallTitle.
  ///
  /// In en, this message translates to:
  /// **'Cortex for Mac, iPhone and iPad'**
  String get appleInstallTitle;

  /// No description provided for @appleInstallDetail.
  ///
  /// In en, this message translates to:
  /// **'Download Cortex for your device.'**
  String get appleInstallDetail;

  /// No description provided for @appleSiliconMac.
  ///
  /// In en, this message translates to:
  /// **'Mac with Apple silicon'**
  String get appleSiliconMac;

  /// No description provided for @appleIntelMac.
  ///
  /// In en, this message translates to:
  /// **'Mac with Intel processor'**
  String get appleIntelMac;

  /// No description provided for @applePhoneTablet.
  ///
  /// In en, this message translates to:
  /// **'iPhone and iPad'**
  String get applePhoneTablet;

  /// No description provided for @appleChecking.
  ///
  /// In en, this message translates to:
  /// **'Checking Apple releases…'**
  String get appleChecking;

  /// No description provided for @appleNotAvailable.
  ///
  /// In en, this message translates to:
  /// **'No verified installable release is available yet.'**
  String get appleNotAvailable;

  /// No description provided for @appleCheckFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not check release availability. Retry.'**
  String get appleCheckFailed;

  /// No description provided for @appleDownloadMac.
  ///
  /// In en, this message translates to:
  /// **'Download for macOS'**
  String get appleDownloadMac;

  /// No description provided for @appleAppStore.
  ///
  /// In en, this message translates to:
  /// **'View in App Store'**
  String get appleAppStore;

  /// No description provided for @appleTestflight.
  ///
  /// In en, this message translates to:
  /// **'Install beta with TestFlight'**
  String get appleTestflight;

  /// No description provided for @appleOpenFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not open the installation link. Try again.'**
  String get appleOpenFailed;

  /// No description provided for @downloads.
  ///
  /// In en, this message translates to:
  /// **'Downloads'**
  String get downloads;

  /// No description provided for @appleIphone.
  ///
  /// In en, this message translates to:
  /// **'iPhone / iOS'**
  String get appleIphone;

  /// No description provided for @appleIpad.
  ///
  /// In en, this message translates to:
  /// **'iPad / iPadOS'**
  String get appleIpad;

  /// No description provided for @cliBinaryDownloads.
  ///
  /// In en, this message translates to:
  /// **'Download CLI archive'**
  String get cliBinaryDownloads;

  /// No description provided for @appleMacGraphical.
  ///
  /// In en, this message translates to:
  /// **'Cortex graphical app'**
  String get appleMacGraphical;

  /// No description provided for @appleManualIpa.
  ///
  /// In en, this message translates to:
  /// **'Download IPA (manual installation)'**
  String get appleManualIpa;

  /// No description provided for @appleHowToInstall.
  ///
  /// In en, this message translates to:
  /// **'How to install'**
  String get appleHowToInstall;

  /// No description provided for @appleManualIosStatus.
  ///
  /// In en, this message translates to:
  /// **'Manual IPA for iPhone and iPad. Sign with your own Apple ID using AltServer on a computer.'**
  String get appleManualIosStatus;

  /// No description provided for @appleMacDevelopmentDownload.
  ///
  /// In en, this message translates to:
  /// **'Download development ZIP'**
  String get appleMacDevelopmentDownload;

  /// No description provided for @appleMacDevelopmentStatus.
  ///
  /// In en, this message translates to:
  /// **'Owner-tested development app. Not notarized; normal macOS security checks apply.'**
  String get appleMacDevelopmentStatus;

  /// No description provided for @appleOfficialChannel.
  ///
  /// In en, this message translates to:
  /// **'Official verified channel'**
  String get appleOfficialChannel;

  /// No description provided for @appleOfficialUnavailable.
  ///
  /// In en, this message translates to:
  /// **'An official verified channel is not available yet.'**
  String get appleOfficialUnavailable;

  /// No description provided for @appleManualGuideTitle.
  ///
  /// In en, this message translates to:
  /// **'Install the IPA on iPhone or iPad'**
  String get appleManualGuideTitle;

  /// No description provided for @appleManualGuideSteps.
  ///
  /// In en, this message translates to:
  /// **'1. Download the IPA and install AltServer on your Mac or Windows computer.\n\n2. Connect your unlocked iPhone or iPad by USB and approve the normal device trust prompts.\n\n3. In AltServer, hold Option (Mac) or Shift (Windows), choose “Sideload .ipa…”, select the IPA and sign with your own Apple ID. Enter Apple credentials only in AltServer.'**
  String get appleManualGuideSteps;

  /// No description provided for @appleManualGuideExpiry.
  ///
  /// In en, this message translates to:
  /// **'Free Apple profiles expire after 7 days. Reinstall or refresh with AltServer before expiry. Follow Apple and AltStore’s normal authorization instructions.'**
  String get appleManualGuideExpiry;

  /// No description provided for @appleAltserverMac.
  ///
  /// In en, this message translates to:
  /// **'AltServer instructions for macOS'**
  String get appleAltserverMac;

  /// No description provided for @appleAltserverWindows.
  ///
  /// In en, this message translates to:
  /// **'AltServer instructions for Windows'**
  String get appleAltserverWindows;

  /// No description provided for @appleDownloadIpad.
  ///
  /// In en, this message translates to:
  /// **'Download for iPad'**
  String get appleDownloadIpad;

  /// No description provided for @appleDownloadIphone.
  ///
  /// In en, this message translates to:
  /// **'Download for iPhone'**
  String get appleDownloadIphone;

  /// No description provided for @downloadApp.
  ///
  /// In en, this message translates to:
  /// **'Download app'**
  String get downloadApp;

  /// No description provided for @desktopUpdateCheck.
  ///
  /// In en, this message translates to:
  /// **'Check for updates'**
  String get desktopUpdateCheck;

  /// No description provided for @desktopUpdateChecking.
  ///
  /// In en, this message translates to:
  /// **'Checking for updates…'**
  String get desktopUpdateChecking;

  /// No description provided for @desktopUpdateCurrent.
  ///
  /// In en, this message translates to:
  /// **'Cortex is up to date.'**
  String get desktopUpdateCurrent;

  /// No description provided for @desktopUpdateUnknown.
  ///
  /// In en, this message translates to:
  /// **'The installed Cortex version could not be identified.'**
  String get desktopUpdateUnknown;

  /// No description provided for @desktopUpdateUnavailable.
  ///
  /// In en, this message translates to:
  /// **'No desktop release is available for this device.'**
  String get desktopUpdateUnavailable;

  /// No description provided for @desktopUpdateCheckFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not check for an update. Try again.'**
  String get desktopUpdateCheckFailed;

  /// No description provided for @desktopUpdateAvailable.
  ///
  /// In en, this message translates to:
  /// **'Cortex {version} is available.'**
  String desktopUpdateAvailable(String version);

  /// No description provided for @desktopUpdateWorking.
  ///
  /// In en, this message translates to:
  /// **'Getting the desktop update…'**
  String get desktopUpdateWorking;

  /// No description provided for @desktopUpdateRestartHelp.
  ///
  /// In en, this message translates to:
  /// **'Save any unsent drafts before installing. Cortex will restart.'**
  String get desktopUpdateRestartHelp;

  /// No description provided for @desktopUpdateMacHelp.
  ///
  /// In en, this message translates to:
  /// **'Download the Mac development package. Quit Cortex before replacing the app in Applications.'**
  String get desktopUpdateMacHelp;

  /// No description provided for @desktopUpdateLinuxHelp.
  ///
  /// In en, this message translates to:
  /// **'Download the desktop package. Install with the Cortex Desktop installer to enable in-app updates.'**
  String get desktopUpdateLinuxHelp;

  /// No description provided for @desktopUpdateApplyFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not apply the update. Try again.'**
  String get desktopUpdateApplyFailed;

  /// No description provided for @desktopUpdateInstall.
  ///
  /// In en, this message translates to:
  /// **'Install and restart'**
  String get desktopUpdateInstall;

  /// No description provided for @desktopUpdateDownload.
  ///
  /// In en, this message translates to:
  /// **'Download update'**
  String get desktopUpdateDownload;

  /// No description provided for @overview.
  ///
  /// In en, this message translates to:
  /// **'Overview'**
  String get overview;

  /// No description provided for @about.
  ///
  /// In en, this message translates to:
  /// **'About'**
  String get about;

  /// No description provided for @contact.
  ///
  /// In en, this message translates to:
  /// **'Contact'**
  String get contact;

  /// No description provided for @support.
  ///
  /// In en, this message translates to:
  /// **'Support'**
  String get support;

  /// No description provided for @profile.
  ///
  /// In en, this message translates to:
  /// **'Profile'**
  String get profile;

  /// No description provided for @legalConsent.
  ///
  /// In en, this message translates to:
  /// **'Consent'**
  String get legalConsent;

  /// No description provided for @legalPrivacyShort.
  ///
  /// In en, this message translates to:
  /// **'Privacy'**
  String get legalPrivacyShort;

  /// No description provided for @legalTermsShort.
  ///
  /// In en, this message translates to:
  /// **'Terms'**
  String get legalTermsShort;

  /// No description provided for @featuresTab.
  ///
  /// In en, this message translates to:
  /// **'Features'**
  String get featuresTab;

  /// No description provided for @workflowTab.
  ///
  /// In en, this message translates to:
  /// **'Workflow'**
  String get workflowTab;

  /// No description provided for @onboardingSkip.
  ///
  /// In en, this message translates to:
  /// **'Skip'**
  String get onboardingSkip;

  /// No description provided for @onboardingNext.
  ///
  /// In en, this message translates to:
  /// **'Next'**
  String get onboardingNext;

  /// No description provided for @onboardingBack.
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get onboardingBack;

  /// No description provided for @onboardingStepLabel.
  ///
  /// In en, this message translates to:
  /// **'Step {current} of {total}'**
  String onboardingStepLabel(int current, int total);

  /// No description provided for @onboardingFeaturesTitle.
  ///
  /// In en, this message translates to:
  /// **'Memory, web research and thinking'**
  String get onboardingFeaturesTitle;

  /// No description provided for @onboardingFeaturesBody.
  ///
  /// In en, this message translates to:
  /// **'Search your scoped memories, verify answers with live web sources and inspect next-token predictions.'**
  String get onboardingFeaturesBody;

  /// No description provided for @onboardingLegalTitle.
  ///
  /// In en, this message translates to:
  /// **'Review and accept before signing in'**
  String get onboardingLegalTitle;

  /// No description provided for @onboardingLegalBody.
  ///
  /// In en, this message translates to:
  /// **'Accept the Terms of Service and Privacy Policy to continue with your Asodya account.'**
  String get onboardingLegalBody;

  /// No description provided for @onboardingAcceptTerms.
  ///
  /// In en, this message translates to:
  /// **'I accept the Terms of Service'**
  String get onboardingAcceptTerms;

  /// No description provided for @onboardingAcceptPrivacy.
  ///
  /// In en, this message translates to:
  /// **'I accept the Privacy Policy'**
  String get onboardingAcceptPrivacy;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'pt', 'th'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'pt':
      return AppLocalizationsPt();
    case 'th':
      return AppLocalizationsTh();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
