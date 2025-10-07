#!/usr/bin/env bash

source "$( cd -- "$( dirname -- "${BASH_SOURCE[0]}" )" &> /dev/null && pwd )/common.sh"

has_table ar_exchanges && psql  <<EOF
SET search_path TO stage,"\$user",public;
INSERT INTO proposal_exchange (
  id, proposal_number, traveller, country_name,
  start_date, duration_days, country,
  proposal_id)
SELECT s.recno, s.proposal, s.traveller, s.country,
  s.start_date, s.duration_days,
  c.code, p.id
FROM "${SCHEMA}".ar_exchanges AS s
LEFT JOIN proposal AS p
  ON p."number"=s.proposal
LEFT JOIN country AS c
  ON upper(c.name)=upper(s.country)
ON CONFLICT (id) DO NOTHING;
EOF

has_table exchanges && psql  <<EOF
SET search_path TO stage,"\$user",public;
UPDATE "${SCHEMA}".exchanges SET start_date='12/09/2018' WHERE start_date='12/091/2018';
UPDATE "${SCHEMA}".exchanges SET start_date='13/11/2019' WHERE start_date='11/13/2019';
INSERT INTO contract_exchange (
  id, contract_number, traveller, country_name, is_reported, notes,
  start_date_value,
  start_date, duration_days, country,
  contract_id)
SELECT s.id, s.contract, s.traveller, s.country, s.reported, s."reporting notes",
  s.start_date,
  CASE
    WHEN s.start_date IS NOT NULL AND s.start_date LIKE '?/%' THEN to_date(replace(s.start_date, '?/', '01/'), 'dd/mm/yyyy')::date
    WHEN count_substr(s.start_date, '/')=2 THEN to_date(s.start_date, 'dd/mm/yyyy')::date
    ELSE NULL::date
  END,
  s.duration_days,
  c.code,
  co.id
FROM "${SCHEMA}".exchanges AS s
LEFT JOIN contract AS co ON co."number"=s.contract
LEFT JOIN country AS c
  ON upper(c.name)=upper(s.country)
ON CONFLICT (id) DO NOTHING;
EOF
