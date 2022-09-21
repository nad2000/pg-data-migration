#!/usr/bin/env bash

source "$( cd -- "$( dirname -- "${BASH_SOURCE[0]}" )" &> /dev/null && pwd )/common.sh"

### ARCHIVED:

has_column ar_proposal funding1 && has_column ar_proposal funding2 && has_column ar_proposal funding3 && psql <<EOF
SET search_path TO stage,"\$user",public;
WITH s AS (
  SELECT 1 AS period, proposal, funding1 AS requested FROM "${SCHEMA}".ar_proposal WHERE funding1 IS NOT NULL AND funding1!=0
  UNION ALL
  SELECT 2, proposal, funding2 FROM "${SCHEMA}".ar_proposal WHERE funding2 IS NOT NULL AND funding2!=0
  UNION ALL
  SELECT 3, proposal, funding3 FROM "${SCHEMA}".ar_proposal WHERE funding3 IS NOT NULL AND funding3!=0
)
INSERT INTO funds_requested(
  period, requested, proposal_id, state)
SELECT
  s.period, s.requested, p.id, 'archived'
FROM s LEFT JOIN proposal AS p ON p."number"=s.proposal
ON CONFLICT (proposal_id, period) DO UPDATE
SET requested=EXCLUDED.requested;
EOF

if has_table ar_funds_requested ; then
psql  <<EOF
SET search_path TO stage,"\$user",public;
INSERT INTO funds_requested(
  period, year, requested, proposal_id, state)
SELECT
  s.period, s.year, s.requested, p.id, 'submitted'
FROM "${SCHEMA}".ar_funds_requested AS s
JOIN proposal AS p ON p.number=s.proposal
LEFT JOIN funds_requested AS d ON d.proposal_id=p.id AND
  (d.period=s.period OR (d.period IS NULL AND s.period IS NULL))
  AND (d.year=s.year OR (d.year IS NULL AND s.year IS NULL))
WHERE d.id IS NULL;
EOF

psql  <<EOF
SET search_path TO stage,"\$user",public;
INSERT INTO funds_requested_history(
  id, period, year, requested, proposal_id, state,
  history_type, history_date, history_change_reason)
SELECT
  d.id, d.period, d.year, d.requested, d.proposal_id, d.state,
  '+', (COALESCE(d.year,p.year)||'-01-01')::timestamp, 'submitted'
FROM funds_requested AS d
JOIN proposal AS p ON p.id=d.proposal_id
LEFT JOIN funds_requested_history AS h ON h.proposal_id=d.proposal_id
  AND (d.period=h.period OR (d.period IS NULL AND h.period IS NULL))
  AND (d.year=h.year OR (d.year IS NULL AND h.year IS NULL))
AND h.history_type='+'
WHERE h.id IS NULL;
EOF

psql  <<EOF
SET search_path TO stage,"\$user",public;
UPDATE funds_requested AS d
SET state='archived'
FROM proposal AS p
JOIN "${SCHEMA}".ar_funds_requested AS s ON p.number=s.proposal
WHERE p.id=d.proposal_id AND d.state!='archived'
  AND s.proposal=p.number
  AND (d.period=s.period OR (d.period IS NULL AND s.period IS NULL))
  AND (d.year=s.year OR (d.year IS NULL AND s.year IS NULL));
EOF

psql  <<EOF
SET search_path TO stage,"\$user",public;
INSERT INTO funds_requested_history(
  id, period, year, requested, proposal_id, state,
  history_type, history_date, history_change_reason)
SELECT
  d.id, d.period, d.year, d.requested, d.proposal_id, d.state,
  '~', (COALESCE(d.year,p.year)||'-12-31')::timestamp, 'archived'
FROM funds_requested AS d
JOIN proposal AS p ON p.id=d.proposal_id
LEFT JOIN funds_requested_history AS h ON h.proposal_id=d.proposal_id
  AND (d.period=h.period OR (d.period IS NULL AND h.period IS NULL))
  AND (d.year=h.year OR (d.year IS NULL AND h.year IS NULL))
  AND h.history_type='~' AND h.state='archived'
WHERE h.id IS NULL;
EOF
fi


# CURRENT:

if has_table funds_requested ; then
psql  <<EOF
SET search_path TO stage,"\$user",public;
INSERT INTO funds_requested(
  period, year, requested, proposal_id, state)
SELECT
  s.period, s.year, s.requested, p.id, 'submitted'
FROM "${SCHEMA}".funds_requested AS s
JOIN proposal AS p ON p.number=s.proposal
LEFT JOIN funds_requested AS d ON d.proposal_id=p.id AND
  (d.period=s.period OR (d.period IS NULL AND s.period IS NULL))
  AND (d.year=s.year OR (d.year IS NULL AND s.year IS NULL))
WHERE d.id IS NULL;
EOF

psql  <<EOF
SET search_path TO stage,"\$user",public;
INSERT INTO funds_requested_history(
  id, period, year, requested, proposal_id, state,
  history_type, history_date, history_change_reason)
SELECT
  d.id, d.period, d.year, d.requested, d.proposal_id, d.state,
  '+', (COALESCE(d.year,p.year)||'-01-01')::timestamp, 'submitted'
FROM funds_requested AS d
JOIN proposal AS p ON p.id=d.proposal_id
LEFT JOIN funds_requested_history AS h ON h.proposal_id=d.proposal_id
  AND (d.period=h.period OR (d.period IS NULL AND h.period IS NULL))
  AND (d.year=h.year OR (d.year IS NULL AND h.year IS NULL))
AND h.history_type='+'
WHERE h.id IS NULL;
EOF
fi
