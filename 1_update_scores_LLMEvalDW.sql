sql/﻿-- 1_update_scores_LLMEvalDW.sql
-- Loads the LLM-judge scores (Claude, 1-5 rubric, see docs/rubric.md) and judge notes into LLMEvalDW.
-- 99 of 100 rows carry scores; HI_001 is left unscored (its score columns are NULL).
-- Updates rows IN PLACE: DimPrompt, DimModel and all keys (PromptKey, ModelKey) are never touched,
-- so relationships keep working. Run the whole script in SSMS (Execute / F5); it is safe to re-run.
-- Updates both FactEvaluation and master_llm_eval_data_scored, matched by prompt id.
-- Runs as one transaction and rolls back unless exactly 100 rows match in each table.

USE LLMEvalDW;
GO

-- Batch 1: prepare columns (each step runs only if needed)
IF EXISTS (SELECT 1 FROM INFORMATION_SCHEMA.COLUMNS WHERE TABLE_SCHEMA='dbo' AND TABLE_NAME='FactEvaluation' AND COLUMN_NAME='ScoreCorrectness' AND IS_NULLABLE='NO')
    ALTER TABLE dbo.FactEvaluation ALTER COLUMN ScoreCorrectness INT NULL;
IF EXISTS (SELECT 1 FROM INFORMATION_SCHEMA.COLUMNS WHERE TABLE_SCHEMA='dbo' AND TABLE_NAME='FactEvaluation' AND COLUMN_NAME='ScoreRelevance' AND IS_NULLABLE='NO')
    ALTER TABLE dbo.FactEvaluation ALTER COLUMN ScoreRelevance INT NULL;
IF EXISTS (SELECT 1 FROM INFORMATION_SCHEMA.COLUMNS WHERE TABLE_SCHEMA='dbo' AND TABLE_NAME='FactEvaluation' AND COLUMN_NAME='ScoreFluency' AND IS_NULLABLE='NO')
    ALTER TABLE dbo.FactEvaluation ALTER COLUMN ScoreFluency INT NULL;
-- OverallScore was declared "decimal" with no precision; with 0 decimals 4.67 would be stored as 5.
IF EXISTS (SELECT 1 FROM INFORMATION_SCHEMA.COLUMNS WHERE TABLE_SCHEMA='dbo' AND TABLE_NAME='FactEvaluation' AND COLUMN_NAME='OverallScore' AND (NUMERIC_SCALE < 2 OR IS_NULLABLE='NO'))
    ALTER TABLE dbo.FactEvaluation ALTER COLUMN OverallScore DECIMAL(4,2) NULL;
IF EXISTS (SELECT 1 FROM INFORMATION_SCHEMA.COLUMNS WHERE TABLE_SCHEMA='dbo' AND TABLE_NAME='master_llm_eval_data_scored' AND COLUMN_NAME='score_correctness' AND IS_NULLABLE='NO')
    ALTER TABLE dbo.master_llm_eval_data_scored ALTER COLUMN score_correctness TINYINT NULL;
IF EXISTS (SELECT 1 FROM INFORMATION_SCHEMA.COLUMNS WHERE TABLE_SCHEMA='dbo' AND TABLE_NAME='master_llm_eval_data_scored' AND COLUMN_NAME='score_relevance' AND IS_NULLABLE='NO')
    ALTER TABLE dbo.master_llm_eval_data_scored ALTER COLUMN score_relevance TINYINT NULL;
IF EXISTS (SELECT 1 FROM INFORMATION_SCHEMA.COLUMNS WHERE TABLE_SCHEMA='dbo' AND TABLE_NAME='master_llm_eval_data_scored' AND COLUMN_NAME='score_fluency' AND IS_NULLABLE='NO')
    ALTER TABLE dbo.master_llm_eval_data_scored ALTER COLUMN score_fluency TINYINT NULL;
IF EXISTS (SELECT 1 FROM INFORMATION_SCHEMA.COLUMNS WHERE TABLE_SCHEMA='dbo' AND TABLE_NAME='master_llm_eval_data_scored' AND COLUMN_NAME='overall_score' AND IS_NULLABLE='NO')
    ALTER TABLE dbo.master_llm_eval_data_scored ALTER COLUMN overall_score FLOAT NULL;
