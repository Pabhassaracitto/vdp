# zh_TW — M13 色界心 draft handoff

## Scope

`l10n_work/zh_tw/M13_SAC_GIOI.json` contains only the `zh_TW` draft for the
15 fine-material-sphere cittas: 3 complete lesson sections, 10 review cards,
and 10 complete quiz items. Module title and description reproduce the
existing zh_TW values. The translation is not integrated into a shipping
catalog and has not been independently reviewed by a native speaker or a
qualified doctrinal reviewer. Keep status `draft`.

References used: `assets/content/content_en.json` and
`assets/content/content_vi.json` M13, whose source references include
`VDP-Tam.pdf` pp. 35–37 and 50; the current `l10n_work/glossary.json` for
Mahaggata 廣大, Rūpāvacara 色界, Jhāna 禪那, Ekaggatā 一境性, Vitakka 尋,
Vicāra 伺, Pīti 喜, Abhiññā 神通 (勝智), and Nirodha-samāpatti 滅盡定.
These are repository reference checks, not a claim of independent verification
against the cited pages.

## Review questions

- `TERM_EKAGGATA_M13`: the English reference says that both initial and
  sustained application are abandoned by the second jhāna, which conflicts
  with its own fivefold explanation immediately above (and the Vietnamese
  key term): second jhāna retains vicāra; third jhāna drops it. The draft uses
  the narrower Vietnamese statement that one-pointedness is present in all
  five jhānas. An expert should review the English source as well.
- `M13_S03`: the English source says cessation resembles Nibbāna without
  residue, while the Vietnamese calls it a temporary state of Nibbāna without
  residue. This potentially misleading comparison is omitted rather than
  presented as doctrine. Please review against the source and have a qualified
  reviewer decide whether any comparison belongs here.
- Check that 禪那, 一境性, 喜/樂, 捨受, 現法樂住, 滅盡定, and the fivefold
  classification are appropriate and consistent with the Taiwan tradition.
  Review quiz distractors and source claims as well as the translations.

## Integration precautions and validation

`merge_batch.py` replaces the entire target module, so the integrator must
first recheck that the current target contains no newly authored lessons,
cards, or quizzes; preserve any existing content and metadata. In the tested
main catalog at `824066e`, the M13 title/description match this proposal and
all three content collections are absent. The merge helper copies `id`, Pāḷi,
`type`, and `sourceRefs` from the Vietnamese structural source. It returns
`translationStatus: draft` but does not preserve other target metadata: take
care to retain `needsReview` if required by the integration workflow.

RAN: merge-module smoke test, alignment of IDs and `sourceRefs`, existing title
and description preservation, and glossary checker on a temporary main catalog
with the corrected batch 1 plus M13 applied. Output: `✓ zh_TW (1876/4312 slots, 43.5%)`.
This is a projection, not current shipped coverage. M13 adds 112 counted slots;
the removal of the contradictory example reduces the original batch-1
projection by one slot. NOT RUN: shared catalog builder, full
localization checks, Flutter analyze/test, independent language or doctrinal
review, and on-device screen review.

## Earlier batch correction

Removed the second `KM_T_01` example from the zh_TW source: it says the five
heinous deeds ripen in the next life, but `KM_T_01` is defined as maturing in
this life. The same contradiction exists in `content_en.json` at
`kammas.KM_T_01.examples`; the English source needs a separate doctrinal
review and correction. This change does not alter the English catalog.
