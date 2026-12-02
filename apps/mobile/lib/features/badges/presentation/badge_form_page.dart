import 'dart:async';
import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ticketsur/app/navigation.dart';
import 'package:ticketsur/app/routes.dart';
import 'package:ticketsur/design_system/components/controls.dart';
import 'package:ticketsur/design_system/components/hero_header.dart';
import 'package:ticketsur/design_system/ticketsur_spacing.dart';
import 'package:ticketsur/design_system/tikeo_tints.dart';
import 'package:ticketsur/design_system/widgets/toaster.dart';
import 'package:ticketsur/features/badges/application/badge_photo.dart';
import 'package:ticketsur/features/badges/application/badge_providers.dart';
import 'package:ticketsur/features/badges/domain/badge.dart';
import 'package:ticketsur/features/badges/presentation/badge_photo_crop_page.dart';
import 'package:ticketsur/features/badges/presentation/badge_widgets.dart';
import 'package:ticketsur/features/events/application/event_providers.dart';
import 'package:ticketsur/features/events/domain/event.dart';
import 'package:ticketsur/features/events/presentation/image_source_sheet.dart';
import 'package:ticketsur/features/tickets/domain/ticket_holder.dart';
import 'package:ticketsur/l10n/l10n.dart';

final RegExp _phonePattern = RegExp(r'^\+[1-9][0-9]{7,14}$');

/// B3 · Créer un badge ([badgeId] null) ou le modifier : catégorie, photo
/// (prise ou importée, cadrée), nom, fonction, société, téléphone, validité.
class BadgeFormPage extends ConsumerWidget {
  const new({required this.eventId, this.badgeId, super.key});

  final String eventId;
  final String? badgeId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final event = ref.watch(eventByIdProvider(eventId));
    final setup = ref.watch(badgeSetupProvider(eventId)).value;
    final badges = ref.watch(eventBadgesProvider(eventId)).value;
    final badge = badgeId == null
        ? null
        : badges?.where((b) => b.id == badgeId).firstOrNull;
    final title = badgeId == null
        ? l10n.badgeFormNewTitle
        : l10n.badgeFormEditTitle;
    final ready =
        event != null && setup != null && (badgeId == null || badge != null);
    return Scaffold(
      appBar: TikeoAppBar(title: Text(title)),
      body: ready
          ? _Form(
              key: ValueKey('badge-form-${badge?.id ?? 'new'}'),
              event: event,
              setup: setup,
              badge: badge,
            )
          : const Center(child: CircularProgressIndicator()),
    );
  }
}

class _Form extends ConsumerStatefulWidget {
  const new({
    required this.event,
    required this.setup,
    required this.badge,
    super.key,
  });

  final TicketEvent event;
  final BadgeSetup setup;
  final AccessBadge? badge;

  @override
  ConsumerState<_Form> createState() => _FormState();
}

class _FormState extends ConsumerState<_Form> {
  final _formKey = GlobalKey<FormState>();
  late final _name = TextEditingController(text: widget.badge?.holderName);
  late final _job = TextEditingController(text: widget.badge?.jobTitle);
  late final _company = TextEditingController(text: widget.badge?.company);
  late final _phone = TextEditingController(text: widget.badge?.phone);
  late String? _categoryId =
      widget.badge?.categoryId ?? widget.setup.categories.firstOrNull?.id;
  late bool _wholeEvent =
      widget.badge?.validFrom == null && widget.badge?.validUntil == null;
  late BadgeDay _from = widget.badge?.validFrom ?? widget.setup.eventFrom;
  late BadgeDay _until = widget.badge?.validUntil ?? widget.setup.eventUntil;
  BadgePhoto? _photo;
  bool _removePhoto = false;
  bool _preparing = false;
  bool _busy = false;
  String? _error;

  bool get _editing => widget.badge != null;

  BadgeCategory? get _category =>
      _categoryId == null ? null : widget.setup.category(_categoryId!);

  bool get _hasPhoto =>
      _photo != null || (!_removePhoto && widget.badge?.photoPath != null);

  @override
  void initState() {
    super.initState();
    // Nouveau badge : validité par défaut de la catégorie.
    if (!_editing) _applyCategoryValidity();
  }

  void _applyCategoryValidity() {
    final category = _category;
    _wholeEvent = category?.validFrom == null && category?.validUntil == null;
    _from = category?.validFrom ?? widget.setup.eventFrom;
    _until = category?.validUntil ?? widget.setup.eventUntil;
  }

  @override
  void dispose() {
    _name.dispose();
    _job.dispose();
    _company.dispose();
    _phone.dispose();
    super.dispose();
  }

