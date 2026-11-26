# Plan v1 (SUPERSEDED — see 02-plan-v2.md)

Move all nightly reports to Airflow. Stand up a managed Airflow instance,
write one DAG per report, retire cron.

Phases: (1) provision Airflow, (2) port reports, (3) cut over.

Superseded 2026-07-02: the platform team will not support Airflow for a
single team. See decisions.md D-001 and D-002.
