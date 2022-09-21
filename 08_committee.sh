#!/usr/bin/env bash

source "$( cd -- "$( dirname -- "${BASH_SOURCE[0]}" )" &> /dev/null && pwd )/common.sh"

psql -XSn10ztq -c "SELECT 1 FROM \"${SCHEMA}\".committee LIMIT 0" >&/dev/null &&  psql <<EOF
SET search_path TO stage,"\$user",public;
INSERT INTO committee(
  "role", elected_on, expires_on, active, fund_id, person_id)
SELECT s."role", s.elected, s.expires, s.active, f.id, p.id
FROM "${SCHEMA}".committee AS s
JOIN person AS p ON p.code=s.person
JOIN fund AS f ON f.code=s.fund
LEFT JOIN committee AS d ON d.person_id=p.id AND d.elected_on=s.elected
WHERE d.id IS NULL;
EOF