  Future<void> _choosePhoto() async {
    final l10n = context.l10n;
    final toast = Toaster.of(context);
    final navigator = Navigator.of(context);
    final source = await showImageSourceSheet(context);
    if (source == null || !mounted) return;
    final Uint8List bytes;
    try {
      final picked = await ref.read(badgePhotoPickerProvider)(source);
      if (picked == null) return;
      bytes = picked.bytes;
    } on Object {
      toast.error(l10n.badgeErrorPhoto);
      return;
    }
    if (!mounted) return;
    final crop = await navigator.push<BadgeCrop>(
      MaterialPageRoute(builder: (_) => BadgePhotoCropPage(bytes: bytes)),
    );
    if (crop == null || !mounted) return;
    setState(() => _preparing = true);
    try {
      final photo = await ref.read(badgePhotoPreparerProvider)(bytes, crop);
      if (mounted) {
        setState(() {
          _photo = photo;
          _removePhoto = false;
        });
      }
    } on Object {
      toast.error(l10n.badgeErrorPhoto);
    } finally {
      if (mounted) setState(() => _preparing = false);
    }
  }

  Future<void> _pickDay({required bool from}) async {
    final picked = await showDatePicker(
      context: context,
      initialDate: (from ? _from : _until).date,
      firstDate: widget.setup.eventFrom.date,
      lastDate: widget.setup.eventUntil.date,
    );
    if (picked == null) return;
    setState(() {
      final day = BadgeDay.of(picked);
      if (from) {
        _from = day;
        if (_until.compareTo(day) < 0) _until = day;
      } else {
        _until = day;
        if (_from.compareTo(day) > 0) _from = day;
      }
    });
  }

  String? _text(TextEditingController controller) =>
      normalizeHolderText(controller.text);

