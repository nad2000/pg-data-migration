#!/usr/bin/env bash

source "$( cd -- "$( dirname -- "${BASH_SOURCE[0]}" )" &> /dev/null && pwd )/common.sh"

# Rename '%_share' to 'share' columnt name
for t in $(psql -A -X -n -t -c "SELECT table_name FROM information_schema.columns WHERE column_name='rcc_share' AND table_name ~ 'rcc' AND table_schema='${SCHEMA}';"); do 
    psql  <<EOF
ALTER TABLE "${SCHEMA}".$t RENAME COLUMN rcc_share TO "share";
EOF
done


has_table ar_rcc_preliminary && psql  <<EOF
SET search_path TO stage,"\$user",public;
ALTER TABLE "${SCHEMA}".ar_rcc_preliminary ADD COLUMN IF NOT EXISTS "share" smallint default null;
WITH s AS (
  SELECT proposal, rcc, "share" FROM  "${SCHEMA}".ar_rcc_preliminary)
INSERT INTO proposal_rcc(proposal_id, rcc_id, share)
SELECT DISTINCT ON (p.id, r.id) p.id, r.id, s."share"::int
FROM s
  JOIN proposal AS p ON p.number=s.proposal
  JOIN rcc AS r ON r.rcc=s.rcc
ORDER BY p.id, r.id, s."share"::int DESC
ON CONFLICT (proposal_id, rcc_id) DO UPDATE
SET "share"=EXCLUDED."share"
WHERE EXCLUDED."share" IS NOT NULL;
EOF

has_table ar_rcc_full && psql  <<EOF
SET search_path TO stage,"\$user",public;
ALTER TABLE "${SCHEMA}".ar_rcc_full ADD COLUMN IF NOT EXISTS "share" smallint default null;
WITH pr AS (
  SELECT proposal, rcc, "share" FROM  "${SCHEMA}".ar_rcc_full)
INSERT INTO proposal_rcc(proposal_id, rcc_id, share)
SELECT DISTINCT ON (proposal.id, rcc.id) proposal.id, rcc.id, pr."share"::int
FROM pr
  JOIN proposal ON proposal.number=pr.proposal
  JOIN rcc ON rcc.rcc=pr.rcc
ORDER BY proposal.id, rcc.id, pr."share"::int DESC
ON CONFLICT (proposal_id, rcc_id) DO UPDATE
SET "share"=EXCLUDED."share"
WHERE EXCLUDED."share" IS NOT NULL;
EOF

has_table rcc_preliminary && psql  <<EOF
SET search_path TO stage,"\$user",public;
ALTER TABLE "${SCHEMA}".rcc_preliminary ADD COLUMN IF NOT EXISTS "share" smallint default null;
WITH pr AS (
  SELECT proposal, rcc, "share" FROM  "${SCHEMA}".rcc_preliminary)
INSERT INTO proposal_rcc(proposal_id, rcc_id, share)
SELECT DISTINCT ON (proposal.id, rcc.id) proposal.id, rcc.id, pr."share"::int
FROM pr
  JOIN proposal ON proposal.number=pr.proposal
  JOIN rcc ON rcc.rcc=pr.rcc
ORDER BY proposal.id, rcc.id, pr."share"::int DESC
ON CONFLICT (proposal_id, rcc_id) DO UPDATE
SET "share"=EXCLUDED."share"
WHERE EXCLUDED."share" IS NOT NULL;
EOF

has_table rcc_full && psql  <<EOF
SET search_path TO stage,"\$user",public;
ALTER TABLE "${SCHEMA}".rcc_full ADD COLUMN IF NOT EXISTS "share" smallint default null;
WITH pr AS (
  SELECT proposal, rcc, "share" FROM  "${SCHEMA}".rcc_full)
INSERT INTO proposal_rcc(proposal_id, rcc_id, share)
SELECT DISTINCT ON (proposal.id, rcc.id) proposal.id, rcc.id, pr."share"::int
FROM pr
  JOIN proposal ON proposal.number=pr.proposal
  JOIN rcc ON rcc.rcc=pr.rcc
ORDER BY proposal.id, rcc.id, pr."share"::int DESC
ON CONFLICT (proposal_id, rcc_id) DO UPDATE
SET "share"=EXCLUDED."share"
WHERE EXCLUDED."share" IS NOT NULL;
EOF

has_table ar_rcc && psql  <<EOF
SET search_path TO stage,"\$user",public;
INSERT INTO proposal_rcc(proposal_id, rcc_id, share)
SELECT DISTINCT ON (proposal.id, rcc.id) proposal.id, rcc.id, s."share"::int
FROM "${SCHEMA}".ar_rcc AS s
  JOIN proposal ON proposal.number=s.proposal
  JOIN rcc ON rcc.rcc=s.rcc_code
ORDER BY proposal.id, rcc.id, s."share"::int DESC
ON CONFLICT (proposal_id, rcc_id) DO UPDATE
SET "share"=EXCLUDED."share"
WHERE EXCLUDED."share" IS NOT NULL;
EOF

