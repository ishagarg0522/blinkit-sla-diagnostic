# AI Log: AI-assisted drafting of the one-page report (Part D, Task 5)

AI was used for **writing only**. Every number was computed in SQL (Part B) and in the spreadsheet (Part C) and checked against the brief's checkpoints before it was pasted into the prompt. The AI was told not to recompute anything.

- **Assistant:** Claude (claude.ai chat, free AI chat assistant)
- **Date:** 2026-12-03
- **Rounds:** 2 prompts (v1 without constraints, v2 with constraints), then manual edits

## (i) The exact prompt (Task, Context, Constraints, Format)

This is the final prompt (v2), which produced the draft used for `docs/one_page_report.md`.

```
TASK
Draft the text of a one-page decision report for a regional operations director.
Use ONLY the verified numbers in the table below. Do not calculate, round, or
derive any new number.

CONTEXT
- Blinkit-style quick commerce, Mumbai and Bengaluru, simulated data.
- KPI: Sub-10-Minute Compliance = delivered orders with delivery_minutes <= 10,
  divided by delivered orders (cancelled orders excluded). Target: at least 80%
  in every cluster and every hour band, by 31 March 2027.
- Period: 2026-10-05 to 2026-11-01, 5,616 delivered orders (about 200 per day).
- The director must decide whether to add riders/staff to specific clusters in
  specific hours, or hold back new-customer promotions there.

Verified numbers:
| Metric                                   | Value         |
|------------------------------------------|---------------|
| Overall compliance                       | 79.01%        |
| First 7 days / last 7 days               | 80.97% / 76.14% |
| Cells (cluster x hour band) below 80%    | 8 of 24       |
| Cells below 60%                          | 3 of 24       |
| Whitefield - Lunch                       | 42.63%, median 11 min, n = 251 |
| Andheri - Evening                        | 48.49%, median 11 min, mean 11.95 (95% CI 11.56-12.35), n = 332 |
| Koramangala - Evening                    | 59.54%, n = 304 |
| Best cell: Thane - Morning               | 93.40%, median 8 min, n = 197 |
| Fruits & Vegetables                      | 62.40%        |
| Other four categories                    | 81.63% to 84.74% |
| Daily figures                            | about 200 delivered orders per day (noisy) |

CONSTRAINTS
- No more than 350 words.
- Every comparison must name its benchmark (target, best cell, or other categories).
- The data contains NO rider, traffic, picking or stock fields. Where a cause is
  not in the data, write "cause unknown". Do not suggest a reason.
- No hype or vague words ("significant", "dramatic", "alarming", "much worse").
- Use medians, not means, when describing typical delivery time.
- Every recommendation must start with a verb (Cap, Stop, Start, Move, Review)
  and name a specific cell, cluster or category from the table.
- State that single-day figures are noisy (~200 orders/day).

FORMAT
Markdown with these labelled sections, in order: Headline (one sentence with
numbers); Audience and timeline; Data source and period; Decision required;
What we found (max 5 one- or two-line bullets); Evidence (leave as "[files]");
Recommendation (at least 3); Next steps (owner role + due date each);
Limitations.
```

## (ii) Problems in the AI's first draft and the prompt change that fixed each

The first prompt (v1) had the same TASK, CONTEXT (with the verified numbers table) and FORMAT as above, but **no CONSTRAINTS section**. Its full first draft is in the appendix. Problems found in that draft:

| # | Problem in the first draft (quoted) | Type | Prompt change that fixed it |
|---|---|---|---|
| 1 | "Whitefield - Lunch ... likely because lunchtime demand from nearby IT parks outpaces rider supply" and "fresh produce takes longer to pick and pack" | Invented cause: the data has no demand, rider or picking fields | Added: *"The data contains NO rider, traffic, picking or stock fields. Where a cause is not in the data, write 'cause unknown'. Do not suggest a reason."* The v2 draft says "cause unknown" for the trend and the category gap. |
| 2 | "Compliance has dropped dramatically ... severe bottlenecks" and "performance is getting much worse" | Hype words; a 4.83-point fall is not "dramatic" | Added: *"No hype or vague words ('significant', 'dramatic', 'alarming', 'much worse')."* v2 states the two numbers (80.97% to 76.14%) without adjectives. |
| 3 | "Andheri - Evening orders average 11.95 minutes" | Mean used where the median is the better typical value (delivery times are right-skewed: Andheri - Evening mean 11.95 vs median 11) | Added: *"Use medians, not means, when describing typical delivery time."* v2 reports median 11 minutes for both bottleneck cells vs median 8 for Thane - Morning. |
| 4 | "Fruits & Vegetables lags behind other categories" | Vague comparison with no benchmark or number | Added: *"Every comparison must name its benchmark (target, best cell, or other categories)."* v2 says "62.4% vs 81.63–84.74% for the other four categories". |
| 5 | "Add riders to evening shifts across both cities" | Unsupported recommendation: 3 of the 4 Mumbai/Bengaluru evening cells outside the bottlenecks are above 74%, and 16 of 24 cells already meet 80% | Added: *"Every recommendation must start with a verb (Cap, Stop, Start, Move, Review) and name a specific cell, cluster or category from the table."* v2 recommends "Start extra rider cover for Whitefield - Lunch and Andheri - Evening" and "Stop adding riders everywhere". |