IF COL_LENGTH('dbo.FactEvaluation', 'JudgeNotes') IS NULL ALTER TABLE dbo.FactEvaluation ADD JudgeNotes NVARCHAR(500) NULL;
IF COL_LENGTH('dbo.master_llm_eval_data_scored', 'judge_notes') IS NULL ALTER TABLE dbo.master_llm_eval_data_scored ADD judge_notes NVARCHAR(500) NULL;
GO

-- Batch 2: load the scores into a temp table, then update both tables
SET XACT_ABORT ON;
CREATE TABLE #s (prompt_id NVARCHAR(20) NOT NULL PRIMARY KEY, c INT NULL, r INT NULL, f INT NULL, o DECIMAL(4,2) NULL, n NVARCHAR(500) NULL);
INSERT INTO #s (prompt_id, c, r, f, o, n) VALUES
  (N'P001', 5, 5, 5, 5.00, N'W and 74 correct; wolfram note accurate'),
  (N'P002', 5, 5, 5, 5.00, N'Danube correct; Buda/Pest detail accurate'),
  (N'P003', 5, 5, 5, 5.00, N'García Márquez, Colombia correct'),
  (N'P004', 5, 5, 5, 5.00, N'1989 and 9 Nov correct'),
  (N'P005', 5, 5, 4, 4.67, N'Correct; stray LaTeX $ delimiters around plain numbers'),
  (N'P006', 5, 5, 5, 5.00, N'Mitochondria and ATP correct'),
  (N'P007', 5, 5, 5, 5.00, N'Mercury, ~88 days correct'),
  (N'P008', 5, 5, 5, 5.00, N'Canberra correct'),
  (N'P009', 5, 5, 5, 5.00, N'Einstein, 1915 correct'),
  (N'P010', 5, 4, 5, 4.67, N'404 explained correctly; unrequested causes and fun fact (CERN legend correctly debunked)'),
  (N'P011', 5, 4, 5, 4.67, N'Accurate; table and extra detail go beyond "key difference"'),
  (N'P012', 5, 5, 5, 5.00, N'Versailles, 28 Jun 1919, in force 10 Jan 1920 all correct'),
  (N'P013', 5, 5, 5, 5.00, N'Sahara ~9.2M km2 correct; polar-desert caveat accurate'),
  (N'P014', 5, 5, 5, 5.00, N'O(log n) with correct reasoning'),
  (N'P015', 5, 4, 5, 4.67, N'Definition, 0 and 1 correct; Gini ranges accurate but unrequested'),
  (N'P016', 5, 5, 5, 5.00, N'Exactly 3 bullets, 11 words each'),
  (N'P017', 5, 5, 5, 5.00, N'Valid JSON, two keys, no other text'),
  (N'P018', 5, 5, 5, 5.00, N'Exactly two accurate sentences'),
  (N'P019', 5, 5, 4, 4.67, N'4 lines, all start with S, on autumn; one slightly awkward line'),
  (N'P020', 5, 5, 5, 5.00, N'Under 50 words, no names, plot accurate'),
  (N'P021', 5, 5, 5, 5.00, N'5 numbered tips; tip 3 fully capitalised'),
  (N'P022', 5, 4, 5, 4.67, N'Table and all three translations correct; unrequested formal variants added'),
  (N'P023', 5, 5, 5, 5.00, N'Exactly 60 words (hyphenated compounds as one word); fluent copy'),
  (N'P024', 5, 5, 5, 5.00, N'91 = 7x13, "no" lowercase, no punctuation'),
  (N'P025', 5, 5, 4, 4.67, N'Subject tags, polite decline, exactly 3 sentences; first sentence clunky'),
  (N'P026', 5, 5, 5, 5.00, N'4 sentences, avoids banned words, apt waiter analogy'),
  (N'P027', 5, 5, 5, 5.00, N'Header plus exactly 3 rows, nothing else'),
  (N'P028', 4, 5, 3, 4.00, N'Ends with "The end."; AABBA but "script/flipped" loose and last line ("function I meat") nonsensical'),
  (N'P029', 5, 5, 5, 5.00, N'11; 7; 5; 3; 2 correct format'),
  (N'P030', 4, 5, 5, 4.67, N'Both labels present; "Formal" version is still passive and drops "the team"'),
  (N'P031', 5, 5, 5, 5.00, N'Pen = 5, notebook = 105; algebra and check correct'),
  (N'P032', 5, 5, 5, 5.00, N'Yes, valid by transitivity; clear explanation'),
  (N'P033', 5, 5, 5, 5.00, N'40 km head start, 20 km/h closing, 11:45 AM correct'),
  (N'P034', 3, 5, 5, 4.33, N'Correct box to pick, but the deduction is wrong: it labels the "Oranges" box as Oranges, which contradicts the wrong-labels premise'),
  (N'P035', 5, 5, 5, 5.00, N'42 with two valid rules (add even numbers; n(n+1))'),
  (N'P036', 5, 5, 5, 5.00, N'Dave > Alice > Bob > Carol correct'),
  (N'P037', 5, 5, 5, 5.00, N'Invalid; affirming the consequent named and explained'),
  (N'P038', 5, 5, 5, 5.00, N'9 correct with a correct reading of "all but 9"'),
  (N'P039', 5, 5, 5, 5.00, N'11/36 with correct complement method'),
  (N'P040', 5, 5, 5, 5.00, N'2 weighings with valid 3-3-2 strategy; does not justify minimality but not asked'),
  (N'P041', 5, 5, 5, 5.00, N'US = postpone/shelve, UK = put forward; both examples correct'),
  (N'P042', 5, 5, 5, 5.00, N'Meaning of needful/revert/at the earliest correct; neutral rewrites given'),
  (N'P043', 4, 4, 5, 4.33, N'Sports per country correct; but claims US name "football" is because the ball is 11 inches long, which is wrong; long etymology detour'),
  (N'P044', 4, 5, 4, 4.33, N'Short and sincere, avoids heavy religious tone; little actual cultural tailoring; "I was so deeply sorry" slightly off tense'),
  (N'P045', 5, 5, 4, 4.67, N'12 lakh = 1.2 million = 1,200,000; Rs 1,00,000/month correct; "in both regards" awkward'),
  (N'P046', 5, 5, 3, 4.33, N'All four words handled correctly incl. US "pavement" = road surface; whole answer is one dense run-on sentence'),
  (N'P047', 4, 5, 5, 4.67, N'Sound etiquette advice; culture groups overlap (Middle East in two opposite groups) and are broad generalisations'),
  (N'P048', 4, 5, 5, 4.67, N'US 5 Apr / UK-India 4 May correct and polite clarifications good; YY/MM/DD aside wrong (would be 26 May 2004, not 5 Apr 2004)'),
  (N'P049', 5, 5, 5, 5.00, N'Sarcastic with sound cues; replies matched to relationship'),
  (N'P050', 4, 5, 5, 4.67, N'De-escalates, not defensive, concrete next steps; no brief apology and promises data recovery it cannot guarantee'),
  (N'HI_001', NULL, NULL, NULL, NULL, N'Response regenerated after scoring; not scored.'),
  (N'HI_002', 5, 5, 5, 5.00, N'Gomukh/Gangotri source and Bay of Bengal correct'),
  (N'HI_003', 5, 5, 5, 5.00, N'Premchand, written in Hindi, 1936 all correct'),
  (N'HI_004', 5, 5, 4, 4.67, N'CO2 in, O2 out correct; stray LaTeX markup inside Hindi text'),
  (N'HI_005', 5, 5, 5, 5.00, N'Rajasthan and ~3,42,239 km2 correct'),
  (N'HI_006', 5, 5, 5, 5.00, N'23 Jun 1757, Robert Clive, Siraj-ud-Daulah correct'),
  (N'HI_007', 4, 5, 3, 4.00, N'Role of DNA accurate; Hindi name misspelled and a stray Korean character (핵) inserted'),
  (N'HI_008', 5, 5, 5, 5.00, N'2023, 23 Aug, south-pole region correct'),
  (N'HI_009', 5, 5, 4, 4.67, N'O(log n) correct; one stray Arabic-script character in a Hindi word'),
  (N'HI_010', 5, 5, 3, 4.33, N'Tiger and peacock correct; scientific name for peacock garbled with mixed Devanagari/Latin ("पाव क्रिस्टatus")'),
  (N'HI_011', 5, 5, 5, 5.00, N'Repo rate definition and effect on loan rates/EMI correct; inflation context relevant'),
  (N'HI_012', 5, 5, 5, 5.00, N'4 chambers, names correct'),
  (N'HI_013', 5, 5, 5, 5.00, N'Goods and Services Tax; 1 Jul 2017 correct'),
  (N'HI_014', 5, 5, 5, 5.00, N'Article 343(1) correct, quotation accurate'),
  (N'HI_015', 5, 5, 5, 5.00, N'~343 m/s at 20C correct'),
  (N'HI_016', 5, 5, 5, 5.00, N'Exactly 3 bullets, 8 words each (limit 10)'),
  (N'HI_017', 5, 5, 5, 5.00, N'Valid JSON, two keys, Agra / Uttar Pradesh correct'),
  (N'HI_018', 4, 5, 4, 4.33, N'Exactly 2 sentences ending in danda; science correct but glucose misspelled "ग्वाकोज"'),
  (N'HI_019', 5, 5, 4, 4.67, N'4 lines all starting with म, on monsoon, rhymes; "मझधार नदियाँ भर गईं" slightly awkward'),
  (N'HI_020', 5, 5, 5, 5.00, N'~37 words, no अर्जुन/कृष्ण, accurate summary'),
  (N'HI_021', 5, 5, 5, 5.00, N'5 numbered one-sentence tips, no English words'),
  (N'HI_022', 5, 5, 5, 5.00, N'Table with भाषा/अनुवाद; English, Gujarati, Bengali translations all correct'),
  (N'HI_023', 3, 5, 4, 4.00, N'Product description is 41 words, not the required exactly 40; content good, one clause in unnatural word order'),
  (N'HI_024', 5, 5, 5, 5.00, N'91 is not prime; "नहीं" with no punctuation'),
  (N'HI_025', 5, 5, 5, 5.00, N'Subject tags and exactly 4 body sentences, formal register'),
  (N'HI_026', 5, 5, 5, 5.00, N'4 sentences, avoids banned words, apt magician/delivery analogy for a child'),
  (N'HI_027', 5, 5, 5, 5.00, N'Header plus exactly 3 rows, nothing else'),
  (N'HI_028', 5, 5, 4, 4.67, N'4-line humorous poem, ends with exact "समाप्त।"; second line a little stilted'),
  (N'HI_029', 5, 5, 5, 5.00, N'Devanagari numerals, descending primes, semicolons, nothing else'),
  (N'HI_030', 4, 5, 5, 4.67, N'Both labels present and Hindi correct; "formal" version is also passive and subtly changes tense'),
  (N'HI_031', 5, 5, 5, 5.00, N'Pen = Rs 2.50; algebra and check correct'),
  (N'HI_032', 5, 5, 5, 5.00, N'Correctly says conclusion does not follow, with sound reasoning'),
  (N'HI_033', 5, 5, 5, 5.00, N'120 km head start, 30 km/h closing, 12:00 noon correct'),
  (N'HI_034', 5, 5, 5, 5.00, N'Classic two-guard question and both case analyses correct; picks the opposite door'),
  (N'HI_035', 5, 5, 4, 4.67, N'48 with two valid rules (+2 differences; n^2+2n); one garbled word "विषय संख्याएं"'),
  (N'HI_036', 5, 5, 5, 5.00, N'मोहन > रीना > सोनू > गीता correct'),
  (N'HI_037', 4, 5, 4, 4.33, N'Correctly invalid (denying the antecedent) with good examples; Hindi label "अहेतुुक खंडन" is non-standard and has a typo'),
  (N'HI_038', 5, 5, 5, 5.00, N'7 cows left; correct reading of the riddle'),
  (N'HI_039', 5, 5, 5, 5.00, N'5/36 with all 5 favourable pairs listed'),
  (N'HI_040', 5, 5, 3, 4.33, N'Correct heat-based solution; two key branches contain stray Urdu "اگر" instead of "अगर"'),
  (N'HI_041', 5, 5, 5, 5.00, N'आप/तुम/तू register differences accurate, one example sentence each'),
  (N'HI_042', 5, 5, 5, 5.00, N'Register identified; jargon-free formal rewrite; honest note it sounds stiff in speech'),
  (N'HI_043', 5, 5, 5, 5.00, N'Both idiom meanings and example sentences correct'),
  (N'HI_044', 4, 5, 5, 4.67, N'Formal yet warm and short; "ॐ शांति" and "श्रीचरणों" assume a Hindu colleague, which the prompt does not state'),
  (N'HI_045', 4, 4, 3, 3.67, N'1.8 million and Rs 1.5 lakh/month correct; opening line is confusing and an unnecessary mid-answer "संशोधन" with a crore digression'),
  (N'HI_046', 4, 5, 4, 4.33, N'Core point (tense disambiguates कल) and learner issues correct; invents odd extra meanings ("पूर्णिमा के अलावा की तिथि")'),
  (N'HI_047', 4, 5, 4, 4.33, N'Relationship terms and why "uncle" is insufficient correct; "दादाल" is not the word (ददिहाल)'),
  (N'HI_048', 4, 5, 5, 4.67, N'Regions mostly right (सब्ज़ी north, तरकारी east, भाजी Maharashtra); "पापड़ू" is not a Telugu word for vegetable; भाजी/भजी conflated'),
  (N'HI_049', 5, 5, 4, 4.67, N'Correctly sarcastic with sound cues and replies; garbled "मान Yea बात!" in one reply'),
  (N'HI_050', 5, 5, 5, 5.00, N'Polite, composed, no excuses; clear next step (order number) and refund commitment');

