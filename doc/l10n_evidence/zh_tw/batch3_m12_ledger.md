# zh_TW — M12 無因心 draft handoff

## Deliverable

`l10n_work/zh_tw/M12_VO_NHAN.json` proposes four lesson sections, ten review
cards and ten complete quiz items. It is an unintegrated draft; retain
`translationStatus: draft` and `needsReview` and have it reviewed before use.
The existing target title and description are unchanged.

References consulted: M12 in `assets/content/content_en.json` and
`assets/content/content_vi.json`, and the main glossary entries 無因, 異時因,
不善異熟無因心, 善異熟無因心, 轉向心, 領受心, 推度心, 生笑心. These are
repository checks, not independent verification of the cited source pages.

## Review questions and fallback caution

- M12_S01 in English says a rootless citta is a result of past kamma, although
  the same module includes three rootless functional cittas. The draft limits
  that assertion to resultant cittas. A qualified reviewer should check this
  and the source's term `Nānākālika hetu` / 異時因, particularly its relation
  to different-time kamma condition; the text is a provisional interpretation.
- Verify descriptions of the five-door and mind-door adverting functions,
  and the use of 喜 versus 身樂, as well as every quiz answer and distractor.
- The user requested English for uncertain passages. **Do not assume missing
  zh_TW fields fall straight back to English:** the current lesson chain is
  zh_TW → zh → en, and main now has many more zh lesson translations. Leaving
  a zh_TW item missing may show Simplified Chinese instead. Coordinators should
  resolve the policy explicitly before promising English on individual items;
  do not copy English into zh_TW as a fake translation.
- The existing merge helper requires complete lists and replaces the whole
  module; it cannot simply omit an uncertain quiz/section in its input. The
  M12 proposal remains a draft and must not be merged unreviewed. Partial
  integration must preserve existing localized items and the complete quiz
  invariant.

## Integration and validation

On main `d6826f3`, the zh_TW M12 title/description match the proposal and the
three content collections are absent. Before integration, recheck against the
current main and preserve metadata: `merge_batch.py` replaces an entire module
and drops `needsReview`. The merge helper uses the Vietnamese structural
source for immutable IDs, Pāḷi, types and `sourceRefs`.

RAN: `merge_module` smoke on M5, M12, M13, M14; ID/sourceRefs/Pāḷi alignment;
existing title/description and missing-collection checks; unique complete quiz
choices; batch-1 idempotence; and `check_content_locale.py zh_TW --file ...
--glossary` against a temporary main catalog. Combined projection: **2217/4312
(51.4%)**, compared with **2101/4312 (48.7%)** without M12. Shipping zh_TW on
that main revision remains **1120/4312 (26.0%)**. Simplified zh on that same
revision checks at **3963/4312 (91.9%)**; it has been integrated since the
previous audit, so old claims that its proposals are not integrated are stale.

NOT RUN: full builder, full localization checks, Flutter analyze/test,
independent language/doctrinal review or on-device review.
