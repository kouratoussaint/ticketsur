// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appName => 'Tikéo';

  @override
  String get appSlogan => 'Your event in one click';

  @override
  String get welcomeSignIn => 'Sign in';

  @override
  String get verdictPreviewTitle => 'Verdict screens';

  @override
  String get verdictTitleAdmitted => 'ENTRY ALLOWED';

  @override
  String get verdictTitleRefused => 'ENTRY REFUSED';

  @override
  String get verdictTitleIndeterminate => 'STATUS TO CONFIRM';

  @override
  String get verdictVerifying => 'Checking…';

  @override
  String get verdictVerifyingHint => 'Do not let anyone in before the verdict.';

  @override
  String get verdictReasonAccepted => 'Valid ticket — entry allowed';

  @override
  String get verdictReasonAlreadyUsed => 'Ticket already used';

  @override
  String get verdictReasonRevoked => 'Ticket cancelled';

  @override
  String get verdictReasonExpired => 'Ticket expired';

  @override
  String get verdictReasonNotFound => 'Ticket not found';

  @override
  String get verdictReasonWrongEvent => 'Ticket not valid for this event';

  @override
  String get verdictReasonUnauthorized => 'Check not allowed';

  @override
  String get verdictReasonEventInactive => 'Check unavailable for this event';

  @override
  String get verdictReasonRateLimited => 'Too many attempts, try again';

  @override
  String get verdictReasonPending => 'Confirming validation';

  @override
  String get verdictReasonUnavailable => 'Cannot check — connection required';

  @override
  String verdictFirstPassage(String time) {
    return 'First entry at $time';
  }

  @override
  String verdictFirstPassageAt(String time, String checkpoint) {
    return 'First entry at $time · $checkpoint';
  }

  @override
  String verdictReference(String reference) {
    return 'Ref. $reference';
  }

  @override
  String get verdictIndeterminateAdvice =>
      'Do not let anyone in based on the app alone.';

  @override
  String get verdictNextScan => 'Next scan';

  @override
  String get verdictRetry => 'Check again';

  @override
  String get signInTitle => 'Sign in';

  @override
  String get signInEmailLabel => 'Email address';

  @override
  String get signInPasswordLabel => 'Password';

  @override
  String get signInShowPassword => 'Show password';

  @override
  String get signInHidePassword => 'Hide password';

  @override
  String get signInSubmit => 'Sign in';

  @override
  String get signInForgotPassword => 'Forgot password?';

  @override
  String get validationEmailRequired => 'Enter your email address';

  @override
  String get validationEmailInvalid => 'Invalid email address';

  @override
  String get validationPasswordRequired => 'Enter your password';

  @override
  String get authErrorInvalidCredentials =>
      'Incorrect email address or password.';

  @override
  String get authErrorEmailNotConfirmed =>
      'Email address not confirmed. Open the link you received by email.';

  @override
  String get authErrorRateLimited =>
      'Too many attempts. Wait a minute before trying again.';

  @override
  String get authErrorNetwork =>
      'Cannot reach the server. Check your network and try again.';

  @override
  String get authErrorUnknown => 'Something went wrong. Try again.';

  @override
  String get forgotPasswordTitle => 'Forgot password';

  @override
  String get forgotPasswordIntro =>
      'Enter your account\'s email address. You will receive a link to choose a new password.';

  @override
  String get forgotPasswordSubmit => 'Send the link';

  @override
  String forgotPasswordSent(String email) {
    return 'If an account exists for $email, a reset email has just been sent.';
  }

  @override
  String get forgotPasswordBackToSignIn => 'Back to sign in';

  @override
  String get homeTitle => 'Home';

  @override
  String homeSignedInAs(String email) {
    return 'Signed in: $email';
  }

  @override
  String get homeComingSoon =>
      'The promoter and controller spaces are coming in the next versions.';

  @override
  String get homeSignOut => 'Sign out';

  @override
  String get configErrorTitle => 'Missing configuration';

  @override
  String get configErrorHint =>
      'Run the app with --dart-define-from-file=config/staging.json.';

  @override
  String get exitConfirm => 'Press Back again to exit Tikéo';

  @override
  String get navHome => 'Home';

  @override
  String get navEvents => 'Events';

  @override
  String get navTickets => 'Tickets';

  @override
  String get navTeam => 'Team';

  @override
  String get navProfile => 'Profile';

  @override
  String get homeGreeting => 'Welcome to Tikéo';

  @override
  String get profileTitle => 'Profile';

  @override
  String get profileAccountActive => 'Active account';

  @override
  String get profileAbout => 'About';

  @override
  String get orgLoading => 'Loading…';

  @override
  String get orgLoadError => 'Could not load your organizations.';

  @override
  String get orgRetry => 'Try again';

  @override
  String get orgCreateTitle => 'Create your organization';

  @override
  String get orgCreateIntro =>
      'Your organization (company, association, collective…) brings together your events, your tickets and your team. You will be its owner.';

  @override
  String get orgCreateAnotherTitle => 'New organization';

  @override
  String get orgNameLabel => 'Organization or company name';

  @override
  String get orgNameHint => 'E.g. Festival des Nuits Sacrées';

  @override
  String get orgNameRequired => 'Enter a name of at least 2 characters';

  @override
  String get orgCreateSubmit => 'Create the organization';

  @override
  String get orgErrorInvalidName =>
      'Invalid name: between 2 and 120 characters.';

  @override
  String get orgErrorLimit => 'You have reached the limit of 5 organizations.';

  @override
  String orgCreated(String name) {
    return 'Organization “$name” created';
  }

  @override
  String get orgSwitchTitle => 'Switch organization';

  @override
  String get orgSwitchAction => 'Switch';

  @override
  String get orgCreateAction => 'Create an organization';

  @override
  String get orgActiveLabel => 'Organization';

  @override
  String get roleOwner => 'Owner';

  @override
  String get roleManager => 'Manager';

  @override
  String get roleController => 'Controller';

  @override
  String get eventsEmptyTitle => 'No events yet';

  @override
  String get eventsEmptyBody =>
      'Create your first event: title, venue, dates and time zone. It stays a draft until you publish it.';

  @override
  String get eventsEmptyControllerBody =>
      'The events you are assigned to will appear here.';

  @override
  String get eventsFilterEmpty => 'No events in this category.';

  @override
  String get eventsNew => 'New event';

  @override
  String get eventsLoadError => 'Could not load events.';

  @override
  String get eventsFilterActive => 'Upcoming';

  @override
  String get eventsFilterDrafts => 'Drafts';

  @override
  String get eventsFilterPublished => 'Published';

  @override
  String get eventsFilterDone => 'Past';

  @override
  String get eventsFilterAll => 'All';

  @override
  String get eventStatusDraft => 'Draft';

  @override
  String get eventStatusPublished => 'Published';

  @override
  String get eventStatusInProgress => 'In progress';

  @override
  String get eventStatusClosed => 'Closed';

  @override
  String get eventStatusArchived => 'Archived';

  @override
  String get eventStatusCancelled => 'Cancelled';

  @override
  String get eventFormCreateTitle => 'New event';

  @override
  String get eventFormEditTitle => 'Edit the event';

  @override
  String get eventTitleLabel => 'Title';

  @override
  String get eventTitleHint => 'E.g. New Year\'s Eve concert';

  @override
  String get eventVenueLabel => 'Venue (optional)';

  @override
  String get eventVenueHint => 'E.g. Palais des sports, Ouaga 2000';

  @override
  String get eventTimezoneLabel => 'Time zone';

  @override
  String get eventTimezoneHelp =>
      'Times are entered and shown in this time zone.';

  @override
  String get eventStartsLabel => 'Start';

  @override
  String get eventEndsLabel => 'End';

  @override
  String get eventDateLabel => 'Date';

  @override
  String get eventTimeLabel => 'Time';

  @override
  String get eventCapacityLabel => 'Capacity (optional)';

  @override
  String get eventCapacityHint => 'Maximum number of attendees';

  @override
  String get eventFormSubmitCreate => 'Create the draft';

  @override
  String get eventFormSubmitSave => 'Save';

  @override
  String eventCreated(String title) {
    return '“$title” created as a draft';
  }

  @override
  String get eventSaved => 'Changes saved';

  @override
  String get eventErrorTitle => 'Enter a title of 2 to 160 characters.';

  @override
  String get eventErrorVenue => 'The venue must not exceed 160 characters.';

  @override
  String get eventErrorDates =>
      'The end must come after the start, within 31 days.';

  @override
  String get eventErrorTimezone => 'Unknown time zone.';

  @override
  String get eventErrorCapacity => 'Enter a capacity between 1 and 1,000,000.';

  @override
  String get eventErrorCapacityBelowIssued =>
      'The capacity cannot be lower than the number of tickets already issued.';

  @override
  String get eventErrorLocked => 'This event can no longer be edited.';

  @override
  String get eventErrorInvalidTransition =>
      'This status change is not allowed.';

  @override
  String get eventErrorHasTickets =>
      'Tickets have been issued: it cannot go back to draft.';

  @override
  String get eventErrorAlreadyEnded =>
      'This event has already ended: it cannot be published.';

  @override
  String get eventErrorNotFound => 'Event not found or insufficient rights.';

  @override
  String get eventErrorNetwork =>
      'Cannot connect. Check your network and try again.';

  @override
  String get eventErrorUnknown => 'An unexpected error occurred. Try again.';

  @override
  String get eventDetailDates => 'Dates';

  @override
  String get eventDetailVenue => 'Venue';

  @override
  String get eventDetailCapacity => 'Capacity';

  @override
  String eventCapacityValue(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString places',
      one: '1 place',
    );
    return '$_temp0';
  }

  @override
  String get eventNoCapacity => 'Unlimited';

  @override
  String get eventNoVenue => 'Not specified';

  @override
  String eventTimeZoneLine(String zone, String offset) {
    return '$zone ($offset)';
  }

  @override
  String get eventEdit => 'Edit';

  @override
  String get eventLifecycleTitle => 'Status';

  @override
  String get eventLifecycleDraft =>
      'Draft: hidden from controllers. Publish it to issue tickets.';

  @override
  String get eventLifecyclePublished =>
      'Published: you can issue tickets. Entries will be validated as soon as you start the check.';

  @override
  String get eventLifecycleInProgress =>
      'Check in progress: controllers validate entries until you stop the check.';

  @override
  String get eventLifecycleClosed =>
      'Check stopped: no more entries are accepted.';

  @override
  String get eventLifecycleArchived => 'Archived: read only.';

  @override
  String get eventLifecycleCancelled => 'Cancelled: no entries are accepted.';

  @override
  String get eventActionPublish => 'Publish';

  @override
  String get eventActionStart => 'Start the check';

  @override
  String get eventActionClose => 'Close';

  @override
  String get eventActionArchive => 'Archive';

  @override
  String get eventActionDraft => 'Back to draft';

  @override
  String get eventActionCancel => 'Cancel the event';

  @override
  String get eventConfirmPublish =>
      'Tickets can be issued. The check at the gates will begin when you start it.';

  @override
  String get eventConfirmStart =>
      'Assigned controllers can validate entries right away, whatever the time, until you stop the check.';

  @override
  String get eventConfirmClose =>
      'No more entries will be accepted. This cannot be undone.';

  @override
  String get eventConfirmArchive =>
      'The event will become read only. This cannot be undone.';

  @override
  String get eventConfirmDraft =>
      'The event becomes editable again and hidden from controllers.';

  @override
  String get eventConfirmCancel =>
      'No entries will be accepted. This cannot be undone.';

  @override
  String get eventConfirmBack => 'Back';

  @override
  String eventStatusChanged(String status) {
    return 'Status: $status';
  }

  @override
  String get eventNotFoundTitle => 'Event not found';

  @override
  String get homeNextEventTitle => 'Next event';

  @override
  String get homeNoEventBody => 'No upcoming events.';

  @override
  String get homeCreateEvent => 'Create an event';

  @override
  String get homeSeeEvents => 'See events';

  @override
  String get categoriesTitle => 'Ticket categories';

  @override
  String get categoriesEmpty =>
      'No categories. Add one, for example Standard, VIP or Invitation.';

  @override
  String get setupAdd => 'Add';

  @override
  String get setupSave => 'Save';

  @override
  String get setupCancel => 'Cancel';

  @override
  String get setupLoadError => 'Could not load.';

  @override
  String categoryCounts(int issued, int redeemed) {
    return '$issued issued · $redeemed entered';
  }

  @override
  String categoryQuota(int capacity) {
    return 'Quota: $capacity';
  }

  @override
  String get categoryNoQuota => 'No quota';

  @override
  String categoriesTotal(int issued, int capacity) {
    return '$issued tickets issued out of $capacity';
  }

  @override
  String categoriesTotalUnlimited(int issued) {
    return '$issued tickets issued, unlimited capacity';
  }

  @override
  String get categoryNewTitle => 'New category';

  @override
  String get categoryEditTitle => 'Edit the category';

  @override
  String get categoryNameLabel => 'Name';

  @override
  String get categoryNameHint => 'E.g. VIP';

  @override
  String get categoryQuotaLabel => 'Quota (optional)';

  @override
  String get categoryQuotaHelp =>
      'Empty: limited only by the event\'s capacity.';

  @override
  String get categoryDelete => 'Delete';

  @override
  String get categoryDeleteTitle => 'Delete the category?';

  @override
  String categoryDeleteBody(String name) {
    return '“$name” will be deleted. This is not possible if tickets have been issued in it.';
  }

  @override
  String get categorySaved => 'Category saved';

  @override
  String get categoryDeleted => 'Category deleted';

  @override
  String get checkpointsTitle => 'Check gates';

  @override
  String get checkpointsEmpty =>
      'No gates. Add the entrances where your controllers will scan tickets.';

  @override
  String get checkpointActive => 'Active';

  @override
  String get checkpointInactive => 'Disabled: scans refused';

  @override
  String get checkpointNewTitle => 'New gate';

  @override
  String get checkpointEditTitle => 'Rename the gate';

  @override
  String get checkpointNameHint => 'E.g. Main entrance';

  @override
  String get checkpointDeactivateTitle => 'Disable the gate?';

  @override
  String checkpointDeactivateBody(String name) {
    return 'Scans at “$name” will be refused right away, until it is enabled again.';
  }

  @override
  String get checkpointDeactivate => 'Disable';

  @override
  String get checkpointSaved => 'Gate saved';

  @override
  String get setupErrorNotFound => 'Item not found or insufficient rights.';

  @override
  String get setupErrorName => 'Enter a name of 1 to 60 characters.';

  @override
  String get setupErrorNameTaken => 'This name is already used for this event.';

  @override
  String get setupErrorCapacity => 'Enter a quota between 1 and 1,000,000.';

  @override
  String get setupErrorCapacityBelowIssued =>
      'The quota cannot be lower than the tickets already issued.';

  @override
  String get setupErrorHasTickets =>
      'There are tickets in this category: it cannot be deleted.';

  @override
  String get setupErrorLocked => 'Event closed: its setup is frozen.';

  @override
  String get teamInvite => 'Invite';

  @override
  String get teamMembersTitle => 'Members';

  @override
  String get teamInvitationsTitle => 'Pending invitations';

  @override
  String teamInvitationLine(String role, String hint) {
    return '$role · code …$hint';
  }

  @override
  String teamInvitationDetail(String date, int uses, int max) {
    return 'Expires on $date · $uses of $max';
  }

  @override
  String get teamRevoke => 'Revoke';

  @override
  String get teamRevokeTitle => 'Revoke the invitation?';

  @override
  String teamRevokeBody(String hint) {
    return 'The code ending in $hint will no longer work.';
  }

  @override
  String get teamInactive => 'Disabled';

  @override
  String get teamYou => 'You';

  @override
  String get teamControllerTitle => 'Team managed by the promoters';

  @override
  String teamControllerBody(String org) {
    return 'You are a controller for “$org”. The promoters manage the team and your gate assignments.';
  }

  @override
  String get inviteTitle => 'Invite to the team';

  @override
  String get inviteRoleLabel => 'Role';

  @override
  String get inviteRoleControllerHelp =>
      'Scans tickets at the gates assigned to them.';

  @override
  String get inviteRoleManagerHelp =>
      'Manages events, tickets and controllers.';

  @override
  String get inviteValidity => 'Validity';

  @override
  String inviteDays(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days days',
      one: '1 day',
    );
    return '$_temp0';
  }

  @override
  String get inviteUses => 'Number of people';

  @override
  String inviteUsesCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count people',
      one: '1 person',
    );
    return '$_temp0';
  }

  @override
  String get inviteCreate => 'Create the code';

  @override
  String get inviteCodeTitle => 'Invitation code';

  @override
  String get inviteCodeHint =>
      'Share it now. You can find it again in the invitation details while it is active.';

  @override
  String inviteCodeValid(String date) {
    return 'Valid until $date';
  }

  @override
  String get inviteShare => 'Share';

  @override
  String get inviteCopy => 'Copy';

  @override
  String get inviteCopied => 'Code copied';

  @override
  String inviteShareText(String org, String role, String code, String date) {
    return 'Join “$org” on Tikéo as $role. In the app, tap “Join with a code” and enter $code (valid until $date).';
  }

  @override
  String get inviteDone => 'Done';

  @override
  String get memberRoleLabel => 'Role';

  @override
  String get memberActiveLabel => 'Active access';

  @override
  String get memberActiveHelp =>
      'Disabled: no more actions possible, scans refused right away.';

  @override
  String get memberSaved => 'Access updated';

  @override
  String get teamErrorForbidden => 'Action not allowed for your role.';

  @override
  String get teamErrorInvalid => 'Invalid settings.';

  @override
  String get teamErrorMemberNotFound => 'Member not found or access disabled.';

  @override
  String get teamErrorIsOwner => 'The owner cannot be changed.';

  @override
  String get teamErrorIsSelf => 'You cannot change your own access.';

  @override
  String get teamErrorCheckpoint => 'Unknown gate for this event.';

  @override
  String get joinTitle => 'Join an organization';

  @override
  String get joinIntro =>
      'Enter the code you received from an event promoter. It starts with TSI.';

  @override
  String get joinCodeLabel => 'Invitation code';

  @override
  String get joinSubmit => 'Join';

  @override
  String joinWelcome(String org) {
    return 'Welcome to “$org”';
  }

  @override
  String get joinInvalid =>
      'Unknown or revoked code. Check it with the promoter.';

  @override
  String get joinExpired =>
      'This code has expired or has already been used. Ask for a new one.';

  @override
  String get joinAlreadyMember => 'You are already part of this organization.';

  @override
  String get joinRateLimited =>
      'Too many attempts. Try again in fifteen minutes.';

  @override
  String get joinUnauthorized => 'Your session has expired. Sign in again.';

  @override
  String get joinAction => 'Join with a code';

  @override
  String get joinHaveCode => 'I have an invitation code';

  @override
  String get eventTeamTitle => 'Assigned controllers';

  @override
  String get eventTeamEmpty =>
      'Nobody is assigned. Add the members who will scan at this event.';

  @override
  String get eventTeamAllCheckpoints => 'All gates';

  @override
  String get eventTeamAssignTitle => 'Assign a member';

  @override
  String get eventTeamMemberLabel => 'Member';

  @override
  String get eventTeamCheckpointLabel => 'Gate';

  @override
  String get eventTeamAssign => 'Assign';

  @override
  String get eventTeamRemoveTitle => 'Remove the assignment?';

  @override
  String eventTeamRemoveBody(String name) {
    return '$name will no longer be able to scan at this gate.';
  }

  @override
  String get eventTeamRemove => 'Remove';

  @override
  String get eventTeamNoMembers => 'First invite members from the Team tab.';

  @override
  String get eventTeamMemberInactive => 'Access disabled';

  @override
  String get ticketRevokedStamp => 'Ticket cancelled';

  @override
  String get ticketRedeemedStamp => 'USED';

  @override
  String get ticketQrHidden => 'QR hidden';

  @override
  String get ticketFooter =>
      'Single-use ticket. Do not post it: the first one shown at the entrance counts.';

  @override
  String get ticketsNoEventTitle => 'No published events';

  @override
  String get ticketsNoEventBody => 'Publish an event to issue its tickets.';

  @override
  String get ticketsGoEvents => 'See events';

  @override
  String get ticketsEventLabel => 'Event';

  @override
  String ticketsSummary(int issued, int redeemed) {
    return '$issued issued · $redeemed entered';
  }

  @override
  String get ticketsFilterAll => 'All';

  @override
  String get ticketsFilterValid => 'Valid';

  @override
  String get ticketsFilterRedeemed => 'Used';

  @override
  String get ticketsFilterRevoked => 'Cancelled';

  @override
  String get ticketsSearchHint => 'Reference, category, name or phone';

  @override
  String get ticketsEmpty =>
      'No tickets yet. Tap “Issue” to create the first ones.';

  @override
  String get ticketsEmptyFilter => 'No matching tickets.';

  @override
  String get ticketsLoadMore => 'Show more';

  @override
  String ticketsCount(int shown, int total) {
    return '$shown of $total';
  }

  @override
  String get ticketsIssue => 'Issue';

  @override
  String get ticketsControllerBody =>
      'Tickets are managed by the promoters. You will check them at the entrance.';

  @override
  String get ticketStatusIssued => 'Valid';

  @override
  String get ticketStatusRedeemed => 'Used';

  @override
  String get ticketStatusRevoked => 'Cancelled';

  @override
  String get ticketStatusExpired => 'Expired';

  @override
  String get issueTitle => 'Issue tickets';

  @override
  String get issueCategory => 'Category';

  @override
  String issueRemaining(int count) {
    return '$count left';
  }

  @override
  String get issueUnlimited => 'no quota';

  @override
  String get issueQuantity => 'Number of tickets';

  @override
  String get issueQuantityHelp => 'From 1 to 1,000 per batch.';

  @override
  String get issueQuantityError => 'Enter a number between 1 and 1,000.';

  @override
  String issueSubmit(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Issue $count tickets',
      one: 'Issue 1 ticket',
    );
    return '$_temp0';
  }

  @override
  String get issueNoCategory => 'First add a category in the event page.';

  @override
  String get issueDraft => 'Publish the event to issue tickets.';

  @override
  String issueDoneTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count tickets issued',
      one: '1 ticket issued',
    );
    return '$_temp0';
  }

  @override
  String get issueDoneBody =>
      'Share them now. You can also download them again later from their page.';

  @override
  String get issueSharePdf => 'Share as PDF';

  @override
  String get issueSeeTickets => 'See tickets';

  @override
  String get ticketErrorNotFound =>
      'Ticket or event not found, or insufficient rights.';

  @override
  String get ticketErrorNotPublished =>
      'Publish the event before issuing tickets.';

  @override
  String get ticketErrorCategoryCapacity => 'Category quota reached.';

  @override
  String get ticketErrorEventCapacity => 'Event capacity reached.';

  @override
  String get ticketErrorInvalid =>
      'Request refused by the server (quantity or category).';

  @override
  String get ticketDetailTitle => 'Ticket';

  @override
  String get ticketShowQr => 'Show the QR';

  @override
  String get ticketShowQrHint =>
      'Downloading it again is recorded in the organization\'s log.';

  @override
  String get ticketShareImage => 'Share the image';

  @override
  String get ticketSharePdf => 'PDF';

  @override
  String ticketShareText(String event) {
    return 'Your ticket for “$event”. Show this QR code at the entrance.';
  }

  @override
  String get ticketRevoke => 'Cancel the ticket';

  @override
  String get ticketRevokeTitle => 'Cancel this ticket?';

  @override
  String ticketRevokeBody(String reference) {
    return 'Ticket $reference will be refused at the entrance. This cannot be undone.';
  }

  @override
  String get ticketRevokeReason => 'Reason (optional)';

  @override
  String get ticketRevoked => 'Ticket cancelled';

  @override
  String get ticketAlreadyRedeemed =>
      'This ticket has already been used: it can no longer be cancelled.';

  @override
  String ticketIssuedAt(String date) {
    return 'Issued on $date';
  }

  @override
  String ticketRedeemedAt(String date, String checkpoint) {
    return 'Used on $date · $checkpoint';
  }

  @override
  String ticketRevokedAt(String date) {
    return 'Cancelled on $date';
  }

  @override
  String get ticketPreparing => 'Preparing…';

  @override
  String get navControl => 'Check';

  @override
  String get navHistory => 'History';

  @override
  String get controlTitle => 'Entry check';

  @override
  String get controlEmptyTitle => 'No post assigned';

  @override
  String get controlEmptyBody =>
      'A promoter must assign you to an event and a gate. Pull down to refresh.';

  @override
  String get controlWindowOpen => 'Check open';

  @override
  String get controlWindowClosed => 'Check stopped';

  @override
  String get controlChooseDoor => 'Choose your gate';

  @override
  String get controlLoadError => 'Could not load your posts.';

  @override
  String get scannerManualLabel => 'Ticket or badge code';

  @override
  String get scannerManualHelp =>
      'Paste or type the ticket or badge code. It starts with TS1. or TB1.';

  @override
  String get scannerPaste => 'Paste and check';

  @override
  String get scannerValidate => 'Check';

  @override
  String scannerCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count tickets checked',
      one: '1 ticket checked',
      zero: 'No tickets checked',
    );
    return '$_temp0';
  }

  @override
  String get scannerOutsideWindow =>
      'Check not started or stopped: the promoter must start it, otherwise entries will be refused.';

  @override
  String get scannerEmptyClipboard => 'The clipboard does not contain text.';

  @override
  String get historyTitle => 'My recent scans';

  @override
  String get historyEmpty => 'No scans in the last 7 days.';

  @override
  String get historyLoadError => 'Could not load the history.';

  @override
  String get homeControlTitle => 'Check entries';

  @override
  String homeControlBody(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count gates are assigned to you',
      one: '1 gate is assigned to you',
    );
    return '$_temp0';
  }

  @override
  String get eventControl => 'Check entries';

  @override
  String get feedbackTitle => 'Sounds and vibrations';

  @override
  String get feedbackScanSounds => 'Check sounds';

  @override
  String get feedbackScanSoundsHelp =>
      'A distinct sound for each verdict: entry allowed, refused, to confirm.';

  @override
  String get feedbackUiSounds => 'Interface sounds';

  @override
  String get feedbackUiSoundsHelp => 'Navigation and confirmations, discreet.';

  @override
  String get feedbackHaptics => 'Vibrations';

  @override
  String get feedbackPreviewAdmitted => 'Listen: entry allowed';

  @override
  String get feedbackPreviewRefused => 'Listen: entry refused';

  @override
  String get feedbackPreviewIndeterminate => 'Listen: to confirm';

  @override
  String get scannerHint => 'Place the QR code in the frame';

  @override
  String get scannerManual => 'Enter the code';

  @override
  String get scannerTorchOn => 'Turn on the flashlight';

  @override
  String get scannerTorchOff => 'Turn off the flashlight';

  @override
  String get scannerLeave => 'Leave the post';

  @override
  String get cameraDeniedTitle => 'Camera access denied';

  @override
  String get cameraDeniedBody =>
      'Allow the camera for Tikéo in the Android settings (Apps › Tikéo › Permissions), then try again. You can also enter the code.';

  @override
  String get cameraErrorTitle => 'Camera unavailable';

  @override
  String get cameraErrorBody =>
      'Close other apps using the camera, then try again. You can also enter the code.';

  @override
  String get cameraRetry => 'Try again';

  @override
  String get homeQuickTitle => 'Quick actions';

  @override
  String get homeQuickNewEvent => 'New event';

  @override
  String get homeQuickIssue => 'Issue';

  @override
  String get homeQuickInvite => 'Invite the team';

  @override
  String get eventErrorIncomplete =>
      'Add a cover photo and a city before publishing.';

  @override
  String get eventErrorCity => 'Enter a city of 2 to 80 characters.';

  @override
  String get eventErrorAddress => 'Address of 200 characters at most.';

  @override
  String get eventErrorDescription =>
      'Description of 2,000 characters at most.';

  @override
  String get eventErrorCover =>
      'Photo refused: choose a JPEG, PNG or WebP image of 2 MB at most.';

  @override
  String get eventKindConcert => 'Concert';

  @override
  String get eventKindConference => 'Conference';

  @override
  String get eventKindWorship => 'Worship';

  @override
  String get eventKindSport => 'Sport';

  @override
  String get eventKindWedding => 'Wedding';

  @override
  String get eventKindTraining => 'Training';

  @override
  String get eventKindGala => 'Gala';

  @override
  String get eventKindOther => 'Other';

  @override
  String get eventStepInfo => 'Details';

  @override
  String get eventStepWhenWhere => 'Date and venue';

  @override
  String get eventStepCover => 'Photo';

  @override
  String get eventStepReview => 'Preview';

  @override
  String eventStepCounter(int current, int total) {
    return 'Step $current of $total';
  }

  @override
  String get eventStepNext => 'Next';

  @override
  String get eventStepBack => 'Previous';

  @override
  String get eventKindLabel => 'Event type';

  @override
  String get eventDescriptionLabel => 'Description (optional)';

  @override
  String get eventDescriptionHint => 'Program, artists, access instructions…';

  @override
  String get eventTaglineLabel => 'Tagline (optional)';

  @override
  String get eventTaglineHint => 'A short sentence printed on the ticket';

  @override
  String get eventCityLabel => 'City';

  @override
  String get eventCityHint => 'E.g. Ouagadougou';

  @override
  String get eventCityHelp => 'Required to publish.';

  @override
  String get eventAddressLabel => 'Address (optional)';

  @override
  String get eventAddressHint => 'District, street, landmark';

  @override
  String get eventCoverTitle => 'Cover photo';

  @override
  String get eventCoverHelp =>
      'Landscape format recommended. It appears on the event page, shared tickets and the check screen. Required to publish.';

  @override
  String get eventCoverGallery => 'Gallery';

  @override
  String get eventCoverCamera => 'Camera';

  @override
  String get eventCoverChange => 'Change the photo';

  @override
  String get eventCoverAdd => 'Add a photo';

  @override
  String get eventCoverRemove => 'Remove';

  @override
  String get eventCoverEmpty => 'No photo yet';

  @override
  String get eventCoverSaved => 'Photo saved';

  @override
  String get eventCoverUploadFailed =>
      'Event saved, but the photo could not be sent. Try again from the event page.';

  @override
  String get eventCoverLater =>
      'You can also add it later from the event page.';

  @override
  String get eventReviewTitle => 'Here is your event';

  @override
  String get eventReviewHint =>
      'Check the details, then save. The event stays a draft until you publish it.';

  @override
  String get eventCityMissing => 'City to specify';

  @override
  String get eventToCompleteTitle => 'To complete before publishing';

  @override
  String get eventMissingCover => 'Cover photo';

  @override
  String get eventMissingCity => 'City';

  @override
  String get eventDetailDescription => 'Description';

  @override
  String get eventDetailAddress => 'Address';

  @override
  String get eventDetailKind => 'Type';

  @override
  String get authErrorWeakPassword =>
      'Password too weak: at least 8 characters, with letters and numbers.';

  @override
  String get authErrorSamePassword =>
      'The new password must be different from the current one.';

  @override
  String get authErrorEmailTaken =>
      'This address is already used by another account.';

  @override
  String get profileEdit => 'Edit profile';

  @override
  String get profileEditTitle => 'My profile';

  @override
  String get profileNameLabel => 'Display name';

  @override
  String get profileNameHint => 'First and last name';

  @override
  String get profileNameError => 'Enter a name of 2 to 60 characters.';

  @override
  String get profilePhoneLabel => 'Phone (optional)';

  @override
  String get profilePhoneHint => 'E.g. 70 12 34 56';

  @override
  String get profilePhoneHelp =>
      '8-digit Burkinabe number, or international format (+225…).';

  @override
  String get profilePhoneError => 'Invalid phone number.';

  @override
  String get profileEmailLabel => 'Email address';

  @override
  String get profileSave => 'Save';

  @override
  String get profileSaved => 'Profile saved';

  @override
  String get profilePhotoChange => 'Change the photo';

  @override
  String get profilePhotoSaved => 'Profile photo saved';

  @override
  String get profilePhotoError =>
      'Photo refused: JPEG, PNG or WebP image of 1 MB at most.';

  @override
  String get profileLoadError => 'Could not load your profile.';

  @override
  String get profileErrorUnknown => 'Could not save. Try again.';

  @override
  String get profileSecurityTitle => 'Security';

  @override
  String get profileChangePassword => 'Change password';

  @override
  String get profileChangeEmail => 'Change email address';

  @override
  String get profileSignOutEverywhere => 'Sign out all devices';

  @override
  String get profileSignOutEverywhereBody =>
      'All your sessions will be closed, including this one. You will need to sign in again.';

  @override
  String get profileCurrentPassword => 'Current password';

  @override
  String get profileNewPassword => 'New password';

  @override
  String get profileConfirmPassword => 'Confirm the new password';

  @override
  String get profilePasswordTooShort => 'At least 8 characters.';

  @override
  String get profilePasswordMismatch => 'The two passwords differ.';

  @override
  String get profilePasswordRequired => 'Enter your current password.';

  @override
  String get profileWrongPassword => 'Incorrect current password.';

  @override
  String get profilePasswordChanged => 'Password changed';

  @override
  String get profileNewEmail => 'New email address';

  @override
  String get profileEmailHelp =>
      'A confirmation link will be sent to the new address. It will only replace the current one after confirmation.';

  @override
  String get profileEmailSame => 'This is already your address.';

  @override
  String profileEmailSent(String email) {
    return 'Confirmation link sent to $email.';
  }

  @override
  String get profileSend => 'Send the link';

  @override
  String get profileDangerTitle => 'Sensitive area';

  @override
  String get profileDeleteAccount => 'Delete my account';

  @override
  String get profileDeleteBody =>
      'Your account will be deleted in 30 days: your personal data will be erased, tickets already issued stay with your organizations, and the organizations you own will be suspended. You can cancel until then. Type DELETE to confirm.';

  @override
  String get profileDeleteWord => 'DELETE';

  @override
  String get profileDeleteConfirm => 'Schedule the deletion';

  @override
  String profileDeletionPending(String date) {
    return 'Account deletion scheduled on $date.';
  }

  @override
  String get profileDeletionCancel => 'Cancel the deletion';

  @override
  String get profileDeletionCancelled => 'Deletion cancelled';

  @override
  String get profileDeletionRequested => 'Deletion scheduled in 30 days';

  @override
  String get profileCancel => 'Cancel';

  @override
  String get profileConfirm => 'Confirm';

  @override
  String get orgCardTitle => 'Organization';

  @override
  String get orgEdit => 'Edit the profile';

  @override
  String get orgEditTitle => 'Organization profile';

  @override
  String get orgEditHelp =>
      'This information appears on your tickets and, soon, on the public page of your events.';

  @override
  String get orgPhoneLabel => 'Contact phone (optional)';

  @override
  String get orgEmailLabel => 'Contact email (optional)';

  @override
  String get orgCityLabel => 'City (optional)';

  @override
  String get orgLogoChange => 'Change the logo';

  @override
  String get orgLogoSaved => 'Logo saved';

  @override
  String get orgSaved => 'Profile saved';

  @override
  String get orgLeave => 'Leave the organization';

  @override
  String orgLeaveTitle(String name) {
    return 'Leave “$name”?';
  }

  @override
  String get orgLeaveBody =>
      'You will lose access to its events, tickets and checks. To come back, you will need a new invitation code.';

  @override
  String orgLeft(String name) {
    return 'You left “$name”';
  }

  @override
  String get orgErrorNotFound =>
      'Organization not found or insufficient rights.';

  @override
  String get orgErrorPhone => 'Invalid phone number.';

  @override
  String get orgErrorEmail => 'Invalid email address.';

  @override
  String get orgErrorCity => 'City of 2 to 80 characters.';

  @override
  String get orgErrorLogo =>
      'Logo refused: JPEG, PNG or WebP image of 1 MB at most.';

  @override
  String get orgErrorLastOwner =>
      'You are the last owner: appoint another one before leaving.';

  @override
  String get dashboardTitle => 'Dashboard';

  @override
  String get dashboardOpen => 'Live dashboard';

  @override
  String get dashboardLive => 'Live';

  @override
  String get dashboardClosed => 'Check closed';

  @override
  String get dashboardStale => 'Not refreshed';

  @override
  String dashboardUpdatedAt(String time) {
    return 'Refreshed at $time';
  }

  @override
  String dashboardStaleBody(String time) {
    return 'Connection lost: figures from $time. Retrying automatically.';
  }

  @override
  String get dashboardRefresh => 'Refresh';

  @override
  String get dashboardAttendance => 'Entry rate';

  @override
  String dashboardAdmittedCount(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString entries',
      one: '1 entry',
      zero: 'No entries',
    );
    return '$_temp0';
  }

  @override
  String dashboardIssuedOf(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString tickets issued',
      one: '1 ticket issued',
    );
    return 'out of $_temp0';
  }

  @override
  String dashboardCapacityLine(String value) {
    return 'Capacity: $value';
  }

  @override
  String get dashboardKpiAdmitted => 'Entered';

  @override
  String get dashboardKpiRemaining => 'Expected';

  @override
  String get dashboardKpiRefused => 'Refused';

  @override
  String dashboardKpiRate(int minutes) {
    return 'Entries / $minutes min';
  }

  @override
  String get dashboardTimelineTitle => 'Entries over time';

  @override
  String dashboardTimelineStepMinutes(int minutes) {
    return 'Per $minutes-minute slot';
  }

  @override
  String dashboardTimelineStepHours(int hours) {
    String _temp0 = intl.Intl.pluralLogic(
      hours,
      locale: localeName,
      other: 'Per $hours-hour slot',
      one: 'Per 1-hour slot',
    );
    return '$_temp0';
  }

  @override
  String get dashboardTimelineEmpty =>
      'Entries will appear here from the first scan.';

  @override
  String get dashboardLegendAdmitted => 'Entries';

  @override
  String get dashboardLegendRefused => 'Refused';

  @override
  String dashboardTimelineSemantics(
    int accepted,
    int refused,
    String from,
    String to,
  ) {
    return '$accepted entries and $refused refusals between $from and $to';
  }

  @override
  String get dashboardRefusalsTitle => 'Refusal reasons';

  @override
  String get dashboardOtherReason => 'Other reason';

  @override
  String get dashboardCategoriesTitle => 'By category';

  @override
  String dashboardCategoryLine(int admitted, int issued) {
    final intl.NumberFormat admittedNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String admittedString = admittedNumberFormat.format(admitted);
    final intl.NumberFormat issuedNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String issuedString = issuedNumberFormat.format(issued);

    String _temp0 = intl.Intl.pluralLogic(
      admitted,
      locale: localeName,
      other: '$admittedString entered',
      one: '1 entered',
      zero: 'None entered',
    );
    return '$_temp0 out of $issuedString';
  }

  @override
  String dashboardQuota(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    return 'Quota: $countString';
  }

  @override
  String get dashboardCheckpointsTitle => 'By gate';

  @override
  String dashboardCheckpointLine(int admitted, int refused) {
    final intl.NumberFormat admittedNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String admittedString = admittedNumberFormat.format(admitted);
    final intl.NumberFormat refusedNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String refusedString = refusedNumberFormat.format(refused);

    String _temp0 = intl.Intl.pluralLogic(
      admitted,
      locale: localeName,
      other: '$admittedString entries',
      one: '1 entry',
      zero: 'No entries',
    );
    String _temp1 = intl.Intl.pluralLogic(
      refused,
      locale: localeName,
      other: '$refusedString refusals',
      one: '1 refusal',
      zero: 'no refusals',
    );
    return '$_temp0 · $_temp1';
  }

  @override
  String get dashboardCheckpointInactive => 'Closed';

  @override
  String dashboardLastScan(String time) {
    return 'Last scan at $time';
  }

  @override
  String get dashboardNoScan => 'No scans';

  @override
  String get dashboardControllersTitle => 'Controllers';

  @override
  String dashboardRevokedExpired(int revoked, int expired) {
    final intl.NumberFormat revokedNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String revokedString = revokedNumberFormat.format(revoked);
    final intl.NumberFormat expiredNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String expiredString = expiredNumberFormat.format(expired);

    return 'Tickets cancelled: $revokedString · expired: $expiredString';
  }

  @override
  String get dashboardNoTickets => 'No tickets issued for this event.';

  @override
  String get dashboardIssueTickets => 'Issue tickets';

  @override
  String get dashboardErrorNotFound =>
      'Dashboard unavailable: event not found or insufficient rights.';

  @override
  String get dashboardErrorLoad => 'Could not load the dashboard.';

  @override
  String get homeDashboard => 'Follow entries live';

  @override
  String get holderTitle => 'Holder';

  @override
  String get holderOptional => 'Holder (optional)';

  @override
  String get holderOptionalHint =>
      'The name is printed on the ticket. Without a holder, the ticket belongs to whoever carries it.';

  @override
  String get holderName => 'Full name';

  @override
  String get holderPhone => 'Phone';

  @override
  String get holderPhoneHelp => 'E.g. 70 12 34 56 or +225 07 08 09 10 11';

  @override
  String get holderEmail => 'Email';

  @override
  String get holderNone => 'No holder: bearer ticket';

  @override
  String get holderAdd => 'Add a holder';

  @override
  String get holderEdit => 'Edit the holder';

  @override
  String get holderSave => 'Save';

  @override
  String get holderSaved => 'Holder saved';

  @override
  String get holderErrorName => 'Name of 120 characters at most.';

  @override
  String get holderErrorPhone => 'Invalid phone number.';

  @override
  String get holderErrorEmail => 'Invalid email address.';

  @override
  String get ticketErrorNotEditable =>
      'Only a valid ticket, not yet used, can change holder.';

  @override
  String ticketCardHolder(String name) {
    return 'Holder: $name';
  }

  @override
  String get importTitle => 'Import a list';

  @override
  String get importEntry => 'Import a list (Excel, CSV)';

  @override
  String get importIntro =>
      'One row per attendee. Recognized columns: name (or first and last name), phone, email and category. Excel (.xlsx) or CSV file, 1,000 rows at most.';

  @override
  String get importPick => 'Choose a file';

  @override
  String get importChange => 'Change file';

  @override
  String get importTemplate => 'Share a template to fill in';

  @override
  String importRowsRead(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString rows read',
      one: '1 row read',
      zero: 'No rows read',
    );
    return '$_temp0';
  }

  @override
  String get importDefaultCategory => 'Category for rows without a category';

  @override
  String get importNoCategory =>
      'First create a ticket category for this event.';

  @override
  String get importErrorUnsupported =>
      'Unsupported format: choose an Excel (.xlsx) or CSV file.';

  @override
  String get importErrorLegacy =>
      'Old Excel format (.xls): save the file as .xlsx or CSV.';

  @override
  String get importErrorUnreadable => 'Unreadable or damaged file.';

  @override
  String get importErrorTooLarge => 'File too large (5 MB at most).';

  @override
  String get importErrorNoName =>
      'Name column not found: add a “Name” header above the list.';

  @override
  String get importErrorEmpty => 'No rows to import in this file.';

  @override
  String importReady(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString rows ready',
      one: '1 row ready',
      zero: 'No rows ready',
    );
    return '$_temp0';
  }

  @override
  String importErrorCount(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString with errors',
      one: '1 with errors',
    );
    return '$_temp0';
  }

  @override
  String importWarningCount(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString to check',
      one: '1 to check',
    );
    return '$_temp0';
  }

  @override
  String get importColumnsTitle => 'Recognized columns';

  @override
  String get importColumnsGuessed =>
      'No header: columns guessed from their content.';

  @override
  String get importColumnName => 'Name';

  @override
  String get importColumnFirstName => 'First name';

  @override
  String get importColumnPhone => 'Phone';

  @override
  String get importColumnEmail => 'Email';

  @override
  String get importColumnCategory => 'Category';

  @override
  String importColumnFrom(String field, String header) {
    return '$field ← “$header”';
  }

  @override
  String importColumnAt(String field, String letter) {
    return '$field ← column $letter';
  }

  @override
  String get importPerCategoryTitle => 'By category';

  @override
  String importQuotaCategory(String category, int wanted, int remaining) {
    return '$category: $wanted requested, $remaining left';
  }

  @override
  String importQuotaEvent(int wanted, int remaining) {
    return 'Event capacity: $wanted requested, $remaining places left';
  }

  @override
  String get importErrorsTitle => 'Rows with errors';

  @override
  String get importWarningsTitle => 'To check';

  @override
  String importLine(int line, String reason) {
    return 'Row $line · $reason';
  }

  @override
  String importMore(int count) {
    return '… and $count more';
  }

  @override
  String get importProblemNameMissing => 'name missing';

  @override
  String get importProblemNameTooLong =>
      'name too long (120 characters at most)';

  @override
  String get importProblemPhone => 'invalid phone';

  @override
  String get importProblemEmail => 'invalid email';

  @override
  String importProblemCategory(String label) {
    return 'unknown category “$label”';
  }

  @override
  String get importProblemNoCategory => 'category missing';

  @override
  String get importWarningPhone => 'same phone as a previous row';

  @override
  String get importWarningEmail => 'same email as a previous row';

  @override
  String get importPreviewTitle => 'Preview';

  @override
  String get importSkipErrors => 'Skip rows with errors';

  @override
  String get importTooMany =>
      '1,000 tickets at most per import: split the list into several files.';

  @override
  String importSubmit(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Issue $countString tickets',
      one: 'Issue 1 ticket',
      zero: 'Issue the tickets',
    );
    return '$_temp0';
  }

  @override
  String sendMessageNamed(
    String name,
    String event,
    String date,
    String place,
  ) {
    return 'Hello $name, here is your ticket for “$event”, $date$place. Show the QR code at the entrance. Single-use ticket: do not pass it on to anyone.';
  }

  @override
  String sendMessage(String event, String date, String place) {
    return 'Hello, here is your ticket for “$event”, $date$place. Show the QR code at the entrance. Single-use ticket: do not pass it on to anyone.';
  }

  @override
  String sendSubject(String event) {
    return 'Your ticket: $event';
  }

  @override
  String get sendChannelWhatsApp => 'WhatsApp';

  @override
  String get sendChannelSms => 'SMS';

  @override
  String get sendChannelEmail => 'Email';

  @override
  String get sendTitle => 'Send to the holder';

  @override
  String get sendNoContact =>
      'Add a phone number or email to the holder to send them their ticket.';

  @override
  String get sendConfirmTitle => 'Was the ticket sent?';

  @override
  String sendConfirmBody(String channel) {
    return 'Confirm once the message has been sent by $channel. Only confirmed sends are recorded.';
  }

  @override
  String get sendConfirmYes => 'Yes, sent';

  @override
  String get sendConfirmNo => 'No';

  @override
  String get sendRecorded => 'Send recorded';

  @override
  String get sendMissingWhatsApp => 'WhatsApp is not installed on this phone.';

  @override
  String get sendMissingSms => 'No SMS app available.';

  @override
  String get sendMissingEmail => 'No email app set up on this phone.';

  @override
  String get sendFailed => 'Could not open. Try again.';

  @override
  String sendLast(String channel, String date) {
    return 'Last sent: $channel, $date';
  }

  @override
  String ticketSentVia(String channel, String date) {
    return 'Sent by $channel on $date';
  }

  @override
  String get ticketErrorNotSendable =>
      'Only a valid ticket, not yet used, can be sent.';

  @override
  String get sendBatchTitle => 'Send the tickets';

  @override
  String get sendBatchIntro =>
      'Valid tickets never sent, one by one: the app opens on the right conversation with the ticket attached, you tap Send, then confirm here.';

  @override
  String sendBatchProgress(int current, int total) {
    return 'Ticket $current of $total';
  }

  @override
  String sendBatchStats(int sent, int skipped) {
    String _temp0 = intl.Intl.pluralLogic(
      sent,
      locale: localeName,
      other: '$sent sent',
      one: '1 sent',
      zero: 'None sent',
    );
    String _temp1 = intl.Intl.pluralLogic(
      skipped,
      locale: localeName,
      other: '$skipped skipped',
      one: '1 skipped',
      zero: 'none skipped',
    );
    return '$_temp0 · $_temp1';
  }

  @override
  String sendBatchSend(String channel) {
    return 'Send by $channel';
  }

  @override
  String get sendBatchSkip => 'Skip';

  @override
  String get sendBatchRetry => 'Try again';

  @override
  String get sendBatchNext => 'Yes, sent · next';

  @override
  String sendBatchEmptyTitle(String channel) {
    return 'No tickets to send by $channel';
  }

  @override
  String get sendBatchEmptyPhone =>
      'Only valid tickets, never sent, whose holder has a phone number are offered.';

  @override
  String get sendBatchEmptyEmail =>
      'Only valid tickets, never sent, whose holder has an email address are offered.';

  @override
  String get sendBatchDoneTitle => 'Series finished';

  @override
  String get sendBatchClose => 'Close';

  @override
  String get sendBatchLoadError => 'Could not load the tickets to send.';

  @override
  String get reportAction => 'Report';

  @override
  String get reportSheetTitle => 'Event report';

  @override
  String get reportPdf => 'PDF summary';

  @override
  String get reportPdfHint =>
      'Key figures, entries, categories, gates, refusals and controllers.';

  @override
  String get reportCsv => 'Ticket list (Excel, CSV)';

  @override
  String get reportCsvHint =>
      'One ticket per row, holders included. Each export is recorded in the organization\'s log.';

  @override
  String get reportErrorNotFound =>
      'Report unavailable: event not found or insufficient rights.';

  @override
  String get reportErrorLoad => 'Could not prepare the report. Try again.';

  @override
  String get reportTitle => 'Event report';

  @override
  String reportStatsAt(String date) {
    return 'Figures as of $date';
  }

  @override
  String get reportIssued => 'Tickets issued';

  @override
  String get reportAdmitted => 'Entered';

  @override
  String get reportAttendance => 'Entry rate';

  @override
  String get reportNoShow => 'Expected, not entered';

  @override
  String get reportRevoked => 'Cancelled';

  @override
  String get reportRefused => 'Refused at check';

  @override
  String get reportTimeline => 'Entries over time';

  @override
  String get reportCategories => 'By category';

  @override
  String get reportCheckpoints => 'By gate';

  @override
  String get reportRefusals => 'Refusal reasons';

  @override
  String get reportControllers => 'Controllers';

  @override
  String get reportColCategory => 'Category';

  @override
  String get reportColQuota => 'Quota';

  @override
  String get reportColIssued => 'Issued';

  @override
  String get reportColAdmitted => 'Entered';

  @override
  String get reportColRate => 'Rate';

  @override
  String get reportColCheckpoint => 'Gate';

  @override
  String get reportColRefused => 'Refused';

  @override
  String get reportColLastScan => 'Last scan';

  @override
  String get reportColReason => 'Reason';

  @override
  String get reportColCount => 'Count';

  @override
  String get reportColController => 'Controller';

  @override
  String get reportUnlimited => 'Unlimited';

  @override
  String get reportNone => 'None';

  @override
  String reportPage(int page, int pages) {
    return 'Page $page of $pages';
  }

  @override
  String get reportCsvHeader =>
      'Reference;Category;Type;Status;Holder;Phone;Email;Issued on;Entered on;Gate;Cancelled on;Last sent;Sent on';

  @override
  String get categoryInvitationLabel => 'Invitation category';

  @override
  String get categoryInvitationHelp =>
      'Its tickets are presented as invitations (card, PDF, message). The entrance check does not change.';

  @override
  String get categoryInvitationBadge => 'Invitations';

  @override
  String get ticketInvitation => 'Invitation';

  @override
  String ticketInvitationOf(String category) {
    return 'Invitation $category';
  }

  @override
  String get invitationFooter =>
      'Personal single-use invitation. Do not post it: the first one shown at the entrance counts.';

  @override
  String invitationShareText(String event) {
    return 'Your invitation for “$event”. Show this QR code at the entrance.';
  }

  @override
  String invitationMessage(String event, String date, String place) {
    return 'Hello, you are invited to “$event”, $date$place. Your invitation is attached: show the QR code at the entrance. Personal single-use invitation: do not pass it on to anyone.';
  }

  @override
  String invitationMessageNamed(
    String name,
    String event,
    String date,
    String place,
  ) {
    return 'Hello $name, you are invited to “$event”, $date$place. Your invitation is attached: show the QR code at the entrance. Personal single-use invitation: do not pass it on to anyone.';
  }

  @override
  String invitationSubject(String event) {
    return 'Your invitation: $event';
  }

  @override
  String dashboardInvitations(int admitted, int count) {
    final intl.NumberFormat admittedNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String admittedString = admittedNumberFormat.format(admitted);
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString invitations',
      one: '1 invitation',
    );
    return 'Guests: $admittedString entered out of $_temp0';
  }

  @override
  String get reportTypeTicket => 'Ticket';

  @override
  String get reportTypeInvitation => 'Invitation';

  @override
  String reportCategoryInvitation(String name) {
    return '$name (invitations)';
  }

  @override
  String reportInvitationsLine(int admitted, int count) {
    final intl.NumberFormat admittedNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String admittedString = admittedNumberFormat.format(admitted);
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    return 'Including invitations: $admittedString entries out of $countString.';
  }

  @override
  String get appearanceTitle => 'Appearance';

  @override
  String get appearanceHelp =>
      'On this device. “System” follows the phone\'s light or dark setting.';

  @override
  String get appearanceSystem => 'System';

  @override
  String get appearanceLight => 'Light';

  @override
  String get appearanceDark => 'Dark';

  @override
  String get categoryPriceLabel => 'Indicative price (optional)';

  @override
  String get categoryPriceHelp =>
      'Shown on the event\'s public page. 0 for free entry.';

  @override
  String get categoryPriceError => 'Price from 0 to 10,000,000 FCFA.';

  @override
  String get navExplore => 'Explore';

  @override
  String get navOrganize => 'Organize';

  @override
  String get navAccount => 'Account';

  @override
  String get exploreSearchHint => 'Concert, venue, promoter…';

  @override
  String get exploreSearchLabel => 'Search for an event';

  @override
  String get exploreFilters => 'Filters';

  @override
  String get exploreAllCities => 'All cities';

  @override
  String get exploreCityTitle => 'City';

  @override
  String get exploreAll => 'All';

  @override
  String get exploreFeatured => 'Featured';

  @override
  String get exploreUpcoming => 'Coming soon';

  @override
  String exploreUpcomingIn(String city) {
    return 'Coming soon in $city';
  }

  @override
  String get exploreResults => 'Results';

  @override
  String exploreCount(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString events',
      one: '1 event',
      zero: 'No events',
    );
    return '$_temp0';
  }

  @override
  String get exploreEmptyTitle => 'No events found';

  @override
  String get exploreEmptyBody =>
      'Try another category, another city or another word.';

  @override
  String get exploreEmptyCatalogBody =>
      'Promoters have not yet published any event open to the public here.';

  @override
  String get exploreResetFilters => 'Clear filters';

  @override
  String get exploreErrorNetwork =>
      'No connection. Check the network and try again.';

  @override
  String get exploreErrorLoad => 'Could not load events.';

  @override
  String get exploreRetry => 'Try again';

  @override
  String get exploreMore => 'See more events';

  @override
  String exploreFromPrice(String price) {
    return 'From $price';
  }

  @override
  String get exploreFree => 'Free entry';

  @override
  String explorePrice(String amount) {
    return '$amount FCFA';
  }

  @override
  String get exploreKindConcert => 'Concerts';

  @override
  String get exploreKindConference => 'Conferences';

  @override
  String get exploreKindWorship => 'Worship';

  @override
  String get exploreKindSport => 'Sport';

  @override
  String get exploreKindWedding => 'Weddings';

  @override
  String get exploreKindTraining => 'Training';

  @override
  String get exploreKindGala => 'Galas';

  @override
  String get exploreKindOther => 'Other';

  @override
  String get filtersTitle => 'Filters';

  @override
  String get filtersClear => 'Clear all';

  @override
  String get filtersCategory => 'Category';

  @override
  String get filtersWhen => 'When?';

  @override
  String get filtersAnyTime => 'Any date';

  @override
  String get filtersToday => 'Today';

  @override
  String get filtersWeekend => 'This weekend';

  @override
  String get filtersWeek => 'This week';

  @override
  String get filtersFree => 'Free entry only';

  @override
  String get filtersFreeHelp => 'When the promoter says so';

  @override
  String get filtersApply => 'See events';

  @override
  String get publicEventAbout => 'About';

  @override
  String get publicEventTickets => 'Tickets';

  @override
  String get publicEventPriceUnknown => 'Price from the promoter';

  @override
  String get publicEventOrganizer => 'Organized by';

  @override
  String get publicEventGetTicket => 'Get a ticket';

  @override
  String get publicEventNoContact => 'Tickets from the promoter';

  @override
  String publicEventWhatsAppMessage(String event, String date) {
    return 'Hello, I would like a ticket for “$event” ($date). Seen on Tikéo.';
  }

  @override
  String get publicEventWhatsAppFailed =>
      'WhatsApp could not open on this phone.';

  @override
  String get publicEventNotFound => 'This event is no longer visible.';

  @override
  String get publicEventShare => 'Share';

  @override
  String publicEventShareText(String event, String date, String place) {
    return '“$event”, $date — $place. On Tikéo.';
  }

  @override
  String get publicEventOnline => 'Happening now';

  @override
  String get organizeTitle => 'Are you an event promoter?';

  @override
  String get organizeBody =>
      'Create your organization, issue QR tickets, send them by WhatsApp and check entries live.';

  @override
  String get organizePoint1 => 'One ticket = one entry, checked online';

  @override
  String get organizePoint2 => 'Guest lists from Excel';

  @override
  String get organizePoint3 => 'Dashboard and reports';

  @override
  String get eventPublicTitle => 'Visible to the public';

  @override
  String get eventPublicHelp =>
      'The event appears in Tikéo\'s Explore, without an account, once published. Neither tickets nor figures are shown.';

  @override
  String get eventPublicOn => 'Visible in Explore';

  @override
  String get eventPublicOff => 'Private: only your guests have their ticket';

  @override
  String get orgPublicPhoneLabel => 'Public WhatsApp number';

  @override
  String get orgPublicPhoneHelp =>
      'Shown on your public events (“Get a ticket”). Optional.';

  @override
  String get homeAllEvents => 'My events';

  @override
  String homeHello(String name) {
    return 'Hello $name';
  }

  @override
  String get homeHelloPlain => 'Hello';

  @override
  String get homeMyEventsTitle => 'My events';

  @override
  String get homeSeeAll => 'See all';

  @override
  String get homeStatAdmitted => 'entered';

  @override
  String get homeStatIssued => 'issued';

  @override
  String get homeStatAttendance => 'attendance';

  @override
  String get homeProfileLabel => 'My profile';

  @override
  String get eventErrorBlocked =>
      'This event was removed from the catalog by Tikéo. Contact support.';

  @override
  String get eventPublicBlocked => 'Removed from the catalog by Tikéo. Reason:';

  @override
  String get consoleTitle => 'Tikéo console';

  @override
  String get consoleEntrySubtitle => 'Platform administration';

  @override
  String get consoleForbidden =>
      'This console is reserved for Tikéo administrators.';

  @override
  String get consoleLoadError => 'Could not load. Check the connection.';

  @override
  String get consoleRetry => 'Try again';

  @override
  String consoleUpdatedAt(String time) {
    return 'Figures from $time';
  }

  @override
  String consoleStatLine(String label, String value) {
    return '$label: $value';
  }

  @override
  String get consoleSectionOrganizations => 'Organizations';

  @override
  String get consoleSectionAccounts => 'Accounts';

  @override
  String get consoleSectionEvents => 'Events';

  @override
  String get consoleSectionTickets => 'Tickets issued';

  @override
  String get consoleSectionScans => 'Checks 24 h';

  @override
  String get consoleStatActiveF => 'Active';

  @override
  String get consoleStatDisabledF => 'Suspended';

  @override
  String get consoleStatNew7d => 'Last 7 days';

  @override
  String get consoleStatDisabledM => 'Disabled';

  @override
  String get consoleStatDeletion => 'To delete';

  @override
  String get consoleStatUpcoming => 'Upcoming';

  @override
  String get consoleStatInProgress => 'In progress';

  @override
  String get consoleStatListed => 'In the catalog';

  @override
  String get consoleStatBlocked => 'Removed';

  @override
  String get consoleStatRedeemed => 'Entered';

  @override
  String get consoleStatAccepted => 'Accepted';

  @override
  String get consoleStatRefused => 'Refused';

  @override
  String get consoleNavOrganizations => 'Organizations';

  @override
  String get consoleNavOrganizationsHint => 'Search, suspend or reactivate';

  @override
  String get consoleNavCatalog => 'Public catalog';

  @override
  String get consoleNavCatalogHint => 'Moderate public events';

  @override
  String get consoleNavJournal => 'Audit log';

  @override
  String get consoleNavJournalHint => 'All actions, newest first';

  @override
  String get consoleSearchOrganizations => 'Search for an organization';

  @override
  String get consoleDisabledOnly => 'Suspended only';

  @override
  String consoleOrgCounts(int members, int events, int tickets) {
    final intl.NumberFormat membersNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String membersString = membersNumberFormat.format(members);
    final intl.NumberFormat eventsNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String eventsString = eventsNumberFormat.format(events);
    final intl.NumberFormat ticketsNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String ticketsString = ticketsNumberFormat.format(tickets);

    return 'Members: $membersString · Events: $eventsString · Tickets: $ticketsString';
  }

  @override
  String consoleOrgOwner(String name) {
    return 'Owner: $name';
  }

  @override
  String consoleOrgCreated(String date) {
    return 'Created on $date';
  }

  @override
  String get consoleSuspended => 'Suspended';

  @override
  String consoleSuspendedSince(String date, String reason) {
    return 'Suspended on $date. Reason: $reason';
  }

  @override
  String get consoleSuspend => 'Suspend the organization';

  @override
  String get consoleSuspendHint =>
      'Its members will no longer be able to issue or check tickets, and its events leave the catalog.';

  @override
  String get consoleReason => 'Reason (required)';

  @override
  String get consoleReasonRequired => 'Enter a reason.';

  @override
  String get consoleConfirmSuspend => 'Suspend';

  @override
  String get consoleReactivate => 'Reactivate the organization';

  @override
  String get consoleSuspendedDone => 'Organization suspended.';

  @override
  String get consoleReactivatedDone => 'Organization reactivated.';

  @override
  String get consoleActionError => 'Action not possible. Try again.';

  @override
  String get consoleEmpty => 'No results.';

  @override
  String get consoleLoadMore => 'See more';

  @override
  String get consoleCancel => 'Cancel';

  @override
  String get consoleSearchEvents => 'Event, organization or city';

  @override
  String get consoleBlockedOnly => 'Removed only';

  @override
  String get consoleListed => 'In the catalog';

  @override
  String get consoleNotListed => 'Not in the catalog';

  @override
  String get consoleBlocked => 'Removed';

  @override
  String consoleBlockedSince(String date, String reason) {
    return 'Removed on $date. Reason: $reason';
  }

  @override
  String get consoleBlock => 'Remove from the catalog';

  @override
  String get consoleBlockHint =>
      'The event leaves the catalog and the promoter can no longer publish it again. They will see the reason.';

  @override
  String get consoleConfirmBlock => 'Remove';

  @override
  String get consoleUnblock => 'Restore';

  @override
  String get consoleUnblockHint =>
      'The promoter will be able to make the event public again.';

  @override
  String get consoleBlockedDone => 'Event removed from the catalog.';

  @override
  String get consoleUnblockedDone => 'Event restored.';

  @override
  String get consoleAuditAll => 'All';

  @override
  String get consoleAuditConsole => 'Console';

  @override
  String get consoleAuditEvents => 'Events';

  @override
  String get consoleAuditTickets => 'Tickets';

  @override
  String get consoleAuditOrganizations => 'Organizations';

  @override
  String consoleAuditBy(String name) {
    return 'by $name';
  }

  @override
  String get auditAdminEventModerated => 'Catalog moderation';

  @override
  String get auditAdminOrganizationStatusChanged =>
      'Organization status changed';

  @override
  String get auditAssignmentAdded => 'Controller assigned';

  @override
  String get auditAssignmentRemoved => 'Controller removed';

  @override
  String get auditCategoryCreated => 'Category created';

  @override
  String get auditCategoryDeleted => 'Category deleted';

  @override
  String get auditCategoryPriceChanged => 'Indicative price changed';

  @override
  String get auditCategoryUpdated => 'Category updated';

  @override
  String get auditCheckpointCreated => 'Gate created';

  @override
  String get auditCheckpointUpdated => 'Gate updated';

  @override
  String get auditEventCoverChanged => 'Event photo changed';

  @override
  String get auditEventCreated => 'Event created';

  @override
  String get auditEventReportExported => 'Report exported';

  @override
  String get auditEventStatusChanged => 'Event status changed';

  @override
  String get auditEventUpdated => 'Event updated';

  @override
  String get auditEventVisibilityChanged => 'Public visibility changed';

  @override
  String get auditInvitationAccepted => 'Team invitation accepted';

  @override
  String get auditInvitationCreated => 'Team invitation created';

  @override
  String get auditInvitationRevoked => 'Team invitation cancelled';

  @override
  String get auditMemberLeft => 'Member left';

  @override
  String get auditMemberUpdated => 'Member updated';

  @override
  String get auditOrganizationCreated => 'Organization created';

  @override
  String get auditOrganizationLogoChanged => 'Logo changed';

  @override
  String get auditOrganizationPublicPhoneChanged => 'Public number changed';

  @override
  String get auditOrganizationUpdated => 'Organization updated';

  @override
  String get auditTicketHolderUpdated => 'Holder changed';

  @override
  String get auditTicketRevoked => 'Ticket cancelled';

  @override
  String get auditTicketsExported => 'Tickets exported';

  @override
  String get auditTicketsIssued => 'Tickets issued';

  @override
  String get auditDetailYes => 'yes';

  @override
  String get auditDetailNo => 'no';

  @override
  String get auditFieldPublic => 'public';

  @override
  String get auditFieldBlocked => 'removed';

  @override
  String get auditFieldStatus => 'status';

  @override
  String get auditFieldQuantity => 'quantity';

  @override
  String get auditFieldCount => 'count';

  @override
  String get auditFieldRemoved => 'deleted';

  @override
  String get auditFieldFrom => 'from';

  @override
  String get auditFieldTo => 'to';

  @override
  String get auditFieldRole => 'role';

  @override
  String get auditFieldCapacity => 'capacity';

  @override
  String get auditFieldFields => 'fields';

  @override
  String get auditFieldInvitation => 'invitation';

  @override
  String get auditFieldRows => 'rows';

  @override
  String get auditFieldChannel => 'channel';

  @override
  String get auditFieldPrice => 'price';

  @override
  String get eventActionStop => 'Stop the check';

  @override
  String get eventConfirmStop =>
      'No more entries will be accepted at the gates. This cannot be undone.';

  @override
  String get controlNotStarted => 'The check has not started yet';

  @override
  String get ticketsTypeAll => 'All types';

  @override
  String ticketsTypeCount(String name, int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    return '$name · $countString';
  }

  @override
  String get eventsFilterCurrent => 'In progress';

  @override
  String eventsSectionTitle(String title, int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    return '$title ($countString)';
  }

  @override
  String get favoriteAdd => 'Add to favorites';

  @override
  String get favoriteRemove => 'Remove from favorites';

  @override
  String get favoriteAdded => 'Added to your favorites';

  @override
  String get favoriteRemoved => 'Removed from your favorites';

  @override
  String get navFavorites => 'Favorites';

  @override
  String get favoritesTitle => 'My favorites';

  @override
  String get favoritesEmptyTitle => 'No favorites yet';

  @override
  String get favoritesEmptyBody =>
      'Tap the heart on an event to find it here, even without an account.';

  @override
  String get favoritesExplore => 'Explore events';

  @override
  String get favoritesUpcoming => 'Upcoming';

  @override
  String get favoritesPast => 'Past';

  @override
  String get welcomeCreateAccount => 'Create an account';

  @override
  String get welcomeHaveCode => 'I have an invitation code';

  @override
  String get signUpTitle => 'Create an account';

  @override
  String get signUpNameLabel => 'Full name';

  @override
  String get signUpNameRequired => 'Enter your name.';

  @override
  String get signUpPasswordHelp => 'At least 8 characters';

  @override
  String get signUpPasswordTooShort => 'At least 8 characters.';

  @override
  String get signUpPromoter => 'I am an event promoter';

  @override
  String get signUpPromoterHint =>
      'Create your organization to publish events, issue tickets and manage your team.';

  @override
  String get signUpStructureRequired => 'Enter your organization\'s name.';

  @override
  String get signUpCodeLabel => 'Invitation code (optional)';

  @override
  String get signUpCodeHelp => 'Received from a promoter to join their team';

  @override
  String get signUpSubmit => 'Create my account';

  @override
  String get signUpHaveAccount => 'Already have an account? Sign in';

  @override
  String get signInNoAccount => 'No account yet? Create one';

  @override
  String get signUpConfirmEmail =>
      'Account created. Confirm your address from the email you received, then sign in.';

  @override
  String signUpWelcome(String name) {
    return 'Welcome to Tikéo, $name!';
  }

  @override
  String signUpStepFailed(String reason) {
    return 'Your account is created, but the next step failed: $reason You can redo it from your profile.';
  }

  @override
  String get profilePromoterTitle => 'Are you an event promoter?';

  @override
  String get profilePromoterBody =>
      'Create your organization to publish your events and issue tickets.';

  @override
  String get profilePromoterAction => 'Create my organization';

  @override
  String get profileJoinAction => 'Join a team with a code';

  @override
  String get consoleNotAllowed => 'Action not possible for this account.';

  @override
  String get consoleStatDue => 'To delete';

  @override
  String get consoleNavAccounts => 'Accounts';

  @override
  String get consoleNavAccountsHint => 'Search, disable, delete when due';

  @override
  String get consoleSearchAccounts => 'Name or email address';

  @override
  String get consoleAccountsAll => 'All';

  @override
  String get consoleAccountsDisabled => 'Disabled';

  @override
  String get consoleAccountsDeletion => 'Deletion requested';

  @override
  String get consoleAccountsDue => 'To delete';

  @override
  String get consoleAccountsDeleted => 'Deleted';

  @override
  String get consoleAccountAdmin => 'Administrator';

  @override
  String get consoleAccountDisabled => 'Disabled';

  @override
  String get consoleAccountDeleted => 'Deleted';

  @override
  String get consoleAccountDue => 'To delete';

  @override
  String consoleAccountCreated(String date) {
    return 'Signed up on $date';
  }

  @override
  String consoleAccountLastSignIn(String date) {
    return 'Last sign-in: $date';
  }

  @override
  String get consoleAccountNeverSignedIn => 'Never signed in';

  @override
  String consoleAccountCounts(int memberships, int owned) {
    final intl.NumberFormat membershipsNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String membershipsString = membershipsNumberFormat.format(
      memberships,
    );
    final intl.NumberFormat ownedNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String ownedString = ownedNumberFormat.format(owned);

    return 'Organizations: $membershipsString · Owner of $ownedString';
  }

  @override
  String consoleAccountDeletionAt(String date, String due) {
    return 'Deletion requested on $date · due on $due';
  }

  @override
  String consoleAccountDisabledSince(String date, String reason) {
    return 'Disabled on $date. Reason: $reason';
  }

  @override
  String consoleAccountDeletedOn(String date) {
    return 'Deleted on $date';
  }

  @override
  String get consoleDisableAccount => 'Disable the account';

  @override
  String get consoleDisableAccountHint =>
      'The account loses all its rights in its organizations (issuing, checking, team). It can still browse Explore.';

  @override
  String get consoleConfirmDisable => 'Disable';

  @override
  String get consoleReactivateAccount => 'Reactivate the account';

  @override
  String get consoleAccountDisabledDone => 'Account disabled.';

  @override
  String get consoleAccountReactivatedDone => 'Account reactivated.';

  @override
  String get consolePurgeAccount => 'Delete permanently';

  @override
  String get consolePurgeAccountHint =>
      'The profile is anonymized, signing in becomes impossible and the organizations it owns are suspended. Tickets and logs remain. This cannot be undone.';

  @override
  String consolePurgeDone(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    return 'Account deleted. Organizations suspended: $countString';
  }

  @override
  String consolePurgeAll(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString accounts',
      one: '1 account',
    );
    return 'Delete the $_temp0 now due';
  }

  @override
  String get consolePurgeAllHint =>
      'Each account whose deletion was requested at least 30 days ago is anonymized; the organizations it owns are suspended. This cannot be undone.';

  @override
  String consolePurgeAllDone(int accounts, int structures) {
    final intl.NumberFormat accountsNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String accountsString = accountsNumberFormat.format(accounts);
    final intl.NumberFormat structuresNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String structuresString = structuresNumberFormat.format(structures);

    return 'Accounts deleted: $accountsString · organizations suspended: $structuresString';
  }

  @override
  String get auditAdminAccountStatusChanged => 'Account status changed';

  @override
  String get auditAdminAccountPurged => 'Account permanently deleted';

  @override
  String get auditFieldStructuresSuspended => 'organizations suspended';

  @override
  String get auditFieldCause => 'cause';

  @override
  String get auditValueOwnerDeleted => 'owner\'s account deleted';

  @override
  String get announcementDismiss => 'Hide the announcement';

  @override
  String get supportEntryTitle => 'Help and support';

  @override
  String get supportEntrySubtitle => 'Ask the Tikéo team a question';

  @override
  String supportUnread(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString new replies',
      one: '1 new reply',
    );
    return '$_temp0';
  }

  @override
  String get supportTitle => 'Help and support';

  @override
  String get supportNew => 'New request';

  @override
  String get supportEmptyTitle => 'No requests';

  @override
  String get supportEmptyBody =>
      'A question, a problem? Write to the Tikéo team: the reply comes here.';

  @override
  String get supportLoadError => 'Could not load. Check the connection.';

  @override
  String get supportStatusOpen => 'Waiting';

  @override
  String get supportStatusAnswered => 'Answered';

  @override
  String get supportStatusClosed => 'Closed';

  @override
  String get supportCategoryQuestion => 'Question';

  @override
  String get supportCategoryProblem => 'Problem';

  @override
  String get supportCategoryAccount => 'Account';

  @override
  String get supportCategoryPayment => 'Payment';

  @override
  String get supportCategoryOther => 'Other';

  @override
  String get supportSubjectLabel => 'Subject';

  @override
  String get supportBodyLabel => 'Your message';

  @override
  String get supportCategoryLabel => 'Category';

  @override
  String get supportSend => 'Send';

  @override
  String get supportSent =>
      'Request sent. You will be notified here as soon as there is a reply.';

  @override
  String get supportSubjectInvalid => 'Between 3 and 120 characters.';

  @override
  String get supportBodyInvalid =>
      'Write your message (2,000 characters at most).';

  @override
  String get supportLimit =>
      'Too many open requests or messages: try again later.';

  @override
  String get supportNotFound => 'Request not found.';

  @override
  String get supportError => 'Could not send. Check the connection.';

  @override
  String get supportReplyHint => 'Your reply';

  @override
  String get supportClose => 'Close the request';

  @override
  String get supportClosed => 'Request closed. Write a message to reopen it.';

  @override
  String get supportTeam => 'Tikéo support';

  @override
  String supportLastMessage(String date) {
    return 'Last message on $date';
  }

  @override
  String get consoleNavSupport => 'Support';

  @override
  String get consoleNavSupportHint => 'Reply to user requests';

  @override
  String consoleNavSupportUnread(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString unread requests',
      one: '1 unread request',
      zero: 'No unread requests',
    );
    return '$_temp0';
  }

  @override
  String get consoleSupportAll => 'All';

  @override
  String get consoleSupportSearch => 'Subject, name or address';

  @override
  String consoleSupportFrom(String name, String email) {
    return '$name · $email';
  }

  @override
  String consoleSupportMessages(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString messages',
      one: '1 message',
    );
    return '$_temp0';
  }

  @override
  String get consoleNavAnnouncements => 'Announcements';

  @override
  String get consoleNavAnnouncementsHint => 'Publish a message in the app';

  @override
  String get consoleAnnouncementNew => 'New announcement';

  @override
  String get consoleAnnouncementTitleLabel => 'Title';

  @override
  String get consoleAnnouncementBodyLabel => 'Message';

  @override
  String get consoleAnnouncementAudience => 'Recipients';

  @override
  String get consoleAudienceVisitors => 'Visitors without an account';

  @override
  String get consoleAudienceUsers => 'Regular accounts';

  @override
  String get consoleAudiencePromoters => 'Promoters';

  @override
  String get consoleAudienceControllers => 'Controllers';

  @override
  String get consoleAnnouncementAudienceRequired =>
      'Choose at least one recipient.';

  @override
  String get consoleAnnouncementImportant => 'Important (highlighted)';

  @override
  String get consoleAnnouncementDuration => 'Shown for';

  @override
  String get consoleDuration1d => '24 hours';

  @override
  String get consoleDuration7d => '7 days';

  @override
  String get consoleDuration30d => '30 days';

  @override
  String get consoleDurationNone => 'No end';

  @override
  String get consoleAnnouncementPublish => 'Publish';

  @override
  String get consoleAnnouncementPublished => 'Announcement published.';

  @override
  String get consoleAnnouncementArchive => 'Remove';

  @override
  String get consoleAnnouncementArchived => 'Announcement removed.';

  @override
  String get consoleAnnouncementActive => 'Online';

  @override
  String get consoleAnnouncementInactive => 'Offline';

  @override
  String consoleAnnouncementUntil(String date) {
    return 'Until $date';
  }

  @override
  String get consoleAnnouncementInvalid =>
      'Title of 3 to 80 characters, message of 1,000 characters at most.';

  @override
  String get consoleStatSupportOpen => 'Support waiting';

  @override
  String get auditAdminSupportReplied => 'Support reply';

  @override
  String get auditAdminAnnouncementPublished => 'Announcement published';

  @override
  String get auditAdminAnnouncementArchived => 'Announcement removed';

  @override
  String get auditFieldAudiences => 'recipients';

  @override
  String get auditFieldLevel => 'importance';

  @override
  String get settingsTitle => 'Settings';

  @override
  String get settingsEntrySubtitle =>
      'Appearance, language, sounds, storage, version, legal';

  @override
  String get settingsStorage => 'Storage';

  @override
  String get settingsImageCache => 'Saved images';

  @override
  String settingsImageCacheSize(String size) {
    return '$size on this phone';
  }

  @override
  String get settingsImageCacheEmpty => 'No saved images';

  @override
  String get settingsImageCacheClear => 'Clear';

  @override
  String get settingsImageCacheCleared => 'Images removed from the phone.';

  @override
  String get settingsAbout => 'About';

  @override
  String settingsVersion(int build) {
    final intl.NumberFormat buildNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String buildString = buildNumberFormat.format(build);

    return 'Pilot version $buildString';
  }

  @override
  String get settingsVersionDev => 'Development version';

  @override
  String get settingsCheckUpdate => 'Check for an update';

  @override
  String get settingsUpToDate => 'You have the latest version.';

  @override
  String get settingsCheckFailed => 'Could not check. Check the connection.';

  @override
  String get legalTerms => 'Terms of use';

  @override
  String get legalPrivacy => 'Privacy policy';

  @override
  String legalUpdated(int version, String date) {
    final intl.NumberFormat versionNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String versionString = versionNumberFormat.format(version);

    return 'Version $versionString of $date';
  }

  @override
  String get legalLoadError => 'Document unavailable. Check the connection.';

  @override
  String get legalRetry => 'Try again';

  @override
  String get signUpLegalPrefix => 'By creating an account, you accept the ';

  @override
  String get signUpLegalAnd => ' and the ';

  @override
  String get updateAvailableTitle => 'New version available';

  @override
  String updateAvailableBody(int build) {
    final intl.NumberFormat buildNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String buildString = buildNumberFormat.format(build);

    return 'Pilot version $buildString is ready. Download it, then install it over the current one: your data is kept.';
  }

  @override
  String get updateDownload => 'Download';

  @override
  String get consoleNavLegal => 'Legal notices';

  @override
  String get consoleNavLegalHint => 'Terms of use and privacy';

  @override
  String consoleLegalVersion(int version, String date) {
    final intl.NumberFormat versionNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String versionString = versionNumberFormat.format(version);

    return 'Version $versionString · $date';
  }

  @override
  String get consoleLegalTitleLabel => 'Title';

  @override
  String get consoleLegalBodyLabel => 'Text';

  @override
  String get consoleLegalBodyHelp =>
      'Blank line between two paragraphs, “##” for a subheading, “-” for a bullet. Fill in the passages in square brackets.';

  @override
  String get consoleLegalEdit => 'Edit';

  @override
  String get consoleLegalPreview => 'Preview';

  @override
  String get consoleLegalSave => 'Publish';

  @override
  String consoleLegalConfirm(int version) {
    final intl.NumberFormat versionNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String versionString = versionNumberFormat.format(version);

    return 'Publish version $versionString?';
  }

  @override
  String get consoleLegalConfirmBody =>
      'The new text is shown right away to all users.';

  @override
  String consoleLegalSaved(int version) {
    final intl.NumberFormat versionNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String versionString = versionNumberFormat.format(version);

    return 'Version $versionString published.';
  }

  @override
  String get consoleLegalInvalid =>
      'Title of 3 to 80 characters, text of 20 to 20,000 characters.';

  @override
  String consoleLegalPlaceholders(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$countString passages in square brackets are still to be filled in.',
      one: '1 passage in square brackets is still to be filled in.',
    );
    return '$_temp0';
  }

  @override
  String get auditAdminLegalUpdated => 'Legal notices changed';

  @override
  String get auditFieldDocument => 'document';

  @override
  String selectionCount(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString selected',
      one: '1 selected',
    );
    return '$_temp0';
  }

  @override
  String get selectionClose => 'Leave the selection';

  @override
  String get selectionAll => 'Select all';

  @override
  String get selectionHint => 'Long-press a ticket to select several';

  @override
  String get ticketsBulkPdf => 'Share as PDF';

  @override
  String get ticketsBulkRevoke => 'Cancel';

  @override
  String ticketsBulkRevokeTitle(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Cancel $countString tickets?',
      one: 'Cancel 1 ticket?',
    );
    return '$_temp0';
  }

  @override
  String get ticketsBulkRevokeBody =>
      'They will be refused at the entrance. Tickets already used or cancelled do not change. This cannot be undone.';

  @override
  String ticketsBulkRevoked(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString tickets cancelled.',
      one: '1 ticket cancelled.',
      zero: 'No tickets to cancel.',
    );
    return '$_temp0';
  }

  @override
  String get ticketsBulkNothingValid => 'No valid tickets in the selection.';

  @override
  String get ticketsBulkError => 'Action not possible. Check the connection.';

  @override
  String get eventDuplicate => 'Duplicate';

  @override
  String get eventDuplicateTitle => 'Duplicate the event';

  @override
  String get eventDuplicateBody =>
      'Categories, gates and team are copied. Tickets are not. The copy is a draft.';

  @override
  String eventDuplicateName(String title) {
    return '$title (copy)';
  }

  @override
  String get eventDuplicateNameLabel => 'Title of the copy';

  @override
  String get eventDuplicateStart => 'Start';

  @override
  String get eventDuplicateKeepLength =>
      'The duration stays the same as the original.';

  @override
  String get eventDuplicateSubmit => 'Create the copy';

  @override
  String get eventDuplicated => 'Copy created as a draft.';

  @override
  String get eventDuplicateError =>
      'Could not copy. Check the date and the connection.';

  @override
  String get firstStepsTitle => 'First steps';

  @override
  String firstStepsProgress(int done, int total) {
    final intl.NumberFormat doneNumberFormat = intl.NumberFormat.decimalPattern(
      localeName,
    );
    final String doneString = doneNumberFormat.format(done);
    final intl.NumberFormat totalNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String totalString = totalNumberFormat.format(total);

    return '$doneString of $totalString';
  }

  @override
  String get firstStepsHide => 'Hide';

  @override
  String get firstStepsEvent => 'Create an event';

  @override
  String get firstStepsCategory => 'Add a ticket type';

  @override
  String get firstStepsPublish => 'Publish the event';

  @override
  String get firstStepsIssue => 'Issue a first ticket';

  @override
  String get firstStepsTeam => 'Invite a controller';

  @override
  String get firstStepsPhone => 'Add the public WhatsApp number';

  @override
  String get firstStepsDone => 'Well done, your organization is ready!';

  @override
  String get navWallet => 'My tickets';

  @override
  String get walletTitle => 'My tickets';

  @override
  String get walletEntrySubtitle =>
      'The tickets you received to attend an event';

  @override
  String get walletAdd => 'Add a ticket';

  @override
  String get walletEmptyTitle => 'No tickets yet';

  @override
  String get walletEmptyBody =>
      'Did you receive a ticket by WhatsApp, SMS or email? Add it here: scan its QR or choose its image.';

  @override
  String get walletUpcoming => 'Upcoming';

  @override
  String get walletPast => 'Past';

  @override
  String walletOffline(String date) {
    return 'Offline: list saved on $date. QR codes remain valid; their status will be checked at the entrance.';
  }

  @override
  String get walletLoadError => 'Could not load. Check the connection.';

  @override
  String get walletRetry => 'Try again';

  @override
  String get walletStatusValid => 'Valid';

  @override
  String get walletStatusUsed => 'Used';

  @override
  String get walletStatusRevoked => 'Cancelled';

  @override
  String get walletStatusExpired => 'Expired';

  @override
  String get walletAddTitle => 'Add a ticket';

  @override
  String get walletAddIntro =>
      'Only the QR proves the ticket is yours: once added, it can no longer go into another account.';

  @override
  String get walletAddScan => 'Scan the QR';

  @override
  String get walletAddScanHint =>
      'With the camera, if the ticket is on another screen or on paper';

  @override
  String get walletAddImage => 'Choose an image';

  @override
  String get walletAddImageHint =>
      'The ticket image received by WhatsApp or saved in the gallery';

  @override
  String get walletAddPaste => 'Paste the code';

  @override
  String get walletAddPasteHint => 'Code starting with TS1.';

  @override
  String get walletAddPasteSubmit => 'Add';

  @override
  String get walletAddScanTitle => 'Scan the ticket\'s QR';

  @override
  String get walletAdded => 'Ticket added to your tickets.';

  @override
  String get walletNoQrInImage => 'No readable QR in this image.';

  @override
  String get walletErrorInvalid => 'This code is not a Tikéo ticket.';

  @override
  String get walletErrorUnknown => 'Unknown ticket.';

  @override
  String get walletErrorRevoked =>
      'This ticket was cancelled by the organizer.';

  @override
  String get walletErrorClaimed =>
      'This ticket is already in someone else\'s account.';

  @override
  String get walletErrorNetwork => 'No connection. Try again.';

  @override
  String get walletErrorOther => 'Could not add. Try again.';

  @override
  String get walletShowAtEntry =>
      'Show this QR at the entrance. Turn up the screen brightness.';

  @override
  String walletUsedAt(String date) {
    return 'Used on $date';
  }

  @override
  String get walletRevokedNote =>
      'This ticket was cancelled: it will be refused at the entrance.';

  @override
  String walletOrganizer(String name) {
    return 'Organized by $name';
  }

  @override
  String get walletRelease => 'Remove from my tickets';

  @override
  String get walletReleaseTitle => 'Remove this ticket?';

  @override
  String get walletReleaseBody =>
      'It will no longer be shown in your account. You can add it again with its QR, as long as another account has not done so.';

  @override
  String get walletReleased => 'Ticket removed.';

  @override
  String get walletNotFound => 'This ticket is no longer in your tickets.';

  @override
  String get auditTicketClaimed => 'Ticket added by its holder';

  @override
  String get auditTicketReleased => 'Ticket removed by its holder';

  @override
  String get pushOpen => 'View';

  @override
  String get settingsNotifications => 'Notifications';

  @override
  String get settingsPushSwitch => 'Receive notifications';

  @override
  String get settingsPushActive =>
      'Support replies, important announcements, check opening';

  @override
  String get settingsPushDisabled => 'Turned off on this phone';

  @override
  String get settingsPushDenied =>
      'Denied in the phone settings: allow Tikéo in Settings › Notifications.';

  @override
  String get settingsPushUnavailable =>
      'Unavailable in this version of the app';

  @override
  String get settingsPushTest => 'Send a test notification';

  @override
  String get settingsPushTestHint =>
      'Checks delivery on this phone, with the app closed.';

  @override
  String get settingsPushTestSent =>
      'Sending in 8 seconds: put Tikéo in the background (Home button) to see the notification.';

  @override
  String get settingsPushTestNoDevice =>
      'This phone is not registered yet. Close and reopen Tikéo, then try again.';

  @override
  String get settingsPushTestRateLimited =>
      'Too many attempts: try again in an hour.';

  @override
  String get settingsPushTestNetwork =>
      'Could not send. Check your connection and try again.';

  @override
  String verdictHolder(String name) {
    return 'Holder: $name';
  }

  @override
  String get scannerSearch => 'Lost QR? Search';

  @override
  String get doorSearchTitle => 'Find a ticket';

  @override
  String get doorSearchIntro =>
      'Search by name, phone or reference, then validate the entry. A ticket only goes through once.';

  @override
  String get doorSearchHint => 'Name, phone or reference';

  @override
  String get doorSearchEmpty => 'No tickets found.';

  @override
  String get doorSearchTooShort => 'At least 3 characters.';

  @override
  String get doorSearchRateLimited =>
      'Too many searches: try again in a few minutes.';

  @override
  String get doorSearchForbidden =>
      'Search is only possible when the check is open, at your gate.';

  @override
  String get doorSearchNetwork => 'No connection. Try again.';

  @override
  String get doorSearchValidate => 'Validate the entry';

  @override
  String get auditScanManual => 'Entry validated without QR (search)';

  @override
  String get journalTitle => 'Organization log';

  @override
  String get journalEntrySubtitle =>
      'Who issued, cancelled, validated or changed what';

  @override
  String get journalAll => 'All';

  @override
  String get journalEvents => 'Events';

  @override
  String get journalTickets => 'Tickets';

  @override
  String get journalControl => 'Check';

  @override
  String get journalTeam => 'Team';

  @override
  String get journalStructure => 'Organization';

  @override
  String get journalByTikeo => 'by the Tikéo team';

  @override
  String get auditEventDuplicated => 'Event duplicated';

  @override
  String get auditFieldResult => 'result';

  @override
  String get auditFieldReason => 'reason';

  @override
  String get auditFieldBulk => 'selection';

  @override
  String get auditFieldTitle => 'title';

  @override
  String get auditValueAccepted => 'entry allowed';

  @override
  String get auditValueAlreadyUsed => 'already used';

  @override
  String get auditValueRefused => 'refused';

  @override
  String get ticketScanHere => 'Scan here';

  @override
  String ticketNumber(String number) {
    return 'No. $number';
  }

  @override
  String get templatesEntry => 'Ticket designs';

  @override
  String get templatesTitle => 'Ticket designs';

  @override
  String get templatesIntro =>
      'Each category has its design: the image sent and the PDF use it. The QR and the entrance check do not change.';

  @override
  String templatesProposed(String theme) {
    return 'Suggested: $theme';
  }

  @override
  String templatesChosen(String theme) {
    return 'Design: $theme';
  }

  @override
  String get templatesCustom => 'Imported design';

  @override
  String get templatesLoadError => 'Designs unavailable for now.';

  @override
  String templateEditorTitle(String category) {
    return 'Design — $category';
  }

  @override
  String get templateBuiltinSection => 'Tikéo designs';

  @override
  String get templateSingleFont => 'Title in a single font';

  @override
  String get templateSingleFontHint => 'No handwriting or condensed lettering';

  @override
  String get templateCustomSection => 'Your own design';

  @override
  String get templateImportHint =>
      'JPG or PNG image in the proportions you like (1:4 to 4:1, at least 400 px on the long side). A horizontal strip of about 2.4 × 1 prints best. Leave free space for the QR.';

  @override
  String get templateImport => 'Import my design';

  @override
  String get templateAdjust => 'Place the QR';

  @override
  String get templateSave => 'Save';

  @override
  String get templateSaved => 'Design saved';

  @override
  String get templateReset => 'Back to the suggested design';

  @override
  String get templateResetDone => 'Suggested design restored';

  @override
  String get templateErrorQrTooSmall =>
      'The QR must take up at least 35% of the ticket\'s shorter side.';

  @override
  String get templateErrorImage => 'Image not found: import it again.';

  @override
  String get templateErrorTooLarge => 'Image too heavy (2 MB at most).';

  @override
  String get templateErrorFormat =>
      'Image refused: it needs proportions between 1:4 and 4:1 and at least 400 px on the long side.';

  @override
  String get templateErrorLocked =>
      'Event closed: the design can no longer change.';

  @override
  String get templateErrorNotFound =>
      'You do not have the rights to change this design.';

  @override
  String get templateErrorInvalid =>
      'Placement refused: the QR must stay entirely on the ticket.';

  @override
  String get templateErrorNetwork =>
      'Could not save. Check your connection and try again.';

  @override
  String get placementTitle => 'Place the QR';

  @override
  String get placementHelp =>
      'Drag the QR and the reference block. Pinch the QR or use the slider to change its size.';

  @override
  String get placementSize => 'QR size';

  @override
  String get placementMinReached =>
      'Minimum size reached: the QR must take up at least 35% of the ticket\'s shorter side to stay readable at the entrance.';

  @override
  String get placementAuto => 'Automatic placement';

  @override
  String get placementDone => 'Done';

  @override
  String get placementFoundSquare =>
      'QR placed in the white area of your design.';

  @override
  String get placementFallback =>
      'No white area large enough: the QR is placed on its own white square, on the right.';

  @override
  String get ticketTheme1 => 'Concert';

  @override
  String get ticketTheme2 => 'Cultural festival';

  @override
  String get ticketTheme3 => 'Cinema';

  @override
  String get ticketTheme4 => 'Match';

  @override
  String get ticketTheme5 => 'Theater';

  @override
  String get ticketTheme6 => 'Conference';

  @override
  String get ticketTheme7 => 'Exhibition';

  @override
  String get ticketTheme8 => 'Food festival';

  @override
  String get ticketTheme9 => 'Youth workshop';

  @override
  String get ticketTheme10 => 'Sports challenge';

  @override
  String get ticketTheme11 => 'Club night';

  @override
  String get ticketTheme12 => 'Workshop';

  @override
  String get auditTicketTemplateUpdated => 'Ticket design changed';

  @override
  String get auditValueTemplateBuiltin => 'Tikéo design';

  @override
  String get auditValueTemplateCustom => 'imported design';

  @override
  String get auditValueTemplateDefault => 'suggested design';

  @override
  String get auditValueTagline => 'tagline';

  @override
  String get auditFieldTemplateKind => 'design';

  @override
  String get ticketsBulkSheet => 'Print tickets';

  @override
  String get templateCrop => 'Frame the photo';

  @override
  String get templateCopy => 'Use this design for other categories';

  @override
  String get templateCopyTitle => 'Also apply this design to:';

  @override
  String templateCopyConfirm(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Apply to $count other categories',
      one: 'Apply to 1 other category',
      zero: 'Choose categories',
    );
    return '$_temp0';
  }

  @override
  String templateCopied(int count) {
    return 'Design saved for $count categories';
  }

  @override
  String get placementSampleHolder => 'Awa Ouédraogo';

  @override
  String get placementHolderFree => 'Place the holder\'s name separately';

  @override
  String get placementHolderFreeHint =>
      'Otherwise, it is written under the reference';

  @override
  String get cropTitle => 'Frame the photo';

  @override
  String get cropHelp =>
      'Drag the photo to choose the visible part, then adjust the zoom.';

  @override
  String get cropZoom => 'Zoom';

  @override
  String get cropReset => 'Default framing';

  @override
  String get walletLargeQr => 'Show at the entrance';

  @override
  String get settingsLanguage => 'Language';

  @override
  String get settingsLanguageSystem => 'Phone language';

  @override
  String get settingsLanguageFr => 'Français';

  @override
  String get settingsLanguageEn => 'English';

  @override
  String get settingsLanguageHelp =>
      'The tickets, PDFs and reports you send follow this language too.';

  @override
  String get auditFieldLanguage => 'language';

  @override
  String get categoryEntriesLabel => 'Entries per ticket';

  @override
  String get categoryEntriesSingle => 'Once';

  @override
  String get categoryEntriesPerDay => 'Once a day';

  @override
  String get categoryEntriesLimited => 'Several';

  @override
  String get categoryEntriesHelpSingle =>
      'The ticket is used at the first entry.';

  @override
  String get categoryEntriesHelpPerDay =>
      'Daily pass: one entry per day, for the whole event.';

  @override
  String get categoryEntriesHelpLimited =>
      'Pass: the ticket allows this many entries in total, over one or several days.';

  @override
  String get categoryEntriesLocked =>
      'Rule locked: tickets in this category have already been used to enter.';

  @override
  String get categoryMaxEntriesLabel => 'Number of entries';

  @override
  String categoryMaxEntriesError(int min, int max) {
    return 'From $min to $max entries.';
  }

  @override
  String get categoryPassDaily => 'Daily pass';

  @override
  String categoryPassEntries(int count) {
    return '$count-entry pass';
  }

  @override
  String get setupErrorEntriesInvalid =>
      'Invalid entry rule: a pass allows 2 to 100 entries.';

  @override
  String get setupErrorEntriesLocked =>
      'Tickets in this category have already been used to enter: the entry rule can no longer change.';

  @override
  String verdictPassEntry(int used, int max) {
    return 'Entry $used of $max';
  }

  @override
  String verdictPassLastEntry(int used, int max) {
    return 'Last entry on this pass ($used of $max)';
  }

  @override
  String verdictPassExhausted(int max) {
    return 'Pass used up: $max entries used';
  }

  @override
  String verdictPassDay(int count) {
    return 'Daily pass · entry day no. $count';
  }

  @override
  String verdictPassDayUsed(int count) {
    return 'Daily pass · already entered today ($count days in total)';
  }

  @override
  String verdictEnteredToday(String time) {
    return 'Entered today at $time';
  }

  @override
  String verdictEnteredTodayAt(String time, String checkpoint) {
    return 'Entered today at $time · $checkpoint';
  }

  @override
  String verdictLastEntry(String time) {
    return 'Last entry at $time';
  }

  @override
  String verdictLastEntryAt(String time, String checkpoint) {
    return 'Last entry at $time · $checkpoint';
  }

  @override
  String dashboardEntriesNote(int entries) {
    return '$entries entries in total (multi-entry passes)';
  }

  @override
  String get auditCategoryEntriesChanged => 'Entry rule changed';

  @override
  String get auditValueEntrySingle => 'single entry';

  @override
  String get auditValueEntryPerDay => 'once a day';

  @override
  String get auditValueEntryLimited => 'several entries';

  @override
  String get auditFieldEntryPolicy => 'entries';

  @override
  String get auditFieldMaxEntries => 'number of entries';

  @override
  String get settingsReminders => 'Event reminders';

  @override
  String get settingsRemindersHint =>
      'The day before and 2 hours before, for tickets added to “My tickets”.';

  @override
  String get settingsRemindersError =>
      'Setting not saved. Check your connection and try again.';

  @override
  String get summaryTitle => 'Summary';

  @override
  String get summaryHeadline => 'At a glance';

  @override
  String summaryPeopleLine(int admitted, int issued) {
    return '$admitted people entered out of $issued tickets';
  }

  @override
  String summaryAverageOthers(int count, String rate) {
    return 'Average of your last $count events: $rate';
  }

  @override
  String summaryPassLine(int entries, int passes) {
    return '$entries entries with $passes passes';
  }

  @override
  String summarySpan(String first, String last) {
    return 'First entry at $first, last at $last';
  }

  @override
  String get summaryEmpty => 'No entries recorded for this event.';

  @override
  String get summaryHoursTitle => 'Busiest hours';

  @override
  String summaryPeak(String hour, int entries) {
    return 'Peak hour: $hour · $entries entries';
  }

  @override
  String summaryHourRange(int start, int end) {
    return '$start:00–$end:00';
  }

  @override
  String get summaryDaysTitle => 'By day';

  @override
  String summaryDayLine(int people, int entries) {
    return '$people people · $entries entries';
  }

  @override
  String get summaryCompareTitle => 'Compared with your events';

  @override
  String get summaryCompareHint =>
      'Attendance rate: people who entered out of tickets issued.';

  @override
  String summaryThisEvent(String title) {
    return '$title (this event)';
  }

  @override
  String get summaryErrorLoad => 'Could not load the summary.';

  @override
  String get summaryColDay => 'Day';

  @override
  String get summaryColPeople => 'People';

  @override
  String get summaryColEntries => 'Entries';

  @override
  String get summaryColEvent => 'Event';

  @override
  String get summaryColDate => 'Date';

  @override
  String get componentGalleryTitle => 'Tikéo components';

  @override
  String get auditBillingInvoiceIssued => 'Usage invoice issued';

  @override
  String get auditBillingOrganizationDefaultSet =>
      'Organization billing chosen';

  @override
  String get auditBillingEventModeSet => 'Event billing chosen';

  @override
  String get auditBillingAddonAdded => 'Add-on added to the event';

  @override
  String get auditBillingRequestCreated => 'Activation request sent';

  @override
  String get auditAdminBillingPackSaved => 'Plan saved';

  @override
  String get auditAdminBillingPackStatusSet => 'Plan status changed';

  @override
  String get auditAdminBillingSettingsSaved => 'Payment settings changed';

  @override
  String get auditAdminBillingRequestActivated =>
      'Request approved, payment received';

  @override
  String get auditAdminBillingRequestRefused => 'Request refused';

  @override
  String get auditAdminBillingSubscriptionGranted => 'Subscription granted';

  @override
  String get auditAdminBillingSubscriptionCancelled => 'Subscription cancelled';

  @override
  String get auditAdminBillingInvoicePaid => 'Invoice paid';

  @override
  String get auditFieldEntries => 'entries';

  @override
  String get auditFieldAmount => 'amount (FCFA)';

  @override
  String get auditFieldBillingSystem => 'billing';

  @override
  String get auditFieldBillingMode => 'billing';

  @override
  String get auditFieldOption => 'option';

  @override
  String get auditFieldUnits => 'blocks';

  @override
  String get auditFieldDuration => 'duration';

  @override
  String get auditFieldCreated => 'created';

  @override
  String get auditFieldAddons => 'add-ons';

  @override
  String get auditValueBillingFlat => 'flat rate';

  @override
  String get auditValueBillingUsage => 'pay per use';

  @override
  String get auditValueBillingInherit => 'same as the organization';

  @override
  String get auditValueDurationMonth => 'monthly';

  @override
  String get auditValueDurationQuarter => 'quarterly';

  @override
  String get auditValueDurationSemester => 'half-yearly';

  @override
  String get auditValueDurationYear => 'yearly';

  @override
  String get auditValueDurationEvent => 'single event';

  @override
  String get auditValueDurationUnlimited => 'no end date';

  @override
  String get auditValueChannelOrangeMoney => 'Orange Money';

  @override
  String get auditValueChannelMoovMoney => 'Moov Money';

  @override
  String get auditValueChannelOther => 'other';

  @override
  String get billingOptionStructures => 'Organizations on the account';

  @override
  String get billingOptionActiveEvents => 'Active events at the same time';

  @override
  String get billingOptionTicketsPerEvent => 'Tickets per event';

  @override
  String get billingOptionTicketsPerPeriod => 'Tickets per period';

  @override
  String get billingOptionMembersPerStructure =>
      'Team members per organization';

  @override
  String get billingOptionControllersPerEvent => 'Controllers per event';

  @override
  String get billingOptionAssistedSend => 'Assisted sending';

  @override
  String get billingOptionBulkSend => 'Bulk sending';

  @override
  String get billingOptionImport => 'Excel / CSV import';

  @override
  String get billingOptionExport => 'Export (CSV, reports, PDF)';

  @override
  String get billingOptionPrintSheet => 'A4 print sheet';

  @override
  String get billingOptionCustomDesign => 'Imported ticket design';

  @override
  String get billingOptionNamedTickets => 'Named tickets';

  @override
  String get billingOptionLiveDashboard => 'Live dashboard';

  @override
  String get billingOptionPublicCatalog => 'Public catalog';

  @override
  String get billingOptionPrioritySupport => 'Priority support';

  @override
  String get homeHeroSubtitle => 'Here\'s what matters for your events.';

  @override
  String get homeTileEvents => 'Events';

  @override
  String get homeTileLive => 'Live';

  @override
  String get homeTileUpcoming => 'Upcoming';

  @override
  String get homeTileDrafts => 'Drafts';

  @override
  String get homeOrgHint => 'Active organization';

  @override
  String get exploreHeroTitle => 'Discover events';

  @override
  String get exploreHeroSubtitle => 'Concerts, conferences, sport… near you.';

  @override
  String get exploreSee => 'View';

  @override
  String get publicEventCall => 'Call the promoter';

  @override
  String get publicEventCallFailed =>
      'The call could not be opened on this phone.';

  @override
  String get ticketsHeroSubtitle =>
      'Issue, send and track your tickets, invitations and badges.';

  @override
  String get teamHeroTitle => 'My team';

  @override
  String get teamStatMembers => 'active members';

  @override
  String get teamStatManagers => 'managers';

  @override
  String get teamStatControllers => 'controllers';

  @override
  String teamMembersCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Team members ($count)',
      zero: 'Team members',
    );
    return '$_temp0';
  }

  @override
  String get profileHeroTitle => 'My profile';

  @override
  String get signInHeroSubtitle => 'Good to see you again.';

  @override
  String get signInEmailHint => 'you@example.com';

  @override
  String get signUpHeroSubtitle => 'A few seconds to get started.';

  @override
  String get signUpPasswordRules =>
      'At least 8 characters, with letters and numbers';

  @override
  String get forgotHeroSubtitle => 'Get a link to choose a new one.';

  @override
  String get forgotSentTitle => 'Link sent';

  @override
  String get forgotNothingTitle => 'Nothing received?';

  @override
  String get forgotNothingBody =>
      'Check your spam folder, then resend the link if needed.';

  @override
  String get forgotResendLink => 'Resend the link';

  @override
  String get authOpenMailbox => 'Open my email app';

  @override
  String get authOpenMailboxFailed =>
      'Open your email app to find the Tikéo email.';

  @override
  String get authResend => 'Resend the email';

  @override
  String authResendIn(String action, int seconds) {
    return '$action in $seconds s';
  }

  @override
  String get authResent => 'Email sent again.';

  @override
  String get confirmEmailTitle => 'Confirm your address';

  @override
  String get confirmEmailBody => 'We sent a confirmation link to:';

  @override
  String get confirmEmailStep1 => 'Open the email from Tikéo.';

  @override
  String get confirmEmailStep2 => 'Tap the confirmation link.';

  @override
  String get confirmEmailStep3 => 'Come back here and sign in.';

  @override
  String get passwordStrengthWeak => 'Weak';

  @override
  String get passwordStrengthMedium => 'Fair';

  @override
  String get passwordStrengthGood => 'Good';

  @override
  String get passwordStrengthStrong => 'Excellent';

  @override
  String passwordStrengthLabel(String level) {
    return 'Password strength: $level';
  }

  @override
  String get newPasswordTitle => 'New password';

  @override
  String get newPasswordSubtitle => 'Choose it, then you will be signed in.';

  @override
  String get newPasswordSubmit => 'Save the password';

  @override
  String get newPasswordRuleLength => 'At least 8 characters';

  @override
  String get newPasswordRuleLetters => 'Letters';

  @override
  String get newPasswordRuleDigits => 'Numbers';

  @override
  String get joinHeroSubtitle => 'A promoter gave you the code.';

  @override
  String get joinAcceptedTitle => 'Code accepted';

  @override
  String get joinAcceptedBody => 'You are now part of the team.';

  @override
  String get joinStart => 'Get started';

  @override
  String get welcomeSpaceTitle => 'Your Tikéo space';

  @override
  String get controlHeroSubtitle =>
      'Pick the event and the door where you scan.';

  @override
  String get controlSummaryOpen => 'Open';

  @override
  String get controlSummaryUpcoming => 'Upcoming';

  @override
  String get controlSummaryDoors => 'Doors';

  @override
  String get controlMyPosts => 'My posts';

  @override
  String get scannerAdmitted => 'Admitted';

  @override
  String get scannerRefused => 'Refused';

  @override
  String get historyHeroSubtitle => 'Your checks over the last 7 days.';

  @override
  String get historyUncertain => 'Uncertain';

  @override
  String get eventsHeroSubtitle => 'Create, publish and follow your events.';

  @override
  String get walletHeroSubtitle => 'Your tickets, even offline.';

  @override
  String get walletSummaryValid => 'Valid';

  @override
  String get walletSummaryUpcoming => 'Next';

  @override
  String get walletSummaryPast => 'Ended';

  @override
  String get supportHeroSubtitle =>
      'A question or a problem? The Tikéo team answers here.';

  @override
  String get settingsHeroSubtitle =>
      'Appearance, language, notifications and storage.';

  @override
  String get consoleHeroSubtitle =>
      'Platform organizations, accounts, support and catalog.';

  @override
  String get billingActivate => 'Activate the subscription';

  @override
  String get billingActivateAddons => 'Activate the add-ons';

  @override
  String get billingActivatedToast =>
      'Payment recorded, subscription activated.';

  @override
  String billingAddonLine(int units, String option) {
    return '+$units $option';
  }

  @override
  String billingAddonPrice(String price, int step) {
    return '$price per block of $step';
  }

  @override
  String get billingAddonsBody =>
      'The subscription add-ons are replaced, with no payment to record.';

  @override
  String get billingAddonsNone => 'This pack offers no add-on.';

  @override
  String get billingAddonsSave => 'Save the add-ons';

  @override
  String get billingAddonsSavedToast => 'Add-ons saved.';

  @override
  String get billingAddonsTitle => 'Add-ons';

  @override
  String get billingCancel => 'Cancel subscription';

  @override
  String billingCancelBody(String name) {
    return '$name\'s subscription ends now; the account returns to the free pack.';
  }

  @override
  String get billingCancelTitle => 'Cancel the subscription?';

  @override
  String get billingCancelledToast => 'Subscription cancelled.';

  @override
  String get billingChangePack => 'Change pack';

  @override
  String billingChangePackBody(String pack) {
    return 'The subscription moves to the $pack pack, with the same dates.';
  }

  @override
  String get billingChangePackTitle => 'Change pack';

  @override
  String get billingChannelMoov => 'Moov Money';

  @override
  String get billingChannelOrange => 'Orange Money';

  @override
  String get billingChannelOther => 'Other';

  @override
  String get billingCollectCheck => 'Check and confirm';

  @override
  String get billingCollectDone => 'Processed';

  @override
  String get billingCollectEmpty => 'Nothing to show here.';

  @override
  String get billingCollectOverdue => 'Overdue';

  @override
  String get billingCollectTitle => 'To collect';

  @override
  String get billingCollectToCheck => 'To check';

  @override
  String billingDates(String start, String end) {
    return 'From $start to $end';
  }

  @override
  String billingDatesEvent(String start) {
    return 'From $start until the end of the covered event';
  }

  @override
  String get billingDaysSuffix => 'days';

  @override
  String billingDeclaredLine(String channel, String transaction) {
    return 'Declared: $channel · $transaction';
  }

  @override
  String billingDueLine(String date) {
    return 'Due: $date';
  }

  @override
  String get billingDurationEvent => 'One event';

  @override
  String get billingDurationMonth => 'Monthly';

  @override
  String get billingDurationQuarter => 'Quarterly';

  @override
  String get billingDurationSemester => 'Half-yearly';

  @override
  String get billingDurationUnlimited => 'No end';

  @override
  String get billingDurationYear => 'Yearly';

  @override
  String get billingErrorAddons =>
      'Add-on not possible with this pack (option, block or cap).';

  @override
  String get billingErrorChoice => 'Choose flat rate, or a pay-per-use pack.';

  @override
  String get billingErrorEnd =>
      'The end must come after the start of the subscription.';

  @override
  String get billingErrorInvoiceExists =>
      'An invoice has already been issued for this event.';

  @override
  String get billingErrorNetwork => 'No connection. Try again.';

  @override
  String get billingErrorNote => 'Give the reason (at least 3 characters).';

  @override
  String get billingErrorPack =>
      'Invalid pack: check the name, prices and options.';

  @override
  String get billingErrorPackProtected => 'The Discovery pack stays published.';

  @override
  String get billingErrorPayment => 'Invalid channel, reference or note.';

  @override
  String get billingErrorProcessed => 'Already processed, or not found.';

  @override
  String get billingErrorSettings => 'Invalid settings: check the numbers.';

  @override
  String get billingEventApply => 'Change the billing';

  @override
  String get billingEventChange => 'Event billing';

  @override
  String get billingEventChangeHelp =>
      'For an event already locked by its first ticket. Not possible once the invoice is issued.';

  @override
  String get billingEventChangedToast => 'Event billing changed.';

  @override
  String get billingEventLocked => 'locked';

  @override
  String get billingEventSearch => 'Event title or organization';

  @override
  String get billingExpected => 'Expected amount';

  @override
  String get billingExtend => 'Extend';

  @override
  String billingExtendBody(String date) {
    return 'New end: $date.';
  }

  @override
  String get billingExtendTitle => 'Extend the subscription';

  @override
  String get billingExtendedToast => 'Subscription extended.';

  @override
  String get billingFeatureAddon => 'Add-on';

  @override
  String get billingFeatureIncluded => 'Included';

  @override
  String get billingFeatureUnavailable => 'No';

  @override
  String get billingFilterAll => 'All';

  @override
  String get billingFormAddonAllowed => 'Add-on possible';

  @override
  String get billingFormAddonCap => 'Cap';

  @override
  String get billingFormAddonPrice => 'Price';

  @override
  String get billingFormAddonStep => 'Block';

  @override
  String get billingFormDescription => 'Description (shown to promoters)';

  @override
  String get billingFormDurations => 'Durations offered';

  @override
  String get billingFormEditTitle => 'Edit the pack';

  @override
  String get billingFormEntryPrice => 'Price per actual entry';

  @override
  String get billingFormFeatures => 'Features';

  @override
  String get billingFormFlatInvalid =>
      'Enter the monthly price and at least one duration.';

  @override
  String get billingFormFreeEntries => 'Free entries';

  @override
  String get billingFormIncluded => 'Included';

  @override
  String get billingFormMonthly => 'Monthly price';

  @override
  String get billingFormName => 'Pack name';

  @override
  String get billingFormNameInvalid => 'The name must be 2 to 60 characters.';

  @override
  String get billingFormNewTitle => 'New pack';

  @override
  String billingFormNumericHelp(String period) {
    return 'Empty: unlimited. Add-ons are paid per block, $period.';
  }

  @override
  String get billingFormNumericOptions => 'Numbered options';

  @override
  String get billingFormPaymentDays => 'Payment term (days)';

  @override
  String get billingFormPreview => 'Preview';

  @override
  String get billingFormPrices => 'Prices';

  @override
  String get billingFormPublish => 'Publish the pack';

  @override
  String get billingFormSave => 'Save';

  @override
  String get billingFormSaveDraft => 'Save as draft';

  @override
  String get billingFormSaved => 'Pack saved.';

  @override
  String get billingFormSortOrder => 'Display order';

  @override
  String get billingFormSystem => 'Billing system';

  @override
  String get billingFormTierAdd => 'Add a tier';

  @override
  String get billingFormTierPrice => 'Price per entry';

  @override
  String get billingFormTierRemove => 'Remove the tier';

  @override
  String get billingFormTierUpTo => 'Up to (entries)';

  @override
  String get billingFormTiers => 'Tiers (optional)';

  @override
  String get billingFormTiersHelp =>
      'Example: 150 FCFA up to 500 entries, 100 FCFA beyond (last tier empty).';

  @override
  String get billingFormTrial => 'Trial days';

  @override
  String get billingFormUsageInvalid => 'Enter the price per entry or tiers.';

  @override
  String get billingFree => 'Free';

  @override
  String get billingGrant => 'Activate a pack without a request';

  @override
  String get billingGrantDuration => 'Duration';

  @override
  String get billingGrantMissing =>
      'Choose the account and the pack, and give the reason.';

  @override
  String get billingGrantPack => 'Pack';

  @override
  String get billingGrantSearch => 'Account name or email';

  @override
  String get billingGrantSubmit => 'Activate the pack';

  @override
  String get billingGrantedToast => 'Pack activated for this account.';

  @override
  String get billingHoursSuffix => 'hours';

  @override
  String billingInvoiceDetail(
    int entries,
    int free,
    String entriesAmount,
    String addonsAmount,
  ) {
    return '$entries entries, $free free · entries $entriesAmount · add-ons $addonsAmount';
  }

  @override
  String billingInvoiceObject(String event, int entries) {
    return '$event · $entries actual entries';
  }

  @override
  String get billingInvoicePaidToast => 'Invoice marked as paid.';

  @override
  String get billingKindActivation => 'Activation request';

  @override
  String get billingKindAddons => 'Add-ons';

  @override
  String get billingKindInvoice => 'Pay-per-use invoice';

  @override
  String get billingKindOverdue => 'Overdue invoice';

  @override
  String get billingMarkPaid => 'Mark as paid';

  @override
  String get billingNoEnd => 'no end';

  @override
  String get billingNotDeclared => 'Payment not yet declared by the promoter';

  @override
  String get billingPackActions => 'Actions';

  @override
  String get billingPackArchive => 'Archive';

  @override
  String get billingPackArchived => 'Archived';

  @override
  String get billingPackArchivedPlural => 'Archived';

  @override
  String get billingPackArchivedToast =>
      'Pack archived: no longer offered, subscriptions continue.';

  @override
  String get billingPackChangedToast => 'Subscription pack changed.';

  @override
  String billingPackCopyName(String name) {
    return '$name (copy)';
  }

  @override
  String get billingPackDraft => 'Draft';

  @override
  String get billingPackDraftToast => 'Pack unpublished: no longer offered.';

  @override
  String get billingPackDuplicate => 'Duplicate';

  @override
  String get billingPackDuplicated => 'Copy created as a draft.';

  @override
  String get billingPackEdit => 'Edit';

  @override
  String billingPackEvents(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count events',
      one: '1 event',
      zero: 'No event',
    );
    return '$_temp0';
  }

  @override
  String get billingPackFeatured => 'Recommended';

  @override
  String get billingPackNew => 'New pack';

  @override
  String get billingPackPublish => 'Publish';

  @override
  String get billingPackPublished => 'Published';

  @override
  String get billingPackPublishedToast =>
      'Pack published: promoters can see it.';

  @override
  String billingPackSubscriptions(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count subscriptions',
      one: '1 subscription',
      zero: 'No subscription',
    );
    return '$_temp0';
  }

  @override
  String get billingPackUnpublish => 'Unpublish (draft)';

  @override
  String get billingPacksEmpty => 'No pack here.';

  @override
  String get billingPacksTitle => 'Packs';

  @override
  String get billingPaymentAmount => 'Amount received';

  @override
  String get billingPaymentDate => 'Payment date';

  @override
  String get billingPaymentInvoiceTitle => 'Collect an invoice';

  @override
  String billingPaymentMismatch(String expected) {
    return 'The amount received differs from the expected amount ($expected): it will be noted.';
  }

  @override
  String get billingPaymentNote => 'Note (optional)';

  @override
  String get billingPaymentReceived => 'Payment received';

  @override
  String get billingPaymentReference => 'Operator reference';

  @override
  String get billingPaymentRequestTitle => 'Confirm a payment';

  @override
  String get billingPaymentToday => 'Today';

  @override
  String billingPerEntry(String price) {
    return '$price per entry';
  }

  @override
  String get billingPerEventShort => 'per event';

  @override
  String billingPerMonth(String price) {
    return '$price / month';
  }

  @override
  String get billingPerMonthShort => 'per month';

  @override
  String billingPreviewAddon(String option, String price) {
    return '$option: add-on ($price)';
  }

  @override
  String billingPreviewIncluded(String value, String option) {
    return '$value · $option';
  }

  @override
  String billingPreviewMore(String price, int step) {
    return '+ $price per $step more';
  }

  @override
  String billingPreviewUnlimited(String option) {
    return '$option: unlimited';
  }

  @override
  String billingReceivedNote(String amount) {
    return 'Received: $amount';
  }

  @override
  String billingReferenceLine(String reference, String date) {
    return 'Reference $reference · $date';
  }

  @override
  String get billingRefuse => 'Refuse the request';

  @override
  String get billingRefuseBody =>
      'The request is closed; the promoter can create another one.';

  @override
  String get billingRefuseTitle => 'Refuse the request?';

  @override
  String get billingRefusedToast => 'Request refused.';

  @override
  String billingRequestAddons(String pack, String addons) {
    return 'Add-ons for the $pack pack: $addons';
  }

  @override
  String billingRequestPack(String pack, String duration) {
    return '$pack pack · $duration';
  }

  @override
  String get billingSettingsBeneficiary => 'Beneficiary name';

  @override
  String get billingSettingsDelays => 'Delays';

  @override
  String get billingSettingsGraceDays => 'Grace period after the end';

  @override
  String get billingSettingsInstructions => 'Instructions shown to promoters';

  @override
  String get billingSettingsInvoiceHours => 'Pay-per-use invoice issued';

  @override
  String get billingSettingsInvoiceHoursHelp =>
      'Hours after the event ends (or when check-in is closed).';

  @override
  String get billingSettingsNumbers => 'Tikéo payment numbers';

  @override
  String get billingSettingsPaymentDays => 'Pay-per-use payment term';

  @override
  String get billingSettingsPaymentDaysHelp =>
      'Default, unless the pack sets one.';

  @override
  String get billingSettingsReminderDays =>
      'Reminder before the subscription ends';

  @override
  String get billingSettingsSave => 'Save the settings';

  @override
  String get billingSettingsSaved => 'Payment settings saved.';

  @override
  String get billingSettingsTitle => 'Payment settings';

  @override
  String get billingStatusActivated => 'Activated';

  @override
  String get billingStatusCancelled => 'Cancelled';

  @override
  String get billingStatusPaid => 'Paid';

  @override
  String get billingStatusRefused => 'Refused';

  @override
  String get billingSubActive => 'Active';

  @override
  String get billingSubActiveOne => 'Active';

  @override
  String get billingSubEndedOne => 'Ended';

  @override
  String get billingSubEndingOne => 'Ending soon';

  @override
  String get billingSubEndingSoon => 'Ending soon';

  @override
  String get billingSubGrace => 'In grace';

  @override
  String get billingSubGraceOne => 'In grace';

  @override
  String get billingSubscriptionsSearch => 'Name, email or pack';

  @override
  String get billingSubscriptionsTitle => 'Subscriptions';

  @override
  String get billingSystemFlat => 'Flat rate';

  @override
  String get billingSystemUsage => 'Pay per use';

  @override
  String billingUntil(String date) {
    return 'until $date';
  }

  @override
  String get consoleNavCollectHint =>
      'Activation requests and pay-per-use invoices';

  @override
  String consoleNavCollectPending(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count payments to check',
      one: '1 payment to check',
    );
    return '$_temp0';
  }

  @override
  String get consoleNavPacksHint =>
      'Flat-rate and pay-per-use packs, options, add-ons';

  @override
  String get consoleNavPaymentSettingsHint =>
      'Orange Money and Moov numbers, delays';

  @override
  String get consoleNavSubscriptionsHint => 'Extend, change pack, grant a pack';

  @override
  String get consoleSectionBilling => 'Billing';

  @override
  String get consoleSectionPlatform => 'Platform';

  @override
  String get auditAdminBillingSubscriptionExtended => 'Subscription extended';

  @override
  String get auditAdminBillingSubscriptionPackChanged =>
      'Subscription pack changed';

  @override
  String get auditAdminBillingSubscriptionAddonsSet =>
      'Subscription add-ons set';

  @override
  String get auditAdminBillingEventSet => 'Event billing changed';

  @override
  String get billingActivatedTitle => 'Pack activated';

  @override
  String get billingActivationDelay =>
      'Your pack is activated as soon as Tikéo has checked the payment, usually within the day.';

  @override
  String get billingAddonLess => 'Less';

  @override
  String get billingAddonMore => 'More';

  @override
  String billingAddonPricePer(int step, String price, String period) {
    return '+$step: $price $period';
  }

  @override
  String billingAddonsCurrent(String date) {
    return 'Current subscription, until $date';
  }

  @override
  String get billingAddonsUnavailable => 'Not included in this pack';

  @override
  String get billingAmountToPay => 'Amount to pay';

  @override
  String billingAvailableWith(String option, String pack) {
    return '$option: available with the $pack pack';
  }

  @override
  String get billingBackToMyPack => 'Back to My pack';

  @override
  String billingBeneficiary(String name) {
    return 'Beneficiary: $name';
  }

  @override
  String get billingByStructure => 'Billing by organization';

  @override
  String get billingCancelRequest => 'Cancel the request';

  @override
  String get billingCancelledTitle => 'Request cancelled';

  @override
  String get billingChoosePack => 'Choose a pack';

  @override
  String get billingChooseThis => 'Choose this pack';

  @override
  String get billingContactSupport => 'Contact support';

  @override
  String get billingContinueToPayment => 'Continue to payment';

  @override
  String get billingCopied => 'Copied.';

  @override
  String get billingCopy => 'Copy';

  @override
  String billingDueInvoices(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count invoices to pay',
      one: '1 invoice to pay',
    );
    return '$_temp0';
  }

  @override
  String get billingEnterprise => 'Enterprise';

  @override
  String get billingEnterpriseBody =>
      'Several organizations, large volumes: a pack on quotation.';

  @override
  String get billingEnterpriseContact => 'Ask for a quote';

  @override
  String get billingErrorLoad => 'Could not load. Check the connection.';

  @override
  String get billingErrorLocked =>
      'Billing is locked once the first ticket is issued.';

  @override
  String get billingErrorNoSubscription => 'No paid subscription in progress.';

  @override
  String get billingErrorPackUnavailable =>
      'This pack or duration is no longer offered.';

  @override
  String get billingErrorTransaction =>
      'Invalid transaction reference (3 to 60 characters).';

  @override
  String billingFreeEntries(int count) {
    return '$count free entries';
  }

  @override
  String get billingGaugeFull => 'Limit reached: change pack to go further.';

  @override
  String get billingGaugeFullAddon =>
      'Limit reached: add an add-on or change pack.';

  @override
  String billingGaugeOf(int used, int max) {
    return '$used of $max';
  }

  @override
  String billingGaugeUnlimited(int used) {
    return '$used · unlimited';
  }

  @override
  String get billingIPaid => 'I have paid';

  @override
  String billingIncludedValue(String value) {
    return '$value included';
  }

  @override
  String billingInvoiceEntries(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count actual entries',
      one: '1 actual entry',
      zero: 'No entry',
    );
    return '$_temp0';
  }

  @override
  String get billingInvoiceOverdue => 'Overdue';

  @override
  String get billingInvoiceToPay => 'To pay';

  @override
  String get billingInvoicesEmpty => 'No invoice or receipt yet.';

  @override
  String get billingInvoicesTitle => 'Invoices and receipts';

  @override
  String get billingMyPackSubtitle =>
      'Your pack, your usage and your invoices.';

  @override
  String get billingMyPackTitle => 'My pack';

  @override
  String get billingNoMinimum => 'No minimum';

  @override
  String get billingNoPacks => 'No pack offered yet.';

  @override
  String get billingNumberMissing => 'Number not yet provided by Tikéo';

  @override
  String get billingOverdueBody =>
      'Pay it to issue tickets for a new pay-per-use event.';

  @override
  String get billingPayStep1 => '1 · Send the amount to';

  @override
  String get billingPayStep2 => '2 · Enter the reference received by SMS';

  @override
  String get billingPaymentTitle => 'Payment';

  @override
  String billingPendingBody(String reference, String amount) {
    return 'Reference $reference · $amount';
  }

  @override
  String get billingPendingDeclared =>
      'Payment declared: awaiting confirmation';

  @override
  String get billingPendingToPay => 'Request awaiting payment';

  @override
  String billingPerMonthEquivalent(String price) {
    return 'i.e. $price per month';
  }

  @override
  String get billingPlanActive => 'Active';

  @override
  String get billingPlanFree => 'Free';

  @override
  String get billingPlanFreeHint => 'Free pack, no end';

  @override
  String get billingPlanGrace => 'In grace';

  @override
  String get billingPlanOverline => 'Your pack';

  @override
  String get billingProfileHint => 'Pack, usage, invoices';

  @override
  String get billingProrataHint =>
      'Estimate pro rata of the remaining days; the exact amount is computed with the request.';

  @override
  String get billingProrataShort => 'per month, pro rata';

  @override
  String get billingReceiptAddons => 'Receipt · add-ons';

  @override
  String get billingReceiptPack => 'Receipt · pack';

  @override
  String get billingReferenceToGive => 'Reference to give with the payment';

  @override
  String get billingRefusedTitle => 'Request refused';

  @override
  String get billingRequestCancelled => 'Request cancelled.';

  @override
  String get billingRequestTitle => 'My request';

  @override
  String get billingSimulator => 'Simulator';

  @override
  String billingSimulatorEntries(int count) {
    return '$count actual entries';
  }

  @override
  String billingSimulatorFree(int count) {
    return '$count free entries';
  }

  @override
  String get billingSimulatorHint =>
      'Estimate without add-ons; only entries accepted at the door count.';

  @override
  String billingSimulatorTier(int from, int to, String price) {
    return 'Entries $from to $to: $price each';
  }

  @override
  String get billingStepActivated => 'Pack activated';

  @override
  String get billingStepChecked => 'Checked by Tikéo';

  @override
  String get billingStepCreated => 'Request created';

  @override
  String get billingStepDeclared => 'Payment declared';

  @override
  String get billingStructureFlatHint => 'Events use your account\'s pack.';

  @override
  String get billingStructureHelp =>
      'Default billing for this organization\'s new events.';

  @override
  String get billingStructureSave => 'Save';

  @override
  String get billingStructureSaved => 'Organization billing saved.';

  @override
  String billingTierBeyond(String price) {
    return 'Beyond: $price per entry';
  }

  @override
  String billingTierUpTo(int count, String price) {
    return 'Up to $count entries: $price per entry';
  }

  @override
  String get billingTotal => 'Total';

  @override
  String get billingTotalEstimate => 'Estimated total';

  @override
  String get billingTransaction => 'Transaction reference (optional)';

  @override
  String get billingTransactionHelp => 'Received by SMS after payment.';

  @override
  String billingTrialDays(int count) {
    return '$count trial days';
  }

  @override
  String billingUsageChosen(String name) {
    return '$name is now billed per use.';
  }

  @override
  String get billingUsageHow => 'How it works';

  @override
  String get billingUsageStep1 => 'No payment in advance.';

  @override
  String get billingUsageStep2 => 'Only actual entries count.';

  @override
  String get billingUsageStep3 => 'The invoice comes at the end of the event.';

  @override
  String get billingUsageTitle => 'Usage';

  @override
  String get billingUseForStructure => 'Use for my organization';

  @override
  String get billingUseForWhich => 'For which organization?';

  @override
  String get billingWaitingTitle => 'Awaiting confirmation';

  @override
  String get billingBlockAdded => 'Add-on added: you can try again.';

  @override
  String get billingBlockAddonInvoice => 'Added to the end-of-event invoice.';

  @override
  String billingBlockAddonOffer(String what, String price) {
    return '$what: + $price';
  }

  @override
  String get billingBlockAskOwner =>
      'Ask the organization owner to change pack.';

  @override
  String get billingBlockChooseUsagePack => 'Choose the event\'s pack';

  @override
  String get billingBlockExceed => 'Go over the limit';

  @override
  String get billingBlockLater => 'Later';

  @override
  String billingBlockLimitBody(int limit) {
    return 'Value included in your pack: $limit.';
  }

  @override
  String billingBlockLimitTitle(String option) {
    return 'Limit reached: $option';
  }

  @override
  String get billingBlockOptionBody =>
      'This feature is not included in your pack.';

  @override
  String billingBlockOptionTitle(String option) {
    return '$option: not included';
  }

  @override
  String get billingBlockOverdueTitle => 'Pay-per-use invoice overdue';

  @override
  String get billingBlockSeeInvoices => 'See my invoices';

  @override
  String get billingBlockSeePacks => 'See the packs';

  @override
  String get billingBlockUsagePackBody =>
      'This event is billed per use: choose its pack.';

  @override
  String get billingBlockUsagePackTitle => 'Choose a pay-per-use pack';

  @override
  String get billingDashboardNotInPack =>
      'The live dashboard is not included in your pack.';

  @override
  String get billingDownloadPdf => 'Download the PDF';

  @override
  String billingDueOn(String date) {
    return 'Due by $date';
  }

  @override
  String get billingDurationTrial => 'Trial';

  @override
  String get billingErrorForbidden => 'Access denied or event not found.';

  @override
  String get billingErrorTrialUnavailable =>
      'No trial during a paid subscription.';

  @override
  String get billingErrorTrialUsed => 'Your free trial has already been used.';

  @override
  String get billingEventChoice => 'Event billing';

  @override
  String billingEventEntriesAmount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count billed entries',
      one: '1 billed entry',
      zero: 'No billed entry',
    );
    return '$_temp0';
  }

  @override
  String get billingEventEstimate => 'Live estimate';

  @override
  String get billingEventInherit => 'Same as the organization';

  @override
  String get billingEventInheritHint =>
      'Follows the organization\'s default billing.';

  @override
  String billingEventInvoice(String amount) {
    return 'Invoice: $amount';
  }

  @override
  String get billingEventInvoiceWhen =>
      'The invoice is issued after the event ends; only accepted entries count.';

  @override
  String get billingEventLimits => 'Event limits';

  @override
  String get billingEventLockHint => 'Locked once the first ticket is issued.';

  @override
  String get billingEventLockedBanner =>
      'Billing locked: the first ticket is issued.';

  @override
  String get billingEventSaved => 'Event billing saved.';

  @override
  String get billingEventTitle => 'Billing';

  @override
  String get billingFilterAllInvoices => 'All';

  @override
  String get billingFilterPaid => 'Paid';

  @override
  String get billingHowToPay => 'How to pay';

  @override
  String get billingInvoiceMissing => 'Invoice not found.';

  @override
  String get billingInvoicePayHint =>
      'Send the amount with the reference: Tikéo marks the invoice paid on receipt.';

  @override
  String get billingInvoicePdfFooter =>
      'Tikéo · pay-per-use invoice: only entries accepted at the door are counted. Payment by Orange Money or Moov Money, with the invoice reference.';

  @override
  String get billingInvoiceTitle => 'Invoice';

  @override
  String billingIssuedOn(String date) {
    return 'issued on $date';
  }

  @override
  String billingLineAddon(String option, int units, String price) {
    return '$option × $units at $price';
  }

  @override
  String billingLineEntries(int count, String price) {
    return '$count entries at $price';
  }

  @override
  String billingLineTier(int from, int to, String price) {
    return 'Entries $from to $to at $price';
  }

  @override
  String billingPaidOn(String date) {
    return 'Paid on $date';
  }

  @override
  String get billingPlanTrial => 'Trial';

  @override
  String get billingSeeAll => 'See all';

  @override
  String billingTrialStarted(String pack, int days) {
    return '$pack trial started for $days days.';
  }

  @override
  String billingTryFree(int days) {
    return 'Try free for $days days';
  }

  @override
  String get auditBillingTrialStarted => 'Free trial started';

  @override
  String get welcomeOrganizeTitle => 'Organize your events';

  @override
  String get aboutTitle => 'About';

  @override
  String get aboutHint => 'Version, updates, legal';

  @override
  String get aboutCheckNow => 'Check now';

  @override
  String aboutLastCheck(String date) {
    return 'Last checked: $date';
  }

  @override
  String get aboutLegal => 'Legal';

  @override
  String get aboutContact => 'Contact';

  @override
  String get profileSupport => 'Help and support';

  @override
  String get updateLater => 'Later';

  @override
  String get settingsAccount => 'Account';

  @override
  String get billingSettingsSaveFailed =>
      'Could not save. Try again; if the problem persists, report it to the technical team.';

  @override
  String get featuredErrorInvalid =>
      'Only an upcoming public event can be featured, ending after it starts.';

  @override
  String get featuredErrorExists => 'This event is already featured.';

  @override
  String get featuredTitle => 'Featured';

  @override
  String get featuredNavHint => 'Events highlighted in Explore';

  @override
  String get featuredHint =>
      'Display order in Explore. With nothing featured right now, Explore shows the next 5 public events.';

  @override
  String get featuredEmpty => 'No event chosen: Explore shows the next 5.';

  @override
  String get featuredAdd => 'Add';

  @override
  String get featuredAdded => 'Event featured.';

  @override
  String get featuredRemove => 'Remove';

  @override
  String get featuredRemoved => 'Removed from featured.';

  @override
  String get featuredUp => 'Move up';

  @override
  String get featuredDown => 'Move down';

  @override
  String get featuredPeriod => 'Featured period';

  @override
  String get featuredPeriodSaved => 'Period saved.';

  @override
  String featuredPeriodLine(String start, String end) {
    return 'From $start to $end';
  }

  @override
  String get featuredLive => 'Showing';

  @override
  String get featuredWaiting => 'Scheduled';

  @override
  String get featuredEnded => 'Ended';

  @override
  String get featuredPick => 'Upcoming public event';

  @override
  String get featuredPickEmpty => 'No upcoming public event found.';

  @override
  String get auditFeaturedAdded => 'Event featured';

  @override
  String get auditFeaturedRemoved => 'Event removed from featured';

  @override
  String get auditFeaturedMoved => 'Featured order changed';

  @override
  String get auditFeaturedPeriod => 'Featured period changed';

  @override
  String get photoSaveFailed => 'Image unavailable. Check the connection.';

  @override
  String get photoSaved => 'Image saved.';

  @override
  String get photoClose => 'Close';

  @override
  String get photoShare => 'Share';

  @override
  String get photoDownload => 'Download';

  @override
  String get shareImageCta => 'Get your ticket on Tikéo.';

  @override
  String get shareImageBanner => 'Get your ticket on the Tikéo app';

  @override
  String get shareImageTitle => 'Share the event';

  @override
  String get shareImageStory => 'Status 9:16';

  @override
  String get shareImagePost => 'Post 4:5';

  @override
  String get shareImageShare => 'Share';

  @override
  String get shareImageSave => 'Save';

  @override
  String get shareImageTextOnly => 'Share the text only';

  @override
  String get shareImageFailed => 'Could not prepare the image. Try again.';

  @override
  String get invitationDetailsTitle => 'Invitation';

  @override
  String get invitationStateActive => 'Active';

  @override
  String get invitationStateExpired => 'Expired';

  @override
  String get invitationStateRevoked => 'Revoked';

  @override
  String get invitationStateExhausted => 'Used up';

  @override
  String get invitationCodeLabel => 'Invitation code';

  @override
  String get invitationCodeShow => 'Show the code';

  @override
  String get invitationCodeHide => 'Hide the code';

  @override
  String get invitationCodeUnavailable =>
      'Code not recoverable: create a new invitation.';

  @override
  String get invitationErrorInactive =>
      'Invitation expired, revoked or used up: code not shown.';

  @override
  String get invitationErrorLimited => 'Too many views: try again in an hour.';

  @override
  String get invitationStructure => 'Organization';

  @override
  String get invitationCreatedBy => 'Created by';

  @override
  String get invitationCreatedAt => 'Created on';

  @override
  String get invitationValidUntil => 'Valid until';

  @override
  String get invitationUses => 'Uses';

  @override
  String get invitationUsedBy => 'Joined with this code';

  @override
  String get invitationRevoke => 'Revoke the invitation';

  @override
  String get printTitle => 'Print tickets';

  @override
  String printCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count tickets to print',
      one: '1 ticket to print',
    );
    return '$_temp0';
  }

  @override
  String get printPerPage => 'Tickets per A4 sheet';

  @override
  String printSheets(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count sheets',
      one: '1 sheet',
    );
    return '$_temp0';
  }

  @override
  String printQrSize(double size) {
    final intl.NumberFormat sizeNumberFormat =
        intl.NumberFormat.decimalPatternDigits(
          locale: localeName,
          decimalDigits: 1,
        );
    final String sizeString = sizeNumberFormat.format(size);

    return 'QR about $sizeString cm';
  }

  @override
  String get printHint =>
      'Cut marks around the tickets. Print at 100%, without fit to page.';

  @override
  String get printGenerate => 'Generate the PDF';

  @override
  String get auditInvitationCodeRevealed => 'Invitation code shown';

  @override
  String get profileActiveOrgTitle => 'Active organization';

  @override
  String get profileMyStructuresTitle => 'My organizations';

  @override
  String get profileMyAccountTitle => 'My account';

  @override
  String get profileOrgInfo => 'Organization details';

  @override
  String get profileOrgTeam => 'Team and invitations';

  @override
  String get profileOrgDoors => 'Doors';

  @override
  String get profileOrgDoorsHint => 'Control posts you are assigned to';

  @override
  String get profileCreateOrg => 'Create an organization';

  @override
  String profileCreateOrgQuota(int used, int max) {
    return '$used of $max with your pack';
  }

  @override
  String get profileJoinOrg => 'Join with a code';

  @override
  String get profileAccountInfo => 'Personal details';

  @override
  String get profileAccountInfoHint => 'Name, photo, phone';

  @override
  String favoritesHeroSubtitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count events kept on this phone',
      one: '1 event kept on this phone',
      zero: 'Kept on this phone, even without an account',
    );
    return '$_temp0';
  }

  @override
  String get favoritesSearchHint => 'Search my favorites';

  @override
  String get favoritesFilters => 'Sort and filter';

  @override
  String favoritesPeriodLabel(String label, int count) {
    return '$label ($count)';
  }

  @override
  String get favoritesSortTitle => 'Sort by';

  @override
  String get favoritesSortNearest => 'Nearest';

  @override
  String get favoritesSortRecent => 'Most recent';

  @override
  String get favoritesNoMatchTitle => 'No favorite matches';

  @override
  String get favoritesNoMatchBody => 'Change the search, period or filters.';

  @override
  String get favoritesApply => 'Apply';

  @override
  String get favoriteUndo => 'Undo';

  @override
  String get assignTitle => 'Assign an organization';

  @override
  String get assignCurrent => 'Current organizations';

  @override
  String get assignNone => 'No organization yet.';

  @override
  String get assignStructure => 'Organization';

  @override
  String get assignSearchHint => 'Organization name (at least 2 letters)';

  @override
  String get assignNoResult => 'No organization found.';

  @override
  String assignOwnerIs(String name) {
    return 'Owner: $name';
  }

  @override
  String get assignChange => 'Choose another organization';

  @override
  String get assignRole => 'Role';

  @override
  String get assignOwnerHint =>
      'Transfer: this account becomes the owner, the former owner stays as a manager. The organization quota of their pack is checked.';

  @override
  String get assignMemberHint =>
      'The account joins the team with this role, or changes role if already a member.';

  @override
  String get assignSubmit => 'Assign';

  @override
  String get assignTransfer => 'Transfer the organization';

  @override
  String assignDone(String role, String name) {
    return 'Account is now $role of “$name”.';
  }

  @override
  String get assignErrorInactive => 'This account is disabled or deleted.';

  @override
  String get assignErrorAlreadyOwner =>
      'This account already owns this organization.';

  @override
  String get assignErrorOwnerLocked =>
      'This account is the owner: transfer the organization to another account first.';

  @override
  String get assignErrorLimit =>
      'This account\'s pack does not allow one more organization.';

  @override
  String get auditAdminOrganizationAssigned =>
      'Organization assigned by the Tikéo team';

  @override
  String get textSizeTitle => 'Text size';

  @override
  String get textSizeSmall => 'Small';

  @override
  String get textSizeNormal => 'Normal';

  @override
  String get textSizeLarge => 'Large';

  @override
  String get textSizeExtraLarge => 'Extra large';

  @override
  String get textSizePreviewTitle => 'Bobo concert';

  @override
  String get textSizePreviewBody =>
      'Saturday 8:00 PM · Maison du peuple, Ouagadougou';

  @override
  String get textSizeHelp => 'Applies on top of the phone\'s text size.';

  @override
  String get devicesTitle => 'Connected devices';

  @override
  String get devicesSubtitle => 'Phones where your account is signed in.';

  @override
  String get devicesRowHint => 'View and sign out remotely';

  @override
  String get devicesThis => 'This device';

  @override
  String get devicesUnknown => 'Unidentified device';

  @override
  String get devicesActiveNow => 'In use now';

  @override
  String devicesLastSeen(String when) {
    return 'Last active: $when';
  }

  @override
  String devicesSince(String when) {
    return 'Signed in since $when';
  }

  @override
  String get devicesSignOut => 'Sign out';

  @override
  String devicesSignOutTitle(String name) {
    return 'Sign out “$name”?';
  }

  @override
  String get devicesSignOutBody =>
      'This device will need to sign in again with the password. Tickets and data are not affected.';

  @override
  String devicesSignedOut(String name) {
    return '“$name” is signed out.';
  }

  @override
  String get devicesSignOutOthers => 'Sign out other devices';

  @override
  String get devicesSignOutOthersBody =>
      'All devices except this one will need to sign in again.';

  @override
  String devicesSignedOutOthers(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count devices signed out.',
      one: '1 device signed out.',
      zero: 'No other device to sign out.',
    );
    return '$_temp0';
  }

  @override
  String get devicesOnlyThis =>
      'Your account is only signed in on this device.';

  @override
  String get devicesRetry => 'Try again';

  @override
  String get devicesErrorCurrent => 'For this device, use “Sign out”.';

  @override
  String get devicesErrorNotFound => 'Device not found or already signed out.';

  @override
  String get devicesErrorNetwork => 'No connection. Try again.';

  @override
  String get devicesErrorUnknown => 'Not possible right now. Try again.';

  @override
  String get devicesRemoteSignedOut =>
      'This device was signed out from another device.';

  @override
  String get appLockSetting => 'Lock with fingerprint';

  @override
  String get appLockSettingHint =>
      'Fingerprint or phone code, after 1 minute away';

  @override
  String get appLockUnavailable =>
      'No fingerprint or screen lock is set up on this phone.';

  @override
  String get appLockEnableReason => 'Confirm to turn on Tikéo lock';

  @override
  String get appLockEnabled => 'Lock turned on.';

  @override
  String get appLockReason => 'Unlock Tikéo';

  @override
  String get appLockTitle => 'Tikéo is locked';

  @override
  String get appLockBody => 'Use your fingerprint or phone code.';

  @override
  String get appLockFailed => 'Not recognised. Try again, or sign out.';

  @override
  String get appLockUnlock => 'Unlock';

  @override
  String get appLockSignOut => 'Sign out';

  @override
  String get auditAccountDeviceRevoked => 'Device signed out remotely';

  @override
  String get auditAccountDevicesRevoked => 'Other devices signed out';

  @override
  String get searchTitle => 'Search';

  @override
  String get searchSubtitle => 'Organization events and tickets';

  @override
  String get searchHint => 'Name, phone, reference or event';

  @override
  String get searchClear => 'Clear';

  @override
  String get searchIdleTitle => 'What are you looking for?';

  @override
  String get searchIdleBody =>
      'A holder (name or phone), a TS-… reference, or an event, across all of the organization\'s events.';

  @override
  String searchNoResult(String query) {
    return 'Nothing for “$query”';
  }

  @override
  String get searchNoResultBody =>
      'Check the spelling, or search by the last 4 digits of the phone.';

  @override
  String searchEvents(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count events',
      one: '1 event',
    );
    return '$_temp0';
  }

  @override
  String searchTickets(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count tickets',
      one: '1 ticket',
    );
    return '$_temp0';
  }

  @override
  String get searchError => 'Search unavailable right now.';

  @override
  String get searchErrorNetwork => 'No connection: try again.';

  @override
  String get bulkCancel => 'Cancel';

  @override
  String bulkPartial(int done, int total) {
    final intl.NumberFormat doneNumberFormat = intl.NumberFormat.decimalPattern(
      localeName,
    );
    final String doneString = doneNumberFormat.format(done);
    final intl.NumberFormat totalNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String totalString = totalNumberFormat.format(total);

    return 'Done for $doneString of $totalString. The others could not be processed: try again.';
  }

  @override
  String eventsBulkSkipped(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString selected events will be left out.',
      one: '1 selected event will be left out.',
    );
    return '$_temp0';
  }

  @override
  String get eventsBulkPublic => 'Make public';

  @override
  String get eventsBulkPrivate => 'Make private';

  @override
  String get eventsBulkDuplicate => 'Duplicate';

  @override
  String get eventsBulkArchive => 'Archive';

  @override
  String get eventsBulkPublicNone =>
      'The selected events are already public, cancelled or archived.';

  @override
  String get eventsBulkPrivateNone =>
      'The selected events are already private.';

  @override
  String get eventsBulkArchiveNone =>
      'Only closed or cancelled events can be archived.';

  @override
  String eventsBulkPublicTitle(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Make $countString events public?',
      one: 'Make 1 event public?',
    );
    return '$_temp0';
  }

  @override
  String eventsBulkPrivateTitle(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Make $countString events private?',
      one: 'Make 1 event private?',
    );
    return '$_temp0';
  }

  @override
  String eventsBulkArchiveTitle(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Archive $countString events?',
      one: 'Archive 1 event?',
    );
    return '$_temp0';
  }

  @override
  String eventsBulkDuplicateTitle(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Duplicate $countString events?',
      one: 'Duplicate 1 event?',
    );
    return '$_temp0';
  }

  @override
  String get eventsBulkPublicBody =>
      'They will appear in Explore, visible to everyone.';

  @override
  String get eventsBulkPrivateBody =>
      'They will no longer be visible in Explore. Tickets already issued stay valid.';

  @override
  String get eventsBulkArchiveBody =>
      'They will become read-only. This cannot be undone.';

  @override
  String get eventsBulkDuplicateBody =>
      'Each copy is created as a draft with its categories, doors and team, one week later (same day, same time). You can change the date afterwards.';

  @override
  String eventsBulkPublicDone(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString events made public',
      one: '1 event made public',
    );
    return '$_temp0';
  }

  @override
  String eventsBulkPrivateDone(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString events made private',
      one: '1 event made private',
    );
    return '$_temp0';
  }

  @override
  String eventsBulkArchiveDone(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString events archived',
      one: '1 event archived',
    );
    return '$_temp0';
  }

  @override
  String eventsBulkDuplicateDone(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString copies created as drafts',
      one: '1 copy created as a draft',
    );
    return '$_temp0';
  }

  @override
  String eventsBulkDuplicateTooMany(int max) {
    final intl.NumberFormat maxNumberFormat = intl.NumberFormat.decimalPattern(
      localeName,
    );
    final String maxString = maxNumberFormat.format(max);

    return 'At most $maxString events can be duplicated at once.';
  }

  @override
  String get favoritesBulkRemove => 'Remove from favorites';

  @override
  String favoritesBulkRemoved(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString favorites removed',
      one: '1 favorite removed',
    );
    return '$_temp0';
  }

  @override
  String get favoritesSelectionHint => 'Long-press an event to remove several';

  @override
  String bulkSkippedItems(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString selected items do not apply and will be left out.',
      one: '1 selected item does not apply and will be left out.',
    );
    return '$_temp0';
  }

  @override
  String get consoleBulkReactivateBody =>
      'They will get their access to Tikéo back.';

  @override
  String get consoleBulkOrgsSuspendNone =>
      'The selected organizations are already suspended.';

  @override
  String get consoleBulkOrgsReactivateNone =>
      'The selected organizations are already active.';

  @override
  String consoleBulkOrgsSuspendTitle(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Suspend $countString organizations?',
      one: 'Suspend 1 organization?',
    );
    return '$_temp0';
  }

  @override
  String consoleBulkOrgsReactivateTitle(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Reactivate $countString organizations?',
      one: 'Reactivate 1 organization?',
    );
    return '$_temp0';
  }

  @override
  String consoleBulkOrgsSuspended(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString organizations suspended',
      one: '1 organization suspended',
    );
    return '$_temp0';
  }

  @override
  String consoleBulkOrgsReactivated(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString organizations reactivated',
      one: '1 organization reactivated',
    );
    return '$_temp0';
  }

  @override
  String get consoleBulkDisable => 'Disable';

  @override
  String get consoleBulkAccountsDisableNone =>
      'None of the selected accounts can be disabled (already disabled, deleted, or yours).';

  @override
  String get consoleBulkAccountsReactivateNone =>
      'None of the selected accounts is disabled.';

  @override
  String consoleBulkAccountsDisableTitle(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Disable $countString accounts?',
      one: 'Disable 1 account?',
    );
    return '$_temp0';
  }

  @override
  String consoleBulkAccountsReactivateTitle(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Reactivate $countString accounts?',
      one: 'Reactivate 1 account?',
    );
    return '$_temp0';
  }

  @override
  String consoleBulkAccountsDisabled(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString accounts disabled',
      one: '1 account disabled',
    );
    return '$_temp0';
  }

  @override
  String consoleBulkAccountsReactivated(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString accounts reactivated',
      one: '1 account reactivated',
    );
    return '$_temp0';
  }

  @override
  String get consoleBulkSupportClose => 'Close';

  @override
  String get consoleBulkSupportCloseNone =>
      'The selected requests are already closed.';

  @override
  String consoleBulkSupportCloseTitle(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Close $countString requests?',
      one: 'Close 1 request?',
    );
    return '$_temp0';
  }

  @override
  String get consoleBulkSupportCloseBody =>
      'The requester can reopen it by replying.';

  @override
  String consoleBulkSupportClosed(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString requests closed',
      one: '1 request closed',
    );
    return '$_temp0';
  }

  @override
  String get eventTeamChooseMembers => 'Tick one or more members';

  @override
  String get eventTeamUncheckAll => 'Untick all';

  @override
  String eventTeamAlreadyAssigned(String doors) {
    return 'already assigned: $doors';
  }

  @override
  String eventTeamAssignMany(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    return 'Assign $countString members';
  }

  @override
  String eventTeamAssignedMany(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString members assigned',
      one: '1 member assigned',
    );
    return '$_temp0';
  }

  @override
  String get batchesTitle => 'Batches';

  @override
  String get batchesIntro =>
      'One batch per ticket generation (quick, named or import).';

  @override
  String get batchesEmpty => 'No batch for this event.';

  @override
  String get batchesError => 'Batches unavailable: check your connection.';

  @override
  String batchTitle(int number, int count) {
    final intl.NumberFormat numberNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String numberString = numberNumberFormat.format(number);
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Batch $numberString · $countString tickets',
      one: 'Batch $numberString · 1 ticket',
    );
    return '$_temp0';
  }

  @override
  String batchCounts(int issued, int redeemed, int revoked) {
    final intl.NumberFormat issuedNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String issuedString = issuedNumberFormat.format(issued);
    final intl.NumberFormat redeemedNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String redeemedString = redeemedNumberFormat.format(redeemed);
    final intl.NumberFormat revokedNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String revokedString = revokedNumberFormat.format(revoked);

    return '$issuedString valid · $redeemedString used · $revokedString cancelled';
  }

  @override
  String get batchSelect => 'Select';

  @override
  String get batchPrint => 'A4 sheet';

  @override
  String batchLabel(int number) {
    final intl.NumberFormat numberNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String numberString = numberNumberFormat.format(number);

    return 'Batch $numberString';
  }

  @override
  String get batchClear => 'All batches';

  @override
  String get photoOpen => 'View the photo full size';

  @override
  String eventTeamRemoved(String name) {
    return '$name is no longer assigned to the event';
  }

  @override
  String get consoleSupportCloseFailed =>
      'The request could not be closed: try again.';

  @override
  String get orgSettingsTitle => 'Organization settings';

  @override
  String get orgSettingsRowHint => 'Send message, new event defaults';

  @override
  String get orgSettingsMessageTitle => 'Send message';

  @override
  String get orgSettingsMessageHelp =>
      'Text sent with the ticket by WhatsApp, SMS or email, for the whole team. The QR code stays in the attachment, never in the message.';

  @override
  String get orgSettingsTicketLabel => 'Message for a ticket';

  @override
  String get orgSettingsInvitationLabel => 'Message for an invitation';

  @override
  String get orgSettingsMessageHint => 'Empty: Tikéo\'s default message';

  @override
  String get orgSettingsInsertField => 'Insert';

  @override
  String get orgSettingsFieldFirstName => 'First name';

  @override
  String get orgSettingsFieldEvent => 'Event';

  @override
  String get orgSettingsFieldDate => 'Date';

  @override
  String get orgSettingsFieldPlace => 'Venue';

  @override
  String get orgSettingsFieldCategory => 'Category';

  @override
  String get orgSettingsPreview => 'Preview';

  @override
  String get orgSettingsResetMessage => 'Back to the default message';

  @override
  String get orgSettingsSampleDate => 'Saturday 12 December 2026, 8:00 PM';

  @override
  String get orgSettingsDefaultsTitle => 'New event';

  @override
  String get orgSettingsDefaultsHelp =>
      'Values suggested when creating an event; they can still be changed.';

  @override
  String get orgSettingsNone => 'No default value';

  @override
  String get orgSettingsCategories => 'Suggested categories';

  @override
  String get orgSettingsAddCategory => 'Add a category';

  @override
  String get orgSettingsEditCategory => 'Suggested category';

  @override
  String get orgSettingsCategoryName => 'Name';

  @override
  String get orgSettingsCategoryCapacity => 'Quota (optional)';

  @override
  String get orgSettingsCategoryPrice => 'Indicative price in FCFA (optional)';

  @override
  String get orgSettingsCategoryInvitation => 'Invitation category';

  @override
  String get orgSettingsUnlimited => 'Unlimited quota';

  @override
  String orgSettingsQuota(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    return 'Quota $countString';
  }

  @override
  String orgSettingsPrice(int price) {
    final intl.NumberFormat priceNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String priceString = priceNumberFormat.format(price);

    return '$priceString FCFA';
  }

  @override
  String get orgSettingsInvitationTag => 'Invitations';

  @override
  String get orgSettingsNameTaken => 'This name is already in the list.';

  @override
  String get orgSettingsNameInvalid => 'Name of 1 to 60 characters.';

  @override
  String get orgSettingsCapacityInvalid => 'Quota from 1 to 1,000,000.';

  @override
  String get orgSettingsPriceInvalid => 'Price from 0 to 10,000,000 FCFA.';

  @override
  String get orgSettingsMaxItems => '10 at most.';

  @override
  String get orgSettingsCheckpoints => 'Suggested doors';

  @override
  String get orgSettingsCheckpointName => 'Door name';

  @override
  String get orgSettingsAdd => 'Add';

  @override
  String get orgSettingsRemove => 'Remove';

  @override
  String get orgSettingsSaved => 'Settings saved';

  @override
  String get orgSettingsLoadFailed =>
      'Couldn\'t load the organization settings.';

  @override
  String get orgSettingsErrorNetwork => 'No connection. Try again.';

  @override
  String get orgSettingsErrorForbidden =>
      'Only the owner and managers can change these settings.';

  @override
  String get orgSettingsErrorMessage => 'Message of 600 characters at most.';

  @override
  String get orgSettingsErrorTimezone => 'Unknown time zone.';

  @override
  String get orgSettingsErrorCity => 'City of 2 to 80 characters.';

  @override
  String get orgSettingsErrorCategories => 'A suggested category isn\'t valid.';

  @override
  String get orgSettingsErrorCheckpoints => 'A suggested door isn\'t valid.';

  @override
  String get orgSettingsErrorUnknown => 'The settings couldn\'t be saved.';

  @override
  String get eventApplyDefaults => 'Add the suggested categories and doors';

  @override
  String eventDefaultsCategories(String names) {
    return 'Categories: $names';
  }

  @override
  String eventDefaultsDoors(String names) {
    return 'Doors: $names';
  }

  @override
  String get eventDefaultsApplyFailed =>
      'The event was created, but the suggested categories and doors weren\'t added.';

  @override
  String get consoleAnnouncementStarted =>
      'This announcement has already been shown or withdrawn: it can no longer be changed.';

  @override
  String get consoleAnnouncementScheduled => 'Scheduled';

  @override
  String consoleAnnouncementStartsAt(String date) {
    return 'Starts: $date';
  }

  @override
  String get consoleAnnouncementEdit => 'Edit announcement';

  @override
  String get consoleAnnouncementSaved => 'Announcement updated';

  @override
  String get consoleAnnouncementStartPast => 'Choose a start in the future.';

  @override
  String consoleAnnouncementScheduledToast(String date) {
    return 'Announcement scheduled for $date';
  }

  @override
  String get consoleAnnouncementStart => 'Start';

  @override
  String get consoleAnnouncementStartNow => 'Now';

  @override
  String get consoleAnnouncementStartLater => 'Schedule';

  @override
  String get consoleAnnouncementScheduledHint =>
      'The announcement will appear at this time; you can edit it until then.';

  @override
  String get consoleAnnouncementScheduledPushHint =>
      'The announcement will appear and the notification will be sent at this time (within 5 minutes); you can edit it until then.';

  @override
  String get consoleAnnouncementSchedule => 'Schedule';

  @override
  String get supportTemplatesTitle => 'Canned replies';

  @override
  String get supportTemplatesEmpty => 'No canned replies yet.';

  @override
  String get supportTemplatesHelp =>
      'Ready-made texts to insert into a support reply, then adapt before sending.';

  @override
  String get supportTemplatesManage => 'Manage canned replies';

  @override
  String get supportTemplateNew => 'New canned reply';

  @override
  String get supportTemplateEdit => 'Edit canned reply';

  @override
  String get supportTemplateDelete => 'Delete';

  @override
  String get supportTemplateDeleted => 'Canned reply deleted';

  @override
  String get supportTemplateSaved => 'Canned reply saved';

  @override
  String get supportTemplateTitleLabel => 'Title (to find it)';

  @override
  String get supportTemplateBodyLabel => 'Reply text';

  @override
  String get supportTemplateTitleInvalid => 'Title of 2 to 60 characters.';

  @override
  String get supportTemplateBodyInvalid => 'Write the reply text.';

  @override
  String get consoleTrendsTitle => 'Last 30 days';

  @override
  String get consoleTrendsError => 'Charts unavailable.';

  @override
  String get consoleTrendAccounts => 'Accounts';

  @override
  String get consoleTrendOrganizations => 'Organizations';

  @override
  String get consoleTrendEvents => 'Events published';

  @override
  String get consoleTrendTickets => 'Tickets issued';

  @override
  String get consoleTrendEntries => 'Entries';

  @override
  String consoleTrendTotal(int total, int days) {
    final intl.NumberFormat totalNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String totalString = totalNumberFormat.format(total);
    final intl.NumberFormat daysNumberFormat = intl.NumberFormat.decimalPattern(
      localeName,
    );
    final String daysString = daysNumberFormat.format(days);

    return '$totalString over $daysString days';
  }

  @override
  String consoleTrendToday(String count) {
    return 'Today: $count';
  }

  @override
  String consoleTrendSemantics(String metric, int total, int days) {
    final intl.NumberFormat totalNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String totalString = totalNumberFormat.format(total);
    final intl.NumberFormat daysNumberFormat = intl.NumberFormat.decimalPattern(
      localeName,
    );
    final String daysString = daysNumberFormat.format(days);

    return '$metric: $totalString over $daysString days';
  }

  @override
  String get auditAdminAnnouncementUpdated => 'Scheduled announcement edited';

  @override
  String get auditAdminSupportTemplateSaved => 'Canned reply saved';

  @override
  String get auditAdminSupportTemplateDeleted => 'Canned reply deleted';

  @override
  String get auditOrganizationSettingsUpdated =>
      'Organization settings changed';

  @override
  String get auditEventDefaultsApplied =>
      'Suggested categories and doors added';

  @override
  String get consoleMfaRequired =>
      'Enter your two-step verification code to open the console.';

  @override
  String get mfaTitle => 'Two-step verification';

  @override
  String get mfaRowOn => 'On for the console';

  @override
  String get mfaRowOff => 'Recommended for the console';

  @override
  String get mfaErrorCode => 'Wrong code: enter the 6 digits shown now.';

  @override
  String get mfaErrorRateLimited => 'Too many attempts: try again in an hour.';

  @override
  String get mfaErrorNotEnrolled => 'Two-step verification isn\'t on.';

  @override
  String get mfaErrorNetwork => 'No connection. Try again.';

  @override
  String get mfaErrorUnknown => 'Something went wrong. Try again.';

  @override
  String get mfaCodeLabel => '6-digit code';

  @override
  String get mfaVerify => 'Verify';

  @override
  String get mfaConsoleTitle => 'Two-step verification code';

  @override
  String get mfaConsoleBody =>
      'Open your authenticator app and enter the Tikéo code. It\'s asked once per session.';

  @override
  String get mfaUseRecovery => 'Use a recovery code';

  @override
  String get mfaRecovered =>
      'Two-step verification removed. Turn it back on from Profile › Security.';

  @override
  String get mfaRecoveryBody =>
      'Lost your phone? A recovery code removes two-step verification from your account; you can turn it on again afterwards.';

  @override
  String get mfaRecoveryLabel => 'Recovery code';

  @override
  String get mfaRecoveryInvalid => 'Unknown or already used recovery code.';

  @override
  String get mfaEnabledToast => 'Two-step verification on';

  @override
  String get mfaDisable => 'Turn off';

  @override
  String get mfaDisableBody =>
      'The console will no longer ask for a code. Your recovery codes will stop working.';

  @override
  String get mfaDisabledToast => 'Two-step verification off';

  @override
  String get mfaOffTitle => 'Protect the console';

  @override
  String get mfaOffBody =>
      'Optional and recommended: on top of your password, the console will ask for a 6-digit code from an authenticator app (Google Authenticator, Microsoft Authenticator…), once per session.';

  @override
  String get mfaEnable => 'Turn on';

  @override
  String get mfaOnTitle => 'On';

  @override
  String mfaCodesLeft(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString recovery codes left',
      one: '1 recovery code left',
      zero: 'No recovery codes left',
    );
    return '$_temp0';
  }

  @override
  String get mfaConfirmFirst =>
      'Enter a code to manage your recovery codes or turn it off.';

  @override
  String get mfaNewCodes => 'New recovery codes';

  @override
  String get mfaEnrollTitle => 'Turn on two-step verification';

  @override
  String get mfaEnrollStep1 =>
      '1. In your authenticator app, add an account by scanning this QR code.';

  @override
  String get mfaEnrollManual => 'Or enter this key manually:';

  @override
  String get mfaEnrollStep2 => '2. Enter the 6-digit code shown by the app.';

  @override
  String get mfaCopy => 'Copy';

  @override
  String get mfaCopied => 'Copied';

  @override
  String get mfaCodesTitle => 'Your recovery codes';

  @override
  String get mfaCodesBody =>
      'Keep them somewhere safe: they won\'t be shown again. Each works once, if you lose your phone.';

  @override
  String get mfaCodesDone => 'I\'ve saved my codes';

  @override
  String get auditAdminMfaCodesGenerated => 'Recovery codes generated';

  @override
  String get auditAdminMfaRecovered =>
      'Two-step verification removed with a recovery code';

  @override
  String get adminAccountsErrorNetwork => 'No connection. Try again.';

  @override
  String get adminAccountsErrorRole =>
      'Your admin role doesn\'t allow this action.';

  @override
  String get adminAccountsErrorMfaNeeded =>
      'Turn on two-step verification (Profile › Security) for this action.';

  @override
  String get adminAccountsErrorProtected =>
      'Only a super admin can act on an admin\'s account.';

  @override
  String get adminAccountsErrorSelf => 'Use your Profile for your own account.';

  @override
  String get adminAccountsErrorReason =>
      'Give the reason (at least 3 characters).';

  @override
  String get adminAccountsErrorName => 'Name of 2 to 60 characters.';

  @override
  String get adminAccountsErrorPhone => 'Invalid phone number.';

  @override
  String get adminAccountsErrorEmail => 'Invalid email address.';

  @override
  String get adminAccountsErrorEmailTaken =>
      'An account already uses this email address.';

  @override
  String get adminAccountsErrorConfirmation =>
      'Type the account\'s email address exactly.';

  @override
  String get adminAccountsErrorLastSuper =>
      'At least one super admin must remain.';

  @override
  String get adminAccountsErrorNoDeletion =>
      'No deletion request for this account.';

  @override
  String get adminAccountsErrorIsAdmin => 'Remove the admin role first.';

  @override
  String get adminAccountsErrorNotFound => 'Account not found or deleted.';

  @override
  String get adminAccountsErrorUnknown => 'The action failed. Try again.';

  @override
  String get adminRoleSuper => 'Super admin';

  @override
  String get adminRoleSupport => 'Support';

  @override
  String get adminRoleModeration => 'Moderation';

  @override
  String get adminRoleFinance => 'Finance';

  @override
  String get adminRoleSuperHint =>
      'Everything, including admins and console settings.';

  @override
  String get adminRoleSupportHint =>
      'Accounts, organizations, tickets and support requests.';

  @override
  String get adminRoleModerationHint =>
      'Events, catalog, featured, announcements, organization suspension.';

  @override
  String get adminRoleFinanceHint =>
      'Packs, payments, invoices and subscriptions.';

  @override
  String get adminAccountsFieldRequired => 'Required field.';

  @override
  String get adminAccountsReason => 'Reason (kept in the console history)';

  @override
  String get adminAccountsNotify => 'Notify the person';

  @override
  String get adminAccountsNotifyHint => 'Notification with the reason.';

  @override
  String get adminAccountsTempPasswordTitle => 'Temporary password';

  @override
  String get adminAccountsTempPasswordHint =>
      'Shown only once. Pass it on to the person: they will choose their password when signing in.';

  @override
  String get adminAccountsTempPasswordDone => 'Noted';

  @override
  String get adminAccountsTitle => 'Account';

  @override
  String get adminAccountsEdit => 'Edit';

  @override
  String get adminAccountsName => 'Name';

  @override
  String get adminAccountsPhone => 'Phone';

  @override
  String get adminAccountsUpdated => 'Account updated';

  @override
  String get adminAccountsEmailChange => 'Change email';

  @override
  String get adminAccountsEmailChangeHint =>
      'The person will sign in with the new address.';

  @override
  String get adminAccountsEmail => 'Email address';

  @override
  String get adminAccountsEmailChanged => 'Email address changed';

  @override
  String get adminAccountsPassword => 'Temporary password';

  @override
  String get adminAccountsPasswordHint =>
      'A new password is created and shown once; the person is signed out and must change it when signing in.';

  @override
  String get adminAccountsPasswordConfirm => 'Create the password';

  @override
  String get adminAccountsSignOut => 'Sign out everywhere';

  @override
  String get adminAccountsSignOutHint =>
      'All the account\'s devices are signed out.';

  @override
  String adminAccountsSignedOut(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString sessions closed',
      one: '1 session closed',
      zero: 'No open session',
    );
    return '$_temp0';
  }

  @override
  String get adminAccountsCancelDeletion => 'Cancel deletion';

  @override
  String get adminAccountsDeletionCancelled => 'Deletion request cancelled';

  @override
  String get adminAccountsDeleteNow => 'Delete now';

  @override
  String adminAccountsDeleteNowHint(String email) {
    return 'Account anonymized right away, owned organizations suspended; tickets and history kept. Irreversible. To confirm, type $email.';
  }

  @override
  String get adminAccountsDeleteConfirmLabel => 'Account\'s email address';

  @override
  String get adminRoleRemoved => 'Admin role removed';

  @override
  String adminRoleGiven(String role) {
    return 'Role given: $role';
  }

  @override
  String get adminAccountsRemoveMfa => 'Remove two-step verification';

  @override
  String get adminAccountsRemoveMfaHint =>
      'For an admin who lost their phone and recovery codes. They can turn it on again.';

  @override
  String get adminAccountsMfaRemoved => 'Two-step verification removed';

  @override
  String get adminRoleTitle => 'Admin role';

  @override
  String get adminAccountsDeletionRequested => 'Deletion requested';

  @override
  String get adminAccountsMustChange => 'Password to change';

  @override
  String adminAccountsDisabledReason(String reason) {
    return 'Disabled: $reason';
  }

  @override
  String get adminAccountsStructures => 'Organizations';

  @override
  String get adminAccountsNoStructure => 'No organization.';

  @override
  String get adminAccountsMemberInactive => 'no longer a member';

  @override
  String get adminAccountsActivity => 'Activity';

  @override
  String adminAccountsWalletTickets(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString tickets in “My tickets”',
      one: '1 ticket in “My tickets”',
      zero: 'No ticket in “My tickets”',
    );
    return '$_temp0';
  }

  @override
  String adminAccountsSupport(int total, int open) {
    final intl.NumberFormat totalNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String totalString = totalNumberFormat.format(total);
    final intl.NumberFormat openNumberFormat = intl.NumberFormat.decimalPattern(
      localeName,
    );
    final String openString = openNumberFormat.format(open);

    return 'Support requests: $totalString (open: $openString)';
  }

  @override
  String get adminAccountsNoDevice => 'No signed-in device.';

  @override
  String adminAccountsDeviceSeen(String date) {
    return 'Seen $date';
  }

  @override
  String get adminAccountsHistory => 'Console actions';

  @override
  String get adminAccountsNoHistory => 'No console action on this account.';

  @override
  String adminAccountsReasonValue(String reason) {
    return 'Reason: $reason';
  }

  @override
  String get adminRoleMfaHint =>
      'Two-step verification required to change a role.';

  @override
  String get adminRoleNone => 'None (not an admin)';

  @override
  String get adminAccountsCreate => 'Create an account';

  @override
  String get adminAccountsCreateHint =>
      'A temporary password is shown only once; the person will change it at first sign-in. The organization is created afterwards from the account page.';

  @override
  String get adminAccountsPhoneOptional => 'Phone (optional)';

  @override
  String get adminAccountsOpen => 'Open account';

  @override
  String get consoleSettingsSaved => 'Setting saved';

  @override
  String get consoleSettingsTitle => 'Settings and admins';

  @override
  String consoleMyRole(String role) {
    return 'Your role: $role';
  }

  @override
  String get consoleSettingsReadOnly =>
      'Only a super admin changes these settings.';

  @override
  String get consoleSettingNotify => 'Notify the person by default';

  @override
  String get consoleSettingNotifyHint =>
      '“Notify the person” checked in advance in account actions (can be changed each time).';

  @override
  String get consoleSettingIssue => 'Issue tickets on behalf of a promoter';

  @override
  String get consoleSettingIssueHint =>
      'Off by default. Used by console event management.';

  @override
  String get consoleAdminsTitle => 'Admins';

  @override
  String get consoleAdminsHint =>
      'The role is changed from the account page (super admin).';

  @override
  String get consoleNavSettingsHint => 'Roles, admins, notifying people';

  @override
  String consoleHeroRole(String role) {
    return 'Your role: $role';
  }

  @override
  String get forcedPasswordTitle => 'Choose your password';

  @override
  String get forcedPasswordSubtitle =>
      'Your current password is temporary. Choose your own to continue.';

  @override
  String get auditAdminConsoleSettingsUpdated => 'Console settings changed';

  @override
  String get auditAdminAccountUpdated => 'Account edited from the console';

  @override
  String get auditAdminAccountSignedOut => 'Account signed out everywhere';

  @override
  String get auditAdminAccountDeletionCancelled => 'Deletion request cancelled';

  @override
  String get auditAdminAccountDeletedNow => 'Account deleted immediately';

  @override
  String get auditAdminAdminRoleChanged => 'Admin role changed';

  @override
  String get auditAdminAccountMfaRemoved =>
      'Two-step verification removed from the console';

  @override
  String get auditAdminAccountCreated => 'Account created from the console';

  @override
  String get auditAdminAccountPasswordReset => 'Temporary password given';

  @override
  String get auditAdminAccountEmailChanged => 'Email changed from the console';

  @override
  String get adminOrgsErrorNotFound => 'Item not found: refresh the page.';

  @override
  String get adminOrgsErrorClosed => 'This organization is closed.';

  @override
  String get adminOrgsErrorTrashed =>
      'This organization is in the trash: restore it first.';

  @override
  String get adminOrgsErrorNotTrashed =>
      'This organization is not in the trash.';

  @override
  String get adminOrgsErrorName => 'Name of 2 to 120 characters.';

  @override
  String get adminOrgsErrorCity => 'City of 2 to 80 characters.';

  @override
  String get adminOrgsErrorOwner =>
      'The owner can\'t be changed: transfer the organization first.';

  @override
  String get adminOrgsErrorOwnerInactive => 'The owner is disabled or deleted.';

  @override
  String get adminOrgsErrorAccountInactive =>
      'This account is disabled or deleted.';

  @override
  String get adminOrgsErrorStructureLimit =>
      'The owner\'s pack doesn\'t allow another organization.';

  @override
  String get adminOrgsTitle => 'Organization';

  @override
  String get adminOrgsOpen => 'Open page';

  @override
  String get adminOrgsCreate => 'Create an organization';

  @override
  String get adminOrgsCreateHint =>
      'The organization uses its owner\'s pack; the owner gets full rights.';

  @override
  String get adminOrgsOwner => 'Owner';

  @override
  String get adminOrgsOwnerRequired => 'Choose the owner account.';

  @override
  String get adminOrgsFindAccount => 'Find an account (name or email)';

  @override
  String get adminOrgsNoAccount => 'No active account found.';

  @override
  String get adminOrgsChangeAccount => 'Choose another account';

  @override
  String get adminOrgsPickAccount => 'Choose an account.';

  @override
  String get adminOrgsName => 'Organization name';

  @override
  String get adminOrgsCity => 'City';

  @override
  String get adminOrgsCityOptional => 'City (optional)';

  @override
  String get adminOrgsPhone => 'Phone';

  @override
  String get adminOrgsContactEmail => 'Contact email';

  @override
  String get adminOrgsPublicPhone => 'Public WhatsApp number';

  @override
  String adminOrgsPhoneValue(String phone) {
    return 'Phone: $phone';
  }

  @override
  String adminOrgsPublicPhoneValue(String phone) {
    return 'Public WhatsApp: $phone';
  }

  @override
  String get adminOrgsEdit => 'Edit';

  @override
  String get adminOrgsUpdated => 'Organization updated';

  @override
  String get adminOrgsRemoveLogo => 'Remove logo';

  @override
  String get adminOrgsRemoveLogoHint =>
      'For an inappropriate logo. The organization can set another one.';

  @override
  String get adminOrgsLogoRemoved => 'Logo removed';

  @override
  String get adminOrgsAddMember => 'Add a member';

  @override
  String get adminOrgsMemberAdded => 'Member added';

  @override
  String get adminOrgsMembers => 'Members';

  @override
  String get adminOrgsNoMember => 'No member.';

  @override
  String get adminOrgsMakeManager => 'Make manager';

  @override
  String get adminOrgsMakeController => 'Make controller';

  @override
  String get adminOrgsRoleChanged => 'Role changed';

  @override
  String get adminOrgsTransfer => 'Transfer ownership';

  @override
  String adminOrgsTransferHint(String name) {
    return '$name becomes the owner; the current owner stays a manager.';
  }

  @override
  String get adminOrgsTransferred => 'Ownership transferred';

  @override
  String get adminOrgsRemoveMember => 'Remove from organization';

  @override
  String get adminOrgsMemberRemoved => 'Member removed';

  @override
  String get adminOrgsInvitations => 'Pending invitations';

  @override
  String adminOrgsInvitationUntil(String date) {
    return 'valid until $date';
  }

  @override
  String get adminOrgsRevokeInvitation => 'Cancel invitation';

  @override
  String get adminOrgsInvitationRevoked => 'Invitation cancelled';

  @override
  String get adminOrgsEvents => 'Latest events';

  @override
  String get adminOrgsNoEvent => 'No event.';

  @override
  String adminOrgsEventTickets(int tickets, int admitted) {
    final intl.NumberFormat ticketsNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String ticketsString = ticketsNumberFormat.format(tickets);
    final intl.NumberFormat admittedNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String admittedString = admittedNumberFormat.format(admitted);

    return '$ticketsString tickets, $admittedString admitted';
  }

  @override
  String adminOrgsEventsCount(int total, int upcoming) {
    final intl.NumberFormat totalNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String totalString = totalNumberFormat.format(total);
    final intl.NumberFormat upcomingNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String upcomingString = upcomingNumberFormat.format(upcoming);

    return 'Events: $totalString (upcoming: $upcomingString)';
  }

  @override
  String adminOrgsTicketsCount(int issued, int admitted) {
    final intl.NumberFormat issuedNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String issuedString = issuedNumberFormat.format(issued);
    final intl.NumberFormat admittedNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String admittedString = admittedNumberFormat.format(admitted);

    return 'Tickets issued: $issuedString (admitted: $admittedString)';
  }

  @override
  String adminOrgsInvoicesCount(int total, int due) {
    final intl.NumberFormat totalNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String totalString = totalNumberFormat.format(total);
    final intl.NumberFormat dueNumberFormat = intl.NumberFormat.decimalPattern(
      localeName,
    );
    final String dueString = dueNumberFormat.format(due);

    return 'Invoices: $totalString (due: $dueString)';
  }

  @override
  String adminOrgsOwnerValue(String name) {
    return 'Owner: $name';
  }

  @override
  String get adminOrgsNoHistory => 'No console action on this organization.';

  @override
  String get adminOrgsClosedTag => 'Closed';

  @override
  String get adminOrgsTrashedTag => 'In the trash';

  @override
  String get adminOrgsPurgedTag => 'Erased';

  @override
  String adminOrgsPurgeOn(String date) {
    return 'Automatic erasure on $date';
  }

  @override
  String get adminOrgsDelete => 'Delete';

  @override
  String get adminOrgsDeleteTrashTitle => 'Move to trash';

  @override
  String get adminOrgsDeleteTrashHint =>
      'Organization without events: it goes to the trash, restorable for 30 days, then erased.';

  @override
  String get adminOrgsDeleteCloseTitle => 'Close permanently';

  @override
  String get adminOrgsDeleteCloseHint =>
      'This organization was used: it is closed forever (members lose access, past events archived, invoices kept). Irreversible.';

  @override
  String adminOrgsPreviewEvents(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString upcoming events cancelled.',
      one: '1 upcoming event cancelled.',
      zero: 'No upcoming event to cancel.',
    );
    return '$_temp0';
  }

  @override
  String adminOrgsPreviewTickets(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString unused tickets cancelled.',
      one: '1 unused ticket cancelled.',
      zero: 'No ticket to cancel.',
    );
    return '$_temp0';
  }

  @override
  String adminOrgsPreviewHolders(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString holders notified in the app.',
      one: '1 holder notified in the app.',
      zero: 'No holder to notify in the app.',
    );
    return '$_temp0';
  }

  @override
  String get adminOrgsConfirmName => 'Organization name';

  @override
  String adminOrgsConfirmNameHint(String name) {
    return 'To confirm, type: $name';
  }

  @override
  String get adminOrgsTrashed => 'Organization moved to trash';

  @override
  String adminOrgsClosed(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Organization closed, $countString tickets cancelled',
      one: 'Organization closed, 1 ticket cancelled',
      zero: 'Organization closed',
    );
    return '$_temp0';
  }

  @override
  String get adminOrgsRestore => 'Restore';

  @override
  String get adminOrgsRestored => 'Organization restored';

  @override
  String get adminOrgsPurge => 'Erase now';

  @override
  String get adminOrgsPurgeHint =>
      'Name, contact details, members and invitations erased right away. Irreversible.';

  @override
  String get adminOrgsPurged => 'Organization erased';

  @override
  String get consoleTrashTitle => 'Trash';

  @override
  String get consoleTrashHint =>
      'Deleted organizations, restorable for 30 days, then erased automatically.';

  @override
  String get consoleTrashEmpty => 'The trash is empty.';

  @override
  String consoleTrashDeletedOn(String date) {
    return 'Deleted on $date';
  }

  @override
  String consoleTrashDaysLeft(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Erased in $countString days',
      one: 'Erased in 1 day',
      zero: 'Erasure imminent',
    );
    return '$_temp0';
  }

  @override
  String get consoleNavTrashHint => 'Restore a deleted organization';

  @override
  String get auditAdminOrganizationCreated =>
      'Organization created from the console';

  @override
  String get auditAdminOrganizationUpdated =>
      'Organization edited from the console';

  @override
  String get auditAdminOrganizationLogoRemoved =>
      'Logo removed from the console';

  @override
  String get auditAdminOrganizationTrashed => 'Organization moved to trash';

  @override
  String get auditAdminOrganizationClosed => 'Organization closed permanently';

  @override
  String get auditAdminOrganizationRestored => 'Organization restored';

  @override
  String get auditAdminOrganizationPurged => 'Organization erased';

  @override
  String get auditAdminMemberRoleChanged =>
      'Member role changed from the console';

  @override
  String get auditAdminMemberRemoved => 'Member removed from the console';

  @override
  String get auditAdminInvitationRevoked =>
      'Invitation cancelled from the console';

  @override
  String get auditAdminEventCancelled =>
      'Event cancelled when the organization closed';

  @override
  String get adminOrgsErrorConfirmName =>
      'Type the organization\'s name exactly.';

  @override
  String get consoleNavEvents => 'Events';

  @override
  String get consoleNavEventsHint => 'All events: edit, status, move';

  @override
  String get consoleNavTickets => 'Tickets';

  @override
  String get consoleNavTicketsHint => 'Find, cancel, change the holder';

  @override
  String get adminEventsTitle => 'Event';

  @override
  String get adminEventsSearch => 'Title, city or organization';

  @override
  String get adminEventsAll => 'All';

  @override
  String get adminEventsEdit => 'Edit';

  @override
  String get adminEventsUpdated => 'Event updated';

  @override
  String get adminEventsFieldTitle => 'Title';

  @override
  String get adminEventsFieldVenue => 'Venue';

  @override
  String get adminEventsFieldAddress => 'Address';

  @override
  String get adminEventsFieldTagline => 'Tagline';

  @override
  String get adminEventsFieldDescription => 'Description';

  @override
  String get adminEventsFieldCapacity => 'Capacity';

  @override
  String adminEventsCapacityValue(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    return 'Capacity: $countString';
  }

  @override
  String get adminEventsDates => 'Change dates';

  @override
  String adminEventsDatesHint(String zone) {
    return 'Event\'s local time ($zone).';
  }

  @override
  String get adminEventsStart => 'Start';

  @override
  String get adminEventsEnd => 'End';

  @override
  String get adminEventsNext => 'Continue';

  @override
  String get adminEventsMakePublic => 'Make public';

  @override
  String get adminEventsMakePrivate => 'Make private';

  @override
  String get adminEventsPublic => 'Public';

  @override
  String get adminEventsPrivate => 'Private';

  @override
  String get adminEventsBlocked => 'Removed from catalog';

  @override
  String adminEventsStatusChanged(String status) {
    return 'New status: $status';
  }

  @override
  String adminEventsCancelled(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Event cancelled, $countString tickets cancelled',
      one: 'Event cancelled, 1 ticket cancelled',
      zero: 'Event cancelled',
    );
    return '$_temp0';
  }

  @override
  String get adminEventsMove => 'Move to another organization';

  @override
  String get adminEventsMoveTo => 'Destination organization';

  @override
  String adminEventsMoveHint(String name) {
    return 'The event moves to “$name” with its categories, doors and tickets; the old team\'s assignments are removed.';
  }

  @override
  String get adminEventsMoved => 'Event moved';

  @override
  String get adminEventsTrash => 'Move to trash';

  @override
  String get adminEventsTrashHint =>
      'Draft without tickets: hidden from the organization, restorable for 30 days, then erased.';

  @override
  String get adminEventsTrashed => 'Draft moved to trash';

  @override
  String get adminEventsRestored => 'Event restored';

  @override
  String get adminEventsIssue => 'Issue tickets';

  @override
  String get adminEventsIssueHint =>
      'Anonymous tickets, in one batch visible to the promoter, who sends them like the others.';

  @override
  String get adminEventsQuantity => 'Number (1 to 1,000)';

  @override
  String adminEventsIssued(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString tickets issued',
      one: '1 ticket issued',
    );
    return '$_temp0';
  }

  @override
  String get adminEventsTickets => 'Tickets';

  @override
  String adminEventsTicketsCount(
    int total,
    int valid,
    int admitted,
    int revoked,
  ) {
    final intl.NumberFormat totalNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String totalString = totalNumberFormat.format(total);
    final intl.NumberFormat validNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String validString = validNumberFormat.format(valid);
    final intl.NumberFormat admittedNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String admittedString = admittedNumberFormat.format(admitted);
    final intl.NumberFormat revokedNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String revokedString = revokedNumberFormat.format(revoked);

    return 'Issued: $totalString · valid: $validString · admitted: $admittedString · cancelled: $revokedString';
  }

  @override
  String adminEventsDoors(String doors) {
    return 'Doors: $doors';
  }

  @override
  String get adminEventsNoHistory => 'No console action.';

  @override
  String get adminEventsErrorTrashed =>
      'This event is in the trash: restore it first.';

  @override
  String get adminEventsErrorNotTrashed => 'This event is not in the trash.';

  @override
  String get adminEventsErrorLocked =>
      'Event closed, cancelled or archived: no longer editable.';

  @override
  String get adminEventsErrorTransition =>
      'This status change isn\'t possible.';

  @override
  String get adminEventsErrorEnded => 'Event over: it can\'t be published.';

  @override
  String get adminEventsErrorIncomplete =>
      'A photo and a city are needed to publish.';

  @override
  String get adminEventsErrorHasTickets =>
      'Tickets exist: can\'t go back to draft.';

  @override
  String get adminEventsErrorNotTrashable =>
      'Only a draft without tickets goes to the trash: cancel the event instead.';

  @override
  String get adminEventsErrorSameOrg =>
      'The event is already in this organization.';

  @override
  String get adminEventsErrorInvoice =>
      'Event already invoiced: it can\'t be moved.';

  @override
  String get adminEventsErrorOrgInactive =>
      'The destination organization is suspended.';

  @override
  String get adminEventsErrorFields =>
      'Check the fields (title 2 to 160 characters, dates, capacity).';

  @override
  String get adminEventsErrorTagline => 'Tagline of 60 characters at most.';

  @override
  String get adminEventsErrorCapacity =>
      'Capacity is below the tickets already issued.';

  @override
  String get adminEventsErrorEndBeforeStart =>
      'The end must come after the start.';

  @override
  String get adminEventsErrorBilling =>
      'The organization\'s pack doesn\'t allow it.';

  @override
  String get adminTicketsTitle => 'Ticket';

  @override
  String get adminTicketsSearch => 'Reference, name or phone';

  @override
  String get adminTicketsSearchHint =>
      'Across the whole platform. The QR code is never shown.';

  @override
  String get adminTicketsErrorSearch => '3 to 60 characters.';

  @override
  String get adminTicketsErrorLocked =>
      'Only a valid, unused ticket can be edited or cancelled.';

  @override
  String get adminTicketsErrorHolder =>
      'Invalid holder (name, phone or email).';

  @override
  String get adminTicketsErrorIssueOff =>
      'Turn on “Issue tickets on behalf of a promoter” in the settings.';

  @override
  String get adminTicketsErrorQuantity => '1 to 1,000 tickets.';

  @override
  String adminTicketsNumber(int number) {
    final intl.NumberFormat numberNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String numberString = numberNumberFormat.format(number);

    return 'No. $numberString';
  }

  @override
  String adminTicketsIssuedAt(String date) {
    return 'Issued $date';
  }

  @override
  String adminTicketsRevokedAt(String date) {
    return 'Cancelled $date';
  }

  @override
  String adminTicketsEntry(String date, String door, int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    return 'Admitted $date (door: $door) · entries: $countString';
  }

  @override
  String get adminTicketsHolder => 'Holder';

  @override
  String get adminTicketsNoHolder => 'No holder';

  @override
  String adminTicketsWallet(String name) {
    return 'In $name\'s “My tickets”';
  }

  @override
  String get adminTicketsHolderChanged => 'Holder changed';

  @override
  String get adminTicketsRevoke => 'Cancel ticket';

  @override
  String get adminTicketsRevokeHint =>
      'The ticket will no longer be accepted at the door. Irreversible.';

  @override
  String get adminTicketsRevoked => 'Ticket cancelled';

  @override
  String get adminTicketsDeliveries => 'Sends';

  @override
  String get adminTicketsNoDelivery => 'No send recorded.';

  @override
  String get auditAdminEventUpdated => 'Event edited from the console';

  @override
  String get auditAdminEventStatusChanged =>
      'Event status changed from the console';

  @override
  String get auditAdminEventMoved => 'Event moved to another organization';

  @override
  String get auditAdminEventTrashed => 'Draft moved to trash';

  @override
  String get auditAdminEventRestored => 'Event restored';

  @override
  String get auditAdminEventPurged => 'Draft erased';

  @override
  String get auditAdminTicketRevoked => 'Ticket cancelled from the console';

  @override
  String get auditAdminTicketHolderUpdated => 'Holder changed from the console';

  @override
  String get auditAdminTicketsIssued => 'Tickets issued from the console';

  @override
  String get consoleSearchHint => 'Account, organization, event, ticket…';

  @override
  String get consoleSearchTitle => 'Search';

  @override
  String get consoleSearchTooShort => '2 to 60 characters.';

  @override
  String get consoleSearchIdle =>
      'Search by name, email, title, city or reference (tickets: at least 3 characters).';

  @override
  String get consoleSearchEmpty => 'No results.';

  @override
  String get adminMessageSend => 'Send a message';

  @override
  String adminMessageSent(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Message sent to $countString people',
      one: 'Message sent to 1 person',
    );
    return '$_temp0';
  }

  @override
  String get adminMessageErrorInvalid =>
      'Title of at least 3 characters; message required.';

  @override
  String get adminMessageErrorNoRecipients =>
      'No recipients: nobody is linked (ticket in “My tickets” or active member).';

  @override
  String adminMessageHintAccount(String name) {
    return '$name gets it in “Support”, with a notification, and can reply.';
  }

  @override
  String adminMessageHintOrganization(String name) {
    return 'Active members of $name get a notification and see it as a banner in the app.';
  }

  @override
  String adminMessageHintEvent(String name) {
    return 'Holders of “$name” who added their ticket to “My tickets” get a notification and see it as a banner.';
  }

  @override
  String get adminMessageTitle => 'Title';

  @override
  String get adminMessageBody => 'Message';

  @override
  String get adminMessageDuration => 'Banner shown for';

  @override
  String adminMessageDays(int days) {
    final intl.NumberFormat daysNumberFormat = intl.NumberFormat.decimalPattern(
      localeName,
    );
    final String daysString = daysNumberFormat.format(days);

    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$daysString days',
      one: '1 day',
    );
    return '$_temp0';
  }

  @override
  String get adminMessageSubmit => 'Send';

  @override
  String consoleAuditScope(String name) {
    return 'Filtered: $name';
  }

  @override
  String get consoleAuditScopeClear => 'Whole log';

  @override
  String get consoleAuditAdmin => 'Administrator';

  @override
  String get consoleAuditAdminAny => 'All administrators';

  @override
  String get auditAdminMessageSent => 'Message sent (console)';

  @override
  String get auditFieldRecipients => 'People';

  @override
  String get auditValueAudienceAccount => 'one account';

  @override
  String get auditValueAudienceMembers => 'organization members';

  @override
  String get auditValueAudienceHolders => 'event ticket holders';

  @override
  String consoleAnnouncementForOrganization(String name) {
    return 'Only for members of $name';
  }

  @override
  String consoleAnnouncementForEvent(String name) {
    return 'Only for holders of “$name”';
  }

  @override
  String get maintenanceTitle => 'Maintenance in progress';

  @override
  String get maintenanceWritesBlocked =>
      'Changes are paused for now; tickets stay valid and entry checks continue.';

  @override
  String get authErrorSignupsClosed =>
      'Sign-ups are closed: a valid invitation code is required.';

  @override
  String get signUpClosedTitle => 'Sign-up by invitation';

  @override
  String get signUpClosedBody =>
      'For now, an account can only be created with an organization\'s invitation code.';

  @override
  String get signUpCodeRequired => 'Invitation code required.';

  @override
  String get consolePlatformTitle => 'Platform';

  @override
  String get consoleMaintenance => 'Maintenance';

  @override
  String get consoleMaintenanceHint =>
      '“Maintenance in progress” banner for everyone, with your message.';

  @override
  String get consoleMaintenanceMessage => 'Message (optional)';

  @override
  String get consoleMaintenanceWrites => 'Block changes';

  @override
  String get consoleMaintenanceWritesHint =>
      'Except for administrators. Entry checks, “My tickets” and support keep working.';

  @override
  String get consoleSignupsOpen => 'Sign-ups open';

  @override
  String get consoleSignupsOpenHint =>
      'Closed: accounts can only be created with an invitation code, or from the console.';

  @override
  String get consolePlatformSave => 'Save';

  @override
  String get consoleNavExports => 'Exports';

  @override
  String get consoleNavExportsHint =>
      'Accounts, organizations, events, invoices, log for Excel';

  @override
  String get consoleExportsHint =>
      'CSV file for Excel (up to 50,000 rows, most recent first). Each export is recorded in the log.';

  @override
  String get consoleExportInvoices => 'Invoices';

  @override
  String get consoleExportForbidden => 'Your role does not allow this export.';

  @override
  String consoleExportDone(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString rows exported',
      one: '1 row exported',
    );
    return '$_temp0';
  }

  @override
  String consoleExportTruncated(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    return '$countString rows exported (most recent only)';
  }

  @override
  String get exportColId => 'ID';

  @override
  String get exportColName => 'Name';

  @override
  String get exportColEmail => 'Email';

  @override
  String get exportColPhone => 'Phone';

  @override
  String get exportColStatus => 'Status';

  @override
  String get exportColAdminRole => 'Admin role';

  @override
  String get exportColCreatedAt => 'Created';

  @override
  String get exportColLastSignIn => 'Last sign-in';

  @override
  String get exportColDeletionRequested => 'Deletion requested';

  @override
  String get exportColDeleted => 'Deleted';

  @override
  String get exportColCity => 'City';

  @override
  String get exportColClosedAt => 'Closed';

  @override
  String get exportColTrashedAt => 'Trashed';

  @override
  String get exportColOwner => 'Owner';

  @override
  String get exportColOwnerEmail => 'Owner email';

  @override
  String get exportColMembers => 'Members';

  @override
  String get exportColTitle => 'Title';

  @override
  String get exportColOrganization => 'Organization';

  @override
  String get exportColStartsAt => 'Start';

  @override
  String get exportColEndsAt => 'End';

  @override
  String get exportColPublic => 'Public';

  @override
  String get exportColAdmitted => 'Admitted';

  @override
  String get exportColIssuedAt => 'Issued';

  @override
  String get exportColDueAt => 'Due';

  @override
  String get exportColAmount => 'Amount (FCFA)';

  @override
  String get exportColEntries => 'Entries';

  @override
  String get exportColBillableEntries => 'Billable entries';

  @override
  String get exportColAccount => 'Account';

  @override
  String get exportColAccountEmail => 'Account email';

  @override
  String get exportColEvent => 'Event';

  @override
  String get exportColPaidAt => 'Paid';

  @override
  String get exportColAction => 'Action';

  @override
  String get exportColActor => 'Author';

  @override
  String get exportColResourceType => 'Type';

  @override
  String get exportColResourceId => 'Item';

  @override
  String get exportColDetails => 'Details';

  @override
  String get auditAdminPlatformStatusUpdated =>
      'Platform: maintenance or sign-ups changed';

  @override
  String get auditAdminExport => 'Export (console)';

  @override
  String get auditFieldMaintenance => 'Maintenance';

  @override
  String get auditFieldBlockWrites => 'Changes blocked';

  @override
  String get auditFieldSignupsOpen => 'Sign-ups open';

  @override
  String get auditFieldExport => 'Export';

  @override
  String exploreOffline(String ago) {
    return 'Offline, updated $ago';
  }

  @override
  String get exploreOfflineBody =>
      'The list will refresh as soon as you are back online.';

  @override
  String get timeAgoNow => 'just now';

  @override
  String timeAgoMinutes(int minutes) {
    final intl.NumberFormat minutesNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String minutesString = minutesNumberFormat.format(minutes);

    return '$minutesString min ago';
  }

  @override
  String timeAgoHours(int hours) {
    final intl.NumberFormat hoursNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String hoursString = hoursNumberFormat.format(hours);

    return '$hoursString h ago';
  }

  @override
  String timeAgoDays(int days) {
    final intl.NumberFormat daysNumberFormat = intl.NumberFormat.decimalPattern(
      localeName,
    );
    final String daysString = daysNumberFormat.format(days);

    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$daysString days ago',
      one: '1 day ago',
    );
    return '$_temp0';
  }

  @override
  String get closedOrgsTitle => 'Closed organizations';

  @override
  String get closedOrgsSubtitle => 'Read only: nothing can be changed.';

  @override
  String get closedOrgsEntrySubtitle =>
      'Review the events and reports of a closed organization';

  @override
  String get closedOrgsEmpty => 'No closed organization.';

  @override
  String get closedOrgsLoadError => 'Could not load. Check your connection.';

  @override
  String closedOrgClosedOn(String date) {
    return 'Closed on $date';
  }

  @override
  String closedOrgEventCount(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString events',
      one: '1 event',
      zero: 'No event',
    );
    return '$_temp0';
  }

  @override
  String closedOrgReadOnlyTitle(String date) {
    return 'Organization closed on $date: read only';
  }

  @override
  String get closedOrgReadOnlyBody =>
      'Review your events and export their reports (PDF summary, ticket list). Nothing can be created or changed.';

  @override
  String get closedOrgInvoices => 'Invoices';

  @override
  String get closedOrgInvoicesHint => 'Your account\'s invoices and payments';

  @override
  String get closedOrgEventsTitle => 'Events';

  @override
  String get closedOrgEventsHint =>
      'Tap an event to export its summary or its ticket list.';

  @override
  String closedOrgEventCounts(int issued, int admitted, int revoked) {
    final intl.NumberFormat issuedNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String issuedString = issuedNumberFormat.format(issued);
    final intl.NumberFormat admittedNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String admittedString = admittedNumberFormat.format(admitted);
    final intl.NumberFormat revokedNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String revokedString = revokedNumberFormat.format(revoked);

    return 'Tickets: $issuedString · Admitted: $admittedString · Cancelled: $revokedString';
  }

  @override
  String get closedOrgNotFound => 'This organization can no longer be viewed.';

  @override
  String get publicOrgSeeAll => 'See the organizer and its events';

  @override
  String publicOrgSince(String year) {
    return 'On Tikéo since $year';
  }

  @override
  String get publicOrgUpcoming => 'Upcoming';

  @override
  String get publicOrgPast => 'Already held';

  @override
  String get publicOrgEvents => 'Upcoming events';

  @override
  String get publicOrgNoEvents => 'No upcoming event for now.';

  @override
  String get publicOrgContact => 'Contact on WhatsApp';

  @override
  String publicOrgWhatsAppMessage(String organization) {
    return 'Hello, I am contacting you after seeing $organization on Tikéo.';
  }

  @override
  String get publicOrgNotFound =>
      'This organizer is no longer visible on Tikéo.';

  @override
  String get publicOrgTitle => 'Organizer';

  @override
  String get publicEventAddCalendar => 'Add to my calendar';

  @override
  String get publicEventCalendarFailed =>
      'No calendar app found on this phone.';

  @override
  String get publicEventDirections => 'Directions';

  @override
  String get publicEventDirectionsFailed => 'Could not open the map.';

  @override
  String get publicEventSameOrganizer => 'From the same organizer';

  @override
  String get publicEventSeeAllOrganizer => 'See all';

  @override
  String get walletSeeEvent => 'See the event page';

  @override
  String get walletSeeEventHint => 'Venue, directions, other dates';

  @override
  String walletSeeOrganizer(String name) {
    return 'Organized by $name';
  }

  @override
  String get walletSeeOrganizerHint => 'Its other events and contact';

  @override
  String get orgErrorLink =>
      'Invalid link: page address or account name (e.g. @faso.live).';

  @override
  String get orgErrorDescription =>
      'The description is 600 characters at most.';

  @override
  String get orgSocialHint => 'Page address or @account name';

  @override
  String get orgPublicPageTitle => 'Public page';

  @override
  String get orgPublicPageHelp => 'Visible to everyone from your event pages.';

  @override
  String get orgDescriptionLabel => 'About';

  @override
  String get orgDescriptionHint => 'Who are you? What events do you organize?';

  @override
  String get orgSeePublicPage => 'See my public page';

  @override
  String get publicOrgAbout => 'About the organizer';

  @override
  String get publicOrgFollow => 'Follow';

  @override
  String get publicOrgFollowing => 'Following';

  @override
  String publicOrgFollowers(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString followers',
      one: '1 follower',
      zero: 'No follower',
    );
    return '$_temp0';
  }

  @override
  String get publicOrgFollowedToast =>
      'You will be notified of its new events.';

  @override
  String get publicOrgFollowFailed =>
      'Could not do that. Check your connection.';

  @override
  String get publicOrgFollowLimit => 'You already follow 300 organizers.';

  @override
  String get publicOrgShare => 'Share the organizer';

  @override
  String publicOrgShareText(String organization) {
    return 'Discover $organization on Tikéo.';
  }

  @override
  String publicOrgShareUpcoming(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString upcoming events:',
      one: '1 upcoming event:',
      zero: 'No upcoming event for now.',
    );
    return '$_temp0';
  }

  @override
  String get publicOrgShareBanner => 'Follow them on the Tikéo app';

  @override
  String get followedTitle => 'Followed organizers';

  @override
  String get followedSubtitle => 'You are notified of their new events.';

  @override
  String followedEntry(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString followed organizers',
      one: '1 followed organizer',
    );
    return '$_temp0';
  }

  @override
  String get followedEmpty =>
      'You do not follow any organizer. Tap “Follow” on an organizer\'s page.';

  @override
  String followedUpcoming(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString upcoming events',
      one: '1 upcoming event',
      zero: 'No upcoming event',
    );
    return '$_temp0';
  }

  @override
  String get memberDetailTitle => 'Team member';

  @override
  String get memberValidated => 'Entries validated';

  @override
  String get memberValidated30d => 'Last 30 days';

  @override
  String get memberEventsWorked => 'Events';

  @override
  String memberLastValidated(String when) {
    return 'Last entry validated: $when';
  }

  @override
  String get memberNeverValidated => 'No entry validated yet.';

  @override
  String get memberAssignmentsTitle => 'Upcoming assignments';

  @override
  String get memberNoAssignments => 'No assignment to an upcoming event.';

  @override
  String get memberAllDoors => 'All doors';

  @override
  String get memberEdit => 'Change role or access';

  @override
  String get memberActivityError =>
      'Activity unavailable. Check your connection.';

  @override
  String get exploreFollowed => 'From organizers you follow';

  @override
  String get exploreFollowedSeeAll => 'See all';

  @override
  String walletCountdownDays(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'In $countString days',
      one: 'In 1 day',
    );
    return '$_temp0';
  }

  @override
  String walletCountdownTomorrow(String time) {
    return 'Tomorrow at $time';
  }

  @override
  String walletCountdownToday(String time) {
    return 'Today at $time';
  }

  @override
  String get walletCountdownLive => 'Happening now';

  @override
  String get walletCountdownEnded => 'Ended';

  @override
  String get walletShareEvent => 'Share the event';

  @override
  String get walletShareEventHint =>
      'An image or a text to invite your friends';

  @override
  String get walletShareEventFailed =>
      'The event page is unavailable. Try again.';

  @override
  String get flagEventAction => 'Report this event';

  @override
  String get flagOrganizationAction => 'Report this organizer';

  @override
  String get flagEventTitle => 'Report this event';

  @override
  String get flagOrganizationTitle => 'Report this organizer';

  @override
  String get flagIntro =>
      'The Tikéo team reviews every report. The organizer does not know who reported it.';

  @override
  String get flagReasonMisleading => 'Misleading information';

  @override
  String get flagReasonScam => 'Scam or fake event';

  @override
  String get flagReasonOffensive => 'Offensive or hateful content';

  @override
  String get flagReasonDuplicate => 'Duplicate';

  @override
  String get flagReasonOther => 'Another reason';

  @override
  String get flagCommentLabel => 'Details (optional)';

  @override
  String get flagCommentHint =>
      'Do not write any personal phone number or address.';

  @override
  String get flagSubmit => 'Send the report';

  @override
  String get flagSent => 'Thank you, your report was sent to the Tikéo team.';

  @override
  String get flagAlready => 'You already reported this; it is being reviewed.';

  @override
  String get flagErrorRateLimited =>
      'Too many reports today. Try again tomorrow.';

  @override
  String get flagErrorNotFound => 'This content is no longer online.';

  @override
  String get flagErrorComment => 'Comment too long (300 characters at most).';

  @override
  String get flagErrorFailed => 'The report could not be sent. Try again.';

  @override
  String get consoleReportsTitle => 'Reports';

  @override
  String get consoleNavReportsHint => 'Content reported by users';

  @override
  String consoleReportsOpen(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString to review',
      one: '1 to review',
      zero: 'To review',
    );
    return '$_temp0';
  }

  @override
  String get consoleReportsHandled => 'Handled';

  @override
  String consoleReportsCount(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString reports',
      one: '1 report',
    );
    return '$_temp0';
  }

  @override
  String get consoleReportsKindOrg => 'Organizer';

  @override
  String consoleReportsLast(String date) {
    return 'Last report on $date';
  }

  @override
  String consoleReportsHandledAt(String date, String outcome) {
    return 'Handled on $date: $outcome';
  }

  @override
  String get consoleReportsRemoved => 'removed from the catalog';

  @override
  String get consoleReportsSuspended => 'organizer suspended';

  @override
  String get consoleReportsDismissed => 'dismissed';

  @override
  String get consoleReportsOpenFiche => 'Open';

  @override
  String get consoleReportsDismiss => 'Dismiss';

  @override
  String get consoleReportsDismissHint =>
      'The reports on this content are closed; nothing changes for the organizer. Give the reason (kept in the console log).';

  @override
  String get consoleReportsRemoveEvent => 'Remove from catalog';

  @override
  String get consoleReportsRemoveEventHint =>
      'The event leaves the public catalog and its reports are handled. The promoter sees the reason for the removal.';

  @override
  String get consoleReportsSuspend => 'Suspend the organizer';

  @override
  String get consoleReportsSuspendHint =>
      'The organizer is suspended (its members can no longer change anything) and its reports are handled.';

  @override
  String consoleReportsResolved(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString reports handled',
      one: '1 report handled',
    );
    return '$_temp0';
  }

  @override
  String get auditAdminReportsActioned =>
      'Reports handled: content removed (console)';

  @override
  String get auditAdminReportsDismissed => 'Reports dismissed (console)';

  @override
  String get auditFieldReports => 'Reports';

  @override
  String get audienceViewsTitle => 'Public page views';

  @override
  String audienceViewsSummary(int recent, int total) {
    final intl.NumberFormat recentNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String recentString = recentNumberFormat.format(recent);
    final intl.NumberFormat totalNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String totalString = totalNumberFormat.format(total);

    return '$recentString in 7 days · $totalString in total';
  }

  @override
  String get audienceViewsHint =>
      'Each visitor counted once a day (at most 20 per internet connection); your team is not counted.';

  @override
  String get audienceViewsPrivate =>
      'Private event: its page is not in the catalog, no view is counted.';

  @override
  String get audienceFollowersTitle => 'Organizer followers';

  @override
  String audienceFollowersSummary(int count, int recent) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);
    final intl.NumberFormat recentNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String recentString = recentNumberFormat.format(recent);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString followers',
      one: '1 follower',
      zero: 'No followers',
    );
    return '$_temp0 · +$recentString in 30 days';
  }

  @override
  String audienceFollowersCount(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString followers',
      one: '1 follower',
      zero: 'No followers',
    );
    return '$_temp0';
  }

  @override
  String audienceFollowersNew(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString new followers in 30 days',
      one: '1 new follower in 30 days',
      zero: 'No new followers in 30 days',
    );
    return '$_temp0';
  }

  @override
  String get audienceFollowersHint =>
      'Daily arrivals of current followers. They are told about your new public events.';

  @override
  String get audienceLoadError => 'Figures unavailable. Try again later.';

  @override
  String get audienceOpenPublicPage => 'See the public page';

  @override
  String settingsPushLastReceived(String date) {
    return 'Last notification received on this phone: $date';
  }

  @override
  String get settingsPushNeverReceived =>
      'No notification received on this phone yet.';

  @override
  String get settingsNewEvents => 'New events';

  @override
  String settingsNewEventsCity(String city) {
    return 'Published in $city, the city chosen in Explore';
  }

  @override
  String get settingsNewEventsAllCities =>
      'Published in every city. Choose a city in Explore to get only yours.';

  @override
  String get dashboardMoneyTitle => 'Revenue and losses avoided';

  @override
  String get dashboardMoneySubtitle =>
      'Estimate based on indicative prices; invitations are not counted.';

  @override
  String dashboardMoneyCategoryEntries(int count, String price) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString entries',
      one: '1 entry',
    );
    return '$_temp0 × $price';
  }

  @override
  String dashboardMoneyCategoryAvoided(int count, String amount) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString refusals',
      one: '1 refusal',
    );
    return '$_temp0: $amount avoided';
  }

  @override
  String dashboardMoneyRevenueUnpriced(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString entries without an indicative price, not counted.',
      one: '1 entry without an indicative price, not counted.',
    );
    return '$_temp0';
  }

  @override
  String dashboardMoneyAvoidedUnpriced(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$countString refused tickets without an indicative price, not counted.',
      one: '1 refused ticket without an indicative price, not counted.',
    );
    return '$_temp0';
  }

  @override
  String dashboardMoneyUnknown(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString unknown QRs or from other events, no amount.',
      one: '1 unknown QR or from another event, no amount.',
    );
    return '$_temp0';
  }

  @override
  String get dashboardMoneyNoPrice =>
      'Add an indicative price to your categories (event page › Categories) to estimate amounts.';

  @override
  String get dashboardMoneyRevenue => 'Likely revenue';

  @override
  String get dashboardMoneyAvoided => 'Losses avoided';

  @override
  String dashboardMoneyBasis(int entries, int refusals) {
    final intl.NumberFormat entriesNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String entriesString = entriesNumberFormat.format(entries);
    final intl.NumberFormat refusalsNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String refusalsString = refusalsNumberFormat.format(refusals);

    String _temp0 = intl.Intl.pluralLogic(
      entries,
      locale: localeName,
      other: '$entriesString entries',
      one: '1 entry',
      zero: 'no entries',
    );
    String _temp1 = intl.Intl.pluralLogic(
      refusals,
      locale: localeName,
      other: '$refusalsString refused tickets',
      one: '1 refused ticket',
      zero: 'no refusals',
    );
    return 'From $_temp0 and $_temp1.';
  }

  @override
  String dashboardMoneyDoubleScans(int count, int seconds) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);
    final intl.NumberFormat secondsNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String secondsString = secondsNumberFormat.format(seconds);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$countString refusals not counted: tickets presented again less than $secondsString s after their entry (double scan).',
      one:
          '1 refusal not counted: ticket presented again less than $secondsString s after its entry (double scan).',
    );
    return '$_temp0';
  }

  @override
  String get consoleSettingDoubleScan => 'Double scans';

  @override
  String consoleSettingDoubleScanHint(int seconds) {
    final intl.NumberFormat secondsNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String secondsString = secondsNumberFormat.format(seconds);

    String _temp0 = intl.Intl.pluralLogic(
      seconds,
      locale: localeName,
      other:
          'An “already used” refusal less than $secondsString s after the same ticket\'s entry does not count in the dashboard\'s losses avoided.',
      zero: 'Every “already used” refusal counts in the dashboard\'s losses avoided.',
    );
    return '$_temp0';
  }

  @override
  String consoleDoubleScanValue(int seconds) {
    final intl.NumberFormat secondsNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String secondsString = secondsNumberFormat.format(seconds);

    String _temp0 = intl.Intl.pluralLogic(
      seconds,
      locale: localeName,
      other: '$secondsString s',
      zero: 'No delay',
    );
    return '$_temp0';
  }

  @override
  String get consoleDoubleScanSheetTitle => 'Double-scan delay';

  @override
  String get consoleDoubleScanSheetHint =>
      'After a ticket enters, the scanner may read the same QR again. During this delay, those refusals are not counted as losses avoided.';

  @override
  String get auditAdminDoubleScanUpdated => 'Double-scan delay changed';

  @override
  String get verifiedBadgeLabel => 'Verified organization';

  @override
  String get verifiedInfoBody =>
      'The Tikéo team checked this organization\'s identity (documents and contacts). The badge does not vouch for every event: if in doubt, report it from its page.';

  @override
  String get orgNameVerifiedHint =>
      'Your organization is verified: changing its name removes the badge, which the Tikéo team can give back.';

  @override
  String get adminOrgsVerify => 'Mark as verified';

  @override
  String adminOrgsVerifyHint(String name) {
    return '“$name” will show the “Verified organization” badge on its page and events. Only do this after checking its documents.';
  }

  @override
  String get adminOrgsVerified => '“Verified organization” badge given.';

  @override
  String get adminOrgsUnverify => 'Remove verified badge';

  @override
  String get adminOrgsUnverifyHint =>
      'The badge disappears from the organization\'s page and events. The reason is sent to the owner if notified.';

  @override
  String get adminOrgsUnverified => 'Verified badge removed.';

  @override
  String get auditAdminOrganizationVerified =>
      '“Verified organization” badge given';

  @override
  String get auditAdminOrganizationUnverified =>
      '“Verified organization” badge removed';

  @override
  String get auditOrganizationVerificationLapsed =>
      'Verified badge removed (name changed)';

  @override
  String dashboardRealtimeAt(String time) {
    return 'Real time · last computed at $time';
  }

  @override
  String get dashboardAlertCapacity90 => '90% of capacity reached';

  @override
  String get dashboardAlertCapacityFull => 'Capacity reached';

  @override
  String dashboardAlertCapacityBody(int count, int capacity, String time) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);
    final intl.NumberFormat capacityNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String capacityString = capacityNumberFormat.format(capacity);

    return '$countString people in out of $capacityString (alert at $time).';
  }

  @override
  String dashboardAlertRefusals(String door) {
    return 'Refusals rising: $door';
  }

  @override
  String dashboardAlertRefusalsBody(int count, String time) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    return '$countString refusals in 5 minutes (alert at $time). Check what is happening at this gate.';
  }

  @override
  String get dashboardNoDoor => 'unknown gate';

  @override
  String get settingsDashboardAlerts => 'Dashboard alerts';

  @override
  String get settingsDashboardAlertsHint =>
      'During entry control: 90% of capacity, capacity reached, refusals rising at a gate.';

  @override
  String get notificationsTitle => 'Notifications';

  @override
  String get notificationsSubtitle => 'The last 30 days';

  @override
  String get notificationsEntrySubtitle =>
      'Messages received in the last 30 days';

  @override
  String get notificationsToday => 'Today';

  @override
  String get notificationsYesterday => 'Yesterday';

  @override
  String get notificationsNew => 'New';

  @override
  String get notificationsEmptyTitle => 'No notifications';

  @override
  String get notificationsEmptyBody =>
      'Support replies, reminders, new events and alerts will show up here.';

  @override
  String get notificationsErrorTitle => 'Notifications unavailable';

  @override
  String get notificationsErrorBody => 'Check your connection, then try again.';

  @override
  String get notificationsRetry => 'Try again';

  @override
  String get notificationsClear => 'Clear all';

  @override
  String get notificationsClearTitle => 'Clear notifications?';

  @override
  String get notificationsClearBody =>
      'The list is emptied on this phone. Future notifications will show up as usual.';

  @override
  String get billingOptionAccessBadges => 'Access badges per event';

  @override
  String get billingOptionBadgeCustomDesign => 'Imported badge design';

  @override
  String get auditBadgeCategoryCreated => 'Badge category created';

  @override
  String get auditBadgeCategoryUpdated => 'Badge category changed';

  @override
  String get auditBadgeCategoryDeleted => 'Badge category deleted';

  @override
  String get auditBadgeDesignUpdated => 'Badge design changed';

  @override
  String get auditBadgesCreated => 'Access badges created';

  @override
  String get auditBadgeUpdated => 'Access badge changed';

  @override
  String get auditBadgesRevoked => 'Access badges revoked';

  @override
  String get auditBadgeReissued => 'Access badge reissued';

  @override
  String get auditBadgesCopied => 'Badges copied to another event';

  @override
  String get auditBadgesExported => 'Badge QR codes exported';

  @override
  String get badgesTitle => 'Access badges';

  @override
  String get badgesSubtitle =>
      'Staff, press, artists: every door, unlimited entries';

  @override
  String get eventBadgesHint => 'Staff, press, artists and suppliers';

  @override
  String homeBadgesBody(String event) {
    return 'Badges for “$event”';
  }

  @override
  String get badgesChooseEvent => 'Choose an event';

  @override
  String get badgesStatActive => 'Badges';

  @override
  String get badgesStatToday => 'Used today';

  @override
  String get badgesStatRevoked => 'Revoked';

  @override
  String badgesQuota(int used, int limit) {
    final intl.NumberFormat usedNumberFormat = intl.NumberFormat.decimalPattern(
      localeName,
    );
    final String usedString = usedNumberFormat.format(used);
    final intl.NumberFormat limitNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String limitString = limitNumberFormat.format(limit);

    return '$usedString of $limitString badges included in your pack';
  }

  @override
  String get badgesReadOnly =>
      'Event over: badges can no longer be created or edited (revoking is still possible).';

  @override
  String get badgesNoCategoryTitle => 'No badge category yet';

  @override
  String get badgesNoCategoryBody =>
      'First create a category (Staff, Press, Artist…): it gives its colour to the badges.';

  @override
  String get badgesFirstCategory => 'Create a category';

  @override
  String get badgesCreate => 'Create a badge';

  @override
  String get badgesSearchHint => 'Name, role, company or number';

  @override
  String badgesFilterAll(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    return 'All ($countString)';
  }

  @override
  String badgesFilterCategory(String name, int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    return '$name ($countString)';
  }

  @override
  String badgesFilterRevoked(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    return 'Revoked ($countString)';
  }

  @override
  String get badgesEmptyTitle => 'No badge for this event';

  @override
  String get badgesEmptyBody =>
      'Create your team\'s badges: one badge per person, with their photo.';

  @override
  String get badgesNoMatch => 'No matching badge.';

  @override
  String get badgesSelectHint =>
      'Long-press a badge to select several (copy, revoke).';

  @override
  String get badgesRetry => 'Try again';

  @override
  String get badgesActionCopy => 'Copy to…';

  @override
  String get badgesActionRevoke => 'Revoke';

  @override
  String badgesRevokeTitle(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Revoke $countString badges?',
      one: 'Revoke this badge?',
    );
    return '$_temp0';
  }

  @override
  String get badgesRevokeBody =>
      'The badge is refused at the door from now on. Add a reason (optional): the controller will see it.';

  @override
  String badgesRevokeConfirm(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Revoke $countString badges',
      one: 'Revoke the badge',
    );
    return '$_temp0';
  }

  @override
  String badgesRevoked(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString badges revoked',
      one: '1 badge revoked',
      zero: 'No badge revoked',
    );
    return '$_temp0';
  }

  @override
  String badgesCopyTitle(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Copy $countString badges to…',
      one: 'Copy this badge to…',
    );
    return '$_temp0';
  }

  @override
  String get badgesCopyBody =>
      'New badges and new QR codes, valid during the chosen event; category with the same name (created if needed).';

  @override
  String badgesCopied(int count, String event) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString badges copied to $event',
      one: '1 badge copied to $event',
      zero: 'No badge copied to $event',
    );
    return '$_temp0';
  }

  @override
  String badgesCopiedSkipped(int count, String event, int skipped) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);
    final intl.NumberFormat skippedNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String skippedString = skippedNumberFormat.format(skipped);

    return '$countString copied to $event, $skippedString already copied';
  }

  @override
  String get badgeNoOtherEvent => 'No other event in this organisation.';

  @override
  String get badgeCategoryUnknown => 'No category';

  @override
  String get badgeStateActive => 'Active';

  @override
  String get badgeStateRevoked => 'Revoked';

  @override
  String badgeValidOn(String day) {
    return 'On $day';
  }

  @override
  String badgeValidRange(String from, String until) {
    return 'From $from to $until';
  }

  @override
  String badgeFrom(String day) {
    return 'From $day';
  }

  @override
  String badgeUntil(String day) {
    return 'To $day';
  }

  @override
  String get badgeWholeEvent => 'Whole event';

  @override
  String badgeNumber(int number) {
    final intl.NumberFormat numberNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String numberString = numberNumberFormat.format(number);

    return 'No. $numberString';
  }

  @override
  String badgeNumberReference(int number, String reference) {
    final intl.NumberFormat numberNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String numberString = numberNumberFormat.format(number);

    return 'Badge no. $numberString · $reference';
  }

  @override
  String badgePassagesToday(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString entries today',
      one: '1 entry today',
    );
    return '$_temp0';
  }

  @override
  String badgePassagesCount(int count, int today) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);
    final intl.NumberFormat todayNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String todayString = todayNumberFormat.format(today);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString entries',
      one: '1 entry',
      zero: 'No entry',
    );
    return '$_temp0, $todayString today';
  }

  @override
  String get badgeAllDoors => 'Every door · unlimited entries';

  @override
  String get badgeReasonLabel => 'Reason (optional)';

  @override
  String get badgeReasonLost => 'Badge lost';

  @override
  String get badgeReasonStolen => 'Badge stolen';

  @override
  String get badgeReasonEnded => 'Assignment ended';

  @override
  String get badgeCategoriesTitle => 'Badge categories';

  @override
  String get badgeCategoriesRules =>
      'Each category gives its colour and name to the badges. A valid badge opens every door of the event, as often as needed.';

  @override
  String get badgeCategoriesEmptyBody =>
      'Staff, Press, Artist, Supplier, Security…: choose your own.';

  @override
  String badgeCategoryCount(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString badges',
      one: '1 badge',
      zero: 'No badge',
    );
    return '$_temp0';
  }

  @override
  String get badgeCategoryPhotoRequired => 'photo required';

  @override
  String get badgeCategoryNew => 'New category';

  @override
  String get badgeCategoryEdit => 'Edit the category';

  @override
  String get badgeCategoryName => 'Category name';

  @override
  String get badgeCategoryNameHint => 'Staff, Press, Artist…';

  @override
  String get badgeCategoryColor => 'Colour';

  @override
  String badgeCategoryColorLabel(int index) {
    final intl.NumberFormat indexNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String indexString = indexNumberFormat.format(index);

    return 'Colour $indexString';
  }

  @override
  String get badgeCategoryPhotoSwitch => 'Photo required';

  @override
  String get badgeCategoryPhotoHint =>
      'Badges in this category are not printed without a photo.';

  @override
  String get badgeCategoryRulesTitle =>
      'Every door, unlimited entries while valid.';

  @override
  String get badgeCategoryCreate => 'Create the category';

  @override
  String get badgeCategorySave => 'Save';

  @override
  String get badgeCategoryDelete => 'Delete the category';

  @override
  String badgeCategoryDeleteTitle(String name) {
    return 'Delete “$name”?';
  }

  @override
  String get badgeCategoryDeleted => 'Category deleted';

  @override
  String get badgeCropTitle => 'Frame the photo';

  @override
  String get badgeCropHelp =>
      'Drag the photo to place the face in the oval, then adjust the zoom.';

  @override
  String get badgeCropZoom => 'Zoom';

  @override
  String get badgeCropReset => 'Reset framing';

  @override
  String get badgeCropDone => 'Done';

  @override
  String get badgeFormNewTitle => 'Create a badge';

  @override
  String get badgeFormEditTitle => 'Edit the badge';

  @override
  String get badgeFormCategory => 'Category';

  @override
  String get badgeFormPhoto => 'Photo';

  @override
  String get badgeFormPhotoHint =>
      'The controller compares the photo with the face at the door.';

  @override
  String get badgeFormPhotoRequired => 'Photo required for this category.';

  @override
  String get badgeFormPhotoAdd => 'Take or import';

  @override
  String get badgeFormPhotoChange => 'Change the photo';

  @override
  String get badgeFormPhotoRemove => 'Remove';

  @override
  String get badgeFormName => 'Full name';

  @override
  String get badgeFormJob => 'Role';

  @override
  String get badgeFormJobHint => 'Stage manager, photographer, security…';

  @override
  String get badgeFormCompany => 'Company or media';

  @override
  String get badgeFormPhone => 'Phone (optional)';

  @override
  String get badgeFormPhoneHint => 'To send them their badge.';

  @override
  String get badgeFormDoors =>
      'The badge opens every door of the event while valid.';

  @override
  String get badgeFormCreate => 'Create the badge';

  @override
  String get badgeFormSave => 'Save';

  @override
  String badgeCreated(int number) {
    final intl.NumberFormat numberNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String numberString = numberNumberFormat.format(number);

    return 'Badge no. $numberString created';
  }

  @override
  String get badgeSaved => 'Badge saved';

  @override
  String get badgeDetailTitle => 'Access badge';

  @override
  String badgeRevokedOn(String date) {
    return 'Revoked on $date';
  }

  @override
  String badgeReplacedBy(int number) {
    final intl.NumberFormat numberNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String numberString = numberNumberFormat.format(number);

    return 'Reissued: badge no. $numberString';
  }

  @override
  String get badgeEdit => 'Edit';

  @override
  String get badgeHistoryTitle => 'Entries';

  @override
  String get badgeHistoryEmpty => 'No entry yet.';

  @override
  String get badgeHistoryError => 'Entries unavailable right now.';

  @override
  String get badgeHistoryDoor => 'Deleted door';

  @override
  String badgeHistoryLine(String time, int number) {
    final intl.NumberFormat numberNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String numberString = numberNumberFormat.format(number);

    return '$time · entry no. $numberString of the day';
  }

  @override
  String get badgeRevoke => 'Revoke the badge';

  @override
  String badgeRevokeTitle(String name) {
    return 'Revoke “$name”?';
  }

  @override
  String get badgeRevokeBody =>
      'The badge is refused at the door from now on. Add a reason (optional): the controller will see it.';

  @override
  String get badgeRevokeConfirm => 'Revoke';

  @override
  String get badgeRevokedToast => 'Badge revoked';

  @override
  String get badgeRevokeReissue => 'Revoke and reissue';

  @override
  String get badgeReissue => 'Reissue';

  @override
  String badgeReissueTitle(String name) {
    return 'Reissue “$name”?';
  }

  @override
  String get badgeReissueBody =>
      'The old badge is revoked; a new badge, with a new QR code, replaces it.';

  @override
  String get badgeReissueConfirm => 'Revoke and reissue';

  @override
  String badgeReissued(int number) {
    final intl.NumberFormat numberNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String numberString = numberNumberFormat.format(number);

    return 'New badge no. $numberString issued';
  }

  @override
  String get badgeErrorCategoryExists => 'A category already has this name.';

  @override
  String get badgeErrorCategoryName => 'Category name: 1 to 40 characters.';

  @override
  String get badgeErrorCategoryColor => 'Invalid colour.';

  @override
  String get badgeErrorCategoryInUse => 'Badges use this category.';

  @override
  String get badgeErrorCategoriesLimit =>
      'At most 30 badge categories per event.';

  @override
  String get badgeErrorCategoryNotFound => 'Choose a category.';

  @override
  String get badgeErrorNameRequired => 'The name is required.';

  @override
  String get badgeErrorNameTooLong => 'Name of at most 120 characters.';

  @override
  String get badgeErrorPhone => 'Invalid phone number.';

  @override
  String get badgeErrorTextTooLong =>
      'Role and company: at most 80 characters.';

  @override
  String get badgeErrorPeriod => 'Validity must fall within the event dates.';

  @override
  String get badgeErrorPhoto =>
      'Unreadable or missing photo. Try another photo.';

  @override
  String get badgeErrorPhotoTooLarge => 'Photo too large (2 MB at most).';

  @override
  String get badgeErrorPhotoRequired =>
      'Add the photo: it is required for this category.';

  @override
  String get badgeErrorRevoked => 'Badge revoked: reissue it to edit it.';

  @override
  String get badgeErrorAlreadyReissued =>
      'This badge has already been reissued.';

  @override
  String get badgeErrorCopySameEvent =>
      'Choose another event than the badges\' one.';

  @override
  String get badgeErrorReason => 'Reason of at most 200 characters.';

  @override
  String get badgeErrorNotFound => 'Badge not found or insufficient rights.';

  @override
  String get badgeErrorEventLocked => 'Event closed, cancelled or archived.';

  @override
  String get badgeErrorBilling => 'Your pack does not allow this.';

  @override
  String get badgeErrorMaintenance =>
      'Tikéo is under maintenance: changes will resume soon.';

  @override
  String get badgeErrorNetwork =>
      'No connection. Check the network and try again.';

  @override
  String get badgeErrorUnknown => 'Something went wrong. Try again.';

  @override
  String get badgeDesignTitle => 'Badge design';

  @override
  String get badgeDesignIntro =>
      'Choose a design for the whole event, or a design for one category (Artist in Premium, Security in Big colour code…). The category\'s colour and name apply automatically.';

  @override
  String get badgeDesignScopeEvent => 'Whole event';

  @override
  String get badgeDesignInherit => 'Same as the event';

  @override
  String get badgeDesignInheritHint =>
      'Turn off to choose a design and information for this category only.';

  @override
  String get badgeDesignPreviewHint =>
      'Preview with a sample badge: the PDF and the image look like this.';

  @override
  String get badgeDesignCustomCurrent =>
      'Imported design: tap “Edit my design” to change it.';

  @override
  String get badgeDesignChoose => 'Choose a design';

  @override
  String get badgeDesignSave => 'Save the design';

  @override
  String get badgeDesignSaved => 'Design saved';

  @override
  String get badgeDesignSampleName => 'Awa Ouédraogo';

  @override
  String get badgeDesignSampleJob => 'Stage manager';

  @override
  String get badgeDesignSampleCompany => 'Sono Plus';

  @override
  String get badgeDesignSampleCategory => 'Staff';

  @override
  String get badgeDesignPersonal => 'Strictly personal';

  @override
  String get badgeDesign1 => 'Classic Night';

  @override
  String get badgeDesign2 => 'Side band';

  @override
  String get badgeDesign3 => 'Full colour frame';

  @override
  String get badgeDesign4 => 'Big photo';

  @override
  String get badgeDesign5 => 'Minimal';

  @override
  String get badgeDesign6 => 'Festival';

  @override
  String get badgeDesign7 => 'Conference';

  @override
  String get badgeDesign8 => 'Black and gold gala';

  @override
  String get badgeDesign9 => 'Sport';

  @override
  String get badgeDesign10 => 'Striped pagne';

  @override
  String get badgeDesign11 => 'Big colour code';

  @override
  String get badgeDesign12 => 'Premium';

  @override
  String get badgeDesign13 => 'Eco black and white';

  @override
  String get badgeFieldsTitle => 'Information shown on the badge';

  @override
  String get badgeFieldName => 'Full name';

  @override
  String get badgeFieldQr => 'QR code';

  @override
  String get badgeFieldAlways => 'Always shown';

  @override
  String get badgeFieldPhoto => 'Photo';

  @override
  String get badgeFieldPhotoHint =>
      'Hidden on the badge, it stays visible to the controller when scanning.';

  @override
  String get badgeFieldJob => 'Role';

  @override
  String get badgeFieldCompany => 'Company or media';

  @override
  String get badgeFieldCategoryName => 'Category name';

  @override
  String get badgeFieldCategoryColor => 'Category colour';

  @override
  String get badgeFieldValidity => 'Validity';

  @override
  String get badgeFieldNumber => 'Badge number';

  @override
  String get badgeFieldEvent => 'Event (title, dates, city)';

  @override
  String get badgeFieldLogo => 'Organisation logo';

  @override
  String get badgeFieldPersonal => '“Strictly personal”';

  @override
  String get badgeFieldSeal => 'Authenticity seal';

  @override
  String get badgeFieldSealHint => 'For the designs that have one.';

  @override
  String get badgeFieldCategoryWarning =>
      'Without the category name, security teams spot access levels less quickly: keep it if possible.';

  @override
  String get badgeImportEntry => 'Import a list (Excel, CSV)';

  @override
  String get badgeImportTitle => 'Import badges';

  @override
  String get badgeImportIntro =>
      'One row per person. Recognised columns: name (or first and last name), role, company or media, phone and category. Excel (.xlsx) or CSV file, 1,000 rows at most.';

  @override
  String badgeImportReady(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString badges ready',
      one: '1 badge ready',
      zero: 'No badge ready',
    );
    return '$_temp0';
  }

  @override
  String get badgeImportPhotosLater =>
      'Photos are added afterwards, badge by badge.';

  @override
  String badgeImportTooMany(int max) {
    final intl.NumberFormat maxNumberFormat = intl.NumberFormat.decimalPattern(
      localeName,
    );
    final String maxString = maxNumberFormat.format(max);

    return '$maxString rows at most per file: split the list.';
  }

  @override
  String badgeImportOverQuota(int remaining) {
    final intl.NumberFormat remainingNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String remainingString = remainingNumberFormat.format(remaining);

    return 'Your pack still allows $remainingString badges for this event.';
  }

  @override
  String get badgeImportPreview => 'Preview';

  @override
  String get badgeImportProblemText =>
      'role or company too long (80 characters at most)';

  @override
  String badgeImportSubmit(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Create $countString badges',
      one: 'Create 1 badge',
      zero: 'Create the badges',
    );
    return '$_temp0';
  }

  @override
  String badgeImportDone(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString badges created',
      one: '1 badge created',
    );
    return '$_temp0';
  }

  @override
  String badgeImportPartial(int count, String reason) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    return '$countString badges created, then stopped: $reason';
  }

  @override
  String badgeUnnamed(int number) {
    final intl.NumberFormat numberNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String numberString = numberNumberFormat.format(number);

    return 'Badge no. $numberString';
  }

  @override
  String get badgeFormNameOptional => 'Full name (optional)';

  @override
  String get badgeFormNameHint => 'Leave empty for a badge without a name.';

  @override
  String get badgeGenerateEntry => 'Generate in bulk (no name)';

  @override
  String get badgeGenerateTitle => 'Generate badges in bulk';

  @override
  String get badgeGenerateBody =>
      'Badges without name or photo, numbered, for one category. Each has its own QR code.';

  @override
  String get badgeGeneratePhotoCategories =>
      'Categories requiring a photo are not offered: a badge without a photo could not be printed there.';

  @override
  String get badgeGenerateCount => 'Number of badges';

  @override
  String badgeGenerateCountHint(int max) {
    final intl.NumberFormat maxNumberFormat = intl.NumberFormat.decimalPattern(
      localeName,
    );
    final String maxString = maxNumberFormat.format(max);

    return 'From 1 to $maxString badges at once.';
  }

  @override
  String badgeGenerateCountError(int max) {
    final intl.NumberFormat maxNumberFormat = intl.NumberFormat.decimalPattern(
      localeName,
    );
    final String maxString = maxNumberFormat.format(max);

    return 'Enter a number from 1 to $maxString.';
  }

  @override
  String get badgeGenerateLater =>
      'Name, role and photo can be added later, badge by badge.';

  @override
  String badgeGenerateSubmit(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Generate $countString badges',
      one: 'Generate 1 badge',
      zero: 'Generate the badges',
    );
    return '$_temp0';
  }

  @override
  String badgeGenerated(int count, String category) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString $category badges generated',
      one: '1 $category badge generated',
    );
    return '$_temp0';
  }

  @override
  String get verdictBadgeTitleAdmitted => 'ACCESS GRANTED';

  @override
  String get verdictBadgeTitleRefused => 'ACCESS DENIED';

  @override
  String get verdictBadgeReasonAccepted => 'Valid badge — access granted';

  @override
  String get verdictBadgeReasonRevoked => 'Badge revoked';

  @override
  String get verdictBadgeReasonExpired => 'Badge outside its validity period';

  @override
  String get verdictBadgeReasonNotFound => 'Unknown badge';

  @override
  String get verdictBadgeReasonWrongEvent => 'Badge for another event';

  @override
  String verdictBadgePassage(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    return 'Entry no. $countString today';
  }

  @override
  String verdictBadgePassageAt(int count, String checkpoint) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    return 'Entry no. $countString today · $checkpoint';
  }

  @override
  String verdictBadgeRevokedAt(String date, String time) {
    return 'Revoked on $date at $time';
  }

  @override
  String verdictBadgeRevokedReason(String reason) {
    return 'Reason: $reason';
  }

  @override
  String get verdictBadgeRevokedAdvice =>
      'Keep the badge and inform the organizer.';

  @override
  String get verdictBadgeExpiredAdvice => 'The holder must see the organizer.';

  @override
  String get verdictBadgeCompare =>
      'Compare the photo with the holder\'s face.';

  @override
  String get verdictBadgeNoPhoto => 'No photo on this badge';

  @override
  String get verdictBadgePhotoUnavailable => 'Photo unavailable';

  @override
  String verdictBadgeReference(String reference, int number) {
    final intl.NumberFormat numberNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String numberString = numberNumberFormat.format(number);

    return 'Ref. $reference · no. $numberString';
  }

  @override
  String get historyBadge => 'Badge';

  @override
  String badgeArtNumber(int number) {
    final intl.NumberFormat numberNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String numberString = numberNumberFormat.format(number);

    return 'No. $numberString';
  }

  @override
  String get badgeArtPersonal => 'Strictly personal';

  @override
  String get badgeArtNameLabel => 'NAME';

  @override
  String get badgeArtAccess => 'ACCESS';

  @override
  String get badgeArtValidity => 'VALID';

  @override
  String badgeArtAllAccess(String category) {
    return '$category · ALL ACCESS';
  }

  @override
  String get badgePhoneShow => 'Show this badge at the entrance';

  @override
  String get badgePrintTitle => 'Print or send';

  @override
  String get badgePrintEntry => 'Print or send';

  @override
  String badgePrintCount(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString active badges',
      one: '1 active badge',
    );
    return '$_temp0';
  }

  @override
  String badgePrintSkipped(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString revoked badges skipped',
      one: '1 revoked badge skipped',
    );
    return '$_temp0';
  }

  @override
  String get badgePrintFormatA6 => 'A6 badge';

  @override
  String get badgePrintFormatCr80 => 'CR80 card';

  @override
  String get badgePrintFormatImage => 'Image';

  @override
  String badgePrintA6Info(int sheets) {
    final intl.NumberFormat sheetsNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String sheetsString = sheetsNumberFormat.format(sheets);

    String _temp0 = intl.Intl.pluralLogic(
      sheets,
      locale: localeName,
      other: '$sheetsString sheets',
      one: '1 sheet',
    );
    return '4 badges per A4 sheet, actual size (10.5 × 14.8 cm), for lanyards · $_temp0 · 3.6 cm QR';
  }

  @override
  String badgePrintCr80Info(int sheets) {
    final intl.NumberFormat sheetsNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String sheetsString = sheetsNumberFormat.format(sheets);

    String _temp0 = intl.Intl.pluralLogic(
      sheets,
      locale: localeName,
      other: '$sheetsString sheets',
      one: '1 sheet',
    );
    return '9 cards per A4 sheet (5.4 × 8.56 cm), crop marks · $_temp0 · 3 cm QR';
  }

  @override
  String get badgePrintImageInfo =>
      'One image per badge, shown at the entrance from a phone. Send it by WhatsApp, SMS or email.';

  @override
  String get badgePrintGenerate => 'Generate the PDF';

  @override
  String badgePrintProgress(int done, int total) {
    final intl.NumberFormat doneNumberFormat = intl.NumberFormat.decimalPattern(
      localeName,
    );
    final String doneString = doneNumberFormat.format(done);
    final intl.NumberFormat totalNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String totalString = totalNumberFormat.format(total);

    return 'Preparing: $doneString of $totalString';
  }

  @override
  String get badgePrintDone => 'PDF ready: share or print it';

  @override
  String badgePrintPhotoError(int number) {
    final intl.NumberFormat numberNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String numberString = numberNumberFormat.format(number);

    return 'The photo of badge no. $numberString could not be loaded. Check the connection and try again.';
  }

  @override
  String get badgePrintPhotoMissing =>
      'Some badges lack the photo their category requires: add it before printing.';

  @override
  String get badgePrintError => 'The badges could not be prepared. Try again.';

  @override
  String get badgePrintNone => 'No active badge to print.';

  @override
  String get badgeSendShare => 'Share';

  @override
  String get badgeSendWhatsapp => 'WhatsApp';

  @override
  String get badgeSendSms => 'SMS';

  @override
  String get badgeSendNoPhone => 'No phone: share the image';

  @override
  String badgeSendMessage(String category, String event) {
    return 'Your $category badge for $event. Show it at the entrance.';
  }

  @override
  String get badgeSendAppMissing => 'App not found on this phone.';

  @override
  String get badgeSendOpened => 'Message ready: tap Send in the app.';

  @override
  String get badgesActionPrint => 'Print';

  @override
  String get badgePrintAction => 'Print or send';

  @override
  String get dashboardBadgesTitle => 'Access badges';

  @override
  String dashboardBadgesToday(int passages, int people) {
    final intl.NumberFormat passagesNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String passagesString = passagesNumberFormat.format(passages);
    final intl.NumberFormat peopleNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String peopleString = peopleNumberFormat.format(people);

    String _temp0 = intl.Intl.pluralLogic(
      passages,
      locale: localeName,
      other: '$passagesString entries today',
      one: '1 entry today',
      zero: 'No entry today',
    );
    String _temp1 = intl.Intl.pluralLogic(
      people,
      locale: localeName,
      other: '$peopleString people',
      one: '1 person',
      zero: 'no one',
    );
    return '$_temp0 · $_temp1';
  }

  @override
  String dashboardBadgesRefused(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString badges refused today',
      one: '1 badge refused today',
    );
    return '$_temp0';
  }

  @override
  String dashboardBadgesTotal(int passages, int badges) {
    final intl.NumberFormat passagesNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String passagesString = passagesNumberFormat.format(passages);
    final intl.NumberFormat badgesNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String badgesString = badgesNumberFormat.format(badges);

    String _temp0 = intl.Intl.pluralLogic(
      passages,
      locale: localeName,
      other: '$passagesString entries since the start',
      one: '1 entry since the start',
      zero: 'No entry since the start',
    );
    String _temp1 = intl.Intl.pluralLogic(
      badges,
      locale: localeName,
      other: '$badgesString active badges',
      one: '1 active badge',
      zero: 'no active badge',
    );
    return '$_temp0 · $_temp1';
  }

  @override
  String get dashboardBadgesByCategory => 'By category (today)';

  @override
  String get dashboardBadgesByDoor => 'By door (today)';

  @override
  String dashboardBadgesCategoryLine(int people, int total) {
    final intl.NumberFormat peopleNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String peopleString = peopleNumberFormat.format(people);
    final intl.NumberFormat totalNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String totalString = totalNumberFormat.format(total);

    String _temp0 = intl.Intl.pluralLogic(
      people,
      locale: localeName,
      other: '$peopleString people today',
      one: '1 person today',
      zero: 'No one today',
    );
    String _temp1 = intl.Intl.pluralLogic(
      total,
      locale: localeName,
      other: '$totalString entries in total',
      one: '1 entry in total',
    );
    return '$_temp0 · $_temp1';
  }

  @override
  String dashboardBadgesDoorLine(int total) {
    final intl.NumberFormat totalNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String totalString = totalNumberFormat.format(total);

    String _temp0 = intl.Intl.pluralLogic(
      total,
      locale: localeName,
      other: '$totalString entries in total',
      one: '1 entry in total',
    );
    return '$_temp0';
  }

  @override
  String get dashboardBadgesNote =>
      'Kept apart from public entries: badges count neither in attendance nor in billing.';

  @override
  String get ticketsVoletTickets => 'Tickets';

  @override
  String get ticketsVoletInvitations => 'Invitations';

  @override
  String get ticketsVoletBadges => 'Badges';

  @override
  String invitationsSummary(int issued, int redeemed) {
    final intl.NumberFormat issuedNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String issuedString = issuedNumberFormat.format(issued);
    final intl.NumberFormat redeemedNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String redeemedString = redeemedNumberFormat.format(redeemed);

    String _temp0 = intl.Intl.pluralLogic(
      issued,
      locale: localeName,
      other: '$issuedString invitations issued',
      one: '1 invitation issued',
      zero: 'No invitation issued',
    );
    String _temp1 = intl.Intl.pluralLogic(
      redeemed,
      locale: localeName,
      other: '$redeemedString entries',
      one: '1 entry',
      zero: 'no entry',
    );
    return '$_temp0 · $_temp1';
  }

  @override
  String get ticketsNoInvitationTitle => 'No invitation category yet';

  @override
  String get ticketsNoInvitationBody =>
      'In the event page, add a category and tick “Invitation”: its tickets will show here, as real invitations.';

  @override
  String get ticketsNoInvitationAction => 'Open the event page';

  @override
  String get issueInvitationsTitle => 'Issue invitations';

  @override
  String get badgesIssueTitle => 'Issue badges';

  @override
  String get badgesIssueOne => 'One named badge';

  @override
  String get badgesIssueOneBody => 'Name, job, photo, validity.';

  @override
  String get badgesIssueBatchBody =>
      'Up to 500 badges of a category, to complete later.';

  @override
  String get badgesIssueImportBody =>
      'One row per person: name, job, company, category.';

  @override
  String get issueKindTicketsBody =>
      'Paid or free categories, in batches or named.';

  @override
  String get issueKindInvitationsBody =>
      'Categories marked “Invitation”: real invitations.';

  @override
  String get issueKindBadgesBody =>
      'Staff, press, artists: every door, unlimited entries.';

  @override
  String get ticketingTitle => 'Ticketing and access';

  @override
  String get ticketingNoTickets => 'No ticket category.';

  @override
  String get ticketingNoInvitations =>
      'No invitation category: add one to send real invitations.';

  @override
  String get ticketingNoBadges => 'No badge category (Staff, Press, Artists…).';

  @override
  String get ticketingSeeBadges => 'See the badges';

  @override
  String get ticketingPhotoRequired => 'photo required';

  @override
  String ticketingBadgeCount(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString badges',
      one: '1 badge',
      zero: 'No badge',
    );
    return '$_temp0';
  }

  @override
  String get templatesAndDesignsTitle => 'Templates and designs';

  @override
  String get templatesAndDesignsHint => 'Tickets, invitations and badges';

  @override
  String get templatesAndDesignsTickets => 'Tickets and invitations';

  @override
  String get templatesAndDesignsBadges => 'Badges';

  @override
  String get badgeCustomTitle => 'My badge design';

  @override
  String get badgeCustomTile => 'My design';

  @override
  String get badgeCustomNotInPack =>
      'Imported designs aren\'t included in your plan.';

  @override
  String get badgeCustomEdit => 'Edit my design';

  @override
  String get badgeCustomEmptyTitle => 'Import your design';

  @override
  String get badgeCustomEmptyBody =>
      'A PNG or JPG image in portrait A6 (1240 × 1748 pixels recommended, 300 dpi). You will then place the photo, name, QR code and other details on it.';

  @override
  String get badgeCustomPick => 'Choose an image';

  @override
  String get badgeCustomChange => 'Change image';

  @override
  String get badgeCustomCr80Auto =>
      'No image for cards: automatic layout from the A6 image (cropped).';

  @override
  String get badgeCustomPickCr80 => 'Import an image for cards';

  @override
  String get badgeCustomCr80Reset => 'Back to the automatic layout';

  @override
  String get badgeCustomTips =>
      'Drag an element to move it, and its handle to resize it. Recommended size: portrait A6 1240 × 1748 pixels, card 638 × 1011 pixels.';

  @override
  String get badgeCustomElements => 'Elements shown';

  @override
  String get badgeCustomSelectHint =>
      'Tap an element on the badge to adjust it.';

  @override
  String badgeCustomSettingsOf(String name) {
    return 'Settings: $name';
  }

  @override
  String get badgeCustomColor => 'Text colour';

  @override
  String get badgeCustomColorAuto => 'Auto';

  @override
  String get badgeCustomColorNight => 'Night';

  @override
  String get badgeCustomColorWhite => 'White';

  @override
  String get badgeCustomColorCategory => 'Category';

  @override
  String get badgeCustomColorAutoHint =>
      'Auto: night blue or white, whichever reads best on your image.';

  @override
  String get badgeCustomSizeAuto => 'Automatic size';

  @override
  String get badgeCustomSizeAutoHint =>
      'The text fills its frame and shrinks if it is long.';

  @override
  String get badgeCustomSize => 'Text size';

  @override
  String get badgeCustomAlign => 'Alignment';

  @override
  String get badgeCustomAlignStart => 'Left';

  @override
  String get badgeCustomAlignCenter => 'Centre';

  @override
  String get badgeCustomAlignEnd => 'Right';

  @override
  String get badgeCustomShape => 'Photo frame';

  @override
  String get badgeCustomShapeRounded => 'Rounded';

  @override
  String get badgeCustomShapeRound => 'Round';

  @override
  String get badgeCustomQrHint =>
      'The QR code stays square, on a white background, and at least 3 cm wide.';

  @override
  String get badgeCustomHiddenField =>
      'Hidden in “Details shown”: it won\'t appear on badges.';

  @override
  String get badgeCustomBand => 'Automatic band';

  @override
  String get badgeCustomBandHint =>
      'A strip in the category colour at the top: the category stays recognisable even when one image is used for all.';

  @override
  String get badgeCustomSave => 'Save my design';

  @override
  String get badgeCustomPlacedQr =>
      'Image imported: the QR code sits in the largest light area. Adjust the elements if needed.';

  @override
  String get badgeCustomPlaced =>
      'Image imported: elements are in their usual places. Adjust them on your image.';

  @override
  String get badgeCustomErrorFormatA6 =>
      'This image isn\'t portrait A6 (105 × 148 mm). Crop it, for example to 1240 × 1748 pixels.';

  @override
  String get badgeCustomErrorFormatCr80 =>
      'This image isn\'t a portrait card (54 × 85.6 mm). Crop it, for example to 638 × 1011 pixels.';

  @override
  String badgeCustomErrorResolution(int minWidth) {
    final intl.NumberFormat minWidthNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String minWidthString = minWidthNumberFormat.format(minWidth);

    return 'Image too small: at least $minWidthString pixels wide for sharp printing.';
  }

  @override
  String get badgeCustomErrorTooLarge => 'Image too large: 5 MB maximum.';

  @override
  String get badgeCustomErrorUnreadable =>
      'This image can\'t be read. Choose a PNG or JPG file.';

  @override
  String get badgeCustomErrorFormat =>
      'The image doesn\'t match the badge format (A6 or portrait card).';

  @override
  String get badgeErrorDesignInvalid =>
      'Invalid design: the name and QR code must be on the badge, inside the image.';

  @override
  String get badgeErrorDesignImage =>
      'The design image is missing or couldn\'t be uploaded.';

  @override
  String get badgeErrorDesignQr => 'The QR code must be at least 3 cm wide.';

  @override
  String get badgePrintDesignError =>
      'Your design image couldn\'t be loaded. Check the connection and try again.';

  @override
  String get badgeCustomLeaveTitle => 'Leave without saving?';

  @override
  String get badgeCustomLeaveBody => 'Changes to your design will be lost.';

  @override
  String get badgeCustomLeave => 'Leave';

  @override
  String get badgeElementPhoto => 'Photo';

  @override
  String get badgeElementName => 'Name';

  @override
  String get badgeElementJob => 'Role';

  @override
  String get badgeElementCompany => 'Company';

  @override
  String get badgeElementCategory => 'Category';

  @override
  String get badgeElementValidity => 'Validity';

  @override
  String get badgeElementNumber => 'No.';

  @override
  String get badgeElementEvent => 'Event';

  @override
  String get badgeElementLogo => 'Logo';

  @override
  String get badgeElementQr => 'QR code';

  @override
  String get badgeCustomResizeHandle => 'Resize';

  @override
  String get badgeErrorDesignResolution =>
      'Image too small for sharp printing.';

  @override
  String printLayoutPortrait(int columns) {
    String _temp0 = intl.Intl.pluralLogic(
      columns,
      locale: localeName,
      other: '$columns columns',
      one: '1 column',
    );
    return '$_temp0, portrait sheet';
  }

  @override
  String printLayoutLandscape(int columns) {
    String _temp0 = intl.Intl.pluralLogic(
      columns,
      locale: localeName,
      other: '$columns columns',
      one: '1 column',
    );
    return '$_temp0, landscape sheet';
  }

  @override
  String printQrWarning(double size) {
    final intl.NumberFormat sizeNumberFormat =
        intl.NumberFormat.decimalPatternDigits(
          locale: localeName,
          decimalDigits: 1,
        );
    final String sizeString = sizeNumberFormat.format(size);

    return '$sizeString cm QR code. It can still be scanned. Print at normal quality or better, without ink-saving mode, and check that the QR code is sharp on the first sheet.';
  }

  @override
  String get printQrTooSmall =>
      'QR code too small for this design: choose fewer tickets per sheet.';

  @override
  String ticketFormulaDefault(String structure) {
    return '$structure is pleased to invite you to';
  }

  @override
  String get ticketPersonalNotice => 'Strictly personal';

  @override
  String ticketEntriesCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count entries',
      one: 'Valid for 1 entry',
    );
    return '$_temp0';
  }

  @override
  String get ticketEntriesPerDay => '1 entry per day';

  @override
  String get ticketFieldsTitle => 'Details shown';

  @override
  String get ticketFieldsScopeTickets => 'On the event\'s tickets';

  @override
  String get ticketFieldsScopeInvitations => 'On the event\'s invitations';

  @override
  String ticketFieldsScopeCategory(String name) {
    return '“$name” category';
  }

  @override
  String get ticketFieldsInherit => 'Same as the event';

  @override
  String get ticketFieldsInheritHint =>
      'Turn off to choose the details for this category.';

  @override
  String get ticketFieldsAlways =>
      'Always shown: event title, Tikéo logo and QR code.';

  @override
  String get ticketFieldsCustomHint =>
      'Imported design: only the name, number and reference are placed on your image.';

  @override
  String get ticketFieldsInImage => 'Already in your image';

  @override
  String get ticketFieldsPriceHint =>
      'The category\'s indicative price, left out if not set.';

  @override
  String get ticketFieldsFreeTextLabel => 'Note text';

  @override
  String get ticketFieldsFreeTextHint => 'Dress code, programme, contact…';

  @override
  String get ticketFieldsFormulaLabel => 'Wording';

  @override
  String ticketFieldsFormulaHint(String token) {
    return '$token is replaced by the organisation\'s name.';
  }

  @override
  String get ticketFieldsWarnCategory =>
      'The category name helps at the entrance: we recommend keeping it.';

  @override
  String get ticketFieldsWarnReference =>
      'The reference helps find the ticket if the QR code is damaged: we recommend keeping it.';

  @override
  String get ticketFieldsSave => 'Save';

  @override
  String get ticketFieldsSaved => 'Details shown saved.';

  @override
  String get ticketFieldsTextTooLong =>
      'Text too long: 80 characters at most for the note, 120 for the wording.';

  @override
  String get ticketFieldsLoadError => 'Couldn\'t load the details shown.';

  @override
  String get templatesFieldsTitle => 'Details shown';

  @override
  String get templatesFieldsHint =>
      'Choose what appears on tickets and invitations. Each category can differ.';

  @override
  String get templatesFieldsTickets => 'On tickets';

  @override
  String get templatesFieldsInvitations => 'On invitations';

  @override
  String get templatesFieldsOwn => 'Details shown specific to this category';

  @override
  String get templateFields => 'Details shown';

  @override
  String get ticketFieldPhoto => 'Event photo';

  @override
  String get invitationFieldPhoto => 'Event poster';

  @override
  String get ticketFieldTagline => 'Tagline';

  @override
  String get ticketFieldDatetime => 'Date and time';

  @override
  String get ticketFieldVenue => 'Venue and city';

  @override
  String get ticketFieldCategoryName => 'Category name';

  @override
  String get ticketFieldPrice => 'Price';

  @override
  String get ticketFieldHolder => 'Holder\'s name';

  @override
  String get invitationFieldHolder => 'Guest\'s name';

  @override
  String get ticketFieldOrgLogo => 'Organisation logo';

  @override
  String get ticketFieldOrgName => 'Organisation name';

  @override
  String get ticketFieldScanHere => '“Scan here”';

  @override
  String get ticketFieldNumber => 'Number';

  @override
  String get ticketFieldReference => 'Reference';

  @override
  String get ticketFieldPersonalNotice => '“Strictly personal”';

  @override
  String get ticketFieldFreeText => 'Free note';

  @override
  String get ticketFieldFormula => 'Invitation wording';

  @override
  String get ticketFieldEntries => 'Number of entries';

  @override
  String get ticketFieldInvitationMention => '“INVITATION” label';

  @override
  String get auditTicketFieldsUpdated => 'Details shown changed';

  @override
  String get invitationGuestLabel => 'Addressed to';

  @override
  String get invitationCardMention => 'INVITATION CARD';

  @override
  String invitationFormulaOfficial(String structure) {
    return '$structure is honoured to invite you to';
  }

  @override
  String get invitationDateLabel => 'Date:';

  @override
  String get invitationPlaceLabel => 'Venue:';

  @override
  String get invitationDesign1 => 'Elegance';

  @override
  String get invitationDesign2 => 'Starry night';

  @override
  String get invitationDesign3 => 'Black and gold gala';

  @override
  String get invitationDesign4 => 'Faso Dan Fani';

  @override
  String get invitationDesign5 => 'Floral';

  @override
  String get invitationDesign6 => 'Modern';

  @override
  String get invitationDesign7 => 'Official';

  @override
  String get invitationDesign8 => 'Photo';

  @override
  String get ticketFormatBand => 'Strip';

  @override
  String get ticketFormatCardLandscape => 'Landscape card';

  @override
  String get ticketFormatCardPortrait => 'Portrait card';

  @override
  String get ticketFormatCardHint => 'A6 card (148 × 105 mm), 4 per A4 sheet';

  @override
  String get ticketFormatBandHint => 'Like a ticket, 2 to 8 per A4 sheet';

  @override
  String invitationTemplatesTitle(String category) {
    return 'Invitation design · $category';
  }

  @override
  String get invitationFormatSection => 'Format';

  @override
  String get invitationDesignsSection => 'Invitation designs';

  @override
  String get invitationDesignsHint =>
      'Preview with your event and a sample guest.';

  @override
  String get invitationUseTicketTheme => 'Use a ticket theme';

  @override
  String get invitationUseTicketThemeHint =>
      'The 12 ticket themes, with the word “Invitation”.';

  @override
  String get invitationBackToDesigns => 'Back to invitation designs';

  @override
  String get invitationSampleGuest => 'Awa Ouédraogo';

  @override
  String templatesInvitationChosen(String name, String format) {
    return 'Invitation design: $name · $format';
  }

  @override
  String get templateCopyInvitationsOnly =>
      'An invitation design can only be used by invitation categories.';

  @override
  String get printCardsPerSheet =>
      'Invitation cards: 4 per A4 sheet, actual size (A6).';

  @override
  String printCardsOnly(int count, int sheets) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);
    final intl.NumberFormat sheetsNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String sheetsString = sheetsNumberFormat.format(sheets);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString invitation cards',
      one: '1 invitation card',
    );
    String _temp1 = intl.Intl.pluralLogic(
      sheets,
      locale: localeName,
      other: '$sheetsString A4 sheets',
      one: '1 A4 sheet',
    );
    return '$_temp0 at actual size, on $_temp1.';
  }

  @override
  String printCardsApart(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'The $countString invitation cards are printed',
      one: 'The invitation card is printed',
    );
    return '$_temp0 at actual size, on separate sheets.';
  }

  @override
  String get printCardsHint =>
      'Cut along the marks. Print at 100%, without fitting to the page.';

  @override
  String get invitationImport => 'Import my design';

  @override
  String get invitationImportHint =>
      'PNG or JPG, in the proportions you like (at least 400 px on the long side). You then choose the printed size: A6 (4 per sheet), A5 (2) or A4 (1). The title, date and venue are in your image; Tikéo adds the QR code, the guest\'s name and the number.';

  @override
  String get invitationImportFormatError =>
      'Image refused: it needs at least 400 px on the long side and proportions between 1:4 and 4:1.';

  @override
  String invitationImportDetected(String format) {
    return 'Suggested size: $format. You can change it, then place the QR code, the guest\'s name and the number.';
  }

  @override
  String invitationCustomChosen(String format) {
    return 'My design · $format';
  }

  @override
  String get invitationCustomAdjust => 'Place the elements';

  @override
  String templatesInvitationCustom(String format) {
    return 'Imported invitation design · $format';
  }

  @override
  String get placementInvitationHelp =>
      'Drag the QR code, the number and the guest\'s name. Pinch the QR code or use the slider to change its size.';

  @override
  String get placementGuestSection => 'Guest\'s name';

  @override
  String get placementNumberSection => 'Number and reference';

  @override
  String get placementColorAuto => 'Auto';

  @override
  String get placementColorNuit => 'Navy';

  @override
  String get placementColorWhite => 'White';

  @override
  String get placementColorGold => 'Gold';

  @override
  String get placementFontSimple => 'Simple';

  @override
  String get placementFontElegant => 'Elegant';

  @override
  String get placementFontScript => 'Handwritten';

  @override
  String placementQrPrinted(String size) {
    return 'Printed QR code: $size cm';
  }

  @override
  String get placementMinCard =>
      'Minimum size reached: the QR code must be at least 2.5 cm when printed to stay readable at the door.';

  @override
  String get placementPrintSection => 'Printed size';

  @override
  String get printSizeA6 => 'A6 · 4 per sheet';

  @override
  String get printSizeA5 => 'A5 · 2 per sheet';

  @override
  String get printSizeA4 => 'A4 · 1 per sheet';

  @override
  String get printSizeBand => 'Strip · like a ticket';

  @override
  String get cardOrientationLandscape => 'landscape';

  @override
  String get cardOrientationPortrait => 'portrait';

  @override
  String printNameCard(String size, String orientation) {
    return '$size $orientation';
  }

  @override
  String placementPrintedSize(String width, String height) {
    return 'Card printed at $width × $height cm, without distorting your image.';
  }

  @override
  String get placementPrintedBand =>
      'Strip printed like a ticket, 2 to 8 per sheet.';

  @override
  String get placementResolutionWarning =>
      'The image is a little small for this size: the print may lack sharpness. Choose a smaller size or a larger image.';
}
