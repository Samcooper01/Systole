# Run: &lt;campaign&gt;/&lt;point&gt;

- **Date:** YYYY-MM-DD
- **Stage:** A | B | C
- **Campaign:** &lt;name&gt;

## Goal / hypothesis
What this run is testing, and what result would confirm or reject it.

## Config delta
What changed versus the previous point (the exact fragment or parameter), so the step is reproducible.

## Result
- **Functional:** PASS / FAIL (against which golden reference, and bit-exact or within-tolerance).
- **Key metrics:** the numbers that matter for this run (cycles, array utilization, area and its share, power and its share, maximum clock frequency, the figure of merit). Full numbers live in `metrics.json`.

## Decision
Keep or back off, with a one-line rationale (did both gates hold? did the figure of merit improve?).

## What we learned
One or two lines: the insight this run adds to the journal. This is the resume/report material.
