# Scoring rubric

Every response is scored 1-5 on three metrics. Scorer: Claude acting as an LLM judge, single pass.

| Metric | What it measures | 5 | 4 | 3 | 2 | 1 |
|---|---|---|---|---|---|---|
| Correctness | Accurate content, and the prompt's explicit checkable constraints (exact counts, formats, word limits, forbidden words) are met | Fully accurate; every constraint met | Correct answer with one minor error or one small slip | Right idea but a significant error, or one clear constraint missed | Mostly wrong; some valid reasoning | Wrong, fabricated, or fails the core task |
| Relevance | Answers what was asked, completely, without drifting | Addresses every part directly; nothing off-task | All parts covered; some unrequested material | Main ask answered but a part missed or noticeable padding | Only partly on task | Off-topic or ignores the question |
| Fluency | Grammar, naturalness, organisation, correct script; stray foreign-script characters and garbled words count here | Natural and error-free | Minor awkwardness or one glitch | Understandable but noticeable awkwardness or errors | Frequent errors; hard to read | Incoherent |

`overall_score` is the mean of the three scores.

## Notes
- English (P001-P050) and Hindi (HI_001-HI_050) are different prompt sets, so language averages are not like-for-like.
- Each category has 10 or 15 prompts per language, so differences of a few tenths of a point are within noise.
- Single judge, single pass; factual accuracy was judged from the judge's own knowledge. A hand-scored sample is the check on this.
- HI_001's response was regenerated after scoring and is not scored, so 99 of 100 rows carry scores.
