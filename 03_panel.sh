#!/usr/bin/env bash

source "$( cd -- "$( dirname -- "${BASH_SOURCE[0]}" )" &> /dev/null && pwd )/common.sh"

psql -XSn10ztq -c "SELECT 1 FROM \"${SCHEMA}\".panel_master LIMIT 0" >&/dev/null &&  psql <<EOF
INSERT INTO "panel"(
  "id", "state", code, description, active, fund_id)
SELECT
  s."id", 'active', panel, s.description, s.active, m.id
FROM "${SCHEMA}".panel_master AS s JOIN "fund" AS m ON m.code=s.fund
LEFT JOIN "panel" AS d ON d.id=s.id
WHERE d.id IS NULL;
EOF
