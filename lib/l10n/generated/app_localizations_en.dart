// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'Hosanna';

  @override
  String get appTagline =>
      'Your song library and worship plans, always in sync.';

  @override
  String get commonCancel => 'Cancel';

  @override
  String get commonSave => 'Save';

  @override
  String get commonDelete => 'Delete';

  @override
  String get commonBack => 'Back';

  @override
  String get commonRetry => 'Try again';

  @override
  String get commonLoading => 'Loading…';

  @override
  String get commonOk => 'OK';

  @override
  String get commonClose => 'Close';

  @override
  String get commonConfirm => 'Confirm';

  @override
  String get commonSearch => 'Search';

  @override
  String get commonError => 'Something went wrong';

  @override
  String get commonErrorDesc => 'Check your connection and try again.';

  @override
  String get commonOffline => 'No internet connection';

  @override
  String get commonDone => 'Done';

  @override
  String get commonNext => 'Next';

  @override
  String get commonUnknown => 'Unknown';

  @override
  String get commonOpenDrawer => 'Open menu';

  @override
  String get commonCloseDrawer => 'Close menu';

  @override
  String get commonGoHome => 'Go to home page';

  @override
  String get authSignIn => 'Sign In';

  @override
  String get authSignUp => 'Sign Up';

  @override
  String get authSignOut => 'Sign Out';

  @override
  String get authEmail => 'Email Address';

  @override
  String get authPassword => 'Password';

  @override
  String get authName => 'Full Name';

  @override
  String get authConfirmPassword => 'Confirm Password';

  @override
  String get authForgotPassword => 'Forgot your password?';

  @override
  String get authSignInTitle => 'Welcome back';

  @override
  String get authSignUpTitle => 'Create a Hosanna account';

  @override
  String get authSignInSubtitle => 'Sign in to access your library.';

  @override
  String get authSignUpSubtitle => 'Register to start organizing your songs.';

  @override
  String get authSignInButton => 'Sign In';

  @override
  String get authSignUpButton => 'Create Account';

  @override
  String get authCreateAccount => 'Create account';

  @override
  String get authNoAccount => 'Don\'t have an account?';

  @override
  String get authHaveAccount => 'Already have an account?';

  @override
  String get authSignInError => 'Could not sign in. Check your credentials.';

  @override
  String get authSignUpError => 'Could not create your account.';

  @override
  String get authPasswordMinLength => 'Password must be at least 8 characters.';

  @override
  String get authPasswordsDontMatch => 'Passwords do not match.';

  @override
  String get authTermsPrefix => 'I agree to the';

  @override
  String get authTermsLink => 'Terms of Service';

  @override
  String get authTermsAnd => 'and';

  @override
  String get authPrivacyLink => 'Privacy Policy';

  @override
  String get authTermsRequired =>
      'Please accept the Terms of Service and Privacy Policy to continue.';

  @override
  String get authRequiredFields => 'Please enter your email and password.';

  @override
  String get authNameRequired => 'Please enter your name.';

  @override
  String get authEmailInvalid => 'Please enter a valid email.';

  @override
  String get authVerifyEmail => 'Verify Email';

  @override
  String get authVerifyEmailTitle => 'Verify your email';

  @override
  String get authVerifyEmailMessage =>
      'We sent a verification link to your email. Open it to confirm your account.';

  @override
  String get authCheckEmail => 'Check inbox';

  @override
  String get authResendEmail => 'Resend verification email';

  @override
  String get authEmailVerificationSent => 'Verification email sent!';

  @override
  String get authResetPassword => 'Reset Password';

  @override
  String get authResetPasswordTitle => 'Reset password';

  @override
  String get authResetPasswordMessage =>
      'Enter your email and we\'ll send you a link to reset your password.';

  @override
  String get authSendResetLink => 'Send Reset Link';

  @override
  String get authResetLinkSent => 'If that email exists, we sent a reset link.';

  @override
  String get authNewPassword => 'New Password';

  @override
  String get authCurrentPassword => 'Current Password';

  @override
  String get authChangePassword => 'Change Password';

  @override
  String get authAccount => 'Account';

  @override
  String get authProfile => 'Profile';

  @override
  String get authEditProfile => 'Edit Profile';

  @override
  String get authNameSaved => 'Name saved successfully!';

  @override
  String get authPasswordChanged => 'Password changed successfully!';

  @override
  String get authPasswordChangeError =>
      'Could not change password. Check your current password.';

  @override
  String get authEmailVerified => 'Email verified';

  @override
  String get authEmailNotVerified => 'Email not verified';

  @override
  String get authCaptchaNotConfigured =>
      'Security verification (captcha) is not configured.';

  @override
  String get authCaptchaCancelled =>
      'Security verification was cancelled or failed. Please try again.';

  @override
  String get authCaptchaWindowTitle => 'Security check (captcha)';

  @override
  String get authCaptchaWaitingMessage =>
      'Complete the security check in the captcha window that just opened.';

  @override
  String get authCaptchaOpenFailed => 'Could not open the captcha window.';

  @override
  String get authOr => 'or';

  @override
  String authContinueWith(String provider) {
    return 'Continue with $provider';
  }

  @override
  String get authSocialNoAccount =>
      'No account available to sign in on this device.';

  @override
  String get authSocialUnavailable =>
      'This device doesn\'t support this sign-in method.';

  @override
  String get authSocialNotConfigured =>
      'Social sign-in isn\'t configured in this build.';

  @override
  String get authSocialRejected =>
      'We couldn\'t verify your account. Please try again.';

  @override
  String get authSocialNetworkError =>
      'Couldn\'t reach the server. Check your connection.';

  @override
  String get authSocialServerError =>
      'The server couldn\'t complete the sign-in. Please try again.';

  @override
  String get authSocialError => 'Couldn\'t sign in.';

  @override
  String get authTwoFactorTitle => 'Verify your identity';

  @override
  String get authTwoFactorSubtitle =>
      'Enter a verification code to finish signing in.';

  @override
  String get authTwoFactorAuthenticator => 'Authenticator';

  @override
  String get authTwoFactorEmail => 'Email';

  @override
  String get authTwoFactorBackup => 'Backup code';

  @override
  String get authTwoFactorCode => 'Verification code';

  @override
  String get authTwoFactorBackupCode => 'Backup code';

  @override
  String get authTwoFactorCodeRequired => 'Enter a valid verification code.';

  @override
  String get authTwoFactorSendCode => 'Send email code';

  @override
  String get authTwoFactorCodeSent =>
      'A verification code was sent to your email.';

  @override
  String get authTwoFactorVerify => 'Verify and sign in';

  @override
  String get authTwoFactorBackToLogin => 'Back to sign in';

  @override
  String get onboardingTitle => 'Welcome to Hosanna';

  @override
  String get onboardingSubtitle =>
      'Accept an invitation to join your church\'s organization.';

  @override
  String onboardingPendingInvites(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count pending invitations',
      one: '1 pending invitation',
    );
    return '$_temp0';
  }

  @override
  String get onboardingNoInvites => 'No pending invitations';

  @override
  String get onboardingNoInvitesDesc =>
      'Ask a church administrator to invite you.';

  @override
  String get onboardingAccept => 'Accept';

  @override
  String get onboardingReject => 'Reject';

  @override
  String get onboardingRole => 'Role';

  @override
  String get onboardingLoadingInvites => 'Loading invitations…';

  @override
  String get onboardingVerifyEmailTitle => 'Verify your email';

  @override
  String get onboardingVerifyEmailDesc =>
      'Confirm your email address using the link we sent to see your church invitations.';

  @override
  String get onboardingCheckAgain => 'I\'ve verified';

  @override
  String get onboardingSignOut => 'Sign Out';

  @override
  String get setupWelcomeTitle => 'Let\'s set up Hosanna';

  @override
  String get setupWelcomeSubtitle =>
      'A few quick choices so songs and services feel right for how you worship.';

  @override
  String get setupWelcomeCta => 'Get started';

  @override
  String get setupRoleTitle => 'How do you use Hosanna?';

  @override
  String get setupRoleSubtitle =>
      'We\'ll open services the way that fits your role. You can change this later in Settings.';

  @override
  String get setupRoleMusician => 'Musician';

  @override
  String get setupRoleMusicianDesc =>
      'Jump straight into songs with chords, capo, and diagrams.';

  @override
  String get setupRoleLeader => 'Leader';

  @override
  String get setupRoleLeaderDesc =>
      'Start from the service order and run-of-show notes.';

  @override
  String get setupFocusTitle => 'What do you play?';

  @override
  String get setupFocusSubtitle =>
      'This sets your default instrument for chord diagrams.';

  @override
  String get setupFocusGuitar => 'Guitar';

  @override
  String get setupFocusBass => 'Bass Guitar';

  @override
  String get setupFocusUkulele => 'Ukulele';

  @override
  String get setupFocusPiano => 'Piano / keys';

  @override
  String get setupFocusVocals => 'Vocals';

  @override
  String get setupFocusVocalsDesc =>
      'Lyrics first — chords stay available when you need them.';

  @override
  String get setupLeaderFocusTitle => 'When you open a song…';

  @override
  String get setupLeaderFocusSubtitle =>
      'Optional — pick an instrument for chord charts when you review songs.';

  @override
  String get setupPrefsTitle => 'Stage-ready defaults';

  @override
  String get setupPrefsSubtitle =>
      'Handy options for rehearsals and live worship.';

  @override
  String get setupPrefDiagrams => 'Show chord diagrams';

  @override
  String get setupPrefDiagramsDesc =>
      'Fingerings above the song when available.';

  @override
  String get setupPrefAwake => 'Keep screen awake';

  @override
  String get setupPrefAwakeDesc =>
      'Don\'t dim while you\'re in a song or service.';

  @override
  String get setupLanguageTitle => 'Language';

  @override
  String get setupLanguageSubtitle =>
      'Choose the language for menus and labels.';

  @override
  String get setupLanguageSystem => 'Match device';

  @override
  String get setupDoneTitle => 'You\'re ready';

  @override
  String get setupDoneSubtitle =>
      'Hosanna is configured for you. Dive into your library whenever you\'re set.';

  @override
  String get setupDoneCta => 'Enter Hosanna';

  @override
  String get setupSkip => 'Skip for now';

  @override
  String setupStepOf(int current, int total) {
    return 'Step $current of $total';
  }

  @override
  String get settingsRedoSetup => 'Run setup again';

  @override
  String get settingsRedoSetupDesc =>
      'Answer the role and instrument questions again.';

  @override
  String get syncSyncing => 'Syncing…';

  @override
  String get syncSynced => 'Synced';

  @override
  String get syncError => 'Sync error';

  @override
  String get syncOffline => 'Offline';

  @override
  String syncLastSynced(Object time) {
    return 'Last synced: $time';
  }

  @override
  String get syncNever => 'Never synced';

  @override
  String get syncNow => 'Sync now';

  @override
  String get songsSavedOffline =>
      'Saved on this device. Changes will sync when you\'re back online.';

  @override
  String get syncPullToRefresh => 'Pull to sync';

  @override
  String get navSongs => 'Songs';

  @override
  String get navServices => 'Services';

  @override
  String get navFolders => 'Folders';

  @override
  String get navCollections => 'Collections';

  @override
  String get navSettings => 'Settings';

  @override
  String get navCircleOfFifths => 'Circle of Fifths';

  @override
  String get navMetronome => 'Metronome';

  @override
  String get navTuner => 'Tuner';

  @override
  String get tunerUnavailable =>
      'The tuner is not available for this instrument.';

  @override
  String get tunerSearching => 'Searching for a pitch';

  @override
  String get tunerInTune => 'In tune';

  @override
  String get tunerFlat => 'Flat';

  @override
  String get tunerSharp => 'Sharp';

  @override
  String get tunerListening => 'Tuner on';

  @override
  String get tunerStopped => 'Stopped';

  @override
  String get tunerPlayString => 'Play one string at a time.';

  @override
  String get tunerTarget => 'Target string';

  @override
  String get tunerDetectedFrequency => 'Detected frequency';

  @override
  String get tunerNone => '—';

  @override
  String get tunerStart => 'Start tuning';

  @override
  String get tunerStop => 'Stop';

  @override
  String get tunerMicrophoneTitle => 'Microphone access';

  @override
  String get tunerMicrophoneRationale =>
      'Hosanna needs the microphone to detect your instrument\'s pitch.';

  @override
  String get tunerMicrophoneDenied =>
      'Microphone access is blocked. Enable it in Settings to use the tuner.';

  @override
  String get tunerAllow => 'Allow';

  @override
  String get tunerOpenSettings => 'Open Settings';

  @override
  String get tunerNotNow => 'Not now';

  @override
  String get tunerMicrophoneError =>
      'Could not start the microphone. Stop and try again.';

  @override
  String get navAgenda => 'Agenda';

  @override
  String get navAssignments => 'Assignments';

  @override
  String get navExportPdf => 'Export PDF';

  @override
  String get navLibrarySection => 'Library';

  @override
  String get navToolsSection => 'Tools';

  @override
  String get agendaEmptyTitle => 'No upcoming events';

  @override
  String get agendaEmptyBody =>
      'Events from your church calendar will appear here once they sync.';

  @override
  String get agendaNoEventsForDay => 'Nothing on this day';

  @override
  String get agendaNoEventsForDayBody =>
      'Pick another day from the strip above.';

  @override
  String get agendaEventDetails => 'Event';

  @override
  String get agendaEventNotFound => 'Event not found';

  @override
  String get agendaEventNotFoundBody =>
      'This event may have been removed or has not synced yet.';

  @override
  String get agendaFieldDate => 'Date';

  @override
  String get agendaFieldTime => 'Time';

  @override
  String get agendaFieldLocation => 'Location';

  @override
  String get agendaFieldNotes => 'Notes';

  @override
  String get agendaFieldResponsibilities => 'Team';

  @override
  String get agendaLinkedService => 'Linked service';

  @override
  String get agendaUnassigned => 'Unassigned';

  @override
  String get agendaTeamAccountableNoPerson =>
      'This team is accountable; no individual has been selected yet.';

  @override
  String get agendaUnknownPerson => 'Member';

  @override
  String get agendaResponsibilityArchived => 'Archived';

  @override
  String get agendaAutoSuggestion => 'Suggested automatically';

  @override
  String get agendaAssignmentPending => 'Awaiting response';

  @override
  String get agendaAssignmentAccepted => 'Accepted';

  @override
  String get agendaAssignmentDeclined => 'Declined';

  @override
  String get agendaAssignmentMixed => 'Mixed';

  @override
  String agendaResponsibilityStatus(String status) {
    return 'Response: $status';
  }

  @override
  String agendaMinutes(int count) {
    return '$count min';
  }

  @override
  String agendaResponsibilityCount(int count) {
    return '$count assigned';
  }

  @override
  String agendaAssigneeCount(int count) {
    return '$count people';
  }

  @override
  String get agendaRequestsTitle => 'Assignment requests';

  @override
  String get agendaRequestsPendingTab => 'Pending';

  @override
  String get agendaRequestsHistoryTab => 'History';

  @override
  String get agendaRequestsResponsibilitiesLabel => 'Responsibilities';

  @override
  String agendaRequestsPendingCount(int count) {
    return '$count awaiting response';
  }

  @override
  String get agendaRequestsAssignedByMultiple => 'Assigned by several people';

  @override
  String get agendaRequestsHistoryEmptyTitle => 'No history yet';

  @override
  String get agendaRequestsHistoryEmptyBody =>
      'Accepted and declined requests appear here.';

  @override
  String get agendaRequestsPartialError =>
      'Some responses were saved. Please try again for the remaining responsibilities.';

  @override
  String get agendaRequestsGroupAcceptedNotice =>
      'You accepted these responsibilities.';

  @override
  String get agendaRequestsGroupDeclinedNotice =>
      'You declined these responsibilities.';

  @override
  String get agendaRequestsMixedNotice =>
      'You responded to these responsibilities.';

  @override
  String get agendaRequestsPendingSection => 'Awaiting your response';

  @override
  String get agendaRequestsHistorySection => 'History';

  @override
  String get agendaRequestsAllCaughtUpBody => 'You have no pending requests.';

  @override
  String get agendaRequestsEmptyTitle => 'No requests';

  @override
  String get agendaRequestsEmptyBody =>
      'When you are assigned to a responsibility, the request appears here.';

  @override
  String get agendaRequestsLoadError => 'Could not load requests';

  @override
  String get agendaRequestsRefreshError =>
      'Could not refresh. Check your connection and try again.';

  @override
  String get agendaRequestsRespondError =>
      'Could not save your response. Please try again.';

  @override
  String get agendaRequestsConflict =>
      'This request was already answered. We refreshed the list.';

  @override
  String get agendaRequestsResponseSaved => 'Response saved.';

  @override
  String get agendaRequestsAccept => 'Accept';

  @override
  String get agendaRequestsDecline => 'Decline';

  @override
  String get agendaRequestsSaving => 'Saving…';

  @override
  String agendaRequestsService(String name) {
    return 'Service: $name';
  }

  @override
  String agendaRequestsAssignedBy(String name) {
    return 'Assigned by $name';
  }

  @override
  String get agendaRequestsAssignedByPlanner => 'Assigned by the planning team';

  @override
  String agendaRequestsRespondedOn(String date) {
    return 'Responded on $date';
  }

  @override
  String get agendaRequestTitle => 'Assignment request';

  @override
  String get agendaRequestAssignedHeading => 'You\'ve been assigned';

  @override
  String agendaRequestInvitedBy(String name) {
    return '$name has invited you to take on a responsibility for a service.';
  }

  @override
  String get agendaRequestInvitedByPlanner =>
      'The planning team has invited you to take on a responsibility for a service.';

  @override
  String get agendaRequestYourAssignment => 'Your assignment';

  @override
  String get agendaRequestUnavailableTitle => 'Assignment unavailable';

  @override
  String get agendaRequestUnavailableBody =>
      'This assignment may have been removed, reassigned, or is no longer available.';

  @override
  String get agendaRequestViewAll => 'View all requests';

  @override
  String get agendaRequestAcceptedNotice => 'You accepted this assignment.';

  @override
  String get agendaRequestDeclinedNotice => 'You declined this assignment.';

  @override
  String get navAllSongs => 'All songs';

  @override
  String get navFavorites => 'Favorites';

  @override
  String get navRecents => 'Recent';

  @override
  String get songsTitle => 'Songs';

  @override
  String get songsSearchHint => 'Search songs…';

  @override
  String get songsEmpty => 'No songs yet';

  @override
  String get songsEmptyDesc =>
      'Songs from your church will appear here once they sync.';

  @override
  String get songsNoResults => 'No matching songs';

  @override
  String get songsNoResultsDesc =>
      'Try a different search or clear your filters.';

  @override
  String get songsFavoritesEmpty => 'No favorites yet';

  @override
  String get songsFavoritesEmptyDesc =>
      'Tap the heart on a song to save it here.';

  @override
  String get songsRecentsEmpty => 'No recent songs';

  @override
  String get songsRecentsEmptyDesc => 'Songs you open will show up here.';

  @override
  String get songsNotFound => 'Song not found';

  @override
  String get songsNotFoundDesc =>
      'This song may have been removed or has not synced yet.';

  @override
  String get songsAllSongs => 'All songs';

  @override
  String get songsFilterByFolder => 'Filter by folder';

  @override
  String get songsFilterByTag => 'Filter by tag';

  @override
  String get songsFilter => 'Filter';

  @override
  String get songsSortBy => 'Sort by';

  @override
  String get songsSortTitle => 'Title';

  @override
  String get songsSortArtist => 'Artist';

  @override
  String get songsSortNumber => 'Song number';

  @override
  String get songsSortUpdated => 'Updated';

  @override
  String get songsSortAdded => 'Recently added';

  @override
  String get songsSortAscending => 'Ascending';

  @override
  String get songsSortDescending => 'Descending';

  @override
  String get songsMatchAll => 'Match all';

  @override
  String get songsMatchAny => 'Match any';

  @override
  String get songsFilterByKey => 'Filter by key';

  @override
  String get songsFilterByCollection => 'Filter by collection';

  @override
  String get songsFilterBySongNumber => 'Song number';

  @override
  String get songsNumberAny => 'Any';

  @override
  String get songsNumberOnly => 'Numbered';

  @override
  String get songsNumberNone => 'Unnumbered';

  @override
  String get songsSearchLyrics => 'Also search in song lyrics';

  @override
  String get songsWithChords => 'Show only songs that have chords';

  @override
  String get songsResetFilters => 'Reset filters';

  @override
  String get songsClear => 'Clear';

  @override
  String get songsClearFilters => 'Clear filters';

  @override
  String get songsClearSearch => 'Clear search';

  @override
  String get songsTitleLabel => 'Title';

  @override
  String get songsArtistLabel => 'Artist';

  @override
  String get songsFolderLabel => 'Folder';

  @override
  String get songsTagsLabel => 'Tags';

  @override
  String get songsChordPro => 'ChordPro';

  @override
  String get songsRawContent => 'Raw content (ChordPro)';

  @override
  String get songsCreate => 'New song';

  @override
  String get songsEdit => 'Edit song';

  @override
  String get songsPreview => 'Preview';

  @override
  String get songsFieldTitle => 'Title';

  @override
  String get songsFieldSubtitle => 'Subtitle';

  @override
  String get songsFieldArtist => 'Artist';

  @override
  String get songsFieldComposer => 'Composer';

  @override
  String get songsFieldLyricist => 'Lyricist';

  @override
  String get songsFieldTranslator => 'Translator';

  @override
  String get songsFieldArranger => 'Arranger';

  @override
  String get songsFieldSongNumber => 'Song number';

  @override
  String get songsFieldKey => 'Key';

  @override
  String get songsFieldOriginalKey => 'Original key';

  @override
  String get songsFieldKeyNone => 'None';

  @override
  String get songsFieldTempo => 'Tempo (BPM)';

  @override
  String get songsFieldTime => 'Time';

  @override
  String get songsFieldDuration => 'Duration (m:ss)';

  @override
  String get songsFieldCapo => 'Capo';

  @override
  String get songsFieldKeyNote => 'Key note';

  @override
  String get songsFieldAlbum => 'Album';

  @override
  String get songsFieldYear => 'Year';

  @override
  String get songsFieldCopyright => 'Copyright';

  @override
  String get songsFieldCcli => 'CCLI';

  @override
  String get songsFieldYoutube => 'YouTube URL / ID';

  @override
  String get songsFieldTagsHint => 'Comma-separated tags';

  @override
  String get songsTabContent => 'Lyrics & chords';

  @override
  String get songsTabMetadata => 'Details';

  @override
  String get songsTitleRequired => 'Title is required.';

  @override
  String get songsChordProHint =>
      '[G]Write lyrics and [C]chords here…\nUse the chips above for verse, chorus, and more.';

  @override
  String get songsEditorInsertVerse => 'Verse';

  @override
  String get songsEditorInsertChorus => 'Chorus';

  @override
  String get songsEditorInsertBridge => 'Bridge';

  @override
  String get songsEditorInsertComment => 'Comment';

  @override
  String get songsEditorInsertVersion => 'Version';

  @override
  String get songsLintAllClear => 'No issues in ChordPro body.';

  @override
  String songsLintSummary(int errors, int warnings, int infos) {
    return '$errors errors · $warnings warnings · $infos hints';
  }

  @override
  String songsLintLine(int line) {
    return 'L$line';
  }

  @override
  String get songsLintDetails => 'Details';

  @override
  String get songsLintUnclosedBrace => 'Unclosed or mismatched curly braces.';

  @override
  String get songsLintUnclosedBracket =>
      'Unclosed or mismatched chord brackets.';

  @override
  String get songsLintEmptyChord => 'Empty chord brackets.';

  @override
  String songsLintUnknownChord(String chord) {
    return 'Unrecognized chord \"$chord\".';
  }

  @override
  String get songsLintMalformedDirective =>
      'Malformed directive — check braces and name.';

  @override
  String songsLintUnknownDirective(String name) {
    return 'Unrecognized directive \"$name\".';
  }

  @override
  String songsLintUnclosedSection(String section) {
    return 'Unclosed $section — missing end_of_$section.';
  }

  @override
  String songsLintUnexpectedEndSection(String section) {
    return 'Unexpected end_of_$section with no matching start.';
  }

  @override
  String get songsLintInvalidYoutube =>
      'YouTube value is not a recognized video URL or ID.';

  @override
  String songsLintInvalidKey(String value) {
    return 'Unusual key \"$value\". Expected G, Am, F#m, …';
  }

  @override
  String get songsLintInvalidTempo =>
      'Tempo should be a BPM number between 20 and 400.';

  @override
  String get songsLintInvalidCapo =>
      'Capo should be a fret number from 0 to 11.';

  @override
  String get songsLintInvalidKeyShift =>
      'Key Shift should be a positive number.';

  @override
  String get songsLintInvalidTime =>
      'Time signature needs a numerator from 1 to 16 and a denominator of 2, 4, 8, or 16.';

  @override
  String get songsLintInvalidDuration =>
      'Duration should be seconds or m:ss (e.g. 3:45).';

  @override
  String get songsNewSong => 'New song';

  @override
  String get songsCreateManually => 'Create manually';

  @override
  String get songsCreateManuallyDesc => 'Title, chords and lyrics.';

  @override
  String get songsImportWithAi => 'Import with AI';

  @override
  String get songsImportWithAiDesc => 'From PDF, image or photo.';

  @override
  String get songsAddSong => 'Add song';

  @override
  String get songsImportSheetMusic => 'Import your sheet music';

  @override
  String get songsImportSheetMusicBody =>
      'Use Logos AI to turn PDFs, images or photos into songs with lyrics, chords and metadata.';

  @override
  String get songsTakePhoto => 'Take photo';

  @override
  String get songsChooseGallery => 'Choose from gallery';

  @override
  String get songsImportPdf => 'Import PDF';

  @override
  String get songsHowItWorks => 'How it works?';

  @override
  String get songsAiAnalyzing => 'Analyzing the sheet music…';

  @override
  String get songsAiAnalyzingBody =>
      'Logos is extracting lyrics, chords and info.';

  @override
  String get songsAiStepProcess => 'Process the file';

  @override
  String get songsAiStepExtract => 'Extract lyrics and chords';

  @override
  String get songsAiStepMetadata => 'Identify metadata (title, key, …)';

  @override
  String get songsAiStepVerify => 'Verify online & enrich metadata';

  @override
  String get songsAiStepDraft => 'Prepare the draft';

  @override
  String get songsAiPleaseWait => 'This may take a few seconds…';

  @override
  String get songsAiResultTitle => 'Import result';

  @override
  String get songsAiCreatedBanner =>
      'Song drafted with AI. Confirm and adjust before saving.';

  @override
  String get songsAiSave => 'Save';

  @override
  String get songsAiEditContent => 'Edit';

  @override
  String get songsAiImportFailed => 'Could not import this sheet music';

  @override
  String get songsAiImportFailedBody =>
      'Try another photo or PDF, or create the song manually.';

  @override
  String get songsAiCancelledTitle => 'Not a song sheet';

  @override
  String get songsAiCancelledBody =>
      'Logos cancelled this import. Try a clearer photo of a chord chart, or create the song manually.';

  @override
  String get songsAiCancelledGeneric =>
      'This image does not look like an importable song.';

  @override
  String get songsAiCancelledNotASong =>
      'This does not look like sheet music or a chord chart.';

  @override
  String get songsAiCancelledUnreadable =>
      'The image is too blurry or dark to read.';

  @override
  String get songsAiCancelledBlank => 'The page looks blank or empty.';

  @override
  String get songsAiCancelledWrongContent =>
      'Text was found, but it is not a song / chord sheet.';

  @override
  String get songsAiCancelledMultiple =>
      'Several songs appear mixed together with no clear primary song.';

  @override
  String get songsAiCancelImport => 'Cancel';

  @override
  String get songsAiDiscardDraft => 'Discard draft';

  @override
  String songsAiConfidence(String percent) {
    return 'AI confidence: $percent%';
  }

  @override
  String get songsAiLowConfidence =>
      'Low confidence — please review lyrics and chords carefully before saving.';

  @override
  String get songsAiSuccessTitle => 'Import complete';

  @override
  String get songsAiSuccessBody => 'Lyrics, chords and metadata were captured.';

  @override
  String get songsAiViewSong => 'View song';

  @override
  String get songsAiImportAnother => 'Import another';

  @override
  String get songsAiPossibleDuplicates => 'Possible matches in your library';

  @override
  String get songsAiPossibleDuplicatesHint =>
      'Open to compare — you’ll return here afterward. Saving still creates a new song.';

  @override
  String get songsAiOpenExisting => 'Open';

  @override
  String get songsAiLintIssues => 'ChordPro issues';

  @override
  String get songsAiFieldComposer => 'Composer';

  @override
  String get songsAiFieldCcli => 'CCLI';

  @override
  String get songsAiFieldDuration => 'Duration';

  @override
  String get songsAiFieldYoutube => 'YouTube';

  @override
  String get songsAiOpenYoutube => 'Open YouTube';

  @override
  String get songsAiCaptureTip =>
      'Use even lighting and avoid glare or blur for best results.';

  @override
  String get songsAiCaptureQualityHint =>
      'This image looks small or low-quality — try a clearer, well-lit photo.';

  @override
  String get songsAiPdfMultiPageHint =>
      'Up to 5 pages are sent for multi-page PDFs.';

  @override
  String get songsEmptyAddHint =>
      'Add a song manually or import one with Logos AI.';

  @override
  String get songsNoContent => 'No content available.';

  @override
  String get songKey => 'Key';

  @override
  String get songCapo => 'Capo';

  @override
  String get songChords => 'Chords';

  @override
  String get songInstrument => 'Instrument';

  @override
  String get songDiagrams => 'Diagrams';

  @override
  String get songControlsTitle => 'Reading Settings';

  @override
  String get songTranspose => 'Transpose';

  @override
  String get songSemitones => 'semitones';

  @override
  String get songOriginal => 'Original';

  @override
  String get songKeySelected => 'Selected';

  @override
  String get songCapoNone => 'None';

  @override
  String songCapoFret(Object fret) {
    return 'Fret $fret';
  }

  @override
  String get songFontSize => 'Font Size';

  @override
  String get songChordNotation => 'Chord Notation';

  @override
  String get songChordNotationDescription =>
      'Choose how chord names are displayed throughout your songs. This does not change the original song data.';

  @override
  String get songChordNotationInternational => 'International (C, D, E)';

  @override
  String get songChordNotationLatin => 'Latin (Do, Re, Mi)';

  @override
  String get songChordNotationGerman => 'German (H instead of B)';

  @override
  String get songChordNotationSargam => 'Indian / Sargam (Sa on C)';

  @override
  String get songChordNotationNashville => 'Nashville numbers (1, 2m, 3m)';

  @override
  String get songShowChords => 'Show Chords';

  @override
  String get songTwoColumn => '2-Column Layout';

  @override
  String get songShowDiagrams => 'Show Diagrams';

  @override
  String get songSectionBackground => 'Tint Section Backgrounds';

  @override
  String get songGuitar => 'Guitar';

  @override
  String get songBass => 'Bass';

  @override
  String get songUkulele => 'Ukulele';

  @override
  String get songPiano => 'Piano';

  @override
  String get instrumentFamilyFretted => 'Fretted';

  @override
  String get instrumentFamilyKeyboard => 'Keyboard';

  @override
  String get settingsInstrumentConfig => 'Instrument settings';

  @override
  String get settingsInstrumentConfigDesc =>
      'Options for the selected instrument — used when rendering chord diagrams.';

  @override
  String get settingsTuning => 'Tuning';

  @override
  String get settingsTuningDesc =>
      'Open-string configuration for chord diagrams.';

  @override
  String get settingsShowFingerNumbers => 'Show finger numbers';

  @override
  String get settingsShowFingerNumbersDesc =>
      'Paint 1–4 inside fretting dots on chord diagrams.';

  @override
  String get settingsShowCapoMarker => 'Show capo on diagrams';

  @override
  String get settingsShowCapoMarkerDesc =>
      'Draw a capo clamp on the nut when a capo is active (CifraClub-style).';

  @override
  String get settingsShowStringLabels => 'Show string names';

  @override
  String get settingsShowStringLabelsDesc =>
      'Label each string under the chord diagram (E A D G B e, etc.).';

  @override
  String get settingsBassRootNotes => 'Root notes only';

  @override
  String get settingsBassRootNotesDesc =>
      'Show a single fretted root (or slash bass) instead of full chord shapes.';

  @override
  String get settingsPianoCompactVoicing => 'Compact voicings';

  @override
  String get settingsPianoCompactVoicingDesc =>
      'For 7th chords and extensions, omit the root from the right hand (e.g. C7 → Bb-E-G).';

  @override
  String get settingsPianoSlashSplit => 'Slash chords: bass in left hand';

  @override
  String get settingsPianoSlashSplitDesc =>
      'Play the slash bass with the left hand and the chord with the right (e.g. A/C#).';

  @override
  String get tuningGuitarStandard => 'Standard';

  @override
  String get tuningGuitarDropD => 'Drop D';

  @override
  String get tuningGuitarSevenString => '7-string';

  @override
  String get tuningBassFiveString => '5-string';

  @override
  String get tuningUkuleleHighG => 'High G';

  @override
  String get tuningUkuleleLowG => 'Low G';

  @override
  String get tuningUkuleleBaritone => 'Baritone';

  @override
  String get songAutoScrollStart => 'Start auto-scroll';

  @override
  String get songAutoScrollPause => 'Pause scroll';

  @override
  String get songAutoScrollSpeed => 'Scroll speed';

  @override
  String get songYoutubeOpenPlayer => 'Listen on YouTube';

  @override
  String get songYoutubeClosePlayer => 'Close player';

  @override
  String get songYoutubePlay => 'Play';

  @override
  String get songYoutubePause => 'Pause';

  @override
  String get songYoutubeRewind => 'Back 10 seconds';

  @override
  String get songYoutubeForward => 'Forward 30 seconds';

  @override
  String get songYoutubeError => 'Couldn\'t play this video';

  @override
  String get songSectionChorus => 'Chorus';

  @override
  String get songSectionBridge => 'Bridge';

  @override
  String get songSectionTab => 'Tab';

  @override
  String get songSectionPart => 'Part';

  @override
  String get songSectionInstrumental => 'Instrumental';

  @override
  String get songRepeatChorus => '(Repeat chorus)';

  @override
  String songKeyPill(Object key) {
    return 'Key: $key';
  }

  @override
  String songCapoPill(Object fret) {
    return 'Capo: fret $fret';
  }

  @override
  String songShapePill(Object key) {
    return 'Shapes: $key';
  }

  @override
  String songOriginalKeyPill(Object key) {
    return 'Original key: $key';
  }

  @override
  String songTranslatorCredit(String name) {
    return 'Translation: $name';
  }

  @override
  String songLyricistCredit(String name) {
    return 'Lyrics: $name';
  }

  @override
  String songArrangerCredit(String name) {
    return 'Arrangement: $name';
  }

  @override
  String songNumberPill(Object number) {
    return 'No. $number';
  }

  @override
  String songCapoOnFret(Object fret) {
    return 'Capo on fret $fret';
  }

  @override
  String get songChangeKey => 'Change key';

  @override
  String songChordTitle(Object chord) {
    return 'Chord: $chord';
  }

  @override
  String songChordNotFound(Object chord) {
    return 'Chord \"$chord\" not found';
  }

  @override
  String songChordNotes(Object notes) {
    return 'Notes: $notes';
  }

  @override
  String songChordSemantics(Object chord) {
    return 'Chord $chord';
  }

  @override
  String get songPreviousChord => 'Previous chord';

  @override
  String get songNextChord => 'Next chord';

  @override
  String get songPrevious => 'Previous';

  @override
  String get songNext => 'Next';

  @override
  String get foldersTitle => 'Folders';

  @override
  String get foldersEmpty => 'No folders yet';

  @override
  String get foldersEmptyDesc =>
      'Folders help organize your church’s song library.';

  @override
  String get folderContentsEmpty => 'This folder is empty';

  @override
  String get folderContentsEmptyDesc =>
      'No songs or subfolders here yet. Add a song, import with Logos AI, or move songs into this folder from Studio.';

  @override
  String get folderContentsEmptyReadonlyDesc =>
      'No songs or subfolders here yet. Ask a leader to add songs in Studio, or check back after the next sync.';

  @override
  String get foldersNoResultsDesc =>
      'Try a different search or clear your filters.';

  @override
  String get collectionsEmpty => 'No collections yet';

  @override
  String get collectionsEmptyDesc =>
      'Collections appear here when your church creates them.';

  @override
  String get collectionsSearchHint => 'Search collections…';

  @override
  String get collectionContentsEmpty => 'This collection is empty';

  @override
  String get collectionContentsEmptyDesc =>
      'No songs in this collection yet. Add songs to it from Studio — a song can belong to several collections at once.';

  @override
  String get collectionContentsEmptyReadonlyDesc =>
      'No songs in this collection yet. Ask a leader to add some in Studio, or check back after the next sync.';

  @override
  String get foldersSubfolders => 'Subfolders';

  @override
  String foldersSongsCount(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count songs',
      one: '1 song',
    );
    return '$_temp0';
  }

  @override
  String get foldersRoot => 'Root';

  @override
  String get foldersViewGrid => 'Grid view';

  @override
  String get foldersViewList => 'List view';

  @override
  String get servicesTitle => 'Services';

  @override
  String get servicesEmpty => 'No services yet';

  @override
  String get servicesEmptyDesc =>
      'Worship services and plans from your church will appear here.';

  @override
  String get servicesSearchHint => 'Search services…';

  @override
  String get servicesNoResults => 'No matching services';

  @override
  String get servicesNoResultsDesc => 'Try a different search.';

  @override
  String get servicesNoResultsFiltersDesc =>
      'Nothing matches these filters. Try clearing them.';

  @override
  String get servicesFilter => 'Filter services';

  @override
  String get servicesSortDate => 'Date';

  @override
  String get servicesSortName => 'Name';

  @override
  String get servicesFilterWhen => 'When';

  @override
  String get servicesFilterDateAll => 'All dates';

  @override
  String get servicesFilterUpcoming => 'Upcoming';

  @override
  String get servicesFilterPast => 'Past';

  @override
  String get servicesFilterToday => 'Today';

  @override
  String get servicesFilterThisWeek => 'This week';

  @override
  String get servicesFilterThisMonth => 'This month';

  @override
  String get servicesFilterStatus => 'Status';

  @override
  String get servicesFilterActive => 'Active';

  @override
  String get servicesFilterArchivedOnly => 'Archived';

  @override
  String get servicesFilterIncludeArchived => 'Active + archived';

  @override
  String get servicesFilterContent => 'Plan';

  @override
  String get servicesFilterContentAny => 'Any';

  @override
  String get servicesFilterWithSongs => 'Has songs';

  @override
  String get servicesFilterWithNotes => 'Has notes';

  @override
  String get servicesFilterEmptyPlan => 'Empty plan';

  @override
  String get servicesNextService => 'Next service';

  @override
  String get servicesNoUpcoming => 'No upcoming services';

  @override
  String get servicesNoUpcomingDesc =>
      'There are no scheduled services right now.';

  @override
  String get servicesItems => 'Items';

  @override
  String get servicesNotes => 'Notes';

  @override
  String get servicesTabElements => 'Elements';

  @override
  String get servicesGeneralNotes => 'General notes';

  @override
  String get servicesItemNotes => 'Item notes';

  @override
  String get servicesOrderedItems => 'Ordered items';

  @override
  String get servicesNoItems => 'No items in this service';

  @override
  String get servicesNoItemsDesc =>
      'This service doesn’t have any moments or songs yet.';

  @override
  String get servicesNotFound => 'Service not found';

  @override
  String get servicesNotFoundDesc =>
      'This service may have been removed or has not synced yet.';

  @override
  String get servicesOrderTitle => 'Service Order';

  @override
  String get servicesArchived => 'Archived';

  @override
  String get servicesLeave => 'Leave';

  @override
  String get servicesLeaveMode => 'Leave Service Mode';

  @override
  String servicesMoments(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count moments',
      one: '1 moment',
    );
    return '$_temp0';
  }

  @override
  String servicesItemOf(Object current, Object total) {
    return 'Item $current of $total';
  }

  @override
  String get servicesAddNotes => 'Tap to add notes…';

  @override
  String get servicesElementSong => 'Song';

  @override
  String get servicesElementWelcome => 'Welcome';

  @override
  String get servicesElementScripture => 'Scripture';

  @override
  String get servicesElementMessage => 'Message';

  @override
  String get servicesElementAnnouncement => 'Announcement';

  @override
  String get servicesElementDefault => 'Element';

  @override
  String get servicesMore => 'More';

  @override
  String get servicesInProgress => 'In progress';

  @override
  String get servicesItemDetail => 'Item detail';

  @override
  String get servicesEstimatedDuration => 'Estimated duration';

  @override
  String get servicesPassage => 'Passage';

  @override
  String get servicesMarkCompleted => 'Mark as completed';

  @override
  String get servicesLeaderNotes => 'Leader notes';

  @override
  String get servicesLeaderNotesHint => 'Add notes about this moment…';

  @override
  String get servicesTeamNotes => 'Team notes';

  @override
  String get servicesNotesEmpty => 'No notes yet';

  @override
  String get servicesNotesEmptyDesc =>
      'Share updates with the team during the service.';

  @override
  String get servicesNotesAdd => 'Add note';

  @override
  String get servicesNotesEdit => 'Edit note';

  @override
  String get servicesNotesDelete => 'Delete';

  @override
  String get servicesNotesDeleteTitle => 'Delete note?';

  @override
  String get servicesNotesDeleteDesc =>
      'This note will be removed for everyone who can see it.';

  @override
  String get servicesNotesHint => 'Write a note for the team…';

  @override
  String get servicesNotesPrivate => 'Private note';

  @override
  String get servicesNotesPrivateDesc => 'Only you can see this note.';

  @override
  String get servicesNotesSubscriptionRequired =>
      'An active subscription is required to add or edit notes.';

  @override
  String get servicesNotesForbidden =>
      'You don’t have permission to change this note.';

  @override
  String get servicesNotesUnauthorized => 'Sign in again to manage notes.';

  @override
  String get servicesNotesNotFound => 'This note no longer exists.';

  @override
  String get servicesNotesElementNotFound => 'That service item was not found.';

  @override
  String get servicesNotesSomeone => 'Someone';

  @override
  String get servicesNotesQuickSend => 'Quick send';

  @override
  String get servicesNotesLongPressPrivate =>
      'Long press to send as a private note.';

  @override
  String get servicesNotesStale => 'Notes may be out of date';

  @override
  String get servicesNotesStaleRetry => 'Tap to refresh';

  @override
  String get servicesNotesServiceSection => 'Whole service';

  @override
  String get servicesNotesServiceSectionDesc =>
      'Notes visible for the entire service, not tied to this item.';

  @override
  String get servicesNotesAddService => 'Add service note';

  @override
  String get servicesNotesAddItem => 'Add item note';

  @override
  String get servicesNotesDestinationSelect => 'Send notes here';

  @override
  String get servicesNotesDestinationSelected => 'Notes go here';

  @override
  String get servicesStartService => 'Start service';

  @override
  String get servicesStartServiceDesc =>
      'Start the live timer when the service begins.';

  @override
  String servicesScheduledWindow(String window) {
    return 'Scheduled $window';
  }

  @override
  String servicesItemRunning(String elapsed) {
    return 'This item · $elapsed';
  }

  @override
  String get servicesNotStarted => 'Not started';

  @override
  String get noteSugReadyToStart => 'Ready to start';

  @override
  String get noteSugStandbyNext => 'Standby for next';

  @override
  String get noteSugGoNextItem => 'Moving to next item';

  @override
  String get noteSugHoldWait => 'Hold — wait';

  @override
  String get noteSugWrapUp => 'Wrap this up';

  @override
  String get noteSugBehindSchedule => 'We\'re behind schedule';

  @override
  String get noteSugAheadSchedule => 'We\'re ahead of schedule';

  @override
  String get noteSugSkipItem => 'Skip this item';

  @override
  String get noteSugExtendMoment => 'Extend this moment';

  @override
  String get noteSugChangeOfPlan => 'Change of plan';

  @override
  String get noteSugLookingGood => 'Looking good';

  @override
  String get noteSugNeedHelp => 'Need help on stage';

  @override
  String get noteSugQuietMoment => 'Quiet moment please';

  @override
  String get noteSugPrayTogether => 'Let\'s pray';

  @override
  String get noteSugDoorsClosing => 'Doors closing';

  @override
  String get noteSugGuestsReady => 'Guests / welcome ready';

  @override
  String get noteSugMicLive => 'Mic live';

  @override
  String get noteSugMicMute => 'Mute that mic';

  @override
  String get noteSugMicCheck => 'Mic check needed';

  @override
  String get noteSugFeedbackMute => 'Feedback — mute now';

  @override
  String get noteSugSpareMic => 'Bring spare mic';

  @override
  String get noteSugSlidesReady => 'Slides ready';

  @override
  String get noteSugNextSlide => 'Next slide';

  @override
  String get noteSugWrongSlide => 'Wrong slide';

  @override
  String get noteSugBlankScreen => 'Blank / blackout screen';

  @override
  String get noteSugLyricsReady => 'Lyrics ready';

  @override
  String get noteSugAdvanceLyrics => 'Advance lyrics';

  @override
  String get noteSugRepeatChorusSlide => 'Repeat chorus on screen';

  @override
  String get noteSugLightsUp => 'Lights up';

  @override
  String get noteSugLightsDown => 'Lights down';

  @override
  String get noteSugLightsAdjust => 'Adjust lights';

  @override
  String get noteSugVideoPlay => 'Play video';

  @override
  String get noteSugVideoIssue => 'Video issue';

  @override
  String get noteSugStreamIssue => 'Stream issue';

  @override
  String get noteSugHouseVolumeDown => 'House volume down';

  @override
  String get noteSugHouseVolumeUp => 'House volume up';

  @override
  String get noteSugVocalsUp => 'Vocals up';

  @override
  String get noteSugBandDown => 'Band down in the mix';

  @override
  String get noteSugVerse1 => 'Verse 1';

  @override
  String get noteSugVerse2 => 'Verse 2';

  @override
  String get noteSugVerse3 => 'Verse 3';

  @override
  String get noteSugChorus => 'Chorus';

  @override
  String get noteSugBridge => 'Bridge';

  @override
  String get noteSugPreChorus => 'Pre-chorus';

  @override
  String get noteSugTag => 'Tag';

  @override
  String get noteSugInstrumental => 'Instrumental';

  @override
  String get noteSugRepeatSection => 'Repeat this section';

  @override
  String get noteSugEndSong => 'End song';

  @override
  String get noteSugBuildUp => 'Build it up';

  @override
  String get noteSugBringDown => 'Bring it down';

  @override
  String get noteSugDrumsVocals => 'Drums + vocals only';

  @override
  String get noteSugSoftPads => 'Soft pads only';

  @override
  String get noteSugCutVocals => 'Cut vocals';

  @override
  String get noteSugBandTakeIt => 'Band take it';

  @override
  String get noteSugSpontaneousStay => 'Stay here — spontaneous';

  @override
  String get noteSugTempoUp => 'Tempo up';

  @override
  String get noteSugTempoDown => 'Tempo down';

  @override
  String get noteSugKeyChange => 'Key change coming';

  @override
  String get noteSugMoreMonitor => 'More me in monitors';

  @override
  String get noteSugLessMonitor => 'Less me in monitors';

  @override
  String get noteSugClickLouder => 'Click / guide louder';

  @override
  String get noteSugLostClick => 'Lost the click';

  @override
  String get noteSugWrongChart => 'Wrong chart / arrangement';

  @override
  String get noteSugReadyNextSong => 'Ready for next song';

  @override
  String get noteSugStartSong => 'Start the song';

  @override
  String get noteSugStartWelcome => 'Start welcome';

  @override
  String get noteSugWrapWelcome => 'Wrap welcome';

  @override
  String get noteSugOpenDoors => 'Open doors';

  @override
  String get noteSugHospitalityReady => 'Hospitality team ready';

  @override
  String get noteSugReaderReady => 'Reader ready';

  @override
  String get noteSugPassageOnScreen => 'Passage on screen';

  @override
  String get noteSugAdvanceVerse => 'Advance verse';

  @override
  String get noteSugSoftUnderscore => 'Soft underscore';

  @override
  String get noteSugAfterReading => 'After reading — next';

  @override
  String get noteSugPastorWalkingUp => 'Pastor walking up';

  @override
  String get noteSugPastorMicLive => 'Pastor mic live';

  @override
  String get noteSugSermonSlidesReady => 'Sermon slides ready';

  @override
  String get noteSugNextSermonSlide => 'Next sermon slide';

  @override
  String get noteSugTimerCheck => 'Timer check';

  @override
  String get noteSugAltarCallComing => 'Altar call coming';

  @override
  String get noteSugClosingPrayer => 'Closing prayer';

  @override
  String get noteSugSoftMusicUnder => 'Soft music underneath';

  @override
  String get noteSugMessageLights => 'Message lighting';

  @override
  String get noteSugAnnouncementsStart => 'Announcements starting';

  @override
  String get noteSugNextAnnouncement => 'Next announcement';

  @override
  String get noteSugWrapAnnouncements => 'Wrap announcements';

  @override
  String get noteSugGivingMoment => 'Giving / offering';

  @override
  String get noteSugConnectionReminder => 'Connection reminder';

  @override
  String get servicesElementEmpty => 'Nothing prepared for this moment';

  @override
  String get servicesElementEmptyDesc =>
      'No passage, content, or item notes were added yet.';

  @override
  String get settingsTitle => 'Settings';

  @override
  String get settingsAppearance => 'Appearance';

  @override
  String get settingsTheme => 'Theme';

  @override
  String get settingsThemeSystem => 'System';

  @override
  String get settingsThemeLight => 'Light';

  @override
  String get settingsThemeDark => 'Dark';

  @override
  String get settingsHighContrast => 'High contrast';

  @override
  String get settingsLanguage => 'Language';

  @override
  String get settingsLanguageLabel => 'App language';

  @override
  String get settingsAccount => 'Account';

  @override
  String get settingsOffline => 'Offline mode';

  @override
  String get settingsTabAccount => 'Account';

  @override
  String get settingsTabWorkspace => 'Organization';

  @override
  String get settingsTabPreferences => 'Preferences';

  @override
  String get settingsTabService => 'Service';

  @override
  String get settingsTabAppearance => 'Appearance';

  @override
  String get settingsTabSong => 'Song';

  @override
  String get settingsSubscriptionInactive => 'No active subscription';

  @override
  String get settingsSubscriptionInactiveDesc =>
      'This organization is read-only until a subscription or trial is active. You can still browse synced content.';

  @override
  String get settingsOrgSwitching => 'Switching organization…';

  @override
  String get settingsActive => 'Active';

  @override
  String get settingsSwitchOrg => 'Switch Organization';

  @override
  String get settingsOrganization => 'Organization';

  @override
  String get settingsSyncLibrary => 'Library Sync';

  @override
  String get settingsSyncLibraryDesc =>
      'Syncs your organization\'s songs, folders and services.';

  @override
  String get settingsSyncNow => 'Sync';

  @override
  String get settingsLastSync => 'Last Sync';

  @override
  String get settingsSyncState => 'Sync State';

  @override
  String get settingsLocalSongs => 'Local Songs';

  @override
  String get settingsSavedServices => 'Saved Services';

  @override
  String get settingsUserId => 'User ID';

  @override
  String get settingsRole => 'Role';

  @override
  String get settingsOrgRoleOwner => 'Owner';

  @override
  String get settingsOrgRoleAdmin => 'Administrator';

  @override
  String get settingsOrgRoleTeamLeader => 'Team leader';

  @override
  String get settingsOrgRoleEditor => 'Editor';

  @override
  String get settingsOrgRoleMusician => 'Musician';

  @override
  String get settingsOrgRoleMember => 'Member';

  @override
  String get settingsOrgRoleGuest => 'Guest';

  @override
  String get settingsOrgRoleMusicContributor => 'Music contributor';

  @override
  String get settingsOrgRoleMusicEditor => 'Music editor';

  @override
  String get settingsOrgRoleMusicLibrarian => 'Song librarian';

  @override
  String get settingsOrgRolePlanningParticipant => 'Planning participant';

  @override
  String get settingsOrgRolePlanningCoordinator => 'Service planner';

  @override
  String get settingsOrgRolePlanningAdministrator => 'Planning administrator';

  @override
  String get settingsOrgRolePlanningLead => 'Team leader';

  @override
  String get settingsOrgRolePlanningManager => 'Planning manager';

  @override
  String get settingsOrgRolePlatformAiUser => 'AI user';

  @override
  String get settingsOrgRolePlatformNotifier => 'Notification sender';

  @override
  String get settingsOrgPermissions => 'Your permissions';

  @override
  String get settingsOrgId => 'Organization ID';

  @override
  String get settingsOrgPermissionSongAccess => 'View songs';

  @override
  String get settingsOrgPermissionSongEdit => 'Edit songs';

  @override
  String get settingsOrgPermissionSongManage => 'Manage songs';

  @override
  String get settingsOrgPermissionAi => 'Use AI tools';

  @override
  String get settingsOrgPermissionPdf => 'Export PDFs';

  @override
  String get settingsActiveOrg => 'Active Organization';

  @override
  String get settingsNoActiveOrg => 'No active organization';

  @override
  String get settingsChangeEmail => 'Change Email';

  @override
  String get settingsNewEmail => 'New Email';

  @override
  String get settingsSaveEmail => 'Save Email';

  @override
  String get settingsEmailChangeSent => 'Email change request sent!';

  @override
  String get settingsEdit => 'Edit';

  @override
  String get settingsCustomTuning => 'Custom tuning';

  @override
  String get settingsCustomTuningDesc =>
      'One string per line: note, frequency in Hz, and optional name.';

  @override
  String get settingsCustomTuningFormat => 'D2, 73.42, Low D';

  @override
  String get settingsCustomTuningInvalid =>
      'Enter at least one valid line in the shown format.';

  @override
  String settingsCustomTuningStrings(int count) {
    return '$count custom strings';
  }

  @override
  String get settingsUseInstrumentTuning => 'Use preset tuning';

  @override
  String get settingsCancel => 'Cancel';

  @override
  String get settingsReading => 'Reading';

  @override
  String get settingsInstrumentCategory => 'Instrument';

  @override
  String get settingsStage => 'Services and stage';

  @override
  String get settingsPedal => 'Page-turner pedal';

  @override
  String get settingsSyncOffline => 'Sync and offline';

  @override
  String get settingsAppearanceLanguage => 'Appearance and language';

  @override
  String get settingsPrivacyAbout => 'Privacy and about';

  @override
  String get settingsOn => 'On';

  @override
  String get settingsOff => 'Off';

  @override
  String get settingsVersion => 'App version';

  @override
  String get settingsCopied => 'Copied';

  @override
  String get settingsSave => 'Save';

  @override
  String get settingsSaving => 'Saving…';

  @override
  String get settingsNameEmpty => 'Name cannot be empty.';

  @override
  String get settingsEmailInvalid => 'Please enter a valid email.';

  @override
  String get settingsMusicianMode => 'Musician mode';

  @override
  String get settingsMusicianModeDesc =>
      'Open services on the first song with chords and annotation tools. Turn off for a run-of-show view with lyrics and timing.';

  @override
  String get settingsServiceOrderSidePanel => 'Service order side panel';

  @override
  String get settingsServiceOrderSidePanelDesc =>
      'On tablets, keep the service order visible beside the current item in both musician and non-musician modes.';

  @override
  String get settingsMinimalLeaderView => 'Minimal leader view';

  @override
  String get settingsMinimalLeaderViewDesc =>
      'Open non-musician services one moment at a time, like Planning Leader Mode. Off shows the complete service order view.';

  @override
  String get servicesCollapseOrderPanel => 'Collapse order panel';

  @override
  String get servicesExpandOrderPanel => 'Expand order panel';

  @override
  String get settingsKeepAwake => 'Keep Screen Awake';

  @override
  String get settingsKeepAwakeDesc =>
      'Prevents the screen from sleeping while viewing songs.';

  @override
  String get settingsSyncAnnotations => 'Sync annotations';

  @override
  String get settingsSyncAnnotationsDesc =>
      'Shares annotations live between all users';

  @override
  String get settingsPedalEnabled => 'Page-turner pedals';

  @override
  String get settingsPedalEnabledDesc =>
      'Use a Bluetooth pedal paired in system settings. Most pedals appear as a keyboard.';

  @override
  String get settingsPedalActionMode => 'Pedal action';

  @override
  String get settingsPedalActionNavigate => 'Next / previous song';

  @override
  String get settingsPedalActionScroll => 'Scroll page';

  @override
  String get settingsPedalPreset => 'Pedal layout';

  @override
  String get settingsPedalPresetUniversal => 'Universal';

  @override
  String get settingsPedalPresetAirTurn => 'AirTurn';

  @override
  String get settingsPedalPresetBlueTurn => 'iRig BlueTurn';

  @override
  String get settingsPedalPresetDonner => 'Donner / generic';

  @override
  String get settingsPedalPresetCustom => 'Custom';

  @override
  String get settingsPedalCustomNext => 'Next key';

  @override
  String get settingsPedalCustomPrev => 'Previous key';

  @override
  String get settingsPedalCustomUnset => 'Not set';

  @override
  String get settingsPedalCustomCaptureTitle => 'Press a pedal key';

  @override
  String get settingsPedalCustomCaptureMessage =>
      'Press the pedal button you want to assign. Pair the pedal in system Bluetooth first.';

  @override
  String get settingsPedalCustomCaptureCancel => 'Cancel';

  @override
  String get settingsNotifications => 'Allow notifications on this device';

  @override
  String get settingsNotificationsDesc =>
      'Lets the server send notifications to this session. Separate from the system notification permission.';

  @override
  String get notificationConsentTitle => 'Allow notifications on this device?';

  @override
  String get notificationConsentMessage =>
      'If allowed, the server can send you service and library updates on this device. You can change this later in Settings.';

  @override
  String get notificationConsentAllow => 'Allow';

  @override
  String get notificationConsentNotNow => 'Not now';

  @override
  String get notificationOpenAction => 'Open';

  @override
  String get settingsSessionsOnly =>
      'Only this device\'s current session is active.';

  @override
  String get metronomeTitle => 'Metronome';

  @override
  String get metronomeDescription => 'Tempo and time signature for rehearsals.';

  @override
  String get metronomeTapTempo => 'Tap Tempo';

  @override
  String get metronomeTimeSignature => 'TIME SIGNATURE';

  @override
  String get metronomeAccent => 'Accent';

  @override
  String get metronomePlay => 'Play';

  @override
  String get metronomePause => 'Pause';

  @override
  String get metronomeAudioUnavailable =>
      'Metronome sound is unavailable on this device.';

  @override
  String get circleOfFifthsTitle => 'Circle of Fifths';

  @override
  String get circleOfFifthsDescription => 'Key and relative-key reference.';

  @override
  String get circleOfFifthsHarmonicField => 'Harmonic Field';

  @override
  String get circleOfFifthsTonic => 'Tonic';

  @override
  String get circleOfFifthsRelativeMinor => 'Relative Minor';

  @override
  String get exportPdfTitle => 'Export PDF';

  @override
  String get comingSoon => 'Coming soon';

  @override
  String get comingSoonDescription =>
      'This feature will be available in a future release.';

  @override
  String get annotationModeTitle => 'Annotations';

  @override
  String get annotationPen => 'Pen';

  @override
  String get annotationEraser => 'Stroke Eraser';

  @override
  String get annotationPixelEraser => 'Partial Eraser';

  @override
  String get annotationLine => 'Line';

  @override
  String get annotationRectangle => 'Rectangle';

  @override
  String get annotationEllipse => 'Circle';

  @override
  String get annotationSelect => 'Select';

  @override
  String get annotationLasso => 'Lasso';

  @override
  String get annotationText => 'Text';

  @override
  String get annotationLayers => 'Layers';

  @override
  String get annotationUndo => 'Undo';

  @override
  String get annotationRedo => 'Redo';

  @override
  String get annotationClear => 'Clear All';

  @override
  String get annotationClearConfirm => 'Clear all annotations for this song?';

  @override
  String get annotationColorPicker => 'Custom Color';

  @override
  String get annotationClose => 'Done';

  @override
  String get annotationRemoteChanges => 'New changes from another device';

  @override
  String get songConflictMessage =>
      'This song changed on another device. Choose which version to use.';

  @override
  String get annotationKeepMine => 'Keep mine';

  @override
  String get annotationReload => 'Reload';

  @override
  String get songVariant => 'Version';

  @override
  String songVariantTooltip(String name) {
    return 'Version: $name';
  }

  @override
  String get settingsLanguageSystem => 'System';

  @override
  String get settingsFontPreview => 'Sample';

  @override
  String get settingsPrivacyPolicy => 'Privacy Policy';

  @override
  String get settingsTermsOfService => 'Terms of Service';

  @override
  String get settingsAnalytics => 'Analytics';

  @override
  String get settingsAnalyticsDescription =>
      'Allow anonymous app usage analytics.';
}
