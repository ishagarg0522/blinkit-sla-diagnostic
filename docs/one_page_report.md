# Sub-10-Minute Compliance: Decision Report

**Headline:** Compliance is 79.01% against an 80% target; the shortfall sits in three of 24 cluster-hour cells: Whitefield - Lunch (42.63%), Andheri - Evening (48.49%), Koramangala - Evening (59.54%).

**Audience and timeline:** Regional operations review; decision at the next weekly review; target deadline 31 March 2027.

**Data source and period:** blinkit_sla.db `orders` (simulated), 5,616 delivered orders, 5 Oct–1 Nov 2026; on time = delivery_minutes <= 10.

## Decision required
The regional operations director: where to add riders or staff, and where to hold back new-customer promotions.

## What we found
1. 8 of 24 cells are below the 80% target; 3 are below 60%.
2. Whitefield - Lunch 42.63% and Andheri - Evening 48.49% (median 11 minutes each) vs best cell Thane - Morning 93.4% (median 8).
3. Compliance fell from 80.97% (first 7 days) to 76.14% (last 7 days); cause unknown.
4. Fruits & Vegetables: 62.4%, vs 81.63–84.74% for the other four categories; cause unknown.

## Evidence
1: cluster_band_cells.csv, 03_segments.sql
2: blinkit_sla_stats.xlsx (Cell Stats), focus_delivery_minutes.csv
3: kpi_summary.csv, daily_compliance.csv, 04_trend.sql
4: category_compliance.csv, 02_aggregation_joins.sql

## Recommendation
- **Start** extra rider cover for Whitefield - Lunch and Andheri - Evening.
- **Stop** adding riders everywhere; 16 of 24 cells already meet 80%.
- **Cap** new-customer promotions in Whitefield and Andheri until those cells reach 80%.
- **Review** Koramangala - Evening (59.54%) with its store managers before adding riders.
- **Review** Fruits & Vegetables picking with the category lead.

## Next steps
- Rider-fleet lead: plan for the two worst cells, by 16 Dec 2026.
- Store managers of the three cells: context, by 16 Dec 2026.
- Category lead: Fruits & Vegetables findings, by 23 Dec 2026.
- Data / BI team: weekly refresh, by 6 Jan 2027.

## Limitations
- Single days are noisy (about 200 delivered orders a day, roughly ±5.6 points); compare weeks.
- No rider, traffic or picking data: causes unknown.
- Fruits & Vegetables orders occur in every cell, so the two effects may overlap.
- Four weeks of simulated data; a seasonal effect could explain part of the drop.
