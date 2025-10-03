#!/usr/bin/env bash

source "$( cd -- "$( dirname -- "${BASH_SOURCE[0]}" )" &> /dev/null && pwd )/common.sh"

has_table ar_toa && psql <<EOF
SET search_path TO stage,"\$user",public;
WITH s AS (
  SELECT DISTINCT toa FROM "${SCHEMA}".ar_toa
)
INSERT INTO type_of_activity(code, description)
SELECT toa, toa FROM s
ON CONFLICT (code) DO NOTHING;
EOF

for table in ar_toa ar_toa_preliminary ar_toa_full toa_preliminary toa_full ; do 
    if has_table "${table}" ; then
        # basic_percent, strategic_percent, applied_percent, experimental_percent
        if has_column "${table}" basic_percent ; then psql  <<EOF
SET search_path TO stage,"\$user",public;
WITH s AS (
  SELECT proposal, '01' AS toa, basic_percent AS toa_share FROM "${SCHEMA}"."${table}"
  UNION
  SELECT proposal, '02', strategic_percent FROM "${SCHEMA}"."${table}"
  UNION
  SELECT proposal, '03', applied_percent FROM "${SCHEMA}"."${table}"
  UNION
  SELECT proposal, '04', experimental_percent FROM "${SCHEMA}"."${table}"
)
INSERT INTO proposal_toa(proposal_id, toa_id, share)
SELECT p.id, toa.id, s.toa_share::int FROM s
JOIN proposal AS p ON p.number=s.proposal
JOIN type_of_activity AS toa ON toa.code=s.toa
ON CONFLICT (proposal_id, toa_id) DO UPDATE
SET share=EXCLUDED.share;
EOF
        else psql  <<EOF
SET search_path TO stage,"\$user",public;
ALTER TABLE "${SCHEMA}"."${table}" ADD COLUMN IF NOT EXISTS toa_share varchar(255) default null;
\echo INSERT INTO proposal_toa... from "${SCHEMA}"."${table}"
WITH s AS (
  SELECT proposal, toa, toa_share FROM "${SCHEMA}"."${table}"
)
INSERT INTO proposal_toa(proposal_id, toa_id, share)
SELECT p.id, toa.id, s.toa_share::int FROM s
JOIN proposal AS p ON p.number=s.proposal
JOIN type_of_activity AS toa ON toa.code=s.toa
ON CONFLICT (proposal_id, toa_id) DO UPDATE
SET share=EXCLUDED.share;
EOF
        fi
    fi
done

# has_table ar_toa_preliminary && psql <<EOF
# SET search_path TO stage,"\$user",public;
# WITH s AS (
#   SELECT proposal, toa, toa_share FROM "${SCHEMA}".ar_toa_preliminary
# )
# INSERT INTO proposal_toa(proposal_id, toa_id, share)
# SELECT p.id, toa.id, s.toa_share::int FROM s
# JOIN proposal AS p ON p.number=s.proposal
# JOIN type_of_activity AS toa ON toa.code=s.toa
# ON CONFLICT (proposal_id, toa_id) DO UPDATE
# SET share=EXCLUDED.share;
# EOF
# 
# has_table ar_toa && psql <<EOF
# SET search_path TO stage,"\$user",public;
# 
# WITH s AS (
#   SELECT proposal, toa, toa_share FROM "${SCHEMA}".ar_toa
# )
# INSERT INTO proposal_toa(proposal_id, toa_id, share)
# SELECT p.id, toa.id, s.toa_share::int FROM s
# JOIN proposal AS p ON p.number=s.proposal
# JOIN type_of_activity AS toa ON toa.code=s.toa
# ON CONFLICT (proposal_id, toa_id) DO UPDATE
# SET share=EXCLUDED.share
# WHERE EXCLUDED.share IS NOT NULL;
# EOF