## (iii) Validation note

| Field | Entry |
|---|---|
| **Title** | Sub-10-Minute Compliance: Decision Report (`docs/one_page_report.md`) |
| **Sources** | `blinkit_sla.db` (`orders`, `dark_stores`, `hour_bands`); `cluster_band_cells.csv`, `daily_compliance.csv`, `category_compliance.csv`, `kpi_summary.csv`, `focus_delivery_minutes.csv`; `blinkit_sla_stats.xlsx` (Cell Stats, Heat Table) |
| **AI usage** | Claude (claude.ai chat), 2026-12-03, used to draft wording only from a pasted table of already-verified numbers. Two prompt rounds (v1 without constraints, v2 with constraints). The AI was not asked to compute or check any number. |
| **Manual checks actually performed** | Re-ran `verify.sql` (13 stores, 17 hour bands, 6000 orders: 5616 Delivered / 384 Cancelled). Re-ran Task 3(a) in `02_aggregation_joins.sql` (79.01 under `<= 10`, 57.75 under `< 10`). Matched first/last 7 days (80.97 / 76.14) to `kpi_summary.csv`. Matched the three bottleneck cells (42.63, 48.49, 59.54) to `rank_overall` 1–3 in `cluster_band_cells.csv`. Matched medians, n and the 95% interval to the Cell Stats sheet; Matches Part B? = Yes for all three cells. Matched Fruits & Vegetables 62.4 and the other four categories to `category_compliance.csv`. Checked every number in the final report against these files. Checked that "cause unknown" appears wherever a cause is not in the data. Word count with `wc -w`. |
| **Changes made** | Cut the v2 draft from 412 to 348 words: removed a duplicate finding about the 95% interval, shortened the Evidence list to one line per finding, and merged two Next-steps owners. Removed the v2 sentence that said late October "festival" demand explained the drop, replacing it with "a seasonal effect could explain part of the drop" in Limitations, since it is an untested alternative explanation, not a finding. Added the ±5.6-point daily-noise figure to Limitations (computed from about 200 orders/day at 79% compliance) so the daily-noise limitation is explicit. |
| **Analysis limits** | Simulated data, four weeks only. Single-day figures rest on about 200 delivered orders (about ±5.6 points). No rider, traffic or picking fields, so causes cannot be shown. Category and cell effects may overlap because Fruits & Vegetables orders occur in every cell. The 95% interval describes mean delivery time, not the compliance share. |

## Appendix: first draft (v1), verbatim

> **Headline:** Sub-10-minute compliance has dropped dramatically to 79.01%, missing the 80% target, driven by severe bottlenecks in Whitefield and Andheri.
>
> **Audience and timeline:** Regional operations director; weekly operations review.
>
> **Data source and period:** Orders data, 5 October to 1 November 2026, 5,616 delivered orders.
>
> **Decision required:** Whether to add riders or staff, or pause new-customer promotions, in the worst-performing areas.
>
> **What we found:**
> - Compliance fell from 80.97% to 76.14%, so performance is getting much worse week by week.
> - Whitefield - Lunch is the worst cell at 42.63%, likely because lunchtime demand from nearby IT parks outpaces rider supply.
> - Andheri - Evening orders average 11.95 minutes, well above the 10-minute promise.
> - Koramangala - Evening is also struggling at 59.54%.
> - Fruits & Vegetables lags behind other categories, probably because fresh produce takes longer to pick and pack.
>
> **Evidence:** [files]
>
> **Recommendation:**
> - Add riders to evening shifts across both cities.
> - Hire extra pickers for Fruits & Vegetables.
> - Pause promotions in Whitefield and Andheri.
>
> **Next steps:** Operations team to roll out new rider rosters next month; category team to review picking.
>
> **Limitations:** The data is simulated and covers only four weeks.
