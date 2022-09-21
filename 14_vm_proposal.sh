#!/usr/bin/env bash

source "$( cd -- "$( dirname -- "${BASH_SOURCE[0]}" )" &> /dev/null && pwd )/common.sh"

has_table ar_vm_preliminary && psql <<EOF
SET search_path TO stage,"\$user",public;
WITH s AS (
  SELECT vmcode, proposal, share FROM "${SCHEMA}".ar_vm_preliminary
)
INSERT INTO proposal_vm(
  proposal_id, proposal_number, vision_matauranga, "share")
SELECT p.id, s.proposal, vm.code, s.share::integer FROM s
JOIN vision_matauranga AS vm ON vm.code=s.vmcode
JOIN proposal AS p ON p."number"=s.proposal
ON CONFLICT (proposal_id, vision_matauranga) DO NOTHING;
EOF

# has_table ar_vm && psql <<EOF
# WITH s AS (
#   SELECT vmcode, proposal, share FROM "${SCHEMA}".ar_vm
# )
# INSERT INTO proposal_vm(proposal_id, vision_matauranga_id, "share")
# SELECT p.id, vm.id, s.share::integer FROM s
# JOIN vision_matauranga AS vm ON vm.code=s.vmcode
# JOIN proposal AS p ON p."number"=s.proposal
# ON CONFLICT (proposal_id, vision_matauranga_id) DO NOTHING;
# EOF

has_column ar_vm app_id && psql <<EOF
SET search_path TO stage,"\$user",public;
WITH s AS (
  SELECT 'ECS' AS vmcode, proposal, economy_share AS "share" FROM "${SCHEMA}".ar_vm WHERE economy
  UNION
  SELECT 'ENS', proposal, environment_share FROM "${SCHEMA}".ar_vm WHERE environment
  UNION
  SELECT 'HSW', proposal, health_share FROM "${SCHEMA}".ar_vm WHERE health
  UNION
  SELECT 'INK', proposal, knowledge_share FROM "${SCHEMA}".ar_vm WHERE knowledge
  UNION
  SELECT 'NA', proposal, 0 FROM "${SCHEMA}".ar_vm WHERE notapply
)
INSERT INTO proposal_vm(
  proposal_id, proposal_number, vision_matauranga, "share")
SELECT p.id, s.proposal, vm.code, s.share::integer FROM s
JOIN vision_matauranga AS vm ON vm.code=s.vmcode
JOIN proposal AS p ON p."number"=s.proposal
ON CONFLICT (proposal_id, vision_matauranga) DO UPDATE
SET "share"=EXCLUDED."share";
EOF

has_column ar_vm notes && psql <<EOF
SET search_path TO stage,"\$user",public;
INSERT INTO proposal_vm_notes(
  proposal_number, notes, proposal_id)
SELECT s.proposal, s.notes, p.id FROM "${SCHEMA}".ar_vm AS s
LEFT JOIN proposal AS p ON p."number"=s.proposal
WHERE s.notes IS NOT NULL AND trim(s.notes) != ''
ON CONFLICT (proposal_id) DO UPDATE
SET (proposal_number, notes, proposal_id)
= ROW (EXCLUDED.proposal_number, EXCLUDED.notes, EXCLUDED.proposal_id);
EOF

has_table vm_preliminary && psql <<EOF
ALTER TABLE "${SCHEMA}".vm_preliminary ADD COLUMN IF NOT EXISTS "share" varchar(255) NULL;
EOF

has_table vm_preliminary && psql <<EOF
SET search_path TO stage,"\$user",public;
WITH s AS (
  SELECT vmcode, proposal, NULL AS share FROM "${SCHEMA}".vm_preliminary
)
INSERT INTO proposal_vm(
  proposal_id, proposal_number, vision_matauranga, "share")
SELECT p.id, s.proposal, vm.code, s.share::integer FROM s
JOIN vision_matauranga AS vm ON vm.code=s.vmcode
JOIN proposal AS p ON p."number"=s.proposal
ON CONFLICT (proposal_id, vision_matauranga) DO UPDATE
SET "share"=EXCLUDED."share";
EOF

has_table visionmatauranga && psql <<EOF
SET search_path TO stage,"\$user",public;
ALTER TABLE  "${SCHEMA}".visionmatauranga ALTER COLUMN id TYPE varchar(40);

UPDATE "${SCHEMA}".visionmatauranga
SET id='${DEFAULT_FUND3}-'||id
WHERE id ~ '^[0-9][0-9]';

WITH s AS (
SELECT id AS proposal, 'ENS' AS vmcode
        FROM "${SCHEMA}".visionmatauranga
	WHERE taiao
UNION ALL
SELECT id, 'HSW'
	FROM "${SCHEMA}".visionmatauranga
	WHERE hauora
UNION ALL
SELECT id, 'INK'
	FROM "${SCHEMA}".visionmatauranga
	WHERE matauranga
UNION ALL
SELECT id, 'ECS'
	FROM "${SCHEMA}".visionmatauranga
	WHERE innovation
)
INSERT INTO proposal_vm(
  proposal_id, proposal_number, vision_matauranga, "share")
SELECT p.id, s.proposal, vm.code, NULL FROM s
JOIN vision_matauranga AS vm ON vm.code=s.vmcode
JOIN proposal AS p ON p."number"=s.proposal
ON CONFLICT (proposal_id, vision_matauranga) DO UPDATE
SET "share"=EXCLUDED."share";
EOF
