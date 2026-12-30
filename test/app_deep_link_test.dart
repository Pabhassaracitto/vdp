import 'package:flutter_test/flutter_test.dart';
import 'package:vdp_app/core/navigation/app_deep_link.dart';

void main() {
  group('AppDeepLink', () {
    test('opens the Vithi route and validates its optional selection', () {
      final link = AppDeepLink.parse(
        'https://vdp-flutter-preview.vercel.app/#/vithi?vithi=VT_Y_MON&moment=9',
      );

      expect(link, isNotNull);
      expect(link!.isVithi, isTrue);
      expect(link.vithiId, 'VT_Y_MON');
      expect(link.moment, 9);
    });

    test('accepts a bare hash fragment and ignores invalid moments', () {
      final link = AppDeepLink.parse('#/vithi?moment=0');
      expect(link?.isVithi, isTrue);
      expect(link?.moment, isNull);
      expect(AppDeepLink.parse('#/other')?.isVithi, isFalse);
      expect(AppDeepLink.parse(''), isNull);
    });

    test('keeps the existing matrix query and supports Beta compare links', () {
      final legacy = AppDeepLink.parse(
        '?view=associations&direction=cetasika&citta=CI_055&cetasika=CS_SAMMAVACA',
      );
      expect(legacy?.wantsAssociationExplorer, isTrue);
      expect(legacy?.direction, 'cetasika');
      expect(legacy?.cittaId, 'CI_055');
      expect(legacy?.cetasikaId, 'CS_SAMMAVACA');

      final beta = AppDeepLink.parse('#/compare?a=CI_055');
      expect(beta?.isMatrix, isTrue);
      expect(beta?.wantsAssociationExplorer, isTrue);
      expect(beta?.cittaId, 'CI_055');

      final shortBeta = AppDeepLink.parse('#/compare?a=009');
      expect(shortBeta?.cittaId, 'CI_009');

      final javana = AppDeepLink.parse('#/vithi?javana=009');
      expect(javana?.isVithi, isTrue);
      expect(javana?.javanaId, 'CI_009');
    });

    test('opens the Beta UX lab route with shared Flutter IDs', () {
      final link = AppDeepLink.parse(
        'https://vdp-flutter-preview.vercel.app/'
        '#/lab/tuong-ung?cetasika=SAMMAVACA&citta=055&view=citta',
      );

      expect(link?.isAssociationLab, isTrue);
      expect(link?.isMatrix, isTrue);
      expect(link?.wantsAssociationExplorer, isTrue);
      expect(link?.cittaId, 'CI_055');
      expect(link?.cetasikaId, 'CS_SAMMAVACA');
      expect(link?.direction, 'citta');

      final defaultDirection = AppDeepLink.parse(
        '#/lab/tuong-ung?cetasika=SAMMAVACA',
      );
      expect(defaultDirection?.direction, 'cetasika');
      expect(defaultDirection?.cetasikaId, 'CS_SAMMAVACA');
    });
  });
}
