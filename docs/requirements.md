1. Stakeholder grid
Interest: cares less / cares a lot. Influence: cannot change the work / can change, approve or block it.

#	Stakeholder	Interest	Influence	Quadrant	Action I will take
1	Regional operations director (Mumbai and Bengaluru)	Cares a lot	Can change, approve or block it	Manage Closely	Agree the KPI definition and scope with her first; play back the requirements; take findings to her weekly review.
2	Rider-fleet lead	Cares a lot	Can change, approve or block it	Manage Closely	Check that rider allocation by cluster and hour band is a decision she can actually take; review the bottleneck cells with her before the report goes out.
3	Data / BI team	Cares less	Can change, approve or block it	Keep Satisfied	Confirm that delivery_minutes, the <= 10 rule and the delivered-only denominator match the official compliance figure; get sign-off on the KPI definition.
4	Finance team	Cares less	Can change, approve or block it	Keep Satisfied	Share the cost side of any rider or staff change before the recommendation is final; they approve the headcount budget.
5	Dark-store managers (Andheri, Powai, Thane, Koramangala, Whitefield, Indiranagar)	Cares a lot	Cannot change the work	Keep Informed	Send each manager their own cluster's cells after the review, and ask for on-the-ground context (staffing, picking delays) that the data cannot show.
6	Category team (Fruits & Vegetables, Dairy & Bread, etc.)	Cares a lot	Cannot change the work	Keep Informed	Share the category compliance view, since Fruits & Vegetables may be a picking or stock issue rather than a rider issue.
7	Growth / marketing team (new-customer promotions)	Cares less	Cannot change the work	Monitor	Tell them only if the director decides to hold back promotions in a specific cluster.
Quadrants used: Manage Closely (1, 2), Keep Satisfied (3, 4), Keep Informed (5, 6) and Monitor (7).

Owners of official numbers my KPI must match:

Data / BI team: owns the official delivery-time field (delivery_minutes) and the weekly compliance figure the director already receives. My overall compliance must reconcile to their definition.
Rider-fleet lead: owns the rider delivery records behind delivery_minutes; any disagreement about the times is settled with her.
Regional operations director: owns the KPI itself and its 80% target.
2. Questions and playback
Poor question	Why it was poor (one line)	Open-ended, problem-focused rewrite
"Do you want a bar chart or a line chart?"	It asks her to design the visual before we know what decision it supports.	"When you look at this every week, what decision are you trying to make, and what would you need to see to make it with confidence?"
"Should it be real-time?"	It is a yes/no question that invites "yes" without saying what she would do with live data.	"How quickly can you act once you know a cluster is slipping, and what happens today in the gap between the problem starting and you finding out?"
"Do you need every late order listed?"	It jumps to a solution (a list) and ignores that thousands of rows don't show where the problem is.	"When an order is late, what do you need to know about it (where, when, what kind of order) to decide what to change?"
Playback. You asked for a real-time dashboard of every late order across all stores. What I heard is that the real problem is different. You get one city-wide compliance number each week, so you know the 10-minute promise is slipping in Mumbai and Bengaluru but not where. You only find out which cluster is the problem when customers complain, and meanwhile riders are being added everywhere. You need to see, once a week, which dark-store cluster in which hour band (and which kind of order) is below the 80% target, so you can decide whether to add riders or staff there, or hold back new-customer promotions there. A live feed would not help, because you cannot act on anything daily. So I will build a weekly view of compliance by cluster and hour band, with the worst cells ranked, a category cut, and a one-page report with recommendations. I will not build a real-time list of late orders.

