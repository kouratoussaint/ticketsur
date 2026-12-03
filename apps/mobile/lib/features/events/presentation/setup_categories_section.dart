// Partie de `event_setup_sections.dart` (découpage du lot 4-9) :
// section des catégories.
part of 'event_setup_sections.dart';

/// « Billetterie et accès » (ADR 0069) : catégories de tickets, catégories
/// d'invitations et catégories de badges d'un événement, puis les modèles et
/// designs.
class CategoriesSection extends ConsumerWidget {
  const new({required this.event, super.key});

  final TicketEvent event;

  Future<void> _openSheet(
    BuildContext context,
    WidgetRef ref, {
    TicketCategory? category,
    bool invitation = false,
  }) async {
    final l10n = context.l10n;
    final controller = ref.read(categoriesProvider(event.id).notifier);
    final toast = Toaster.of(context);
    final result = await showSetupSheet(
      context,
      title: category == null ? l10n.categoryNewTitle : l10n.categoryEditTitle,
      nameLabel: l10n.categoryNameLabel,
      nameHint: l10n.categoryNameHint,
      initialName: category?.name ?? '',
      withCapacity: true,
      initialCapacity: category?.capacity,
      initialInvitation: category?.isInvitation ?? invitation,
      withPrice: true,
      initialPrice: category?.indicativePrice,
      withEntries: true,
      initialEntryPolicy: category?.entryPolicy ?? EntryPolicy.single,
      initialMaxEntries: category?.maxEntries,
      // Règle figée dès qu'un ticket de la catégorie est entré.
      entriesLocked: (category?.redeemed ?? 0) > 0,
      submitLabel: category == null ? l10n.setupAdd : l10n.setupSave,
      onSubmit: (values) => category == null
          ? controller.create(
              values.name,
              values.capacity,
              isInvitation: values.invitation,
              price: values.price,
              entryPolicy: values.entryPolicy,
              maxEntries: values.maxEntries,
            )
          : controller.edit(
              category.id,
              values.name,
              values.capacity,
              isInvitation: values.invitation,
              price: values.price,
              previousPrice: category.indicativePrice,
              entryPolicy: values.entryPolicy,
              maxEntries: values.maxEntries,
              previousPolicy: category.entryPolicy,
              previousMax: category.maxEntries,
            ),
      onDelete: category == null ? null : () => controller.delete(category.id),
      deleteTitle: l10n.categoryDeleteTitle,
      deleteBody: category == null
          ? null
          : l10n.categoryDeleteBody(category.name),
    );
    if (result == null) return;
    toast.success(
      result == SetupSheetResult.deleted
          ? l10n.categoryDeleted
          : l10n.categorySaved,
    );
  }

