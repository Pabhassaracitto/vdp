# zh_TW — M14 無色界心 draft handoff

## Deliverable

`l10n_work/zh_tw/M14_VO_SAC_GIOI.json` proposes 3 lesson sections, 10 review
cards, and 10 complete quiz items. The title and description match the
existing zh_TW catalog. This is a draft, not yet integrated or independently
reviewed. Keep `translationStatus: draft` and retain `needsReview` at
integration.

Repository references: M14 in `assets/content/content_en.json` and
`assets/content/content_vi.json`, including their structural `sourceRefs`,
and current `l10n_work/glossary.json`: 無色界, 空無邊處, 識無邊處, 無所有處,
非想非非想處 and 無色界唯作. These are repository checks, not independent
verification of the referenced canonical pages.

## Questions for expert review

- M14_S01 in both English and Vietnamese says *any* citta occurring in the
  formless realm is a formless-sphere citta. This broad classification is
  questionable and omitted from the draft. `M14_R01` uses less specific
  wording and should also be checked by a qualified reviewer.
- M14_S02 in both source languages describes the object of 無所有處 as the
  absence of either 空無邊處 or 識無邊處; the English key-term definition and
  review card instead describe the absence of the former's consciousness.
  This draft follows the latter wording, but a doctrinal reviewer should check
  all sources rather than treating this as a resolution of the discrepancy.
- The source describes rebirth in the corresponding realm without an explicit
  ripening condition. The draft says *if* the wholesome jhāna kamma matures as
  the rebirth cause. Review this qualification and all quiz distractors.
- Check Taiwan usage, especially 處, 一境性, 捨, 安止 and the four attainments.
  No native-speaker or doctrinal reviewer has yet approved the draft.

## Integration and gates

The module merge helper replaces the entire target module, including metadata.
Before integration, recheck the current target for newly authored content and
preserve `needsReview`. At main `824066e`, the target M14 has neither lesson
sections nor cards nor quiz seeds, and its title and description match this
proposal. The helper copies Pāḷi, IDs, types and source references from the
Vietnamese structural source.

RAN: merge-module smoke, checks of ID/sourceRefs/Pāḷi alignment, title and
description preservation, unique complete quiz answers/distractors, and the
locale glossary checker on a temporary copy of main with corrected batch 1,
M13 and M14. Output: `✓ zh_TW (1989/4312 slots, 46.1%)`; M14 adds 113 measured
slots relative to the prior projection of 1876/4312. This is not shipped
coverage. NOT RUN: shared builder, full localization gates, Flutter
analyze/test, independent review or on-device review.
