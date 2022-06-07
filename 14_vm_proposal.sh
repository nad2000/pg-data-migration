#!/usr/bin/env bash

source "$( cd -- "$( dirname -- "${BASH_SOURCE[0]}" )" &> /dev/null && pwd )/common.sh"

has_table ar_vm_preliminary && psql <<EOF
WITH s AS (
  SELECT vmcode, proposal, share FROM "${SCHEMA}".ar_vm_preliminary
)
INSERT INTO proposal_vm(proposal_id, vision_matauranga_id, "share")
SELECT p.id, vm.id, s.share::integer FROM s
JOIN vision_matauranga AS vm ON vm.code=s.vmcode
JOIN proposal AS p ON p."number"=s.proposal
ON CONFLICT (proposal_id, vision_matauranga_id) DO NOTHING;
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

has_table vm_preliminary && psql <<EOF
ALTER TABLE "${SCHEMA}".vm_preliminary ADD COLUMN IF NOT EXISTS "share" varchar(255) NULL;
EOF

has_table vm_preliminary && psql <<EOF
WITH s AS (
  SELECT vmcode, proposal, NULL AS share FROM "${SCHEMA}".vm_preliminary
)
INSERT INTO proposal_vm(proposal_id, vision_matauranga_id, "share")
SELECT p.id, vm.id, s.share::integer FROM s
JOIN vision_matauranga AS vm ON vm.code=s.vmcode
JOIN proposal AS p ON p."number"=s.proposal
ON CONFLICT (proposal_id, vision_matauranga_id) DO NOTHING;
EOF

has_table visionmatauranga && psql <<EOF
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
INSERT INTO proposal_vm(proposal_id, vision_matauranga_id, "share")
SELECT p.id, vm.id, NULL FROM s
JOIN vision_matauranga AS vm ON vm.code=s.vmcode
JOIN proposal AS p ON p."number"=s.proposal
ON CONFLICT (proposal_id, vision_matauranga_id) DO NOTHING;
EOF