psql  <<EOF
SET search_path TO stage,"\$user",public;
INSERT INTO proposal_rcc_history(
  id, proposal_id, rcc_id, share, history_type, history_date, history_change_reason)
SELECT
  pr.id, pr.proposal_id, pr.rcc_id, pr.share, '+', (p.year||'-01-01')::timestamp, 'submitted'
FROM proposal_rcc AS pr
JOIN proposal AS p ON p.id=pr.proposal_id
LEFT JOIN proposal_rcc_history AS prh ON prh.id=pr.id AND prh.history_type='+'
WHERE prh.id IS NULL;
EOF

if has_table rcc_preliminary && has_table ar_rcc_preliminary && has_table rcc_full && has_table ar_rcc_full ; then
psql  <<EOF
SET search_path TO stage,"\$user",public;
WITH pr AS (
  SELECT proposal, rcc, share::int FROM  "${SCHEMA}".ar_rcc_preliminary
  UNION
  SELECT proposal, rcc, share::int FROM  "${SCHEMA}".rcc_preliminary
  EXCEPT
  SELECT proposal, rcc, share::int FROM "${SCHEMA}".ar_rcc_full
  EXCEPT
  SELECT proposal, rcc, share::int FROM "${SCHEMA}".rcc_full),
  deleted_pr AS (
    SELECT d.*
    FROM pr
      JOIN proposal ON proposal.number=pr.proposal
      JOIN rcc ON rcc.rcc=pr.rcc
      JOIN proposal_rcc AS d ON d.proposal_id=proposal.id AND d.rcc_id=rcc.id)
INSERT INTO proposal_rcc_history(
  id, proposal_id, rcc_id, share, history_type, history_date, history_change_reason)
SELECT
  deleted_pr.id, deleted_pr.proposal_id, deleted_pr.rcc_id,
  deleted_pr.share, '-', (p.year||'-02-01')::timestamp, 'accepted'
FROM deleted_pr
JOIN proposal AS p ON p.id=deleted_pr.proposal_id
LEFT JOIN proposal_rcc_history AS prh ON prh.proposal_id=deleted_pr.proposal_id
  AND prh.rcc_id=deleted_pr.rcc_id
  AND prh.history_type='-'
WHERE prh.id IS NULL;
EOF

psql  <<EOF
SET search_path TO stage,"\$user",public;
WITH pr AS (
  SELECT proposal, rcc, share::int FROM "${SCHEMA}".ar_rcc_preliminary
  UNION
  SELECT proposal, rcc, share::int FROM  "${SCHEMA}".rcc_preliminary
  EXCEPT
  SELECT proposal, rcc, share::int FROM "${SCHEMA}".ar_rcc_full
  EXCEPT
  SELECT proposal, rcc, share::int FROM "${SCHEMA}".rcc_full),
  deleted_pr AS (
    SELECT d.id
    FROM pr
      JOIN proposal ON proposal.number=pr.proposal
      JOIN rcc ON rcc.rcc=pr.rcc
      JOIN proposal_rcc AS d ON d.proposal_id=proposal.id AND d.rcc_id=rcc.id)
DELETE FROM proposal_rcc AS pr
USING deleted_pr AS d
WHERE pr.id=d.id;
EOF
fi

has_table ar_rcc_propoposal_tabular && psql  <<EOF
SET search_path TO stage,"\$user",public;
-- ALTER TABLE "${SCHEMA}".ar_rcc_propoposal_tabular ADD COLUMN IF NOT EXISTS "share" varchar(255) default null;
WITH s AS (
  SELECT proposal, rcc, "share" FROM  "${SCHEMA}".ar_rcc_propoposal_tabular)
INSERT INTO proposal_rcc(proposal_id, rcc_id, share)
SELECT DISTINCT ON (p.id, r.id) p.id, r.id, s."share"::int
FROM s
  JOIN proposal AS p ON p.number=s.proposal
  JOIN rcc AS r ON r.rcc=s.rcc
ORDER BY p.id, r.id, s."share"::int DESC
ON CONFLICT (proposal_id, rcc_id) DO UPDATE
SET "share"=EXCLUDED."share"
WHERE EXCLUDED."share" IS NOT NULL;
EOF

echo '***** %_for ... ****'
psql  <<EOF
SET search_path TO stage,"\$user",public;
INSERT INTO contract_for(contract_id, code, share)
SELECT DISTINCT s.contract_id, f.code, s.share
FROM contract_rcc AS s
JOIN field_of_research AS f ON f.rcc_id=s.rcc_id
LEFT JOIN contract_for AS d ON d.code=f.code AND d.contract_id=s.contract_id
WHERE d.id IS NULL;

INSERT INTO proposal_for(proposal_id, share, code)
SELECT DISTINCT s.proposal_id, s.share, f.code
FROM proposal_rcc AS s
JOIN field_of_research AS f ON f.rcc_id=s.rcc_id
LEFT JOIN proposal_for AS d ON d.code=f.code AND d.proposal_id=s.proposal_id
WHERE d.id IS NULL;
EOF
