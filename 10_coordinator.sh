#!/usr/bin/env bash

source "$( cd -- "$( dirname -- "${BASH_SOURCE[0]}" )" &> /dev/null && pwd )/common.sh"

has_table coor_roles && psql <<EOF
SET search_path TO stage,"\$user",public;
INSERT INTO coordinator_role(code, description)
SELECT "role", description FROM "${SCHEMA}".coor_roles
ON CONFLICT (code) DO UPDATE SET description = EXCLUDED.description;
EOF

psql <<EOF
SET search_path TO stage,"\$user",public;
WITH r AS (
SELECT CASE code
  WHEN 'MF' THEN 'MAR'
  WHEN 'RF' THEN 'RFT'
  WHEN 'RD' THEN 'RDF'
  END AS coordinator_role, id AS fund_id
FROM fund)
INSERT INTO coordinator_role_fund(coordinator_role, fund_id)
SELECT coordinator_role, fund_id
FROM r
WHERE coordinator_role IS NOT NULL
ON CONFLICT (coordinator_role, fund_id) DO NOTHING;
EOF

psql <<EOF
SET search_path TO stage,"\$user",public;
WITH c AS (
  SELECT DISTINCT ON (p.source_id, p.coordinator_id, p.fund_id)
    upper(s.code) AS source_code,
    true AS is_active,
    p.coordinator_id AS person_id,
    crf.coordinator_role AS role_code,
    p.source_id
  FROM proposal AS p
  JOIN "source" AS s ON s.id=p.source_id
  JOIN coordinator_role_fund AS crf ON crf.fund_id=p.fund_id
  WHERE p.coordinator_id IS NOT NULL
  ORDER BY
    p.source_id, p.coordinator_id, p.fund_id, p.year DESC
)
INSERT INTO coordinator(
  source_code, is_active, person_id, role, source_id)
SELECT source_code, is_active, person_id, role_code, source_id
FROM c
ON CONFLICT (role, person_id, source_id) DO NOTHING;
EOF

has_table mwf_coordinators && psql <<EOF
SET search_path TO stage,"\$user",public;
INSERT INTO coordinator(
  source_code,
  -- is_active,
  -- comments,
  person_code,
  person_id,
  -- role_code,
  source_id)
SELECT
  upper(source), coordinator,
  c.id, o.id
FROM "${SCHEMA}".mwf_coordinators AS s
LEFT JOIN person AS c ON c.code=s.coordinator
LEFT JOIN source AS o ON o.code=upper(s.source)
LEFT JOIN coordinator AS d
  ON d.person_code=s.coordinator AND d.source_code=upper(s.source)
WHERE d.id IS NULL;
EOF