  /// Catégorie de badges (création ou modification), puis relecture.
  Future<void> _openBadgeSheet(
    BuildContext context,
    WidgetRef ref,
    BadgeSetup setup, [
    BadgeCategory? category,
  ]) async {
    final saved = await showBadgeCategorySheet(
      context,
      event: event,
      setup: setup,
      category: category,
    );
    if (saved ?? false) refreshBadges(ref, event.id);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final categories = ref.watch(categoriesProvider(event.id));
    final badgeSetup = ref.watch(badgeSetupProvider(event.id)).value;
    final editable = isConfigurable(event);
    final badgesEditable = badgesWritable(event);
    final tickets = [
      for (final c in categories.value ?? const <TicketCategory>[])
        if (!c.isInvitation) c,
    ];
    final invitations = [
      for (final c in categories.value ?? const <TicketCategory>[])
        if (c.isInvitation) c,
    ];
    Widget hint(String text, {Key? key}) => Padding(
      padding: const EdgeInsets.fromLTRB(
        TicketSurSpacing.md,
        0,
        TicketSurSpacing.md,
        TicketSurSpacing.xs,
      ),
      child: Text(key: key, text, style: theme.textTheme.bodySmall),
    );
    final ticketGroups = switch (categories) {
      AsyncError() => _SectionMessage(
        key: const ValueKey('error'),
        text: l10n.setupLoadError,
        onRetry: () => ref.invalidate(categoriesProvider(event.id)),
      ),
      AsyncData(:final value) => Column(
        key: const ValueKey('categories'),
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _GroupHeader(
            title: l10n.ticketsVoletTickets,
            icon: Icons.confirmation_number_rounded,
            addKey: const Key('category-add'),
            onAdd: editable ? () => unawaited(_openSheet(context, ref)) : null,
          ),
          if (tickets.isEmpty)
            hint(
              value.isEmpty ? l10n.categoriesEmpty : l10n.ticketingNoTickets,
              key: const Key('categories-empty'),
            ),
          for (final category in tickets)
            _CategoryTile(
              key: Key('category-${category.id}'),
              category: category,
              onTap: editable
                  ? () =>
                        unawaited(_openSheet(context, ref, category: category))
                  : null,
            ),
          _GroupHeader(
            title: l10n.ticketsVoletInvitations,
            icon: Icons.card_giftcard_rounded,
            addKey: const Key('category-add-invitation'),
            onAdd: editable
                ? () => unawaited(_openSheet(context, ref, invitation: true))
                : null,
          ),
          if (invitations.isEmpty)
            hint(
              l10n.ticketingNoInvitations,
              key: const Key('categories-no-invitation'),
            ),
          for (final category in invitations)
            _CategoryTile(
              key: Key('category-${category.id}'),
              category: category,
              onTap: editable
                  ? () =>
                        unawaited(_openSheet(context, ref, category: category))
                  : null,
            ),
        ],
      ),
      _ => const Padding(
        key: ValueKey('loading'),
        padding: EdgeInsets.all(TicketSurSpacing.md),
        child: Center(child: CircularProgressIndicator()),
      ),
    };
    final issued = [
      ...tickets,
      ...invitations,
    ].fold(0, (sum, c) => sum + c.issued);
    return TikeoCard(
      key: const Key('categories-section'),
      padding: const EdgeInsets.only(bottom: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _SectionHeader(
            title: l10n.ticketingTitle,
            icon: Icons.confirmation_number_rounded,
            tint: context.tints.blue,
          ),
          MotionSize(alignment: Alignment.topCenter, child: ticketGroups),
          // Badges d'accès : leurs catégories ici, leur liste dans l'onglet
          // Tickets (volet Badges).
          _GroupHeader(
            title: l10n.badgesTitle,
            icon: Icons.badge_rounded,
            addKey: const Key('category-add-badge'),
            onAdd: badgesEditable && badgeSetup != null
                ? () => unawaited(_openBadgeSheet(context, ref, badgeSetup))
                : null,
          ),
          if (badgeSetup != null && badgeSetup.categories.isEmpty)
            hint(l10n.ticketingNoBadges, key: const Key('categories-no-badge')),
          for (final category
              in badgeSetup?.categories ?? const <BadgeCategory>[])
            _BadgeCategoryTile(
              key: Key('event-badge-category-${category.id}'),
              category: category,
              setup: badgeSetup!,
              onTap: badgesEditable
                  ? () => unawaited(
                      _openBadgeSheet(context, ref, badgeSetup, category),
                    )
                  : null,
            ),
          if (badgeSetup != null && badgeSetup.categories.isNotEmpty)
            Align(
              alignment: Alignment.centerLeft,
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: TicketSurSpacing.xs,
                ),
                child: TextButton.icon(
                  key: const Key('event-badges'),
                  onPressed: () => openTicketsVolet(
                    context,
                    ref,
                    event.id,
                    TicketsVolet.badges,
                  ),
                  icon: const Icon(Icons.badge_rounded),
                  label: Text(l10n.ticketingSeeBadges),
                ),
              ),
            ),
          const Divider(height: 16),
          ListTile(
            key: const Key('categories-templates'),
            leading: const Icon(Icons.style_rounded),
            title: Text(l10n.templatesAndDesignsTitle),
            subtitle: Text(l10n.templatesAndDesignsHint),
            trailing: const Icon(Icons.chevron_right_rounded),
            onTap: () =>
                unawaited(context.push(AppRoutes.ticketTemplates(event.id))),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(
              TicketSurSpacing.md,
              0,
              TicketSurSpacing.md,
              TicketSurSpacing.sm,
            ),
            child: AnimatedCount(
              value: issued,
              builder: (context, shown) => Text(
                event.capacity == null
                    ? l10n.categoriesTotalUnlimited(shown)
                    : l10n.categoriesTotal(shown, event.capacity!),
                key: const Key('categories-total'),
                style: theme.textTheme.bodySmall,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Titre d'un groupe de catégories, avec « Ajouter ».
class _GroupHeader extends StatelessWidget {
  const new({
    required this.title,
    required this.icon,
    required this.addKey,
    this.onAdd,
  });

  final String title;
  final IconData icon;
  final Key addKey;
  final VoidCallback? onAdd;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        TicketSurSpacing.md,
        TicketSurSpacing.sm,
        TicketSurSpacing.xs,
        0,
      ),
      child: Row(
        children: [
          Icon(icon, size: 18, color: theme.colorScheme.onSurfaceVariant),
          const SizedBox(width: TicketSurSpacing.xs),
          Expanded(
            child: Text(
              title,
              style: theme.textTheme.titleSmall?.copyWith(
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
          if (onAdd != null)
            TextButton.icon(
              key: addKey,
              onPressed: onAdd,
              icon: const Icon(Icons.add_rounded),
              label: Text(context.l10n.setupAdd),
            ),
        ],
      ),
    );
  }
}

/// Catégorie de badges : sa couleur, son nombre de badges, sa validité.
class _BadgeCategoryTile extends StatelessWidget {
  const new({
    required this.category,
    required this.setup,
    this.onTap,
    super.key,
  });

  final BadgeCategory category;
  final BadgeSetup setup;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: TicketSurSpacing.md,
          vertical: TicketSurSpacing.sm,
        ),
        child: Row(
          children: [
            CircleAvatar(
              radius: 9,
              backgroundColor: badgeColor(category.color),
            ),
            const SizedBox(width: TicketSurSpacing.sm),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(category.name, style: theme.textTheme.titleSmall),
                  Text(
                    [
                      badgeValidityLabel(
                        l10n,
                        category.validFrom ?? setup.eventFrom,
                        category.validUntil ?? setup.eventUntil,
                      ),
                      if (category.photoRequired) l10n.ticketingPhotoRequired,
                    ].join(' · '),
                    style: theme.textTheme.bodySmall,
                  ),
                ],
              ),
            ),
            const SizedBox(width: TicketSurSpacing.xs),
            Flexible(
              child: Text(
                l10n.ticketingBadgeCount(category.badges),
                textAlign: TextAlign.end,
                style: theme.textTheme.labelMedium,
              ),
            ),
            if (onTap != null)
              Icon(
                Icons.chevron_right_rounded,
                color: theme.colorScheme.onSurfaceVariant,
              ),
          ],
        ),
      ),
    );
  }
}

