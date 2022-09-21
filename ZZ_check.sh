#!/usr/bin/env bash

source "$( cd -- "$( dirname -- "${BASH_SOURCE[0]}" )" &> /dev/null && pwd )/common.sh"

### Table list:
# SELECt DISTINCT ''''||table_name||''','  FROM information_schema.tables WHERE table_name LIKE '%proposal%' AND table_schema IN ('fm', 'ie-contracts', 'jcf', 'mwf', 'rdf', 'rf') AND table_name NOT LIKE '%team%' AND table_name NOT LIKE '%master%' ORDER BY 1;

### Query:
# SELECT 'CREATE OR REPLACE TEMPORARY VIEW proposal_counts AS
# '||
# STRING_AGG(
#   'SELECT '''||table_schema||''' AS table_schema, '''||table_name||''' AS table_name, count(*) AS c FROM "'||table_schema||'"."'||table_name||'"', '
# UNION ALL
# ')||';'
# FROM information_schema.tables
# WHERE table_name LIKE '%proposal%'
#   AND table_schema IN ('fm', 'ie-contracts', 'jcf', 'mwf', 'rdf', 'rf')
#   AND table_name IN (
#  -- '2019 proposals',
#  'ar_proposal',
#  'ar_proposal_full',
#  'ar_proposal_preliminary',
#  -- 'ar_seo_proposal_tabular',
#  -- 'contract_refcode_proposal',
#  'proposal_full',
#  -- 'proposal_master',
#  'proposal_preliminary'
# );

psql <<EOF
SET search_path TO stage,"\$user",public;
CREATE OR REPLACE TEMPORARY VIEW proposal_counts AS
SELECT 'jcf' AS table_schema, 'ar_proposal' AS table_name, count(*) AS c FROM "jcf"."ar_proposal"
UNION ALL
SELECT 'ie-contracts' AS table_schema, 'ar_proposal' AS table_name, count(*) AS c FROM "ie-contracts"."ar_proposal"
UNION ALL
SELECT 'mwf' AS table_schema, 'ar_proposal_full' AS table_name, count(*) AS c FROM "mwf"."ar_proposal_full"
UNION ALL
SELECT 'mwf' AS table_schema, 'ar_proposal_preliminary' AS table_name, count(*) AS c FROM "mwf"."ar_proposal_preliminary"
UNION ALL
SELECT 'rdf' AS table_schema, 'ar_proposal_full' AS table_name, count(*) AS c FROM "rdf"."ar_proposal_full"
UNION ALL
SELECT 'rdf' AS table_schema, 'ar_proposal_preliminary' AS table_name, count(*) AS c FROM "rdf"."ar_proposal_preliminary"
UNION ALL
SELECT 'rdf' AS table_schema, 'proposal_preliminary' AS table_name, count(*) AS c FROM "rdf"."proposal_preliminary"
UNION ALL
SELECT 'rdf' AS table_schema, 'proposal_full' AS table_name, count(*) AS c FROM "rdf"."proposal_full"
UNION ALL
SELECT 'rf' AS table_schema, 'ar_proposal_full' AS table_name, count(*) AS c FROM "rf"."ar_proposal_full"
UNION ALL
SELECT 'rf' AS table_schema, 'ar_proposal_preliminary' AS table_name, count(*) AS c FROM "rf"."ar_proposal_preliminary"
UNION ALL
SELECT 'fm' AS table_schema, 'ar_proposal_full' AS table_name, count(*) AS c FROM "fm"."ar_proposal_full"
UNION ALL
SELECT 'fm' AS table_schema, 'ar_proposal_preliminary' AS table_name, count(*) AS c FROM "fm"."ar_proposal_preliminary"
UNION ALL
SELECT 'fm' AS table_schema, 'proposal_preliminary' AS table_name, count(*) AS c FROM "fm"."proposal_preliminary"
UNION ALL
SELECT 'fm' AS table_schema, 'proposal_full' AS table_name, count(*) AS c FROM "fm"."proposal_full";


WITH
  i AS (SELECT count(*) AS t FROM proposal),
  s AS (SELECT sum(c) AS t FROM proposal_counts)
SELECT
  s.t AS "Total Count of Proposals",
  i.t AS "Total Count of Imported Proposals",
  s.t-i.t AS "Difference"
FROM i, s;

SELECT table_schema, sum(c) AS c FROM proposal_counts GROUP BY table_schema;

EOF
