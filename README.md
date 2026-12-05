# LLM Evaluation: English vs Hindi

![Dashboard](dashboard/dashboard.png)

A 100-prompt benchmark comparing how an LLM (Gemini 3.5 Flash-Lite) answers in English and Hindi, scored on correctness, relevance and fluency, stored in a SQL Server star schema and reported in Power BI.

## Key findings
- Correctness is about equal across languages: English 4.82, Hindi 4.78.
- Hindi fluency is lower (4.61 vs 4.82); 7 of its 15 deductions come from stray or garbled characters.
- Nuance & Localization is the weakest category (overall 4.65).
- 64 of 99 scored responses got 5/5/5, so this prompt set is too easy to separate the two languages well.

## Method
- 100 prompts (50 English, 50 Hindi) across 4 categories: Factual QA, Instruction Following, Nuance & Localization, Reasoning & Logic. The two prompt sets differ, so language averages are not like-for-like.
- Each response scored 1-5 on correctness, relevance and fluency using the rubric in [docs/rubric.md](docs/rubric.md). Scorer: Claude as an LLM judge, single pass, with a short written reason per row (`judge_notes`). 99 of the 100 responses are scored; HI_001's response was added after scoring and is not scored.
- Data model: `LLMEvalDW` (SQL Server) with `FactEvaluation`, `DimPrompt` and `DimModel`; dashboard built in Power BI.

## Data quality work
- Found Hindi responses shifted one row against their prompts in the raw export and realigned them.
- Repaired 15 cells with encoding errors and regenerated one missing response (HI_001, not scored).

## Limitations
- Single LLM judge, single pass.
- Scores sit close to the 5-point ceiling.
- 10-15 prompts per category per language, so small gaps are noise.

## Repo structure
| Folder | Contents |
|---|---|
| `data/` | Scored dataset (xlsx and csv) |
| `prompts/` | The 100 prompts (English and Hindi JSON) |
| `sql/` | Scripts that load scores and text into `LLMEvalDW` |
| `dashboard/` | Dashboard screenshot and Power BI file |
| `docs/` | Scoring rubric |
| `scripts/` | Helper to export the workbook to CSV |
