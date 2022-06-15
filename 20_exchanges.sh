#!/usr/bin/env bash

source "$( cd -- "$( dirname -- "${BASH_SOURCE[0]}" )" &> /dev/null && pwd )/common.sh"

has_table ar_exchanges && psql  <<EOF
INSERT INTO proposal_exchange (
  id, proposal_number, traveller, country_name,
  start_date, duration_days, country_code,
  proposal_id)
SELECT s.recno, s.proposal, s.traveller, s.country,
  s.start_date, s.duration_days,
  c.code, p.id
FROM "${SCHEMA}".ar_exchanges AS s
LEFT JOIN proposal AS p
  ON p."number"=s.proposal
LEFT JOIN country AS c
  ON upper(c.name)=upper(s.country)
ON CONFLICT (id)
DO NOTHING;
EOF

has_table exchanges && psql  <<EOF
INSERT INTO proposal_exchange (
  id, proposal_number, traveller, country_name,
  start_date, duration_days, country_code,
  proposal_id)
SELECT s.recno, s.proposal, s.traveller, s.country,
  s.start_date, s.duration_days,
  c.code, p.id
FROM "${SCHEMA}".exchanges AS s
LEFT JOIN proposal AS p
  ON p."number"=s.proposal
LEFT JOIN country AS c
  ON upper(c.name)=upper(s.country)
ON CONFLICT (id)
DO NOTHING;
EOF
