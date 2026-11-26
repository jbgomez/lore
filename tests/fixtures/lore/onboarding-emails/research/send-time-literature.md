# Send-time effects: what is known

Notes for designing the M3 experiment.

- Published benchmarks from email providers mostly report aggregate open rates
  by hour and are confounded by sender mix; they are weak evidence for any one
  product.
- The consistent finding across the more careful studies is that *local*
  morning (roughly 08:00–10:00) outperforms local evening for
  action-oriented email, with effects in the range of a few percent relative,
  not multiples.
- Effects on opens are larger than effects on downstream actions. Our goal
  metric should be the action each email promotes (project created,
  collaborator invited, upgrade), not opens.
- Day-of-week interacts with hour. With a signup-relative schedule we cannot
  control day-of-week, so the analysis has to stratify by it or the comparison
  between buckets is biased by signup-day patterns.
- Three arms is the most our signup volume supports at a four-week horizon if
  we want to detect a 5% relative difference in the day-2 action rate.
