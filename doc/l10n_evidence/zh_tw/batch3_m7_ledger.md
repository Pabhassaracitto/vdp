# zh_TW — M7 出世間心 partial draft handoff

## Scope and omissions

`l10n_work/zh_tw_partial/M7_SIEU_THE.json` is a **partial**, unintegrated
proposal: 2/3 lesson sections, 9/12 review cards and 10/12 complete quiz items.
It uses stable source IDs but contains only translatable fields. It is not a
full module and must NOT be passed to `merge_batch.py` or
`merge_module_translation.py`, which require complete lists and replace the
entire module. All proposed translations remain draft and require independent
native-language and doctrinal review.

Intentionally absent pending review:

- `M7_S03`, `M7_R10`, `M7_Q09`: the source makes categorical claims about first
  path arising in the formless realms and its prerequisites; the full section
  also contains other source-specific interpretations requiring review.
- `M7_R08`: the seven-lifetime statement is not in the corresponding lesson
  section and was not independently verified here.
- `M7_R12`: characterising the third path as the third experience of Nibbāna
  may overlook repeated fruition; verify before translation.
- `M7_Q12`: the source explanation says stream-entry destroys primordial
  ignorance; this needs doctrinal review before the whole quiz item can be
  translated safely.

All quiz items included in this proposal include the question, answer, every
distractor and explanation together. Do not fill omitted items with guessed
translations or copy English into the locale file to inflate completeness.

Sources consulted: M7 in repository English and Vietnamese catalogs and main
`l10n_work/glossary.json`, especially 出世間, 道心, 果心, 須陀洹 (預流),
斯陀含 (一來), 阿那含 (不來), 阿羅漢果. These are repository checks, not
independent verification against canonical sources. Verify all terminology,
statements and distractors with qualified reviewers before integration.

## Integration caution

At main `d6826f3` the zh_TW M7 content collections are absent. For future
integration, merge *by ID*, fill only absent locale items/fields, preserve
existing zh_TW values, status and `needsReview`, and copy immutable `type`,
`pali` and `sourceRefs` from the structural source. Recheck current main
before doing so. Do not overwrite a whole module to insert partial content.

The current runtime fallback chain is **zh_TW → zh → en**, not directly to
English. Main has zh translations for these items; absent zh_TW items may
therefore display Simplified Chinese, contrary to the user's request to leave
uncertain content in English. This draft does not change shared fallback
policy; an integrator must resolve this before integration.

The four earlier full-module zh_TW proposals were moved to
`l10n_work/zh_tw/` because main added Myanmar files at the previous shared
`l10n_work/gen/` paths; both sets must be retained. For these full proposals
`merge_batch.py l10n_work/zh_tw` has the expected shape but still replaces
whole modules and drops metadata, so it is not safe without the precautions
above. Do not pass the partial directory to that tool.

## Validation

RAN: applied batch 1 and the four complete proposals to a temporary copy of
main, checked existing titles/collections and preserved `needsReview`; then
constructed a temporary partial M7 projection from stable IDs, copying only
structural fields from the Vietnamese source. Checked source IDs, Pāḷi,
sourceRefs, and complete non-duplicate quiz choices. `check_content_locale.py
zh_TW --file ... --glossary` output: `✓ zh_TW (2321/4312 slots, 53.8%)`, up
from `2217/4312 (51.4%)` before M7. This is a projection, not shipping
coverage. RAN: batch-1 idempotence on this temporary main catalog.

NOT RUN: full builder, full localization checks, Flutter analyze/test,
independent review, on-device review, or production partial integration.
