#!/usr/bin/env bash

source "$( cd -- "$( dirname -- "${BASH_SOURCE[0]}" )" &> /dev/null && pwd )/common.sh"

has_table fund_activity &&  psql <<EOF
SET search_path TO stage,"\$user",public;
INSERT INTO "fund"(id, code, code3, description, cost_centre, catalyst_cost_centre)
SELECT
  s."id",
  fund, fund_3code, funddescription, costcentre, catalyst_costcentre
FROM "${SCHEMA}".fund_activity AS s LEFT JOIN "fund" AS d ON d.code=s.fund
WHERE d.id IS NULL;
EOF
