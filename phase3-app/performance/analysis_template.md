# Task II: Query performance and indexing (fill in with YOUR results)        OWNER: [name]

The assignment requires: a benchmark dataset with a table of about 100,000+ rows built by a script
committed to the repo; at least two frequently used, expensive queries; before/after execution plans
(EXPLAIN ANALYZE); an index you chose and can justify; repeated timings; an honest explanation.
Write the analysis in your own words.

## 0. Benchmark dataset
- Which table(s) did you make large, and how many rows?
- Script name and how to run it (so someone else can reproduce it):
- Why this table? (which app queries touch it?)
- Did you keep the benchmark in a separate database or schema from the real data? Why?

## 1. Query A
**Which app route runs it, and why is it expensive?**

**SQL:**
```sql
-- paste the query
```

**Plan BEFORE the new index (EXPLAIN ANALYZE output):**
```
-- paste
```
Fill in from the plan: access method ____ | estimated rows ____ | actual rows ____ | loops ____ | total time ____

**Index I created and why these columns in this order:**
```sql
-- paste CREATE INDEX
```
Explanation (what does the query filter, join and sort on? which column goes first and why?):

**Plan AFTER:**
```
-- paste
```
Access method ____ | estimated rows ____ | actual rows ____ | loops ____ | total time ____

**Timings (run each version at least 5 times; say how you timed them):**
| Run | Before (ms) | After (ms) |
|---|---|---|
| 1 | | |
| 2 | | |
| 3 | | |
| 4 | | |
| 5 | | |

**Did the index actually help? Why or why not?** (If it did not, say so and explain; that is a good answer.)

**Cost of the index:** extra storage, slower INSERT/UPDATE/DELETE? How would you measure it?

## 2. Query B
(same sections as Query A)

## 3. Conclusions
- Which index was worth keeping and which was not?
- What would you want to measure next?
