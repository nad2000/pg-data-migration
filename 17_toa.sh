#!/usr/bin/env bash

source "$( cd -- "$( dirname -- "${BASH_SOURCE[0]}" )" &> /dev/null && pwd )/common.sh"

has_table toa_preliminary && psql  <<EOF
ALTER TABLE "${SCHEMA}".toa_preliminary ADD COLUMN IF NOT EXISTS toa_share varchar(255) default null;
EOF

has_table ar_toa_preliminary && psql  <<EOF
ALTER TABLE "${SCHEMA}".ar_toa_preliminary ADD COLUMN IF NOT EXISTS toa_share varchar(255) default null;
EOF

has_table toa_full && psql  <<EOF
ALTER TABLE "${SCHEMA}".toa_full ADD COLUMN IF NOT EXISTS toa_share varchar(255) default null;
EOF

has_table ar_toa_full && psql  <<EOF
ALTER TABLE "${SCHEMA}".ar_toa_full ADD COLUMN IF NOT EXISTS toa_share varchar(255) default null;
EOF

has_table ar_toa_preliminary && psql <<EOF
SET search_path TO stage,"\$user",public;
WITH s AS (
  SELECT proposal, toa, toa_share FROM "${SCHEMA}".ar_toa_preliminary
)
INSERT INTO proposal_toa(proposal_id, toa_id, share)
SELECT p.id, toa.id, s.toa_share::int FROM s
JOIN proposal AS p ON p.number=s.proposal
JOIN type_of_activity AS toa ON toa.code=s.toa
ON CONFLICT (proposal_id, toa_id) DO UPDATE
SET share=EXCLUDED.share;
EOF

has_table ar_toa && psql <<EOF
SET search_path TO stage,"\$user",public;
WITH s AS (
  SELECT DISTINCT toa FROM "${SCHEMA}".ar_toa
)
INSERT INTO type_of_activity(code, description)
SELECT toa, toa FROM s
ON CONFLICT (code) DO NOTHING;

WITH s AS (
  SELECT proposal, toa, toa_share FROM "${SCHEMA}".ar_toa
)
INSERT INTO proposal_toa(proposal_id, toa_id, share)
SELECT p.id, toa.id, s.toa_share::int FROM s
JOIN proposal AS p ON p.number=s.proposal
JOIN type_of_activity AS toa ON toa.code=s.toa
ON CONFLICT (proposal_id, toa_id) DO UPDATE
SET share=EXCLUDED.share
WHERE EXCLUDED.share IS NOT NULL;
EOF
