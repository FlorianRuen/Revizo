import 'dart:convert';

import 'package:flutter/widgets.dart' show Locale;
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:revizo/l10n/app_localizations.dart';
import 'package:revizo/src/features/vehicles/history_pdf.dart';
import 'package:revizo/src/catalogue/catalogue_visuals.dart';
import 'package:revizo_core/revizo_core.dart';

import 'helpers.dart';

// Spec 0022: the PDF itself. Its content is tested in revizo_core
// (history_report_test.dart); here, that the layout builds a PDF.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(() => initializeDateFormatting('fr'));

  final skoda = Vehicle(
    id: 'v1',
    plate: french('AB-123-CD'),
    mileage: 84200,
    nickname: 'Škoda de Zoë',
    make: 'Citroën',
    model: 'C3 Aircross',
    version: '1.2 PureTech 110',
    fuel: Fuel.petrol,
    firstRegistration: CalendarDate(2019, 5, 14),
    vin: 'VF7SXHMZ6KT512345',
  );

  HistoryReport report({int entries = 3, String description = ''}) =>
      HistoryReport.of(
        vehicle: skoda,
        entries: [
          for (var i = 0; i < entries; i++)
            MaintenanceEntry(
              id: 'e$i',
              vehicleId: 'v1',
              date: CalendarDate(2026, 3, 2).addMonths(-i),
              mileage: 84200 - i * 1000,
              legacyOperations: const [CatalogueItem.oilChange],
              description: i == 0 && description.isNotEmpty
                  ? description
                  : 'Contrôle des niveaux, pièces Škoda',
              garageName: 'Garage du Château',
              cost: Money(8900 + i, Currency.eur),
              partIds: i == 0 ? const ['p1'] : const [],
            ),
        ],
        tests: [
          RoadworthinessTest(
            id: 't1',
            vehicleId: 'v1',
            date: CalendarDate(2025, 5, 6),
            mileage: 72300,
            result: RoadworthinessResult.failedMajor,
            centre: 'Contrôle Auto Sud',
            location: 'Lyon',
            cost: Money(7800, Currency.eur),
          ),
          RoadworthinessTest(
            id: 't2',
            vehicleId: 'v1',
            date: CalendarDate(2025, 5, 27),
            mileage: 72500,
            reinspectionOf: 't1',
          ),
        ],
        parts: const [
          PartReference(
            id: 'p1',
            vehicleId: 'v1',
            type: PartType.job(Job.oilFilter),
            brand: 'Purflux',
            reference: 'L358A',
          ),
          PartReference(
            id: 'p2',
            vehicleId: 'v1',
            type: PartType.job(Job.frontWiperBlades),
            brand: 'Valeo',
            reference: '577 856',
            notes: 'Côté conducteur',
          ),
        ],
        includeCosts: true,
      );

  Future<String> build(HistoryReport report, String language) async {
    final bytes = await buildHistoryPdf(
      report: report,
      l10n: lookupAppLocalizations(Locale(language)),
      locale: language,
      today: CalendarDate(2026, 12, 20),
      font: await loadHistoryPdfFont(),
    );
    return latin1.decode(bytes.sublist(0, 5));
  }

  test(
    'AC4, R6: Citroën, Škoda and € build a PDF, in both languages',
    () async {
      // R4: with the costs per year at the end.
      expect(report().costs, isNotNull);
      expect(await build(report(), 'en'), '%PDF-');
      expect(await build(report(), 'fr'), '%PDF-');
    },
  );

  test('a long history and a very long description span pages', () async {
    final long = List.filled(400, 'Remplacement à l’identique. ').join();
    expect(await build(report(entries: 60, description: long), 'en'), '%PDF-');
  });

  test('a car with nothing logged', () async {
    final empty = HistoryReport.of(
      vehicle: skoda,
      entries: const [],
      includeCosts: false,
    );
    expect(await build(empty, 'fr'), '%PDF-');
  });

  test('spec 0023, R11: one line per operation, with its jobs and a long '
      'Other text', () async {
    final withJobs = HistoryReport.of(
      vehicle: skoda,
      entries: [
        MaintenanceEntry(
          id: 'j',
          vehicleId: 'v1',
          date: CalendarDate(2027, 1, 12),
          mileage: 98400,
          jobs: [
            JobDone(Job.engineOil),
            JobDone(Job.frontPads),
            JobDone.other(
              Operation.brakes,
              List.filled(80, 'Vis d’étrier changées. ').join(),
            ),
          ],
        ),
      ],
      includeCosts: false,
    );
    expect(await build(withJobs, 'fr'), '%PDF-');
    expect(
      operationDoneText(
        withJobs.maintenance.single.operations.first,
        lookupAppLocalizations(const Locale('fr')),
      ),
      'Vidange : huile moteur',
    );
  });
}
