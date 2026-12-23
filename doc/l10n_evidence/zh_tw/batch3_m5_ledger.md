# zh_TW — M5 欲界美心 draft handoff

## Deliverable

`l10n_work/zh_tw/M5_SOBHANA.json` proposes 3 lesson sections, 10 review cards,
and 10 complete quiz items. Its title and description match the catalog on
main `824066e`. It is not integrated or independently reviewed; keep the
translation as draft and preserve `needsReview`.

References consulted: the M5 English and Vietnamese lesson content and
structural `sourceRefs` in `assets/content/`, plus the main glossary entries
大善心, 大異熟心, 大唯作心, 智相應, 智不相應 and 欲界. These are repository
checks, not independent verification of the source pages.

## Points for review

- The source's account of where great wholesome cittas arise, including the
  formless realms and beings in unhappy destinations, should be checked in
  its full doctrinal context; the draft follows the repository reference and
  does not establish an independent source authority.
- Review Taiwan terminology and the ten bases of merit, including the
  rendering of 有行/無行 and 彼所緣. Review the complete quiz items and the
  distinction between knowledge and wrong view.
- Independent native-language and doctrinal review remains outstanding. No
  content should be marked reviewed because this draft passed a schema check.

## Integration and validation

`merge_batch.py` replaces a whole module and may discard metadata. Before use,
check the current catalog for newly translated content and preserve existing
metadata, including `needsReview`. The tested main catalog has no M5 lesson
sections, cards or quiz seeds and the title/description match the proposal.
The merge helper copies structural IDs, Pāḷi, quiz type, and `sourceRefs`
from the Vietnamese structural source.

RAN: merge-module smoke for M5, M13 and M14; IDs/sourceRefs/Pāḷi alignment;
M5 title/description and existing fields; complete unique quiz choices;
batch-1 idempotence; and `check_content_locale.py zh_TW --file ... --glossary`
on a temporary catalog with all proposals. Output: `✓ zh_TW (2101/4312 slots,
48.7%)`, versus the previous projection of 1989/4312. This is a projection,
not shipped coverage. NOT RUN: shared builder, full localization checks,
Flutter analyze/test, independent review, on-device review.
