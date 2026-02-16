#!/usr/bin/env bash

source "$( cd -- "$( dirname -- "${BASH_SOURCE[0]}" )" &> /dev/null && pwd )/common.sh"

psql <<EOF
UPDATE person AS d SET code=s.code
FROM stage.person AS s LEFT JOIN users_user AS u ON u.email=lower(s.email)
WHERE
    d.code IS NULL
    AND (u.id IS NOT NULL AND u.email=lower(s.email) OR d.email=lower(s.email))
    AND s.code NOT IN (SELECT code FROM person);

EOF

psql <<EOF
\echo ... UPDATE stage.person_address ...
UPDATE stage.person_address
SET lines=replace(lines,E'\r','')
WHERE lines IS NOT null AND lines LIKE '%\r%';
EOF