class _CategoryTile extends StatelessWidget {
  const new({required this.category, this.onTap, super.key});

  final TicketCategory category;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final fill = category.fill;
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: TicketSurSpacing.md,
          vertical: TicketSurSpacing.sm,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                _CategoryIcon(category: category),
                const SizedBox(width: TicketSurSpacing.sm),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(category.name, style: theme.textTheme.titleSmall),
                      if (category.isInvitation)
                        Text(
                          l10n.categoryInvitationBadge,
                          key: Key('category-invitation-${category.id}'),
                          style: theme.textTheme.labelSmall?.copyWith(
                            color: context.palette.accentText,
                          ),
                        ),
                      if (passBadge(l10n, category) case final badge?)
                        Text(
                          badge,
                          key: Key('category-pass-${category.id}'),
                          style: theme.textTheme.labelSmall?.copyWith(
                            color: context.palette.accentText,
                          ),
                        ),
                    ],
                  ),
                ),
                const SizedBox(width: TicketSurSpacing.xs),
                Flexible(
                  child: Text(
                    category.capacity == null
                        ? l10n.categoryNoQuota
                        : l10n.categoryQuota(category.capacity!),
                    textAlign: TextAlign.end,
                    style: theme.textTheme.labelMedium,
                  ),
                ),
                if (onTap != null)
                  Icon(
                    Icons.chevron_right_rounded,
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
              ],
            ),
            const SizedBox(height: TicketSurSpacing.xs),
            if (fill != null)
              TweenAnimationBuilder<double>(
                tween: Tween(begin: 0, end: fill),
                duration: TicketSurMotion.reduced(context)
                    ? Duration.zero
                    : TicketSurMotion.page,
                curve: TicketSurMotion.standard,
                builder: (context, value, _) => ClipRRect(
                  borderRadius: BorderRadius.circular(4),
                  child: LinearProgressIndicator(value: value, minHeight: 6),
                ),
              ),
            const SizedBox(height: TicketSurSpacing.xxs),
            Text(
              l10n.categoryCounts(category.issued, category.redeemed),
              style: theme.textTheme.bodySmall,
            ),
          ],
        ),
      ),
    );
  }
}

/// Mention « pass » d'une catégorie à plusieurs entrées, `null` sinon.
String? passBadge(AppLocalizations l10n, TicketCategory category) =>
    switch (category.entryPolicy) {
      EntryPolicy.single => null,
      EntryPolicy.perDay => l10n.categoryPassDaily,
      EntryPolicy.limited => l10n.categoryPassEntries(
        category.maxEntries ?? minPassEntries,
      ),
    };

// ---------------------------------------------------------------------------
// Portes (S21, EVT-04)
// ---------------------------------------------------------------------------

/// Rond de la catégorie : VIP dorée, invitations saumon, sinon bleue.
class _CategoryIcon extends StatelessWidget {
  const new({required this.category});

  final TicketCategory category;

  @override
  Widget build(BuildContext context) {
    final tints = context.tints;
    final vip = category.name.toUpperCase().contains('VIP');
    final (tint, icon) = category.isInvitation
        ? (tints.salmon, Icons.card_giftcard_rounded)
        : vip
        ? (tints.vip, Icons.workspace_premium_rounded)
        : (tints.blue, Icons.confirmation_number_rounded);
    return CircleAvatar(
      radius: 20,
      backgroundColor: tint.background,
      child: Icon(icon, size: 20, color: tint.icon),
    );
  }
}