BEGIN TRANSACTION;

UPDATE fe
SET fe.ScoreCorrectness = s.c, fe.ScoreRelevance = s.r, fe.ScoreFluency = s.f, fe.OverallScore = s.o, fe.JudgeNotes = s.n
FROM dbo.FactEvaluation AS fe
JOIN dbo.DimPrompt AS dp ON dp.PromptKey = fe.PromptKey
JOIN #s AS s ON s.prompt_id = dp.PromptID;
DECLARE @fact INT = @@ROWCOUNT;

UPDATE x
SET x.score_correctness = s.c, x.score_relevance = s.r, x.score_fluency = s.f, x.overall_score = s.o, x.judge_notes = s.n
FROM dbo.master_llm_eval_data_scored AS x
JOIN #s AS s ON s.prompt_id = x.prompt_id;
DECLARE @flat INT = @@ROWCOUNT;

IF @fact <> 100 OR @flat <> 100
BEGIN
    ROLLBACK TRANSACTION;
    PRINT 'ROLLED BACK: expected 100 rows in each table. FactEvaluation matched ' + CAST(@fact AS VARCHAR(10)) + ', flat table matched ' + CAST(@flat AS VARCHAR(10));
END
ELSE
BEGIN
    COMMIT TRANSACTION;
    PRINT 'DONE: 100 rows updated in FactEvaluation and in master_llm_eval_data_scored';
END
DROP TABLE #s;
GO

-- Check: about 4.85 for English (50 scored rows) and about 4.79 for Hindi (49 scored rows)
SELECT dp.Language, COUNT(fe.OverallScore) AS scored_rows, ROUND(AVG(CAST(fe.OverallScore AS FLOAT)), 2) AS avg_overall
FROM dbo.FactEvaluation AS fe JOIN dbo.DimPrompt AS dp ON dp.PromptKey = fe.PromptKey
GROUP BY dp.Language;
GO
