// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get logIn => 'Log in';

  @override
  String get legalTerms => 'Terms of Service';

  @override
  String get legalPrivacy => 'Privacy Policy';

  @override
  String get legalAcceptancePrompt =>
      'Review and accept the current documents.';

  @override
  String get legalRead => 'Read in full';

  @override
  String get legalAccept => 'Accept';

  @override
  String legalReadDocument(String document) {
    return 'Read $document in full';
  }

  @override
  String legalAcceptDocument(String document) {
    return 'Accept $document';
  }

  @override
  String get legalStatusChecking => 'Checking document acceptance';

  @override
  String get legalStatusUnavailable => 'Could not check document acceptance.';

  @override
  String get legalAcceptFailed =>
      'Could not save acceptance. Please try again.';

  @override
  String get legalRetry => 'Retry';

  @override
  String get logOut => 'Log out';

  @override
  String get newChat => 'New chat';

  @override
  String get temporaryChat => 'Temporary chat';

  @override
  String get chats => 'Chats';

  @override
  String get memory => 'Memory';

  @override
  String get personas => 'Personas';

  @override
  String get usage => 'Usage';

  @override
  String get timing => 'Timing';

  @override
  String get stats => 'Statistics';

  @override
  String get events => 'Events';

  @override
  String get newPersona => 'New persona';

  @override
  String get details => 'Details';

  @override
  String get close => 'Close';

  @override
  String get notFoundTitle => 'Page not found';

  @override
  String get notFoundMessage => 'This path or item does not exist.';

  @override
  String get goToChats => 'Go to chats';

  @override
  String get signingIn => 'Signing you in …';

  @override
  String get noChatsYet => 'No chats yet';

  @override
  String get output => 'Output';

  @override
  String get product => 'Product';

  @override
  String get howItWorks => 'How it works';

  @override
  String get engineering => 'Engineering';

  @override
  String get faq => 'FAQ';

  @override
  String get language => 'Language';

  @override
  String get themeSwitch => 'Theme';

  @override
  String get menu => 'Menu';

  @override
  String get heroLabel => 'AI chat workspace';

  @override
  String get heroTitle => 'Chat with your memory, files and the web';

  @override
  String get heroLead =>
      'Cortex answers with a local model and shows each step: memory, files, web sources and thinking.';

  @override
  String get startChat => 'Start a chat';

  @override
  String get heroInstallCli => 'Install the Cortex CLI';

  @override
  String get heroCopyCommand => 'Copy command';

  @override
  String get example => 'Example';

  @override
  String get demoMemoryPrompt => 'What did I decide about the usage balancer?';

  @override
  String get demoFastPrompt => 'What is the latest stable Rust version?';

  @override
  String get demoDeepPrompt =>
      'Compare SQLite and PostgreSQL for a small web app.';

  @override
  String get demoThinkPrompt =>
      'A train leaves at 09:40 and arrives at 13:05. How many minutes?';

  @override
  String get demoMemoryAnswer =>
      'You decided on a fair share per user over 24 hours, with a base weight of 1 for new users.';

  @override
  String get demoFastAnswer =>
      'The answer comes from the pages read now, and each source is listed below the answer.';

  @override
  String get demoDeepAnswer =>
      'For one small app with few writers, SQLite is simpler; for many writers at the same time, PostgreSQL is safer.';

  @override
  String get demoThinkAnswer => 'The trip takes 205 minutes.';

  @override
  String get demoReplay => 'Replay';

  @override
  String get stepSecurity => 'Security check OK';

  @override
  String get stepMemorySearch => 'Searching your memory';

  @override
  String get stepMemoriesFound => 'Memories found';

  @override
  String get stepQueries => 'Preparing search queries';

  @override
  String get stepWebSearch => 'Searching the web';

  @override
  String get stepPageRead => 'Reading the web page';

  @override
  String get stepThinking => 'Thinking step';

  @override
  String get stepAnswer => 'Writing the answer';

  @override
  String get sources => 'Sources';

  @override
  String get whatTitle => 'What it does';

  @override
  String get cliTitle => 'Cortex CLI: command-line tool';

  @override
  String get cliIntro =>
      'Command-line tool for Linux, macOS and native Android Termux. Choose your operating system and CPU architecture.';

  @override
  String get cliSourceTitle => 'Build from source';

  @override
  String get cliSourceDetail =>
      'Requires Rust 1.91.1 or newer with Cargo. These commands install cortex from its source checkout.';

  @override
  String get cliLinuxPrerequisite =>
      'Building from source on Linux also requires the ALSA and D-Bus development libraries and pkg-config. macOS uses Keychain.';

  @override
  String get cliSignIn =>
      'Sign in to Asodya in your browser with cortex login.';

  @override
  String get cliProviderNote =>
      'Asodya sign-in does not provide external AI provider access. Provider credentials are configured separately.';

  @override
  String get cliInstallTitle => 'Install with the release installer';

  @override
  String get cliInstallDetail =>
      'For Linux, macOS or native Termux on x86_64 or ARM64. This command installs the latest stable CLI release.';

  @override
  String get cliReleaseStatus =>
      'The CLI is available. The installer selects the latest stable release for your platform.';

  @override
  String get androidInstallTitle => 'Cortex Android app (APK)';

  @override
  String get androidInstallDetail =>
      'Install Cortex on Android phones and tablets.';

  @override
  String get androidReleaseStatus =>
      'The Android APK download link is unavailable. Try again later.';

  @override
  String get androidDownload => 'Download for Android';

  @override
  String get androidInstallHelp => 'Installation help';

  @override
  String get androidHelpTitle => 'Install Cortex on Android';

  @override
  String get androidHelpDetail =>
      'Download the signed APK from this page. Open the downloaded file and follow Android’s prompts. Keep Google Play Protect on. If Android asks to allow installs from your browser or files app, allow only the trusted app you used to download Cortex.';

  @override
  String get androidOfficialHelp => 'Android safety and install help';

  @override
  String get cliCopy => 'Copy commands';

  @override
  String get cliReadme => 'CLI README';

  @override
  String get cliReleases => 'Upstream CLI release page';

  @override
  String get whatMemory => 'Chat with memory';

  @override
  String get whatMemoryText =>
      'Cortex finds up to 5 of your memories that match the question and shows which ones it used.';

  @override
  String get whatWeb => 'Web research';

  @override
  String get whatWebText =>
      'Fast, medium or deep: more queries and more pages for harder questions, with every source shown.';

  @override
  String get whatFiles => 'Files';

  @override
  String get whatFilesText =>
      'PDF (with OCR for scanned pages), DOC and DOCX with tables, CSV, Markdown and text, audio and video up to 10 minutes, and images.';

  @override
  String get whatThinking => 'Thinking';

  @override
  String get whatThinkingText =>
      'Plan, work and check steps before the final answer, at most 2 rounds, and you can stop thinking at any time.';

  @override
  String get pipelineTitle => 'How one request works';

  @override
  String get stageAccept => 'Accept';

  @override
  String get stageGather => 'Gather';

  @override
  String get stageAssemble => 'Assemble';

  @override
  String get stageThink => 'Think';

  @override
  String get stageAnswer => 'Answer';

  @override
  String get stageSave => 'Save';

  @override
  String get stageAcceptText =>
      'Size and token checks, then the security check.';

  @override
  String get stageGatherText => 'Files, memory and web at the same time.';

  @override
  String get stageAssembleText =>
      'Fills the 8192-token context in a fixed order.';

  @override
  String get stageThinkText => 'Optional plan, work and check.';

  @override
  String get stageAnswerText => 'One model call, streamed token by token.';

  @override
  String get stageSaveText => 'History, memory, usage and the run record.';

  @override
  String get pipelineDescription =>
      'Diagram of the six stages of one request: Accept, Gather with files, memory and web in parallel, Assemble, Think, Answer and Save.';

  @override
  String get pause => 'Pause';

  @override
  String get play => 'Play';

  @override
  String get memoryTitle => 'Memory with Hippocampus';

  @override
  String get memoryScope =>
      'Every memory has a scope: workspace, app and user. A search never leaves the scope.';

  @override
  String get memorySearch =>
      'Word search and semantic search are merged with Reciprocal Rank Fusion (RRF).';

  @override
  String get memoryPersonas =>
      'Personas: the person you are, a bot voice for a chat, and people you name in a question.';

  @override
  String get memoryRepo => 'Hippocampus repository';

  @override
  String get scopeDescription =>
      'Tree of a memory scope: a workspace holds apps, and an app holds users.';

  @override
  String get graphDescription =>
      'Example memory graph: memories linked to tags, entities and files.';

  @override
  String get webTitle => 'Web research';

  @override
  String get webMode => 'Mode';

  @override
  String get webQueries => 'Queries';

  @override
  String get webPages => 'Pages';

  @override
  String get webDepth => 'Link depth';

  @override
  String get webTime => 'Time limit';

  @override
  String get webFast => 'Fast';

  @override
  String get webMedium => 'Medium';

  @override
  String get webDeep => 'Deep';

  @override
  String get webFastPages => '5';

  @override
  String get webMediumPages => '5 per level';

  @override
  String get webMethod =>
      'Pages are cut into chunks of about 500 tokens and ranked with BM25 and RRF. Web text uses no embeddings, and sources stay apart from your memory.';

  @override
  String seconds(int n) {
    return '$n s';
  }

  @override
  String get liveTitle => 'Live control';

  @override
  String get liveSteps =>
      'Live steps: every stage and step is streamed as it happens.';

  @override
  String get liveReconnect =>
      'Reconnect: the answer keeps running on the server, and you can come back to it.';

  @override
  String get liveStop => 'Stop: you can stop an answer at any time.';

  @override
  String get liveStopThinking =>
      'Stop thinking: go to the final answer with the notes so far.';

  @override
  String get engTitle => 'Engineering';

  @override
  String get codeTitle => 'Real code';

  @override
  String get codeRrf => 'Reciprocal Rank Fusion of web search lists';

  @override
  String get codeGather => 'Files, memory and web gathered at the same time';

  @override
  String get codeNames => 'Tag search inside one scope';

  @override
  String get researchTitle => 'Research basis';

  @override
  String get securityTitle => 'Security and privacy';

  @override
  String get securityShield =>
      'Every input passes a security check with fixed rules and a classifier before anything is saved.';

  @override
  String get securityIsolation =>
      'Each user sees only their own chats, files and memories, inside each app.';

  @override
  String get securityLogs => 'Logs and run records hold no chat text.';

  @override
  String get faqLoginQ => 'Do I need an account?';

  @override
  String get faqLoginA =>
      'Yes. You log in with your Asodya account before the first chat.';

  @override
  String get faqModelQ => 'Which model answers?';

  @override
  String get faqModelA =>
      'A local text model, and a local vision model when you send an image.';

  @override
  String get faqDataQ => 'Where does my data live?';

  @override
  String get faqDataA =>
      'On Asodya machines: chats in the database, memories in Hippocampus and files in FSM.';

  @override
  String get faqTempQ => 'What is a temporary chat?';

  @override
  String get faqTempA =>
      'A chat that is not saved: it ends after one hour or when you close it, and it creates no memory.';

  @override
  String get faqLangQ => 'Which languages?';

  @override
  String get faqLangA => 'The app is in English, Portuguese and Thai.';

  @override
  String get finalLine => 'Ask your first question.';

  @override
  String version(String v) {
    return 'Version $v';
  }

  @override
  String get logoDescription => 'Cortex logo';

  @override
  String get chatGreeting => 'What do you want to know?';

  @override
  String get composerHint => 'Message Cortex';

  @override
  String get attach => 'Attach files';

  @override
  String get attachmentPickerError =>
      'Couldn\'t open the file picker. Please try again.';

  @override
  String get webLabel => 'Web';

  @override
  String get webOff => 'Off';

  @override
  String get memoryToggle => 'Memory';

  @override
  String get topicHint => 'Topic (optional)';

  @override
  String get thinkingToggle => 'Thinking';

  @override
  String get personaPicker => 'Bot persona';

  @override
  String get noPersona => 'No persona';

  @override
  String get send => 'Send';

  @override
  String get stop => 'Stop';

  @override
  String get stopThinking => 'Stop thinking';

  @override
  String usuallyAbout(int n) {
    return 'Usually about $n s';
  }

  @override
  String elapsed(int n) {
    return '$n s';
  }

  @override
  String get stagesTimeline => 'Stages';

  @override
  String get thinkingSection => 'Thinking';

  @override
  String get rolePlan => 'Plan';

  @override
  String get roleWork => 'Work';

  @override
  String get roleCheck => 'Check';

  @override
  String get roleNotes => 'Notes';

  @override
  String roundN(int n) {
    return 'round $n';
  }

  @override
  String usedMemories(int n) {
    return 'Used $n memories';
  }

  @override
  String get copy => 'Copy';

  @override
  String get copied => 'Copied';

  @override
  String get retry => 'Retry';

  @override
  String get jumpToLatest => 'Jump to latest';

  @override
  String get reconnecting => 'Reconnecting...';

  @override
  String get rename => 'Rename';

  @override
  String get pin => 'Pin';

  @override
  String get unpin => 'Unpin';

  @override
  String get delete => 'Delete';

  @override
  String get cancel => 'Cancel';

  @override
  String get save => 'Save';

  @override
  String get deleteChatTitle => 'Delete this chat?';

  @override
  String get deleteChatMessage =>
      'The chat and its memories are deleted. This cannot be undone.';

  @override
  String tokenCounter(int n, int max) {
    return '$n of $max tokens';
  }

  @override
  String get overLimit => 'The message is over the input limit.';

  @override
  String get uploading => 'Uploading';

  @override
  String statsLine(String time, String s, int input, int output) {
    return '$time · $s s · $input in, $output out tokens';
  }

  @override
  String statsTimingLine(String time, String s) {
    return '$time · $s s';
  }

  @override
  String statsDurationLine(Object s) {
    return 'Duration: $s s';
  }

  @override
  String get cancelledLine => 'Stopped';

  @override
  String get steps_web_queries => 'Preparing search queries';

  @override
  String get steps_queue_wait => 'Waiting for the model';

  @override
  String get steps_model_load => 'Loading the model';

  @override
  String get steps_model_ready => 'The model is ready';

  @override
  String get steps_security_ok => 'Security check OK';

  @override
  String get steps_file_read_page => 'Reading the file page';

  @override
  String get steps_file_ocr_page => 'Reading the page image';

  @override
  String get steps_file_transcribe => 'Transcribing audio';

  @override
  String get steps_memory_search => 'Searching your memory';

  @override
  String get steps_memory_found => 'Memories found';

  @override
  String get steps_web_search => 'Searching the web';

  @override
  String get steps_web_page_read => 'Reading the web page';

  @override
  String get steps_chunks_selected => 'Text parts selected';

  @override
  String get steps_thinking_step => 'Thinking step';

  @override
  String get steps_thinking_stopped => 'Thinking stopped by the user';

  @override
  String get temporaryBanner =>
      'Temporary chat: not saved, lost when you refresh.';

  @override
  String get justNow => 'Just now';

  @override
  String minutesAgo(int n) {
    return '$n min ago';
  }

  @override
  String hoursAgo(int n) {
    return '$n h ago';
  }

  @override
  String daysAgo(int n) {
    return '$n d ago';
  }

  @override
  String get running => 'Running';

  @override
  String get chatActions => 'Chat actions';

  @override
  String get deleteFailed => 'The chat was not deleted.';

  @override
  String get chatsLoadFailed => 'Chats could not be loaded.';

  @override
  String get graphView => 'Graph';

  @override
  String get listView => 'List';

  @override
  String get depthLabel => 'Depth';

  @override
  String get limitLabel => 'Limit';

  @override
  String get legendMemory => 'Memory';

  @override
  String get legendTag => 'Tag';

  @override
  String get legendEntity => 'Entity';

  @override
  String get legendFile => 'File';

  @override
  String get noMemories => 'No memories yet';

  @override
  String get memoryLoadFailed => 'Memory could not be loaded.';

  @override
  String get memoryNotFound => 'This memory was not found.';

  @override
  String get superseded => 'Superseded';

  @override
  String get detailsLabel => 'Details';

  @override
  String get linkedFiles => 'Files';

  @override
  String get linkedMemories => 'Linked memories';

  @override
  String get typeChat => 'Chat';

  @override
  String get typeFile => 'File';

  @override
  String get typeNote => 'Note';

  @override
  String get graphTruncated =>
      'Only part of the graph is shown. Raise the limit to see more.';

  @override
  String get memoryGraphDescription =>
      'Memory graph. The list view shows the same nodes as text.';

  @override
  String get legendPersona => 'Persona';

  @override
  String get linkedPersonas => 'Linked personas';

  @override
  String get searchPersonas => 'Search personas';

  @override
  String get allPersonaTypes => 'All types';

  @override
  String get personType => 'Person';

  @override
  String get botType => 'Bot';

  @override
  String get you => 'You';

  @override
  String get noPersonas =>
      'No personas yet. A persona tells Cortex about a person or a bot.';

  @override
  String get personasLoadFailed => 'Personas could not be loaded.';

  @override
  String get personaFormFailed => 'The persona form could not be loaded.';

  @override
  String get personaSaveFailed =>
      'The persona could not be saved. Check the marked fields.';

  @override
  String get editPersona => 'Edit persona';

  @override
  String get personaType => 'Type';

  @override
  String get personaName => 'Name';

  @override
  String get personaAliases => 'Aliases';

  @override
  String get personaIsSelf => 'This persona is you';

  @override
  String get personaRequiredLegend => '* Required field';

  @override
  String get personaSaved => 'Persona saved';

  @override
  String get deletePersona => 'Delete persona';

  @override
  String get deletePersonaConfirm => 'Delete this persona and its attributes?';

  @override
  String get personaFieldRequired => 'This field is required.';

  @override
  String get personaFieldUnknown => 'This field is not in the stored schema.';

  @override
  String get personaFieldType => 'Use the type shown for this field.';

  @override
  String get personaFieldInvalid => 'Check this field.';

  @override
  String get addPersonaItem => 'Add item';

  @override
  String get removePersonaItem => 'Remove item';

  @override
  String get choosePersonaDate => 'Choose a date';

  @override
  String get clear => 'Clear';

  @override
  String get personaYes => 'Yes';

  @override
  String get personaNo => 'No';

  @override
  String get personaInteger => 'Whole number';

  @override
  String get personaNumber => 'Number';

  @override
  String get personaActionFailed => 'Could not complete the action. Try again.';

  @override
  String get usageLoadFailed => 'Usage could not be loaded.';

  @override
  String get notAvailableYet => 'Not available yet';

  @override
  String usageWindow(int hours) {
    return 'Your usage in the last $hours hours';
  }

  @override
  String get usageInputTokens => 'Input tokens';

  @override
  String get usageOutputTokens => 'Output tokens';

  @override
  String get usageTotalTokens => 'Total tokens';

  @override
  String get usageImages => 'Images';

  @override
  String get usageAudio => 'Audio items';

  @override
  String get usagePriority => 'Your priority';

  @override
  String get usagePriorityHelp =>
      'The next model call goes to the waiting user with the lowest token use divided by their weight. A call that has started will finish.';

  @override
  String get usageWeight => 'Weight';

  @override
  String get usageAccountAge => 'Account age part';

  @override
  String get usageFrequency => 'Sign-in frequency part';

  @override
  String get usageAccountDays => 'Account age in days';

  @override
  String get usageSignInDays => 'Days with a sign-in in the last 90 days';

  @override
  String get usageWeightFormula =>
      'Weight = 1 + account age part + sign-in frequency part.';

  @override
  String usageKind(String mode, String thinking) {
    return '$mode, $thinking';
  }

  @override
  String get usageThinkingOn => 'thinking on';

  @override
  String get usageThinkingOff => 'thinking off';

  @override
  String usageSeconds(String value) {
    return '$value s';
  }

  @override
  String get usageTimingHelp =>
      'Average of the last 20 completed answers for each kind. Failed and cancelled answers are excluded.';

  @override
  String get usageEmpty => 'No usage records yet';

  @override
  String get usageMetric => 'Measure';

  @override
  String get usageRuns => 'Total answers';

  @override
  String get usageAverageTime => 'Average time';

  @override
  String get usageAverageInput => 'Average input tokens';

  @override
  String get usageAverageOutput => 'Average output tokens';

  @override
  String get usageAverageTotal => 'Average total tokens';

  @override
  String get usageSuccessRate => 'Success rate';

  @override
  String get usageRequest => 'Request ID';

  @override
  String get usageOutput => 'Output ID';

  @override
  String get usageUser => 'User';

  @override
  String get usageModel => 'Model';

  @override
  String get usageRole => 'Role';

  @override
  String get usageStarted => 'Started';

  @override
  String get usageFinished => 'Finished';

  @override
  String get usageNoUser => 'No user';

  @override
  String get loadMore => 'Load more';

  @override
  String get pagePrevious => 'Previous';

  @override
  String get pageNext => 'Next';

  @override
  String pageNumber(int page) {
    return 'Page $page';
  }

  @override
  String get loading => 'Loading';

  @override
  String get process1001 => 'The route was not found';

  @override
  String get process1002 => 'The method is not allowed';

  @override
  String get process1003 => 'The request data is not valid';

  @override
  String get process1004 => 'The JSON body is not valid';

  @override
  String get process1005 => 'The x-uuid header is required';

  @override
  String get process1006 => 'The content type is not supported';

  @override
  String get process1007 => 'The request body is too large';

  @override
  String get process1008 => 'The server could not complete the request';

  @override
  String get process1009 => 'The app_id is not allowed';

  @override
  String get process1010 => 'The server is under heavy load. Try later';

  @override
  String get process1011 => 'The local call queue failed';

  @override
  String get process1012 => 'The local model call failed';

  @override
  String get process1201 => 'The input is over the token limit';

  @override
  String get process1013 => 'The usage data is not available';

  @override
  String get process1014 => 'Are you kidding me, clown?';

  @override
  String get process1015 => 'The input security check is not available';

  @override
  String get process1016 => 'The chat was not found';

  @override
  String get process1017 => 'The chat history could not be loaded or changed';

  @override
  String get process1018 => 'The output was not found';

  @override
  String get process1019 => 'The exchange memory could not be saved';

  @override
  String get process1020 => 'Web search is not available';

  @override
  String get process1021 => 'The web page timed out';

  @override
  String get process1022 => 'The web page is over the size limit';

  @override
  String get process1023 => 'The web page is not HTML';

  @override
  String get process1024 => 'The web page could not be read';

  @override
  String get process1025 => 'The web page has no readable main text';

  @override
  String get process1026 => 'The web time limit was reached';

  @override
  String get process1027 => 'The web page limit was reached';

  @override
  String get process1028 => 'The web crawl rules could not be loaded';

  @override
  String get process1029 => 'Memory could not be loaded';

  @override
  String get process1030 =>
      'The file type is not supported. Use PDF, DOC, DOCX, TXT, MD, CSV, an image, audio or video.';

  @override
  String get process1031 => 'The file is over the size limit';

  @override
  String get process1032 => 'The file text could not be read';

  @override
  String get process1033 => 'The file is over the OCR page limit';

  @override
  String get process1034 => 'The file image text could not be read';

  @override
  String get process1035 => 'Temporary chat storage is not available';

  @override
  String get process1036 => 'The thinking time limit was reached';

  @override
  String get process1037 => 'The live log stream is for the LAN';

  @override
  String get process1038 => 'Telemetry data could not be loaded';

  @override
  String get process1039 => 'The memory graph node was not found';

  @override
  String get process1040 => 'The file was not saved';

  @override
  String get process1041 => 'The file was not found';

  @override
  String get process1042 => 'The output events are not available';

  @override
  String get process1043 => 'The output is not running';

  @override
  String get process1044 => 'The chat memories could not be deleted';

  @override
  String get process1045 => 'The persona was not found';

  @override
  String get process1046 => 'The persona data is not valid';

  @override
  String get process1047 => 'Personas could not be loaded or changed';

  @override
  String get process1048 => 'The audio is over the 10 minute limit';

  @override
  String get process1049 => 'The audio could not be transcribed';

  @override
  String get process1050 => 'The file worker did not answer';

  @override
  String get process1051 => 'The remote session was not found';

  @override
  String get process1052 => 'The remote session belongs to another user';

  @override
  String get process1053 => 'The approval request was already answered';

  @override
  String get process1054 => 'The remote session store is not available';

  @override
  String get process1055 => 'The web source blocked access';

  @override
  String get process1056 => 'The web source rate limit was reached';

  @override
  String get process1057 => 'The child run or action was not found';

  @override
  String get process1058 => 'The child run or action is no longer pending';

  @override
  String get process1059 => 'The selected model profile is unavailable';

  @override
  String get process1060 => 'The output event journal is unavailable';

  @override
  String get process1061 => 'The tool turn reached its execution deadline';

  @override
  String get process1062 => 'The active tool call stopped reporting progress';

  @override
  String get process1063 => 'No speech could be detected in the audio';

  @override
  String get process1064 =>
      'The Remote conversation binding changed; refresh and retry';

  @override
  String get process1065 => 'The remote command expired before acknowledgement';

  @override
  String get process1066 => 'Administrator access is required';

  @override
  String get process1067 => 'The Android release was not found';

  @override
  String get process1068 =>
      'The Android release version or active state conflicts with an existing release';

  @override
  String get process1069 =>
      'The model repeated tool actions without new progress';

  @override
  String get process1070 =>
      'OpenRouter refused provider credentials or model access';

  @override
  String get process1071 => 'The OpenRouter account has insufficient credits';

  @override
  String get process1072 => 'OpenRouter rate limited this request; retry later';

  @override
  String get process1073 => 'OpenRouter is temporarily unavailable';

  @override
  String get process1074 =>
      'The provider returned an incomplete or invalid response';

  @override
  String get process1075 =>
      'The selected OpenRouter model is unavailable or does not support this request';

  @override
  String get process1076 =>
      'The provider reached its output limit; the partial answer is incomplete and no tool request from that response was executed';

  @override
  String get process1077 =>
      'Earlier history could not be fully summarized; original messages are retained and context coverage may be incomplete';

  @override
  String processUnknown(int number) {
    return 'Something went wrong ($number).';
  }

  @override
  String get processGeneric => 'Something went wrong. Try again.';

  @override
  String get networkOffline =>
      'You are offline. Check your connection and retry.';

  @override
  String get stepUnknown => 'Working';

  @override
  String get statusStarted => 'Started';

  @override
  String get statusDone => 'Done';

  @override
  String get statusFailed => 'Failed';

  @override
  String get statusCancelled => 'Cancelled';

  @override
  String get statusSkipped => 'Skipped';

  @override
  String get expandThinking => 'Expand thinking';

  @override
  String get collapseThinking => 'Collapse thinking';

  @override
  String get noPersonaMatches => 'No personas match these filters';

  @override
  String get account => 'Account';

  @override
  String get settings => 'Settings';

  @override
  String get appearance => 'Appearance';

  @override
  String get systemChoice => 'System';

  @override
  String get lightChoice => 'Light';

  @override
  String get darkChoice => 'Dark';

  @override
  String get browserPreferenceNote =>
      'These choices are saved in this browser.';

  @override
  String get collapseSidebar => 'Collapse sidebar';

  @override
  String get expandSidebar => 'Expand sidebar';

  @override
  String get languageEnglish => 'English';

  @override
  String get languagePortugueseBrazil => 'Português (Brasil)';

  @override
  String get languageThai => 'ไทย';

  @override
  String get chatDisclaimer =>
      'Cortex can make mistakes. Check important facts.';

  @override
  String get copyFailed => 'Could not copy. Select the text and try again.';

  @override
  String get answerStarted => 'Answer started';

  @override
  String get answerComplete => 'Answer complete';

  @override
  String thoughtFor(Object seconds) {
    return 'Thought for $seconds s';
  }

  @override
  String get codeLabel => 'Code';

  @override
  String get composerOptions => 'Options';

  @override
  String get modelPicker => 'Model';

  @override
  String modelChoice(String name) {
    return 'Model · $name';
  }

  @override
  String modelUnavailableSelection(String id) {
    return 'Unavailable profile: $id';
  }

  @override
  String get modelUnavailableMessage =>
      'The selected model is unavailable. Choose an available profile to continue.';

  @override
  String get modelCatalogUnavailable =>
      'Model profiles could not be loaded. Try again before sending.';

  @override
  String get modelVisionPrepass =>
      'Cortex vision summarizes images before this text profile responds.';

  @override
  String get modelNoVision =>
      'This profile does not support image attachments.';

  @override
  String get attachmentTimeout => 'The upload took too long. Retry the file.';

  @override
  String get composerEmptyReason => 'Write a message before sending.';

  @override
  String get composerUploadReason => 'Wait for the file upload to finish.';

  @override
  String get graphZoomIn => 'Zoom in';

  @override
  String get graphZoomOut => 'Zoom out';

  @override
  String get graphFit => 'Fit graph';

  @override
  String get graphSearch => 'Search memories';

  @override
  String get graphNoLinks => 'These memories have no links yet';

  @override
  String get graphMissingNode => 'This node is not in the current result.';

  @override
  String get openChat => 'Open chat';

  @override
  String get showInGraph => 'Show in memory graph';

  @override
  String get exampleChat => 'Planning chat';

  @override
  String get exampleMemoryOne => 'Plan the next steps';

  @override
  String get exampleMemoryTwo => 'Compare the options';

  @override
  String get exampleTag => 'Planning';

  @override
  String get exampleFile => 'Plan document';

  @override
  String get exampleEntity => 'Project';

  @override
  String get graphBack => 'Back';

  @override
  String get personasPurpose => 'People and bot voices used in your chats.';

  @override
  String get personaIdentity => 'Identity';

  @override
  String get personaSchemaFields => 'Schema fields';

  @override
  String get engIntro =>
      'Cortex is a chat application with a Flutter web client and a Rust API. Cortex runs the request pipeline; Hippocampus owns scoped memories, personas and file records. The gateway authenticates each request before it reaches the API.';

  @override
  String get engContextTitle => 'System context';

  @override
  String get engContainersTitle => 'Inside the system';

  @override
  String get engPipelineTitle => 'The request pipeline';

  @override
  String get engDecisionsTitle => 'Engineering decisions';

  @override
  String get engContextAlt =>
      'The user reaches Cortex through the gateway. Cortex calls the memory service and the model runtime. Hippocampus uses file storage. Cortex and Hippocampus persist their own data.';

  @override
  String get engContainersAlt =>
      'The Flutter web client calls the gateway, which authenticates and forwards requests to the Rust Cortex API. The API calls Hippocampus and the model runtime. PostgreSQL stores chats and memory metadata. Hippocampus stores documents in CouchDB. Valkey keeps the Cortex event journal and cached context.';

  @override
  String get engContextWord => 'Context';

  @override
  String get engDecisionWord => 'Decision';

  @override
  String get engResultWord => 'Result';

  @override
  String get engSource => 'View source';

  @override
  String get engUser => 'User';

  @override
  String get engCortex => 'Cortex';

  @override
  String get engGateway => 'Gateway';

  @override
  String get engMemoryService => 'Hippocampus';

  @override
  String get engModelRuntime => 'Model runtime';

  @override
  String get engFileStorage => 'File storage';

  @override
  String get engDatabases => 'Databases';

  @override
  String get engApps => 'Cortex and Hippocampus';

  @override
  String get engFrontend => 'Frontend';

  @override
  String get engApi => 'Cortex API';

  @override
  String get engPostgres => 'Relational data';

  @override
  String get engDocumentStore => 'Document store';

  @override
  String get engCache => 'Event journal and cache';

  @override
  String get engSends => 'Sends requests';

  @override
  String get engForwards => 'Authenticates and forwards';

  @override
  String get engRecalls => 'Recalls and saves';

  @override
  String get engGenerates => 'Requests answers';

  @override
  String get engPersists => 'Persists data';

  @override
  String get engStoresDocs => 'Stores documents';

  @override
  String get engCaches => 'Stores events and context';

  @override
  String get engStoresFiles => 'Stores files';

  @override
  String get engFrontendRole => 'Shows chats and memory views.';

  @override
  String get engGatewayRole => 'Authenticates and forwards requests.';

  @override
  String get engApiRole => 'Runs the six request stages.';

  @override
  String get engMemoryRole => 'Owns scoped memories and personas.';

  @override
  String get engModelRole => 'Runs local language models.';

  @override
  String get engPostgresRole => 'Stores chats and memory metadata.';

  @override
  String get engDocumentRole => 'Stores memory documents.';

  @override
  String get engCacheRole => 'Keeps events for replay and caches context.';

  @override
  String get engAcceptDetail => 'Checks input, scope and limits.';

  @override
  String get engGatherDetail =>
      'Reads files, memory and web sources at the same time.';

  @override
  String get engAssembleDetail => 'Builds the context within its budget.';

  @override
  String get engThinkDetail => 'Runs the requested thinking step.';

  @override
  String get engAnswerDetail => 'Streams the answer and its events.';

  @override
  String get engSaveDetail =>
      'Stores the finished answer and its exchange memory.';

  @override
  String get engRustTitle => 'Rust backends';

  @override
  String get engRustContext =>
      'The pipeline has distinct stages and failure states.';

  @override
  String get engRustDecision =>
      'Use Rust and explicit stage types for both backends.';

  @override
  String get engRustResult =>
      'The stage contract can be checked by the compiler and tests.';

  @override
  String get engJournalTitle => 'Reconnect with an event journal';

  @override
  String get engJournalContext =>
      'A browser can lose its connection while an answer runs.';

  @override
  String get engJournalDecision =>
      'Store numbered events and read after the last known event.';

  @override
  String get engJournalResult =>
      'A client can resume the stream within the journal retention window.';

  @override
  String get engGatherTitle => 'Gather sources together';

  @override
  String get engGatherContext =>
      'Files, memory and web reads do not depend on each other.';

  @override
  String get engGatherDecision =>
      'Start the three source jobs together in Gather.';

  @override
  String get engGatherResult =>
      'One source does not need to wait for another to start.';

  @override
  String get engMemoryTitle => 'One memory per finished answer';

  @override
  String get engMemoryContext =>
      'A finished answer must remain useful for later recall.';

  @override
  String get engMemoryDecision =>
      'Save the exchange directly, with its input title and chat link.';

  @override
  String get engMemoryResult =>
      'The save uses no extra model call and keeps its memory assignment.';

  @override
  String get engResearchContext => 'Context and retrieval';

  @override
  String get engResearchPrompts => 'Prompts and output format';

  @override
  String get engResearchReasoning => 'Reasoning and verification';

  @override
  String get engTechFlutter => 'Flutter web';

  @override
  String get engTechHTTP => 'HTTP';

  @override
  String get engTechRust => 'Rust';

  @override
  String get engTechOllama => 'Ollama';

  @override
  String get engTechPostgreSQL => 'PostgreSQL';

  @override
  String get engTechCouchDB => 'CouchDB';

  @override
  String get engTechValkey => 'Valkey';

  @override
  String get settingsGeneral => 'General';

  @override
  String get themeDescription =>
      'Use the system theme, the light theme or the dark theme.';

  @override
  String get languageDescription => 'Select the language of Cortex.';

  @override
  String get pinnedChats => 'Pinned';

  @override
  String get recentChats => 'Recent';

  @override
  String get aiNote => 'AI-generated content may be incorrect';

  @override
  String memSummary(
    int count,
    String size,
    String chats,
    String files,
    String people,
  ) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Cortex keeps $count memories',
      one: 'Cortex keeps 1 memory',
    );
    return '$_temp0 ($size) from $chats, $files and $people.';
  }

  @override
  String memNewest(String date) {
    return 'The newest is from $date.';
  }

  @override
  String get memCardCount => 'Memories';

  @override
  String get memCardSize => 'Size';

  @override
  String get memCardAdded => 'Added in the last 7 days';

  @override
  String get memCardUsed => 'Used in answers in the last 7 days';

  @override
  String get memByMonth => 'By month';

  @override
  String get memFacetSource => 'Source';

  @override
  String get memFacetPeriod => 'Period';

  @override
  String get memSourceAll => 'All';

  @override
  String get memSourceChats => 'Chats';

  @override
  String get memSourceFiles => 'Files';

  @override
  String get memSourceNotes => 'Saved notes';

  @override
  String get memSourcePeople => 'People';

  @override
  String get memSourceTopics => 'Topics';

  @override
  String get memPeriodToday => 'Today';

  @override
  String get memPeriod7 => 'Last 7 days';

  @override
  String get memPeriod30 => 'Last 30 days';

  @override
  String get memPeriodAll => 'All';

  @override
  String get memSearch => 'Search memories';

  @override
  String get memClearAll => 'Clear all';

  @override
  String get memFilters => 'Filters';

  @override
  String get memRemoveFilter => 'Remove filter';

  @override
  String get memToday => 'Today';

  @override
  String get memYesterday => 'Yesterday';

  @override
  String memLineChat(String title, String time) {
    return 'Chat: $title, $time';
  }

  @override
  String memLineFile(String title, String time) {
    return 'File: $title, $time';
  }

  @override
  String memLineNote(String time) {
    return 'Saved note, $time';
  }

  @override
  String memUsedTimes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Used $count times',
      one: 'Used 1 time',
    );
    return '$_temp0';
  }

  @override
  String memSimilar(int count) {
    return '$count similar';
  }

  @override
  String get memShowSimilar => 'Show the similar memories';

  @override
  String memGroupCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count memories',
      one: '1 memory',
    );
    return '$_temp0';
  }

  @override
  String get memBackToGroups => 'All groups';

  @override
  String get memCreated => 'Created';

  @override
  String get memUpdated => 'Updated';

  @override
  String get memSize => 'Size';

  @override
  String memSizeWords(String size, int words) {
    return '$size, $words words';
  }

  @override
  String get memUsedCount => 'Used in answers';

  @override
  String get memLastUsed => 'Last used';

  @override
  String get memNever => 'Never';

  @override
  String get memKeeps => 'What Cortex keeps';

  @override
  String get memShowAll => 'Show all';

  @override
  String get memShowLess => 'Show less';

  @override
  String get memConnects => 'How it connects';

  @override
  String get memUsedIn => 'Used in these answers';

  @override
  String get memNoUse => 'Cortex has not used this memory in an answer yet.';

  @override
  String get memShowPicture => 'Show connections as a picture';

  @override
  String get memHidePicture => 'Hide the picture';

  @override
  String get memOpenChat => 'Open chat';

  @override
  String get memDelete => 'Delete memory';

  @override
  String get memDeleteTitle => 'Delete this memory?';

  @override
  String get memDeleteMessage =>
      'Cortex will not use this memory again. You cannot undo this.';

  @override
  String memConnChat(String label) {
    return 'From the chat $label';
  }

  @override
  String memConnFile(String label) {
    return 'From the file $label';
  }

  @override
  String memConnPerson(String label) {
    return 'Mentions $label';
  }

  @override
  String memConnTopic(String label) {
    return 'Topic: $label';
  }

  @override
  String memConnSupersedes(String label) {
    return 'Replaces $label';
  }

  @override
  String memConnCorrects(String label) {
    return 'Corrects $label';
  }

  @override
  String memConnDerived(String label) {
    return 'Comes from $label';
  }

  @override
  String memConnSupports(String label) {
    return 'Supports $label';
  }

  @override
  String memConnContradicts(String label) {
    return 'Contradicts $label';
  }

  @override
  String memConnPartOf(String label) {
    return 'Part of $label';
  }

  @override
  String memConnRelated(String label) {
    return 'Related to $label';
  }

  @override
  String memConnSameTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count other memories have the same title',
      one: '1 other memory has the same title',
    );
    return '$_temp0';
  }

  @override
  String get memEmpty =>
      'Cortex has no memories yet. Memories are saved when you chat with memory on.';

  @override
  String get memStartChat => 'Start a chat';

  @override
  String get memTruncated => 'Showing the newest 2000 memories';

  @override
  String get memNoResults => 'No memories match these filters.';

  @override
  String get memLoadMore => 'Show more';

  @override
  String get memTypeConversation => 'Conversation';

  @override
  String get memTypeNote => 'Saved note';

  @override
  String get memTypeFile => 'File';

  @override
  String get memDetails => 'Memory details';

  @override
  String memChats(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count chats',
      one: '1 chat',
    );
    return '$_temp0';
  }

  @override
  String memFiles(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count files',
      one: '1 file',
    );
    return '$_temp0';
  }

  @override
  String memPeople(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count people',
      one: '1 person',
    );
    return '$_temp0';
  }

  @override
  String get personaPeople => 'People';

  @override
  String get personaBots => 'Bots';

  @override
  String get personaUsedIn => 'Used in';

  @override
  String personaMentions(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count memories mention this persona.',
      one: '1 memory mentions this persona.',
      zero: 'No memory mentions this persona yet.',
    );
    return '$_temp0';
  }

  @override
  String get personaEdit => 'Edit';

  @override
  String get personaSelect => 'Select a persona to see the details.';

  @override
  String get personaBack => 'All personas';

  @override
  String get usageKindColumn => 'Kind of answer';

  @override
  String get inspectionAction => 'Inspect answer';

  @override
  String get inspectionExit => 'Exit inspection';

  @override
  String get inspectionAverage => 'Average certainty';

  @override
  String get inspectionLowest => 'Lowest certainty';

  @override
  String get inspectionForks => 'Forks · next →';

  @override
  String get inspectionTokens => 'Tokens';

  @override
  String get inspectionInfo =>
      'These values come from the probabilities the model recorded while writing this answer. Links show words that appeared earlier in the text. They are not the model\'s internal attention.';

  @override
  String get inspectionHint => 'Move the pointer over the text';

  @override
  String get inspectionHintTouch => 'Drag your finger over the text';

  @override
  String get inspectionLoading => 'Loading recorded predictions…';

  @override
  String get inspectionReadFailed => 'Could not load prediction data.';

  @override
  String get inspectionNoData =>
      'No prediction data was recorded for this answer.';

  @override
  String get inspectionUnsupported =>
      'This model did not provide prediction data.';

  @override
  String get inspectionUnverified => 'Prediction data could not be verified.';

  @override
  String get inspectionCursorLabel => 'Answer cursor';

  @override
  String inspectionCursorValue(String word, String value) {
    return '$word, certainty $value';
  }

  @override
  String get inspectionRailLine => 'line';

  @override
  String get inspectionRailTokens => 'tokens';

  @override
  String get inspectionRailCertainty => 'certainty';

  @override
  String inspectionLineTip(
    int line,
    String value,
    String word,
    String lowest,
    num forks,
  ) {
    final intl.NumberFormat forksNumberFormat = intl.NumberFormat.compact(
      locale: localeName,
    );
    final String forksString = forksNumberFormat.format(forks);

    String _temp0 = intl.Intl.pluralLogic(
      forks,
      locale: localeName,
      other: ' · $forksString forks',
      one: ' · 1 fork',
      zero: '',
    );
    return 'Line $line · certainty $value · lowest: “$word” $lowest$_temp0';
  }

  @override
  String inspectionChose(String word, String value) {
    return 'The model chose “$word” with $value.';
  }

  @override
  String inspectionInstead(
    String word,
    String value,
    String other,
    String otherValue,
  ) {
    return 'Instead of “$word” ($value), the model also considered “$other” with $otherValue.';
  }

  @override
  String inspectionRest(String value) {
    return 'Other options add up to $value.';
  }

  @override
  String get inspectionFork => 'Fork: the second option was close';

  @override
  String get inspectionChosenTag => 'chosen';

  @override
  String get inspectionRadarLabel => 'Recorded alternatives';

  @override
  String inspectionContinue(String word) {
    return 'Continue with “$word”';
  }

  @override
  String inspectionContinued(String word) {
    return 'Continued from “$word”';
  }

  @override
  String get remoteSessionsTitle => 'Remote sessions';

  @override
  String get remoteSessionsDescription =>
      'Control CLI sessions connected to your Asodya account.';

  @override
  String get remoteRefresh => 'Refresh sessions';

  @override
  String get remoteNoSessionsTitle => 'No CLI sessions yet';

  @override
  String get remoteNoSessionsBody =>
      'Turn on remote control in Cortex CLI to see a session here.';

  @override
  String get remoteSelectSessionTitle => 'Select a CLI session';

  @override
  String get remoteSelectSessionBody =>
      'Choose a session on the left to view progress and send prompts.';

  @override
  String get remoteOpenSession => 'Open session';

  @override
  String get remoteOnline => 'Online';

  @override
  String get remoteOffline => 'Offline';

  @override
  String remoteLastSeen(String time) {
    return 'Last seen $time';
  }

  @override
  String get remoteBackToSessions => 'All sessions';

  @override
  String get remoteProgress => 'Progress';

  @override
  String get remoteAnswer => 'Answer';

  @override
  String get remoteApprovals => 'Approval requests';

  @override
  String get remoteApprovalDescription =>
      'Choose whether the CLI may continue with this action.';

  @override
  String get remoteApprove => 'Approve';

  @override
  String get remoteDeny => 'Deny';

  @override
  String get remoteNoApprovals => 'No pending approvals';

  @override
  String get remotePromptHint => 'Message this session';

  @override
  String get remoteSendPrompt => 'Send prompt';

  @override
  String get remoteAttachImage => 'Attach image';

  @override
  String remoteRemoveAttachment(String name) {
    return 'Remove $name';
  }

  @override
  String get remoteCancelTurn => 'Cancel turn';

  @override
  String get remoteCancelPending =>
      'Cancellation requested; waiting for CLI status.';

  @override
  String get remoteCancelled => 'Turn cancelled.';

  @override
  String get remotePromptSent => 'Prompt sent to the CLI session.';

  @override
  String get remotePromptQueued => 'Prompt queued. The CLI session is offline.';

  @override
  String get remoteCommandExpired =>
      'The command expired before the CLI received it.';

  @override
  String get remoteReconnecting => 'Reconnecting to the event stream…';

  @override
  String get remoteSessionExpired => 'This session is no longer available.';

  @override
  String get remoteRequestFailed =>
      'The request failed. Check your connection and try again.';

  @override
  String get remotePreparingImage => 'Uploading selected image…';

  @override
  String get remoteNoEvents => 'Progress and answers will appear here.';

  @override
  String remoteArtifact(String name) {
    return 'Session file: $name';
  }

  @override
  String get remoteArtifactPreview => 'Preview image';

  @override
  String get remoteArtifactExpand => 'View image larger';

  @override
  String get remoteArtifactExpired => 'This file is no longer available.';

  @override
  String get remoteArtifactMissingFile =>
      'Image preview is unavailable because this event has no saved file reference.';

  @override
  String get remoteArtifactNotImage => 'This file is not a supported image.';

  @override
  String get remoteArtifactTooLarge => 'This image is too large to preview.';

  @override
  String get remoteTurnWaiting => 'Waiting for the CLI';

  @override
  String get remoteTurnPrompt => 'Prompt';

  @override
  String get remoteTurnRunning => 'Working';

  @override
  String get remoteTurnComplete => 'Completed';

  @override
  String get remoteTurnIncomplete =>
      'The CLI stream ended before it reported a result.';

  @override
  String get remoteTurnNotActive =>
      'The CLI is no longer running this turn. Its final result is unavailable.';

  @override
  String get remoteCancelStatusUnknown =>
      'Could not confirm cancellation. Try cancelling again.';

  @override
  String get remoteTurnStatusUnknown => 'Status unknown';

  @override
  String get remoteTurnFailed => 'The CLI could not complete this turn.';

  @override
  String remoteTurnProgressNotice(int number) {
    return 'Notice $number';
  }

  @override
  String get remoteProgressCommandReceived => 'The CLI received the command.';

  @override
  String get remoteProgressActionCancelled => 'An action was cancelled.';

  @override
  String get remoteProgressCancelRequested => 'Cancellation requested.';

  @override
  String get remoteProgressCancelFailed => 'Cancellation failed.';

  @override
  String get remoteProgressCancelPending => 'Cancellation is pending.';

  @override
  String get heroDemoLabel => 'Recorded example: real model data, no live call';

  @override
  String get heroDemoQuestion =>
      'Write a two-sentence story about a girl named Mira who finds an old map under a fig tree.';

  @override
  String get nativeWelcomeTitle => 'Welcome to Cortex';

  @override
  String get nativeWelcomeBody =>
      'Chat and work with your memory and personas in one workspace.';

  @override
  String get nativeSignIn => 'Sign in with your Asodya account';

  @override
  String get nativeMatchCode => 'Confirm this code on the browser sign-in page';

  @override
  String get nativeBrowserOpened =>
      'Finish signing in in your browser, then return here.';

  @override
  String get nativeFinishLogin => 'Finish login';

  @override
  String get nativeCancelLogin => 'Cancel login';

  @override
  String get nativeLoginChecking => 'Checking login status…';

  @override
  String get nativeLoginNotFinished =>
      'Login is not finished yet. Complete it in the browser, then check again.';

  @override
  String get nativeLoginExpired => 'This login expired. Start again.';

  @override
  String get nativeLoginRefused =>
      'Login refused because the browser and app are on different networks. Start again on the same network.';

  @override
  String get nativeLoginCancelled =>
      'This login was cancelled. Start again when ready.';

  @override
  String get nativeLoginUsed => 'This login cannot be used again. Start again.';

  @override
  String get nativeLoginError =>
      'Could not finish login. Check your connection and try again.';

  @override
  String get nativeLoginStartError =>
      'Could not open sign-in. Please try again.';

  @override
  String get nativeLoggedIn => 'Logged in';

  @override
  String nativeLoggedInFrom(String location) {
    return 'Logged in from $location';
  }

  @override
  String get voiceStart => 'Dictate a message';

  @override
  String get voiceStop => 'Stop recording';

  @override
  String get voiceCancel => 'Cancel voice input';

  @override
  String get voiceRecording => 'Recording';

  @override
  String get voiceTranscribing => 'Transcribing';

  @override
  String get voicePermission => 'Allow microphone access to record your voice.';

  @override
  String get voiceSettings => 'Allow microphone access in Android Settings.';

  @override
  String get voiceCaptureFailed => 'Could not record audio. Try again.';

  @override
  String get voiceTranscriptionFailed =>
      'Could not transcribe this recording. Retry or record again.';

  @override
  String get voiceTranscriptReady =>
      'Voice added to your draft. Review it before sending.';

  @override
  String get remoteHistoryTitle => 'CLI conversations';

  @override
  String get remoteActiveSessions => 'Devices';

  @override
  String get remoteHistoryOlder => 'Load earlier messages';

  @override
  String get remoteHistoryFailed => 'Could not load conversation history.';

  @override
  String get remoteHistoryReadOnly =>
      'Start or resume this conversation in Cortex CLI to control it from this device.';

  @override
  String get remoteCopyResumeCommand => 'Copy resume command';

  @override
  String get remoteHistoryLoading => 'Loading conversation…';

  @override
  String get remoteTranscriptUnavailable =>
      'Live answer unavailable. Retry to reconnect.';

  @override
  String get remotePromptStatusUnknown =>
      'Could not confirm delivery. Check the conversation before sending again.';

  @override
  String get remoteChooseConversation => 'Choose a conversation';

  @override
  String get remoteChooseConversationBody =>
      'Open a saved CLI conversation or a connected device.';

  @override
  String get remoteResumeOnDevice => 'Resume on a device';

  @override
  String get remoteResuming => 'Resuming conversation…';

  @override
  String get remoteResumeUnsupported =>
      'Update Cortex CLI on this device to resume from your phone.';

  @override
  String get remoteResumeBusy =>
      'This CLI is working. Wait for the current turn before resuming another conversation.';

  @override
  String get remoteShowWork => 'Show work';

  @override
  String get remoteHideWork => 'Hide work';

  @override
  String get remoteConversationDeletedNotice =>
      'Conversation deleted from another device.';

  @override
  String get composerMaxFilesNotice =>
      'You can attach up to 10 files per message.';

  @override
  String get effortLabel => 'Effort';

  @override
  String get effortLow => 'Low';

  @override
  String get effortMedium => 'Medium';

  @override
  String get effortHigh => 'High';

  @override
  String get memoryScopeOff => 'Off';

  @override
  String get memoryScopeLocal => 'This chat';

  @override
  String get memoryScopeGlobal => 'All memory';

  @override
  String settingDefaultMark(String choice) {
    return '$choice (default)';
  }

  @override
  String get useAccountDefaults => 'Use account defaults';

  @override
  String get chatSettingsNotSaved =>
      'The chat settings were not saved. Change the setting again to retry.';

  @override
  String get settingsChats => 'Chats';

  @override
  String get chatDefaultsTitle => 'Defaults for new chats';

  @override
  String get chatDefaultsIntro =>
      'A new chat starts with these settings. In a chat, the Options menu changes the settings of that chat only.';

  @override
  String get chatDefaultsEffortHint =>
      'Low answers fast. High plans, checks and reads more sources.';

  @override
  String get chatDefaultsMemoryHint =>
      'This chat searches only the memories of the chat. All memory searches every chat.';

  @override
  String get chatDefaultsWebHint =>
      'Off answers without the internet. Medium and deep read more pages.';

  @override
  String get chatDefaultsThinkingHint =>
      'Shows the thinking steps before the final answer.';

  @override
  String get chatDefaultsCliUpdateHint =>
      'Cortex CLI installs a new release when it starts.';

  @override
  String get cliAutoUpdate => 'CLI automatic updates';

  @override
  String get chatDefaultsLoadFailed => 'The chat defaults could not be loaded.';

  @override
  String get chatDefaultsSaveFailed => 'The change was not saved. Try again.';

  @override
  String get nativeStorageUnavailable =>
      'Secure sign-in storage is unavailable. Retry.';

  @override
  String get nativeRestoreUnavailable =>
      'Could not restore saved sign-in. Retry or discard the saved sign-in.';

  @override
  String get nativeRestoreRetry => 'Retry sign-in setup';

  @override
  String get nativeRestoreDiscard => 'Discard saved sign-in';

  @override
  String get appleInstallTitle => 'Cortex for Mac, iPhone and iPad';

  @override
  String get appleInstallDetail => 'Download Cortex for your device.';

  @override
  String get appleSiliconMac => 'Mac with Apple silicon';

  @override
  String get appleIntelMac => 'Mac with Intel processor';

  @override
  String get applePhoneTablet => 'iPhone and iPad';

  @override
  String get appleChecking => 'Checking Apple releases…';

  @override
  String get appleNotAvailable =>
      'No verified installable release is available yet.';

  @override
  String get appleCheckFailed => 'Could not check release availability. Retry.';

  @override
  String get appleDownloadMac => 'Download for macOS';

  @override
  String get appleAppStore => 'View in App Store';

  @override
  String get appleTestflight => 'Install beta with TestFlight';

  @override
  String get appleOpenFailed =>
      'Could not open the installation link. Try again.';

  @override
  String get downloads => 'Downloads';

  @override
  String get appleIphone => 'iPhone / iOS';

  @override
  String get appleIpad => 'iPad / iPadOS';

  @override
  String get cliBinaryDownloads => 'Download CLI archive';

  @override
  String get appleMacGraphical => 'Cortex graphical app';

  @override
  String get appleManualIpa => 'Download IPA (manual installation)';

  @override
  String get appleHowToInstall => 'How to install';

  @override
  String get appleManualIosStatus =>
      'Manual IPA for iPhone and iPad. Sign with your own Apple ID using AltServer on a computer.';

  @override
  String get appleMacDevelopmentDownload => 'Download development ZIP';

  @override
  String get appleMacDevelopmentStatus =>
      'Owner-tested development app. Not notarized; normal macOS security checks apply.';

  @override
  String get appleOfficialChannel => 'Official verified channel';

  @override
  String get appleOfficialUnavailable =>
      'An official verified channel is not available yet.';

  @override
  String get appleManualGuideTitle => 'Install the IPA on iPhone or iPad';

  @override
  String get appleManualGuideSteps =>
      '1. Download the IPA and install AltServer on your Mac or Windows computer.\n\n2. Connect your unlocked iPhone or iPad by USB and approve the normal device trust prompts.\n\n3. In AltServer, hold Option (Mac) or Shift (Windows), choose “Sideload .ipa…”, select the IPA and sign with your own Apple ID. Enter Apple credentials only in AltServer.';

  @override
  String get appleManualGuideExpiry =>
      'Free Apple profiles expire after 7 days. Reinstall or refresh with AltServer before expiry. Follow Apple and AltStore’s normal authorization instructions.';

  @override
  String get appleAltserverMac => 'AltServer instructions for macOS';

  @override
  String get appleAltserverWindows => 'AltServer instructions for Windows';

  @override
  String get appleDownloadIpad => 'Download for iPad';

  @override
  String get appleDownloadIphone => 'Download for iPhone';

  @override
  String get downloadApp => 'Download app';

  @override
  String get desktopUpdateCheck => 'Check for updates';

  @override
  String get desktopUpdateChecking => 'Checking for updates…';

  @override
  String get desktopUpdateCurrent => 'Cortex is up to date.';

  @override
  String get desktopUpdateUnknown =>
      'The installed Cortex version could not be identified.';

  @override
  String get desktopUpdateUnavailable =>
      'No desktop release is available for this device.';

  @override
  String get desktopUpdateCheckFailed =>
      'Could not check for an update. Try again.';

  @override
  String desktopUpdateAvailable(String version) {
    return 'Cortex $version is available.';
  }

  @override
  String get desktopUpdateWorking => 'Getting the desktop update…';

  @override
  String get desktopUpdateRestartHelp =>
      'Save any unsent drafts before installing. Cortex will restart.';

  @override
  String get desktopUpdateMacHelp =>
      'Download the Mac development package. Quit Cortex before replacing the app in Applications.';

  @override
  String get desktopUpdateLinuxHelp =>
      'Download the desktop package. Install with the Cortex Desktop installer to enable in-app updates.';

  @override
  String get desktopUpdateApplyFailed =>
      'Could not apply the update. Try again.';

  @override
  String get desktopUpdateInstall => 'Install and restart';

  @override
  String get desktopUpdateDownload => 'Download update';

  @override
  String get overview => 'Overview';

  @override
  String get about => 'About';

  @override
  String get contact => 'Contact';

  @override
  String get support => 'Support';

  @override
  String get profile => 'Profile';

  @override
  String get legalConsent => 'Consent';

  @override
  String get legalPrivacyShort => 'Privacy';

  @override
  String get legalTermsShort => 'Terms';

  @override
  String get featuresTab => 'Features';

  @override
  String get workflowTab => 'Workflow';

  @override
  String get onboardingSkip => 'Skip';

  @override
  String get onboardingNext => 'Next';

  @override
  String get onboardingBack => 'Back';

  @override
  String onboardingStepLabel(int current, int total) {
    return 'Step $current of $total';
  }

  @override
  String get onboardingFeaturesTitle => 'Memory, web research and thinking';

  @override
  String get onboardingFeaturesBody =>
      'Search your scoped memories, verify answers with live web sources and inspect next-token predictions.';

  @override
  String get onboardingLegalTitle => 'Review and accept before signing in';

  @override
  String get onboardingLegalBody =>
      'Accept the Terms of Service and Privacy Policy to continue with your Asodya account.';

  @override
  String get onboardingAcceptTerms => 'I accept the Terms of Service';

  @override
  String get onboardingAcceptPrivacy => 'I accept the Privacy Policy';
}
