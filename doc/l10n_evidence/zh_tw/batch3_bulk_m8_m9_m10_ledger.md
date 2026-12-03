# zh_TW M8, M9, M10 — accelerated candidate batch

Based on main `414df92`: the zh study modules are marked `draft`; zh_TW has no cards or quizzes in these modules. As an acceleration step, these files are **mechanically converted candidates**, not independent translations or reviewed Traditional Chinese. OpenCC `s2t` was applied to the translatable fields of the existing Simplified Chinese drafts. No claim is made that a character conversion verifies meaning, local terminology, the source translation, or doctrine. IDs are matched against the English source, and non-text fields and sourceRefs are not copied into these candidate files.

| module | review cards in candidate | complete quiz candidates | lesson sections |
|---|---:|---:|---:|
| M8 dependent origination | 16/18 | 16/16 | 0 |
| M9 materiality | 17/20 | 14/16 | 0 |
| M10 cognitive processes | 17/20 | 17/17 | 0 |

The following were deliberately omitted for further review: M8_R05 (explanation of sorrow etc.) and M8_R18 (scope of result); M9_R02/Q02 (unqualified lifespan), M9_R18/Q16 (four characteristics and origination), M9_R19 (timing); M10_R12 (seed metaphor), M10_R15 (causal explanation), M10_R20 (count of special processes). Other items are **not certified correct** merely because they were retained; in particular check claims, Pāli spellings, Chinese terminology and every question, distractor and explanation against the English/Vietnamese and authoritative source. Some statements are presented as a specific commentarial scheme rather than universal facts, including M8's three-life interpretation and M10's standard cognitive-process counts. Validate before any release.

Do not feed these partial files to the whole-module replacement scripts. Coordinator should integrate by stable ID only after linguistic and doctrinal review, preserving existing target text and metadata, and copying structural fields and sourceRefs from the appropriate authoritative records. Uncertain content must remain English as requested, but omission alone does not guarantee this: runtime fallback zh_TW → zh → en may show Simplified Chinese. Coordinator must resolve that mismatch separately. Neither shared builder nor glossary was changed.

## Checks
- RAN: unique/source-matched IDs; 4 distinct nonempty choices, nonempty question/explanation; no target cards/quizzes on audited main. Automated conversion does not validate accuracy.
- RAN: isolated temporary projection of **only these three candidate batches** onto zh_TW main (not batch 1, M5, M7, M12–14 or M6): `check_content_locale.py zh_TW --glossary` reports 1502/4312 (34.8%), versus actual main 1120/4312. This is a coverage metric, not review or shipped progress. Temporary projection copies English structural fields/sourceRefs by ID and is not a production integration.
- NOT RUN: review by native-language or doctrinal experts; combined projection with other drafts; full localization suite; build, Flutter and device tests.