3. Ask → Need → Build
What she asked for	What she actually needs	What I will build
"Real-time dashboard"	To know within days, not months, which cluster to act on	A weekly view of compliance by cluster and hour band (refreshed for the weekly review)
"Every late order"	To see where lateness concentrates, not thousands of rows	24 cluster × hour-band cells, ranked, with the three worst flagged as bottleneck patterns
"Across all stores"	To compare clusters fairly and not be misled by small samples	Cells with a minimum of 150 delivered orders, a 95% interval around delivery time, and a city filter
(implied) "Is it getting worse?"	To know whether the slip is a trend or noise	A daily trend line plus a first-7-days vs last-7-days comparison
(implied) "Is it riders or something else?"	To separate rider capacity from order type	Compliance by product category, with Fruits & Vegetables highlighted
Need statement: The regional operations director needs to see which dark-store cluster and hour band fall below 80% sub-10-minute compliance, every week, so that riders and staff are added only where they are needed and new-customer promotions are held back in the clusters that cannot yet keep the promise.

4. KPI definition: Sub-10-Minute Compliance
Field	Value
Name	Sub-10-Minute Compliance
Definition	The share of delivered orders that reach the customer within 10 minutes (exactly 10 minutes counts as on time).
Question answered	Which clusters, hour bands and categories are failing the 10-minute promise, and by how much?
Formula	SUM(within_sla) * 100.0 / COUNT(delivery_minutes), where within_sla = 1 when delivery_minutes <= 10, else 0. The numerator counts delivered orders with delivery_minutes <= 10; the denominator is delivered orders only (COUNT(delivery_minutes) skips cancelled orders, whose delivery_minutes is NULL).
Counted on	Delivered orders only (status = 'Delivered'). Cancelled orders have no delivery time and are excluded.
Date used	order_date
Cut by	City, cluster, hour band (Morning, Lunch, Afternoon, Evening), cell (cluster × hour band), product category, day
Target	At least 80% in every cluster and every hour band
Deadline	End of the next quarter (31 March 2027)
Starting point	79.01% overall (2026-10-05 to 2026-11-01, 5,616 delivered orders; from Part B Task 3(a))
Owner	Regional operations director
Source	orders table in blinkit_sla.db (built in Part B), joined to dark_stores and hour_bands
Boundary note. Whether an order of exactly 10 minutes counts as on time must be written down, because the two rules give very different answers on the same data. Under the official rule delivery_minutes <= 10, overall compliance is 79.01%, just under the 80% target. Under delivery_minutes < 10, it is 57.75%, far below it. That 21.26-point gap is the share of delivered orders that take exactly 10 minutes. If one team used <= and another used <, they would reach opposite conclusions about whether the target is nearly met, so the rule is fixed as <= 10 (see decision log D1).

5. Decision log and scope
Date	What was decided	Roles that agreed	Why it matters
2026-11-02	D1: An order is on time when delivery_minutes <= 10; exactly 10 minutes counts as on time.	Regional operations director, data / BI team	The < rule would report 57.75% instead of 79.01% on the same orders. Fixing the rule keeps every team's number the same.
2026-11-02	D2: Compliance is measured over delivered orders only; cancelled orders are excluded from both numerator and denominator.	Regional operations director, data / BI team	Cancelled orders have no delivery time. Counting them in the denominator would drag compliance down for a reason that has nothing to do with delivery speed.
2026-11-03	D3: The view refreshes weekly, by cluster and hour band, not in real time.	Regional operations director, rider-fleet lead	She can only act weekly; a weekly cut also has enough orders per cell to be meaningful.
2026-11-03	D4: A cell is reported only if it has at least 150 delivered orders in the period.	Data / BI team	Small cells give unstable percentages; the guard stops one bad evening from flagging a whole cluster.
Out of scope

Item	Reason
Real-time refresh / live late-order feed	The director cannot act on anything daily; weekly is enough for the review (D3).
A row-by-row list of every late order	It does not answer where the problem is; the cell view does. Store managers can query single orders separately.
Root-cause analysis (rider shifts, traffic, picking time, stock-outs)	The data has no rider, traffic or picking fields, so causes cannot be shown; the report says "cause unknown" where needed.
Cancelled-order analysis	Cancellations have no delivery time and are excluded from the KPI by definition (D2).
Cities other than Mumbai and Bengaluru	The slip was raised only for these two cities.
Powai Annex (not yet live)	It handled no orders in the period.