  Future<void> _submit() async {
    final l10n = context.l10n;
    final toast = Toaster.of(context);
    if (_busy || _preparing) return;
    if (!(_formKey.currentState?.validate() ?? false)) return;
    final category = _category;
    if (category == null) {
      setState(() => _error = l10n.badgeErrorCategoryNotFound);
      return;
    }
    if (category.photoRequired && !_hasPhoto) {
      setState(() => _error = l10n.badgeErrorPhotoRequired);
      return;
    }
    FocusManager.instance.primaryFocus?.unfocus();
    setState(() {
      _busy = true;
      _error = null;
    });
    final repository = ref.read(badgeRepositoryProvider);
    final event = widget.event;
    try {
      String? photoPath;
      if (_photo case final photo?) {
        photoPath = await repository.uploadPhoto(
          organizationId: event.organizationId,
          eventId: event.id,
          photo: photo,
        );
      }
      final from = _wholeEvent ? null : _from;
      final until = _wholeEvent ? null : _until;
      if (widget.badge case final badge?) {
        final changes = <String, Object?>{
          if (_text(_name) != badge.holderName) 'holder_name': _text(_name),
          if (_text(_job) != badge.jobTitle) 'job_title': _text(_job),
          if (_text(_company) != badge.company) 'company': _text(_company),
          if (normalizePhone(_phone.text) != badge.phone)
            'phone': normalizePhone(_phone.text),
          if (category.id != badge.categoryId) 'category_id': category.id,
          if (from != badge.validFrom) 'valid_from': from?.wire,
          if (until != badge.validUntil) 'valid_until': until?.wire,
        };
        if (changes.isNotEmpty) await repository.update(badge.id, changes);
        if (photoPath != null || _removePhoto) {
          await repository.setPhoto(badge.id, photoPath);
        }
        toast.success(l10n.badgeSaved, key: const Key('badge-saved'));
      } else {
        final created = await repository.create(event.id, [
          BadgeDraft(
            categoryId: category.id,
            holderName: _text(_name) ?? '',
            jobTitle: _text(_job),
            company: _text(_company),
            phone: normalizePhone(_phone.text),
            photoPath: photoPath,
            validFrom: from,
            validUntil: until,
          ),
        ]);
        toast.success(
          l10n.badgeCreated(created.single.number),
          key: const Key('badge-created'),
        );
      }
      refreshBadges(ref, event.id);
      if (mounted) context.popOr(AppRoutes.badges(event.id));
    } on BadgeFailure catch (failure) {
      if (mounted) {
        setState(() => _error = badgeFailureMessage(l10n, failure));
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final category = _category;
    final badge = widget.badge;
    return Form(
      key: _formKey,
      child: SingleChildScrollView(
        key: const Key('badge-form'),
        padding: const EdgeInsets.all(TicketSurSpacing.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(widget.event.title, style: theme.textTheme.bodyMedium),
            const SizedBox(height: TicketSurSpacing.sm),
            Text(l10n.badgeFormCategory, style: theme.textTheme.titleSmall),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final c in widget.setup.categories)
                  ChoiceChip(
                    key: Key('badge-form-category-${c.id}'),
                    avatar: CircleAvatar(
                      backgroundColor: badgeColor(c.color),
                      radius: 7,
                    ),
                    label: Text(c.name),
                    selected: c.id == _categoryId,
                    onSelected: (_) => setState(() {
                      _categoryId = c.id;
                      if (!_editing) _applyCategoryValidity();
                    }),
                  ),
              ],
            ),
            const SizedBox(height: TicketSurSpacing.md),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                BadgeAvatar(
                  key: const Key('badge-form-photo-preview'),
                  badge: _removePhoto ? null : badge,
                  category: category,
                  width: 84,
                  bytes: _photo?.bytes,
                ),
                const SizedBox(width: TicketSurSpacing.md),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        l10n.badgeFormPhoto,
                        style: theme.textTheme.titleSmall,
                      ),
                      const SizedBox(height: 4),
                      Text(
                        category?.photoRequired ?? false
                            ? l10n.badgeFormPhotoRequired
                            : l10n.badgeFormPhotoHint,
                        key: const Key('badge-form-photo-hint'),
                        style: theme.textTheme.bodySmall,
                      ),
                      const SizedBox(height: 8),
                      Wrap(
                        spacing: 8,
                        runSpacing: 4,
                        children: [
                          OutlinedButton.icon(
                            key: const Key('badge-form-photo'),
                            style: OutlinedButton.styleFrom(
                              minimumSize: const Size(0, 44),
                            ),
                            onPressed: _preparing || _busy
                                ? null
                                : () => unawaited(_choosePhoto()),
                            icon: _preparing
                                ? const SizedBox.square(
                                    dimension: 18,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                    ),
                                  )
                                : const Icon(Icons.photo_camera_rounded),
                            label: Text(
                              _hasPhoto
                                  ? l10n.badgeFormPhotoChange
                                  : l10n.badgeFormPhotoAdd,
                            ),
                          ),
                          if (_hasPhoto)
                            TextButton(
                              key: const Key('badge-form-photo-remove'),
                              onPressed: () => setState(() {
                                _photo = null;
                                _removePhoto = true;
                              }),
                              child: Text(l10n.badgeFormPhotoRemove),
                            ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: TicketSurSpacing.md),
            TextFormField(
              key: const Key('badge-form-name'),
              controller: _name,
              textCapitalization: TextCapitalization.words,
              maxLength: 120,
              decoration: InputDecoration(labelText: l10n.badgeFormName),
              validator: (value) => normalizeHolderText(value) == null
                  ? l10n.badgeErrorNameRequired
                  : null,
            ),
            TextFormField(
              key: const Key('badge-form-job'),
              controller: _job,
              textCapitalization: TextCapitalization.sentences,
              maxLength: 80,
              decoration: InputDecoration(
                labelText: l10n.badgeFormJob,
                hintText: l10n.badgeFormJobHint,
              ),
            ),
            TextFormField(
              key: const Key('badge-form-company'),
              controller: _company,
              textCapitalization: TextCapitalization.words,
              maxLength: 80,
              decoration: InputDecoration(labelText: l10n.badgeFormCompany),
            ),
            TextFormField(
              key: const Key('badge-form-phone'),
              controller: _phone,
              keyboardType: TextInputType.phone,
              decoration: InputDecoration(
                labelText: l10n.badgeFormPhone,
                helperText: l10n.badgeFormPhoneHint,
              ),
              validator: (value) {
                final phone = normalizePhone(value);
                return phone == null || _phonePattern.hasMatch(phone)
                    ? null
                    : l10n.badgeErrorPhone;
              },
            ),
            const SizedBox(height: TicketSurSpacing.sm),
            SwitchListTile(
              key: const Key('badge-form-whole-event'),
              contentPadding: EdgeInsets.zero,
              value: _wholeEvent,
              title: Text(l10n.badgeWholeEvent),
              subtitle: Text(
                badgeValidityLabel(
                  l10n,
                  widget.setup.eventFrom,
                  widget.setup.eventUntil,
                ),
              ),
              onChanged: (value) => setState(() => _wholeEvent = value),
            ),
            if (!_wholeEvent)
              BadgeDayRange(
                from: _from,
                until: _until,
                keyPrefix: 'badge-form',
                onPick: (from) => unawaited(_pickDay(from: from)),
              ),
            Text(
              l10n.badgeFormDoors,
              key: const Key('badge-form-doors'),
              style: theme.textTheme.bodySmall?.copyWith(
                color: context.tints.mint.text,
              ),
            ),
            if (_error case final error?) ...[
              const SizedBox(height: TicketSurSpacing.sm),
              Text(
                error,
                key: const Key('badge-form-error'),
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: theme.colorScheme.error,
                ),
              ),
            ],
            const SizedBox(height: TicketSurSpacing.md),
            TikeoPrimaryButton(
              key: const Key('badge-form-submit'),
              label: _editing ? l10n.badgeFormSave : l10n.badgeFormCreate,
              icon: _editing ? Icons.check_rounded : Icons.badge_rounded,
              busy: _busy,
              onPressed: _busy || _preparing
                  ? null
                  : () => unawaited(_submit()),
            ),
          ],
        ),
      ),
    );
  }
}
