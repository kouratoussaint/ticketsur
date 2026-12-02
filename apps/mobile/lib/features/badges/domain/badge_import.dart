import 'package:flutter/foundation.dart' show immutable;
import 'package:ticketsur/features/badges/domain/badge.dart';
import 'package:ticketsur/features/ticket_import/domain/import_plan.dart'
    show ImportColumn, columnForHeader, foldLabel;
import 'package:ticketsur/features/ticket_import/domain/table_reader.dart';
import 'package:ticketsur/features/tickets/domain/ticket_holder.dart';

/// Colonnes reconnues dans une liste de badges.
enum BadgeColumn { name, firstName, job, company, phone, category }

/// Problème bloquant d'une ligne.
enum BadgeRowProblem {
  nameMissing,
  nameTooLong,
  phoneInvalid,
  textTooLong,
  categoryUnknown,
}

/// Ligne du fichier : badge prêt ou problème.
@immutable
final class BadgeImportRow {
  const new({required this.line, this.draft, this.problem, this.categoryLabel});

  /// Numéro de ligne dans le fichier (1 = première ligne).
  final int line;
  final BadgeDraft? draft;
  final BadgeRowProblem? problem;

  /// Catégorie écrite dans le fichier (pour le message d'erreur).
  final String? categoryLabel;
}

/// Plan d'import : lignes prêtes et lignes en erreur.
@immutable
final class BadgeImportPlan {
  const new({required this.rows, required this.columns});

  final List<BadgeImportRow> rows;

  /// Colonnes trouvées (vide : fichier sans données reconnues).
  final Set<BadgeColumn> columns;

  List<BadgeDraft> get drafts => [for (final row in rows) ?row.draft];

  List<BadgeImportRow> get problems => [
    for (final row in rows)
      if (row.problem != null) row,
  ];
}

const Set<String> _jobWords = {
  'fonction',
  'fonctions',
  'poste',
  'role',
  'job',
  'job title',
  'titre',
  'metier',
  'mission',
};

const Set<String> _companyWords = {
  'societe',
  'entreprise',
  'media',
  'medias',
  'organe',
  'organisation',
  'structure',
  'company',
  'employeur',
  'societe ou media',
  'societe media',
  'agence',
};

/// Champ désigné par un libellé d'en-tête (fonction, société, puis les
/// colonnes communes avec l'import des tickets ; l'e-mail est ignoré).
BadgeColumn? badgeColumnForHeader(String header) {
  final label = foldLabel(header);
  if (label.isEmpty) return null;
  if (_jobWords.contains(label)) return BadgeColumn.job;
  if (_companyWords.contains(label)) return BadgeColumn.company;
  return switch (columnForHeader(header)) {
    ImportColumn.name => BadgeColumn.name,
    ImportColumn.firstName => BadgeColumn.firstName,
    ImportColumn.phone => BadgeColumn.phone,
    ImportColumn.category => BadgeColumn.category,
    _ => null,
  };
}

final RegExp _phonePattern = RegExp(r'^\+[1-9][0-9]{7,14}$');

/// Construit le plan d'import d'une liste de badges.
///
/// * En-tête : première des 5 premières lignes où un nom est reconnu ;
///   sans en-tête, la première colonne remplie est le nom.
/// * Une ligne sans catégorie reçoit [defaultCategoryId] ; les catégories
///   se comparent sans casse, accents ni ponctuation.
/// * Validité : celle de la catégorie (le serveur l'applique).
BadgeImportPlan buildBadgeImportPlan(
  CellTable table, {
  required List<BadgeCategory> categories,
  String? defaultCategoryId,
}) {
  bool blank(List<String> row) => row.every((v) => v.trim().isEmpty);
  int? headerIndex;
  var columns = <BadgeColumn, int>{};
  var inspected = 0;
  for (var r = 0; r < table.length && inspected < 5; r++) {
    if (blank(table[r])) continue;
    inspected++;
    final found = <BadgeColumn, int>{};
    for (final (c, cell) in table[r].indexed) {
      final column = badgeColumnForHeader(cell);
      if (column != null && !found.containsKey(column)) found[column] = c;
    }
    if (found.containsKey(BadgeColumn.name)) {
      headerIndex = r;
      columns = found;
      break;
    }
  }
  if (headerIndex == null) {
    // Sans en-tête : première colonne remplie = nom.
    final first = table.where((row) => !blank(row)).firstOrNull;
    final index = first?.indexWhere((v) => v.trim().isNotEmpty) ?? -1;
    if (index >= 0) columns = {BadgeColumn.name: index};
  }
  final byLabel = {
    for (final category in categories) foldLabel(category.name): category,
  };
  String? cell(List<String> row, BadgeColumn column) {
    final index = columns[column];
    if (index == null || index >= row.length) return null;
    return normalizeHolderText(row[index]);
  }

  final rows = <BadgeImportRow>[];
  for (var r = (headerIndex ?? -1) + 1; r < table.length; r++) {
    final row = table[r];
    if (blank(row)) continue;
    final line = r + 1;
    final first = cell(row, BadgeColumn.firstName);
    final last = cell(row, BadgeColumn.name);
    final name = normalizeHolderText([?first, ?last].join(' '));
    final job = cell(row, BadgeColumn.job);
    final company = cell(row, BadgeColumn.company);
    final phone = normalizePhone(cell(row, BadgeColumn.phone));
    final label = cell(row, BadgeColumn.category);
    final category = label == null
        ? categories.where((c) => c.id == defaultCategoryId).firstOrNull
        : byLabel[foldLabel(label)];
    final problem = switch (()) {
      _ when name == null => BadgeRowProblem.nameMissing,
      _ when name.runes.length > 120 => BadgeRowProblem.nameTooLong,
      _ when phone != null && !_phonePattern.hasMatch(phone) =>
        BadgeRowProblem.phoneInvalid,
      _
          when (job?.runes.length ?? 0) > 80 ||
              (company?.runes.length ?? 0) > 80 =>
        BadgeRowProblem.textTooLong,
      _ when category == null => BadgeRowProblem.categoryUnknown,
      _ => null,
    };
    rows.add(
      problem == null
          ? BadgeImportRow(
              line: line,
              draft: BadgeDraft(
                categoryId: category!.id,
                holderName: name!,
                jobTitle: job,
                company: company,
                phone: phone,
              ),
            )
          : BadgeImportRow(line: line, problem: problem, categoryLabel: label),
    );
  }
  return BadgeImportPlan(rows: rows, columns: columns.keys.toSet());
}
