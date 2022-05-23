#!/usr/bin/env bash

source "$( cd -- "$( dirname -- "${BASH_SOURCE[0]}" )" &> /dev/null && pwd )/common.sh"

### ARCHIVED:

if has_table ar_funds_requested ; then
psql  <<EOF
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
