#!/usr/bin/env bash

source "$( cd -- "$( dirname -- "${BASH_SOURCE[0]}" )" &> /dev/null && pwd )/common.sh"

has_table panel_master && psql <<EOF
SET search_path TO stage,"\$user",public;
INSERT INTO "panel"(
  "id", "state", code, description,
  -- active,
  fund_id)
SELECT
  s."id",
  CASE WHEN s.active THEN 'active' ELSE 'archived' END AS "state",
  panel, s.description,
  -- s.active,
  m.id
FROM "${SCHEMA}".panel_master AS s JOIN "fund" AS m ON m.code=s.fund
LEFT JOIN "panel" AS d ON d.id=s.id
WHERE d.id IS NULL;
EOF
