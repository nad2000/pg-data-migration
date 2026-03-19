#!/usr/bin/env bash

source "$( cd -- "$( dirname -- "${BASH_SOURCE[0]}" )" &> /dev/null && pwd )/common.sh"

psql <<EOF
SET search_path TO stage,"\$user",public;
ALTER TABLE stage.proposal ADD COLUMN IF NOT EXISTS source_db VARCHAR(30) NULL;
ALTER TABLE stage.proposal ADD COLUMN IF NOT EXISTS is_preliminary boolean NULL DEFAULT false;
ALTER TABLE stage.proposal_history ADD COLUMN IF NOT EXISTS source_db VARCHAR(30) NULL;
ALTER TABLE stage.proposal_history ADD COLUMN IF NOT EXISTS is_preliminary boolean NULL DEFAULT false;
EOF

# Adjust "app_id" - add fund code3 prefix:
has_column ar_proposals fund_type && psql <<EOF
\echo -- "${SCHEMA}".ar_proposals
SET search_path TO stage,"\$user",public;
ALTER TABLE "${SCHEMA}".ar_proposals
  ADD COLUMN IF NOT EXISTS fund varchar(10) default NULL;

UPDATE "${SCHEMA}".ar_proposals
SET fund=upper(trim(COALESCE(
      CASE  WHEN fund_type IN ('JPF' ,'JST') THEN 'JSP' ELSE fund_type END, '$DEFAULT_FUND3')))
WHERE fund IS NULL OR trim(fund)!='';
EOF

# has_column ar_proposals app_id && psql <<EOF
# ALTER TABLE "${SCHEMA}".ar_proposals ALTER COLUMN app_id TYPE varchar(40);

# UPDATE "${SCHEMA}".ar_proposals
# SET app_id=fund||'-'||app_id
# WHERE app_id ~ '^[0-9][0-9]' AND fund IS NOT NULL AND fund!='';
# EOF

psql <<EOF
SET search_path TO stage,"\$user",public;
CREATE OR REPLACE FUNCTION new_proposal_number(varchar) RETURNS varchar AS $\$
WITH parts AS (
  SELECT
    split_part(\$1, '-', 1) AS p1,
    split_part(\$1, '-', 2) AS p2,
    split_part(\$1, '-', 3) AS p3,
    split_part(\$1, '-', 4) AS p4,
    split_part(\$1, '-', 5) AS p5
)
SELECT
  CASE
    WHEN p4 IN ('JPF' ,'JST') OR EXISTS (SELECT 1 FROM fund WHERE code3=p4 OR code=p4) THEN (
    upper(trim(COALESCE(
        CASE WHEN p4 IN ('JPF' ,'JST') THEN 'JSP'
        ELSE p4
      END, '$DEFAULT_FUND3')))
      ||'-'||p1
      ||'-'||p2
      ||'-'||p3
      ||CASE p4
        WHEN '' THEN ''
        WHEN 'JPF' THEN '-PD'
        WHEN 'JST' THEN '-ST'
        ELSE ''
      END)
    WHEN p4='' THEN '$DEFAULT_FUND3'||'-'||p1||'-'||p2||'-'||p3
    ELSE \$1
  END
FROM parts;
$\$ LANGUAGE SQL;

CREATE OR REPLACE FUNCTION proposal_year(varchar) RETURNS varchar AS $\$
  WITH yy AS (SELECT split_part(\$1, '-', 2) AS yy)
  SELECT CASE WHEN yy ~ '[89][0-9]' THEN '19' ELSE '20' END || yy AS year
  FROM yy LIMIT 1;
$\$ LANGUAGE SQL;
EOF

psql -Xnz0t -c "SELECT table_name FROM information_schema.columns WHERE column_name='app_id' AND table_schema='${SCHEMA}'" | while read -r table
do
  if [ -n "${table}" ] && ! has_column "${table}" proposal ; then
    echo "**** \"${SCHEMA}\".\"${table}\""
    psql <<EOF
SET search_path TO stage,"\$user",public;
-- ALTER TABLE  "${SCHEMA}"."${table}" ALTER COLUMN app_id TYPE varchar(40);
ALTER TABLE  "${SCHEMA}"."${table}" ADD COLUMN IF NOT EXISTS proposal varchar(40);

\echo -- "${SCHEMA}"."${table}"
UPDATE "${SCHEMA}"."${table}"
SET proposal=new_proposal_number(app_id)
-- WHERE "${table}".app_id ~ '^[0-9][0-9]';
WHERE "${table}".proposal IS NULL OR "${table}".proposal='';

/* UPDATE "${SCHEMA}"."${table}"
SET app_id=p.fund||'-'||"${table}".app_id
FROM "${SCHEMA}".ar_proposals AS p
WHERE "${table}".app_id ~ '^[0-9][0-9]' AND
  p.app_id ~ "${table}".app_id;

UPDATE "${SCHEMA}"."${table}"
SET app_id=split_part(app_id, '-', 1)||'-'||split_part(app_id, '-', 2)||'-'||split_part(app_id, '-', 3)||'-'||split_part(app_id, '-', 4)
WHERE split_part(app_id, '-', 1)=split_part(app_id, '-', 5);
*/

VACUUM FULL ANALYZE "${SCHEMA}"."${table}";
EOF
  fi
done

# has_column ar_proposals app_id && psql <<EOF
# UPDATE "${SCHEMA}".ar_proposals
# SET app_id=split_part(app_id, '-', 1)||'-'||split_part(app_id, '-', 2)||'-'||split_part(app_id, '-', 3)||'-'||split_part(app_id, '-', 4)
# WHERE split_part(app_id, '-', 1)=split_part(app_id, '-', 5);

# VACUUM FULL ANALYZE "${SCHEMA}".ar_proposals;
# EOF

# Adjust the proposal number:
psql -t0 -c "SELECT table_name FROM information_schema.columns WHERE column_name='proposal' AND table_schema='${SCHEMA}'" | while read -r table
do
  if [ -n "${table}" ] ; then psql <<EOF
    ALTER TABLE "${SCHEMA}"."${table}" ALTER COLUMN proposal TYPE varchar(40);
    UPDATE "${SCHEMA}"."${table}"
    SET proposal=substring(proposal,2,100)
    WHERE left(proposal,1)='-';
EOF
  fi

  if [ -n "${table}" ] && ! has_column "${table}" app_id; then
    psql <<EOF
SET search_path TO stage,"\$user",public;
\echo -- "${SCHEMA}"."${table}" (Adjust the proposal number)
UPDATE "${SCHEMA}"."${table}"
SET proposal='${DEFAULT_FUND3}-'||proposal
WHERE proposal ~ '^[0-9][0-9]';
-- NOT LIKE '${DEFAULT_FUND3}-%';

VACUUM FULL ANALYZE "${SCHEMA}"."${table}";
EOF
  fi
done


# # Rename "app_id" to "proposal":
# psql -t0 -c "SELECT table_name FROM information_schema.columns WHERE column_name='app_id' AND table_schema='${SCHEMA}'" | while read -r table
# do
#   [ -n "${table}" ] && psql -c "ALTER TABLE \"${SCHEMA}\".\"${table}\" RENAME COLUMN app_id TO proposal;"
# done

has_column ar_proposal_full panel && psql -c "ALTER TABLE \"${SCHEMA}\".ar_proposal_full RENAME COLUMN  panel TO panels"
has_column ar_proposal_preliminary panel && psql -c "ALTER TABLE \"${SCHEMA}\".ar_proposal_preliminary RENAME COLUMN  panel TO panels"

psql <<EOF
SET search_path TO stage,"\$user",public;
\echo ... ALTER TABLE "${SCHEMA}"."${t}" ...

DROP VIEW IF EXISTS "${SCHEMA}".proposal_tables CASCADE;

CREATE VIEW "${SCHEMA}".proposal_tables AS
SELECT
  table_name,
  CASE
    WHEN table_name ~ '_preliminary' THEN 1
    WHEN table_name ~ '_full' THEN 2
    ELSE 0
  END AS ordering
FROM information_schema.tables
WHERE table_schema='${SCHEMA}' AND table_name ~ 'proposal' AND table_name !~ 'team' AND table_type='BASE TABLE';
EOF

has_table ar_proposals && psql <<EOF
SET search_path TO stage,"\$user",public;
ALTER TABLE "${SCHEMA}".ar_proposals RENAME TO ar_proposal;
EOF

if has_table ar_proposal ; then

has_column ar_proposal org_id && psql <<EOF
SET search_path TO stage,"\$user",public;
ALTER TABLE "${SCHEMA}".ar_proposal RENAME COLUMN org_id TO source;
EOF

has_column ar_proposal prelim_summary_txt && psql <<EOF
SET search_path TO stage,"\$user",public;
ALTER TABLE "${SCHEMA}".ar_proposal RENAME COLUMN prelim_summary_txt TO summary;
EOF

has_column ar_proposal prelim_title && psql <<EOF
SET search_path TO stage,"\$user",public;
ALTER TABLE "${SCHEMA}".ar_proposal RENAME COLUMN prelim_title TO title;
EOF

for t in $(psql -Xnz0t -U  pmspp pmspp -c "SELECT table_name FROM ${SCHEMA}.proposal_tables ORDER BY ordering, table_name") ; do

  has_column "${t}" pi && psql <<EOF
SET search_path TO stage,"\$user",public;
\echo ... ALTER TABLE "${SCHEMA}"."${t}"
ALTER TABLE "${SCHEMA}"."${t}" RENAME COLUMN pi TO principal;
EOF

  psql <<EOF
SET search_path TO stage,"\$user",public;
\echo ... ALTER TABLE "${SCHEMA}"."${t}" ...
ALTER TABLE "${SCHEMA}"."${t}"
  ADD COLUMN IF NOT EXISTS app_year varchar(100),
  ADD COLUMN IF NOT EXISTS abstract text,
  ADD COLUMN IF NOT EXISTS title text,
  ADD COLUMN IF NOT EXISTS fundsrequested numeric(15,2),
  ADD COLUMN IF NOT EXISTS notation text,
  ADD COLUMN IF NOT EXISTS fund varchar(10),
  ADD COLUMN IF NOT EXISTS "portal proposal id" varchar(100);

ALTER TABLE "${SCHEMA}"."${t}"
  ADD COLUMN IF NOT EXISTS duration_years integer default NULL,
  ADD COLUMN IF NOT EXISTS duration_months integer default NULL,
  ADD COLUMN IF NOT EXISTS duration_days integer default NULL,
  ADD COLUMN IF NOT EXISTS year varchar(4) default NULL,
  ADD COLUMN IF NOT EXISTS date_start date default NULL,
  ADD COLUMN IF NOT EXISTS source varchar(10) default NULL,
  ADD COLUMN IF NOT EXISTS app_status varchar(20) default NULL,
  ADD COLUMN IF NOT EXISTS panels varchar(20) default NULL,
  ADD COLUMN IF NOT EXISTS keywords varchar(255) default NULL,
  ADD COLUMN IF NOT EXISTS seo_keywords varchar(255) default NULL,
  ADD COLUMN IF NOT EXISTS catalyst_stream varchar(10) default NULL,
  ADD COLUMN IF NOT EXISTS fund_type varchar(10) default NULL,
  ADD COLUMN IF NOT EXISTS fund_period integer default NULL,
  ADD COLUMN IF NOT EXISTS summary text default NULL,
  ADD COLUMN IF NOT EXISTS project text default NULL;
EOF

  psql <<EOF
  UPDATE "${SCHEMA}"."${t}" AS p
  SET source=upper(COALESCE(m.source, split_part(p.proposal, '-', 3)))
  FROM "${PROPOSAL_MASTER}" AS m
  WHERE p.source IS NULL OR trim(p.source)='' AND m.proposal=p.proposal;

  UPDATE "${SCHEMA}"."${t}" AS p
  SET year=COALESCE(p.app_year, m.year, proposal_year(p.proposal))
  FROM "${PROPOSAL_MASTER}" AS m
  WHERE p.year IS NULL OR trim(p.year)='' AND m.proposal=p.proposal;

  UPDATE "${SCHEMA}"."${t}"
  SET state=CASE
    WHEN app_status IS NULL AND '${t}' ~ '^ar_' THEN 'archived'
    WHEN TRIM(app_status)='' AND '${t}' ~ '^ar_' THEN 'archived'
    WHEN app_status IS NOT NULL AND  THEN lower(app_status)
    ELSE 'submitted'
  END
  WHERE state IS NULL OR trim(state)='';

  UPDATE "${SCHEMA}"."${t}"
  SET duration=CASE
      WHEN ((duration_years IS NULL OR duration_years=0)
        AND (duration_months IS NULL OR duration_months=0)
        AND (duration_days IS NULL OR duration_days=0)) THEN NULL::interval
      ELSE make_interval(duration_years, duration_months,0,duration_days)
    END
  WHERE duration IS NULL AND (duration_years IS NOT NULL OR duration_months IS NOT NULL OR duration_days IS NOT NULL);
EOF

  case "${t}" in
    *_preliminary)
      psql <<EOF
SET search_path TO stage,"\$user",public;
\echo -- "${SCHEMA}"."${t}"
WITH s AS (
  SELECT
    COALESCE(p.proposal, f.proposal) AS proposal,
    COALESCE(p."portal proposal id", f."portal proposal id") AS portal_number,
    -- 1 AS precenece,
    COALESCE(p.principal, f.principal) AS principal,
    COALESCE(f.coordinator, f.coordinator) AS coordinator,
    COALESCE(p.project, f.project, p.title, f.title) AS project_title,
    COALESCE(p.decision, f.decision) AS decision,
    COALESCE(p.active, f.active) AS active,
    COALESCE(p.panels, f.panels) AS panels,
    p.fundsrequested,
    p.notation,
    COALESCE(p.category, f.category) AS category,
    COALESCE(p.keywords, f.keywords) AS keywords,
    -- NULL AS quartile,
    p.summary,
    COALESCE(p.fund, '$DEFAULT_FUND') AS fund,
    p.abstract,
    p.year,
    COALESCE(p.duration, f.duration) AS duration,
    true AS is_preliminary
  FROM "${SCHEMA}"."${t}" AS p LEFT JOIN "${SCHEMA}"."${t/_preliminary/_full}" AS f
    ON f.proposal=p.proposal
), d AS (
	SELECT DISTINCT ON (s.proposal)
	  '${SCHEMA}' AS source_db,
          s.state,
	  s.proposal,
	  s.project_title,
	  s.decision,
	  s.active,
	  s.panels,
	  s.category, s.keywords, s.summary, s.abstract,
	  s.fundsrequested AS funds_requested, s.notation, -- s.quartile,
	  c.id AS coordinator_id, s.coordinator,
	  p.id AS principal_id, s.principal,
	  f.id AS fund_id,
	  s.year,
	  s.duration,
	  is_preliminary,
          o.id AS source_id
	FROM s
	LEFT JOIN person AS c ON c.code=s.coordinator
	LEFT JOIN person AS p ON p.code=s.principal
	LEFT JOIN ${PROPOSAL_MASTER} AS m ON m.proposal=s.proposal
	LEFT JOIN source AS o ON o.code=m.source
	LEFT JOIN fund AS f ON f.code=s.fund
	ORDER BY s.proposal -- , s.precenece DESC
)
MERGE INTO proposal AS t
USING d ON d.proposal=t.number AND d.is_preliminary=t.is_preliminary
WHEN NOT MATCHED THEN INSERT (
  source_db, is_preliminary,
  state, "number", project_title, decision, active, panel_list,
  category, keyword_list, summary, abstract,
  funds_requested, notes, -- quartile,
  coordinator_id,
  coordinator_code,
  principal_id,
  principal_code,
  fund_id,
  source_id,
  duration,
  "year")
VALUES (
  d.source_db,
  d.is_preliminary,
  d.state,
  d.proposal, d.project_title, d.decision, d.active, d.panels,
  d.category,
  d.keywords,
  d.summary, d.abstract,
  d.funds_requested, d.notation, -- d.quartile,
  d.coordinator_id, d.coordinator,
  d.principal_id, d.principal,
  d.fund_id,
  d.source_id,
  d.duration,
  d.year
WHEN MATCHED THEN UPDATE SET
  source_db=coalesce(t.source_db, '${SCHEMA}'),
  state=d.state,
  project_title=coalesce(t.project_title, d.project_title),
  decision=coalesce(t.decision, d.decision),
  active=coalesce(t.active, d.active),
  panel_list=coalesce(t.panel_list, d.panels),
  category=coalesce(t.category, d.category),
  keyword_list=coalesce(t.keyword_list, d.keywords),
  summary=coalesce(t.summary, d.summary),
  abstract=coalesce(t.abstract, d.abstract),
  funds_requested=coalesce(t.funds_requested, d.funds_requested),
  notes=coalesce(t.notes, d.notation), -- quartile,
  coordinator_id=coalesce(t.coordinator_id, d.coordinator_id),
  principal_id=coalesce(t.principal_id, d.principal_id),
  fund_id=coalesce(t.fund_id, d.fund_id),
  source_id=coalesce(t.source_id, d.source_id),
  duration=coalesce(t.duration, d.duration),
  year=coalesce(t.year, d.year),
  is_preliminary=coalesce(t.is_preliminary, d.is_preliminary)
;
EOF
      ;;
    *_full)
      psql <<EOF
SET search_path TO stage,"\$user",public;
\echo -- "${SCHEMA}"."${t}"
WITH s AS (
  SELECT
    COALESCE(f.proposal, p.proposal) AS proposal,
    COALESCE(f."portal proposal id", p."portal proposal id") AS portal_number,
    -- 1 AS precenece,
    COALESCE(f.principal, p.principal) AS principal,
    COALESCE(f.coordinator, p.coordinator) AS coordinator,
    COALESCE(f.project, p.project, f.title, p.title) AS project_title,
    COALESCE(f.decision, p.decision) AS decision,
    COALESCE(f.active, p.active) AS active,
    COALESCE(f.panels, p.panels) AS panels,
    f.fundsrequested,
    f.notation,
    COALESCE(f.category, p.category) AS category,
    COALESCE(f.keywords, p.keywords) AS keywords,
    -- NULL AS quartile,
    p.summary,
    COALESCE(f.fund, '$DEFAULT_FUND') AS fund,
    f.abstract,
    p.year,
    p.duration,
    p.state,
    (f.proposal IS NULL) AS is_preliminary
  FROM "${SCHEMA}"."${t/_full/_preliminary}" AS p RIGHT JOIN "${SCHEMA}"."${t}" AS f
    ON f.proposal=p.proposal
), d AS (
	SELECT DISTINCT ON (s.proposal)
	  '${SCHEMA}' AS source_db,
          s.state,
	  s.proposal,
	  s.project_title,
	  s.decision,
	  s.active,
	  s.panels,
	  s.category, s.keywords, s.summary, s.abstract,
	  s.fundsrequested AS funds_requested, s.notation, -- s.quartile,
	  c.id AS coordinator_id, s.coordinator,
	  p.id AS principal_id, s.principal,
	  f.id AS fund_id,
	  o.id,
          s.duration,
	  s.year,
	  is_preliminary,
          o.id AS source_id
	FROM s
	LEFT JOIN person AS c ON c.code=s.coordinator
	LEFT JOIN person AS p ON p.code=s.principal
	LEFT JOIN ${PROPOSAL_MASTER} AS m ON m.proposal=s.proposal
	LEFT JOIN source AS o ON o.code=m.source
	LEFT JOIN fund AS f ON f.code=s.fund
	ORDER BY s.proposal -- , s.precenece DESC
)
MERGE INTO proposal AS t
USING d ON d.proposal=t.number AND d.is_preliminary=t.is_preliminary
WHEN NOT MATCHED THEN INSERT (
  source_db, is_preliminary,
  state, "number", project_title, decision, active, panel_list,
  category, keyword_list, summary, abstract,
  funds_requested, notes, -- quartile,
  coordinator_id,
  coordinator_code,
  principal_id,
  principal_code,
  fund_id,
  source_id,
  duration,
  "year")
VALUES (
  d.source_db,
  d.is_preliminary,
  d.state,
  d.proposal, d.project_title, d.decision, d.active, d.panels,
  d.category,
  d.keywords,
  d.summary, d.abstract,
  d.funds_requested, d.notation, -- d.quartile,
  d.coordinator_id, d.coordinator,
  d.principal_id, d.principal,
  d.fund_id,
  d.source_id,
  d.duration,
  d.year
WHEN MATCHED THEN UPDATE SET
  source_db=coalesce(t.source_db, '${SCHEMA}'),
  state=d.state,
  project_title=coalesce(t.project_title, d.project_title),
  decision=coalesce(t.decision, d.decision),
  active=coalesce(t.active, d.active),
  panel_list=coalesce(t.panel_list, d.panels),
  category=coalesce(t.category, d.category),
  keyword_list=coalesce(t.keyword_list, d.keywords),
  summary=coalesce(t.summary, d.summary),
  abstract=coalesce(t.abstract, d.abstract),
  funds_requested=coalesce(t.funds_requested, d.funds_requested),
  notes=coalesce(t.notes, d.notation), -- quartile,
  coordinator_id=coalesce(t.coordinator_id, d.coordinator_id),
  principal_id=coalesce(t.principal_id, d.principal_id),
  fund_id=coalesce(t.fund_id, d.fund_id),
  source_id=coalesce(t.source_id, d.source_id),
  duration=coalesce(t.duration, d.duration),
  year=coalesce(t.year, d.year),
  is_preliminary=coalesce(t.is_preliminary, d.is_preliminary)
;
EOF
      ;;
    *)
      echo "**** Import from \"${SCHEMA}\".\"${t}\""
      psql <<EOF
SET search_path TO stage,"\$user",public;
\echo -- "${SCHEMA}"."${t}"
WITH s AS (
  SELECT
    p.proposal,
    p."portal proposal id" AS portal_number,
    -- 1 AS precenece,
    p.principal,
    p.coordinator,
    COALESCE(p.project, p.title) AS project_title,
    p.decision AS decision,
    p.active AS active,
    p.panels AS panels,
    NULL AS fundsrequested,
    NULL AS notation,
    p.category,
    p.keywords,
    -- NULL AS quartile,
    p.summary,
    COALESCE(p.fund, '$DEFAULT_FUND') AS fund,
    p.abstract,
    p.duration,
    p.year,
    p.state,
    NULL AS is_preliminary
  FROM "${SCHEMA}"."${t}" AS p
), d AS (
	SELECT DISTINCT ON (s.proposal)
	  '${SCHEMA}' AS source_db,
	  s.state,
	  s.proposal,
	  s.project_title,
	  s.decision,
	  s.active,
	  s.panels,
	  s.category, s.keywords, s.summary, s.abstract,
	  s.fundsrequested AS funds_requested, s.notation, -- s.quartile,
	  c.id AS coordinator_id, s.coordinator,
	  p.id AS principal_id,
	  f.id AS fund_id,
	  o.id,
          s.duration,
          s.year,
	  is_preliminary,
          o.id AS source_id,
          ----
          s.fund_period,
          s.catalyst_stream,
          s.date_start,
          s.state,
          s.principal,
          s.seo_keywords,
          s.fund_type
	FROM s
	LEFT JOIN person AS c ON c.code=s.coordinator
	LEFT JOIN person AS p ON p.code=s.principal
	LEFT JOIN ${PROPOSAL_MASTER} AS m ON m.proposal=s.proposal
	LEFT JOIN source AS o ON o.code=m.source
	LEFT JOIN fund AS f ON f.code=s.fund
	ORDER BY s.proposal -- , s.precenece DESC
)
MERGE INTO proposal AS t
USING d ON d.proposal=t.number
WHEN NOT MATCHED THEN INSERT (
  source_db, is_preliminary,
  state, "number", project_title, decision, active, panel_list,
  category, keyword_list, summary, abstract,
  funds_requested, notes, -- quartile,
  coordinator_id,
  coordinator_code,
  principal_id,
  principal_code,
  fund_id,
  source_id,
  duration,
  "year")
VALUES (
  d.source_db,
  d.is_preliminary,
  d.state,
  d.proposal, d.project_title, d.decision, d.active, d.panels,
  d.category,
  d.keywords,
  d.summary, d.abstract,
  d.funds_requested, d.notation, -- d.quartile,
  d.coordinator_id, d.coordinator,
  d.principal_id, d.principal,
  d.fund_id,
  d.source_id,
  d.duration,
  d.year
WHEN MATCHED THEN UPDATE SET
  source_db=coalesce(t.source_db, '${SCHEMA}'),
  state=d.state,
  project_title=coalesce(t.project_title, d.project_title),
  decision=coalesce(t.decision, d.decision),
  active=coalesce(t.active, d.active),
  panel_list=coalesce(t.panel_list, d.panels),
  category=coalesce(t.category, d.category),
  keyword_list=coalesce(t.keyword_list, d.keywords),
  summary=coalesce(t.summary, d.summary),
  abstract=coalesce(t.abstract, d.abstract),
  funds_requested=coalesce(t.funds_requested, d.funds_requested),
  notes=coalesce(t.notes, d.notation), -- quartile,
  coordinator_id=coalesce(t.coordinator_id, d.coordinator_id),
  principal_id=coalesce(t.principal_id, d.principal_id),
  fund_id=coalesce(t.fund_id, d.fund_id),
  source_id=coalesce(t.source_id, d.source_id),
  duration=coalesce(t.duration, d.duration),
  year=coalesce(t.year, d.year),
  is_preliminary=d.is_preliminary
;
EOF
       ;;
  esac

done

exit

# has_table ar_proposal_full && has_table ar_proposal_preliminary && psql <<EOF
# SET search_path TO stage,"\$user",public;
# ALTER TABLE "${SCHEMA}".ar_proposal_preliminary
#   ADD COLUMN IF NOT EXISTS app_year varchar(100),
#   ADD COLUMN IF NOT EXISTS abstract varchar(100),
#   ADD COLUMN IF NOT EXISTS title varchar(100),
#   ADD COLUMN IF NOT EXISTS "portal proposal id" varchar(100);

# ALTER TABLE "${SCHEMA}".ar_proposal_full
#   ADD COLUMN IF NOT EXISTS abstract varchar(100),
#   ADD COLUMN IF NOT EXISTS title varchar(100),
#   ADD COLUMN IF NOT EXISTS "portal proposal id" varchar(100);

# \echo -- "${SCHEMA}"."ar_proposal_full"
# WITH s AS (
#   SELECT
#     COALESCE(f.proposal, p.proposal) AS proposal,
#     COALESCE(f."portal proposal id", p."portal proposal id") AS portal_number,
#     -- 1 AS precenece,
#     COALESCE(f.principal, p.principal) AS principal,
#     COALESCE(f.coordinator, p.coordinator) AS coordinator,
#     COALESCE(f.project, p.project, f.title, p.title) AS project_title,
#     COALESCE(f.decision, p.decision) AS decision,
#     COALESCE(f.active, p.active) AS active,
#     COALESCE(f.panels, p.panels) AS panels,
#     f.fundsrequested,
#     f.notation,
#     COALESCE(f.category, p.category) AS category,
#     COALESCE(f.keywords, p.keywords) AS keywords,
#     -- NULL AS quartile,
#     p.summary,
#     COALESCE(f.fund, '$DEFAULT_FUND') AS fund,
#     f.abstract,
#     p.app_year,
#     (p.proposal IS NOT NULLS) AS is_preliminary
#   FROM "${SCHEMA}".ar_proposal_preliminary AS p FULL JOIN "${SCHEMA}".ar_proposal_full AS f
#     ON f.proposal=p.proposal
# )
# INSERT INTO proposal(
#   source_db, is_preliminary,
#   state, "number", project_title, decision, active, panel_list,
#   category, keyword_list, summary, abstract,
#   funds_requested, notes, -- quartile,
#   coordinator_id,
#   coordinator_code,
#   principal_id,
#   principal_code,
#   fund_id,
#   source_id,
#   year,
#   is_preliminary)
# SELECT DISTINCT ON (s.proposal)
#   '${SCHEMA}' AS source_db, true AS is_preliminary,
#   'submitted', s.proposal, s.project_title, s.decision, s.active, s.panels,
#   s.category, s.keywords, s.summary, s.abstract,
#   s.fundsrequested, s.notation, -- s.quartile,
#   c.id AS coordinator_id, s.coordinator,
#   p.id AS principal_id, s.principal,
#   f.id AS fund_id,
#   o.id,
#   COALESCE(app_year, m.year, proposal_year(s.proposal)) AS year,
#   is_preliminary
# FROM s
# LEFT JOIN person AS c ON c.code=s.coordinator
# LEFT JOIN person AS p ON p.code=s.principal
# LEFT JOIN ${PROPOSAL_MASTER} AS m ON m.proposal=s.proposal
# LEFT JOIN source AS o ON o.code=m.source
# LEFT JOIN fund AS f ON f.code=s.fund
# ORDER BY s.proposal -- , s.precenece DESC
# ON CONFLICT ("number") DO UPDATE
# SET (
#   source_db,
#   state, "number", project_title, decision, active, panel_list,
#   category, keyword_list, summary, abstract,
#   funds_requested, notes, -- quartile,
#   coordinator_id,
#   principal_id,
#   fund_id,
#   source_id,
#   year,
#   is_preliminary)
# = (
#   '${SCHEMA}',
#   EXCLUDED.state,
#   EXCLUDED."number", EXCLUDED.project_title, EXCLUDED.decision,
#   EXCLUDED.active, EXCLUDED.panel_list,
#   EXCLUDED.category, EXCLUDED.keyword_list, EXCLUDED.summary, EXCLUDED.abstract,
#   EXCLUDED.funds_requested, EXCLUDED.notes, -- EXCLUDED.quartile,
#   EXCLUDED.coordinator_id,
#   EXCLUDED.principal_id,
#   EXCLUDED.fund_id,
#   EXCLUDED.source_id,
#   EXCLUDED.year,
#   EXCLUDED.is_preliminary);
# EOF

# has_table proposal_full && has_table proposal_preliminary && psql  <<EOF
# SET search_path TO stage,"\$user",public;
# \echo -- "${SCHEMA}"."proposal_preliminary"
# WITH proposals AS (
#   SELECT
#     COALESCE(f.proposal, p.proposal) AS proposal,
#     -- 2 AS precenece,
#     COALESCE(f.principal, p.principal) AS principal,
#     COALESCE(f.coordinator, p.coordinator) AS coordinator,
#     COALESCE(f.project, p.project) AS project_title,
#     COALESCE(f.decision, p.decision) AS decision,
#     COALESCE(f.active, p.active) AS active,
#     COALESCE(f.panels, p.panels) AS panels,
#     f.fundsrequested,
#     f.notation,
#     COALESCE(f.category, p.category) AS category,
#     COALESCE(f.keywords, p.keywords) AS keywords,
#     -- p.quartile,
#     p.summary,
#     COALESCE(f.fund, '$DEFAULT_FUND') AS fund,
#     f.abstract
#   FROM "${SCHEMA}".proposal_preliminary p FULL JOIN "${SCHEMA}".proposal_full AS f
#     ON f.proposal=p.proposal
# )
# INSERT INTO proposal(
#   source_db, is_preliminary,
#   state, "number", project_title, decision, active, panel_list,
#   category, keyword_list, summary, abstract,
#   funds_requested, notes,
#   -- quartile,
#   coordinator_id,
#   principal_id,
#   fund_id,
#   source_id,
#   year)
# SELECT DISTINCT ON (s.proposal)
#   '${SCHEMA}' AS source_db, true AS is_preliminary,
#   'submitted', s.proposal, s.project_title, s.decision, s.active, s.panels,
#   s.category, s.keywords, s.summary, s.abstract,
#   s.fundsrequested, s.notation,
#   -- s.quartile,
#   c.id AS coordinator_id,
#   p.id AS principal_id,
#   f.id AS fund_id,
#   o.id,
#   COALESCE(m.year, proposal_year(s.proposal))
# FROM proposals AS s
# JOIN person AS c ON c.code=s.coordinator
# JOIN person AS p ON p.code=s.principal
# LEFT JOIN ${PROPOSAL_MASTER} AS m ON m.proposal=s.proposal
# LEFT JOIN source AS o ON o.code=upper(m.source)
# LEFT JOIN fund AS f ON f.code=s.fund
# ORDER BY s.proposal -- , s.precenece DESC
# ON CONFLICT ("number") DO UPDATE
# SET (
#   source_db, is_preliminary,
#   state, "number", project_title, decision, active, panel_list,
#   category, keyword_list, summary, abstract,
#   funds_requested, notes,
#   -- quartile,
#   coordinator_id,
#   principal_id,
#   fund_id,
#   source_id,
#   year)
# = (
#   '${SCHEMA}', true,
#   EXCLUDED.state, EXCLUDED."number", EXCLUDED.project_title, EXCLUDED.decision,
#   EXCLUDED.active, EXCLUDED.panel_list,
#   EXCLUDED.category, EXCLUDED.keyword_list, EXCLUDED.summary, EXCLUDED.abstract,
#   EXCLUDED.funds_requested, EXCLUDED.notes,
#   -- EXCLUDED.quartile,
#   EXCLUDED.coordinator_id,
#   EXCLUDED.principal_id,
#   EXCLUDED.fund_id,
#   EXCLUDED.source_id,
#   EXCLUDED.year);
# EOF

has_table ar_proposal && psql <<EOF
SET search_path TO stage,"\$user",public;
\echo -- ALTER TABLE "${SCHEMA}".ar_proposal ...

\echo -- "${SCHEMA}"."ar_proposal" ...
WITH s AS (
  SELECT
    fund_period,
    catalyst_stream,
    date_start,
    CASE
      WHEN ((duration_years IS NULL OR duration_years=0)
        AND (duration_months IS NULL OR duration_months=0)
        AND (duration_days IS NULL OR duration_days=0)) THEN NULL::interval
      ELSE make_interval(duration_years, duration_months,0,duration_days)
    END AS duration,
    CASE
      WHEN app_status IS NULL THEN 'archived'
      ELSE lower(app_status)
    END AS "state",
    proposal,
    nullif(trim(s.principal),'') AS principal,
    -- 2 AS precenece,
    -- principal,
    -- coordinator,
    COALESCE(project, title) AS project_title,
    -- decision,
    -- active,
    panels,
    -- fundsrequested,
    notation,
    -- category,
    keywords,
    seo_keywords,
    -- quartile,
    summary,
    COALESCE(fund, '$DEFAULT_FUND') AS fund,
    fund_type,
    abstract,
    upper(COALESCE(source, split_part(proposal, '-', 3))) AS source,
    COALESCE(
      CASE WHEN proposal ~ '-[89][0-9]-' THEN '19' ELSE '20' END
        ||split_part(proposal, '-', 2), year) AS year
  FROM "${SCHEMA}".ar_proposal
)
INSERT INTO proposal(
  source_db,
  state,
  "number",
  project_title,
  -- decision,
  active,
  panel_list,
  -- category,
  keyword_list,
  summary,
  abstract,
  -- funds_requested,
  notes,
  -- quartile,
  -- coordinator_id,
  principal_id,
  principal_code,
  fund_id,
  source_id,
  year,
  seo_keyword_list,
  fund_period,
  catalyst_stream,
  start_date,
  duration,
  fund_type)
SELECT DISTINCT ON (s.proposal)
  '${SCHEMA}' AS source_db,
  COALESCE(s.state, 'submitted'),
  s.proposal,
  s.project_title,
  -- s.decision,
  true,
  s.panels,
  -- s.category,
  s.keywords,
  s.summary,
  s.abstract,
  -- s.fundsrequested,
  s.notation,
  -- s.quartile,
  -- c.id AS coordinator_id,
  p.id AS principal_id,
  s.principal AS principal_code,
  f.id AS fund_id,
  o.id,
  COALESCE(m.year, s.year, proposal_year(s.proposal)),
  s.seo_keywords,
  s.fund_period,
  s.catalyst_stream,
  -- s.decision,
  s.date_start,
  s.duration,
  s.fund_type
FROM s
-- JOIN person AS c ON c.code=s.coordinator
LEFT JOIN person AS p ON p.code=s.principal
LEFT JOIN ${PROPOSAL_MASTER} AS m ON m.proposal=s.proposal
LEFT JOIN source AS o ON o.code=upper(COALESCE(m.source, s.source))
LEFT JOIN fund AS f ON (f.code=s.fund OR f.code3=s.fund)
ORDER BY s.proposal -- , s.precenece DESC
ON CONFLICT ("number") DO UPDATE
SET (
  source_db,
  state, project_title,
  -- decision,
  active,
  panel_list, -- category,
  keyword_list,
  summary,
  abstract,
  -- funds_requested,
  notes,
  -- quartile,
  -- coordinator_id,
  principal_id,
  principal_code,
  fund_id,
  source_id,
  year,
  seo_keyword_list,
  fund_period,
  catalyst_stream,
  start_date,
  fund_type,
  duration
)
= ROW (
  '${SCHEMA}',
  EXCLUDED.state, EXCLUDED.project_title,
  -- EXCLUDED.decision,
  EXCLUDED.active,
  EXCLUDED.panel_list, -- category,
  EXCLUDED.keyword_list,
  EXCLUDED.summary,
  EXCLUDED.abstract,
  -- funds_requested,
  EXCLUDED.notes,
  -- quartile,
  -- coordinator_id,
  EXCLUDED.principal_id,
  EXCLUDED.principal_code,
  EXCLUDED.fund_id,
  EXCLUDED.source_id,
  EXCLUDED.year,
  EXCLUDED.seo_keyword_list,
  EXCLUDED.fund_period,
  EXCLUDED.catalyst_stream,
  EXCLUDED.start_date,
  EXCLUDED.fund_type,
  EXCLUDED.duration
);
EOF
fi

psql  <<EOF
SET search_path TO stage,"\$user",public;
\echo -- INSERT INTO proposal_history ...
INSERT INTO proposal_history(
  source_db,
  id, state, "number", project_title, decision, active, panel_list,
  funds_requested, notes,
  abstract,
  coordinator_id, coordinator_code,
  fund_id,
  principal_id, principal_code,
  year,
  history_type,
  history_date,
  history_change_reason)
SELECT
  '${SCHEMA}' AS source_db,
  id, state, "number", project_title, decision, active, panel_list,
  funds_requested, notes,
  abstract,
  coordinator_id, coordinator_code,
  fund_id,
  principal_id, principal_code,
  year,
  '+',
  (year||'-01-01')::timestamp,
  'created and submitted'
FROM proposal
WHERE id NOT IN (SELECT id FROM proposal_history)
EOF

# psql  <<EOF
# INSERT INTO proposal_history(
#   id, state, "number", project_title, decision, active, panel_list,
#   funds_requested, notes,
#   category, keyword_list, summary,
#   abstract,
#   coordinator_id,
#   fund_id,
#   principal_id,
#   year,
#   history_type,
#   history_date,
#   history_change_reason)
# SELECT
#   id, state, "number", project_title, decision, active, panel_list,
#   funds_requested, notes,
#   category, keyword_list, summary,
#   abstract,
#   coordinator_id,
#   fund_id,
#   principal_id,
#   year,
#   '+',
#   (year||'-01-01')::timestamp,
#   'created and submitted and accepted'
# FROM proposal
# WHERE id NOT IN (SELECT id FROM proposal_history)
# EOF

has_table proposal_preliminary && psql <<EOF
SET search_path TO stage,"\$user",public;
\echo -- "${SCHEMA}"."proposal_preliminary"
WITH proposals AS (
  SELECT
    '${SCHEMA}' AS source_db,
    true AS is_preliminary,
    proposal,
    principal,
    coordinator,
    project,
    decision, active, panels,
    category, keywords,
    NULL AS quartile,
    NULL AS summary,
    COALESCE(fund, '$DEFAULT_FUND') AS fund,
    abstract
  FROM "${SCHEMA}".proposal_full
  UNION ALL
  SELECT
    '${SCHEMA}', true,
    proposal,
    principal, coordinator, project, decision, active, panels,
    category, keywords,
    quartile,
    summary, '$DEFAULT_FUND' AS fund,
    NULL AS abstract
  FROM "${SCHEMA}".proposal_preliminary
)
UPDATE proposal
SET
  source_db=COALESCE(proposal.source_db, '${SCHEMA}'),
  is_preliminary=COALESCE(proposal.is_preliminary, s.is_preliminary),
  state='accepted',
  project_title=s.project,
  decision=s.decision,
  active=s.active,
  panel_list=s.panels,
  category=s.category,
  keyword_list=s.keywords,
  summary=s.summary,
  abstract=s.abstract,
  coordinator_id=c.id,
  fund_id=f.id,
  principal_id=p.id
FROM proposals AS s
JOIN person AS c ON c.code=s.coordinator
JOIN person AS p ON p.code=s.principal
JOIN fund AS f ON f.code=s.fund
WHERE proposal.number=s.proposal AND proposal.state NOT IN ('accepted', 'archived');
EOF

psql <<EOF
SET search_path TO stage,"\$user",public;
INSERT INTO proposal_history(
  source_db,
  id, state, "number", project_title, decision, active, panel_list,
  funds_requested, notes,
  category, keyword_list, summary,
  abstract,
  coordinator_id, coordinator_code,
  fund_id,
  principal_id, principal_code,
  year,
  history_type,
  history_date,
  history_change_reason)
SELECT
  '${SCHEMA}' AS source_db,
  id, state, "number", project_title, decision, active, panel_list,
  funds_requested, notes,
  category, keyword_list, summary,
  abstract,
  coordinator_id,
  coordinator_code,
  fund_id,
  principal_id,
  principal_code,
  year,
  '~',
  (year||'-01-30')::timestamp,
  'accepted'
FROM proposal
WHERE state='accepted' AND id NOT IN (
  SELECT id FROM proposal_history WHERE history_type='~')
EOF

has_table ar_proposal_full && has_table ar_proposal_preliminary && psql  <<EOF
SET search_path TO stage,"\$user",public;
\echo -- UPDATE proposal SET state='archived' ...
UPDATE proposal SET state='archived'
WHERE state!='archived' AND number IN (
  SELECT proposal FROM "${SCHEMA}".ar_proposal_full
  UNION
  SELECT proposal FROM "${SCHEMA}".ar_proposal_preliminary);
EOF

has_table ar_proposal && psql <<EOF
SET search_path TO stage,"\$user",public;
\echo -- "${SCHEMA}"."ar_proposal"
UPDATE proposal SET state='archived'
WHERE state!='archived' AND number IN (
  SELECT proposal FROM "${SCHEMA}".ar_proposal);
EOF

psql  <<EOF
SET search_path TO stage,"\$user",public;
\echo -- INSERT INTO proposal_history ...
INSERT INTO proposal_history(
  source_db,
  id, state, "number", project_title, decision, active, panel_list,
  funds_requested, notes,
  category, keyword_list, summary,
  abstract,
  coordinator_id,
  fund_id,
  principal_id,
  year,
  history_type,
  history_date,
  history_change_reason)
SELECT
  '${SCHEMA}' AS source_db,
  id, state,
  "number", project_title, decision, active, panel_list,
  funds_requested, notes,
  category, keyword_list, summary,
  abstract,
  coordinator_id,
  fund_id,
  principal_id,
  year,
  '~',
  (year||'-12-31')::timestamp,
  'archived'
FROM proposal
WHERE state='archived' AND id NOT IN (
  SELECT id FROM proposal_history WHERE history_type='~' AND state='archived')
EOF

if has_table ar_panel_full && has_table ar_panel_preliminary ; then
psql <<EOF
SET search_path TO stage,"\$user",public;
WITH pp AS (
  SELECT proposal, panel  FROM  "${SCHEMA}".ar_panel_preliminary
  UNION
  SELECT proposal, panel FROM "${SCHEMA}".ar_panel_full)
INSERT INTO panel_proposal(proposal_id, panel_id)
SELECT proposal.id, panel.id
FROM pp
  JOIN proposal ON proposal.number=pp.proposal
  JOIN panel ON panel.code=pp.panel
LEFT JOIN panel_proposal_history AS prh
  ON prh.proposal_id=proposal.id AND prh.panel_id=panel.id
WHERE prh.id IS NULL;
EOF

psql  <<EOF
SET search_path TO stage,"\$user",public;
INSERT INTO panel_proposal_history(
  id, proposal_id, panel_id, history_type, history_date, history_change_reason)
SELECT
  pp.id, pp.proposal_id, pp.panel_id, '+', (p.year||'-01-01')::timestamp, 'submitted'
FROM panel_proposal AS pp
JOIN proposal AS p ON p.id=pp.proposal_id
LEFT JOIN panel_proposal_history AS pph ON
  pph.proposal_id=pp.proposal_id
  AND pph.panel_id=pp.panel_id
  AND pph.history_type='+'
WHERE pph.id IS NULL;
EOF

psql  <<EOF
SET search_path TO stage,"\$user",public;
WITH pp AS (
    SELECT proposal, panel  FROM  "${SCHEMA}".ar_panel_preliminary
    EXCEPT
    SELECT proposal, panel FROM "${SCHEMA}".ar_panel_full),
  deleted_pp AS (
    SELECT d.* FROM pp
    JOIN proposal ON proposal.number=pp.proposal
    JOIN panel ON panel.code=pp.panel
    JOIN panel_proposal AS d ON d.proposal_id=proposal.id AND d.panel_id=panel.id
  )
INSERT INTO panel_proposal_history(
  id, proposal_id, panel_id, history_type, history_date, history_change_reason)
SELECT
  deleted_pp.id, deleted_pp.proposal_id, deleted_pp.panel_id, '-', (p.year||'-12-31')::timestamp,
  'accepted'
FROM deleted_pp
JOIN proposal AS p ON p.id=deleted_pp.proposal_id
LEFT JOIN panel_proposal_history AS pph
  ON pph.id=deleted_pp.id AND pph.history_type='-'
WHERE pph.id IS NULL;
EOF

psql  <<EOF
SET search_path TO stage,"\$user",public;
WITH pp AS (
    SELECT proposal, panel  FROM  "${SCHEMA}".ar_panel_preliminary
    EXCEPT
    SELECT proposal, panel FROM "${SCHEMA}".ar_panel_full),
  deleted_pp AS (
    SELECT d.* FROM pp
    JOIN proposal ON proposal.number=pp.proposal
    JOIN panel ON panel.code=pp.panel
    JOIN panel_proposal AS d ON d.proposal_id=proposal.id AND d.panel_id=panel.id
  )
DELETE FROM panel_proposal AS pp
USING deleted_pp
WHERE pp.id=deleted_pp.id;
EOF
fi

psql <<EOF
SET search_path TO stage,"\$user",public;
CREATE TABLE IF NOT EXISTS stage_proposal_keyword(
  proposal_id bigint,
  name varchar(2000),
  slug varchar(2000));
EOF

psql  <<EOF
SET search_path TO stage,"\$user",public;
WITH r AS (
  SELECT unnest(string_to_array(replace(replace(keyword_list, ';', ','), '\r\n', ','), ',')) AS kw, id
  FROM proposal
  WHERE keyword_list IS NOT NULL AND trim(keyword_list)!=''),
  k AS (SELECt DISTINCT id AS proposal_id, trim(kw) AS kw FROM r EXCEPT SELECT proposal_id, name FROM stage_proposal_keyword),
  ks AS (SELECT proposal_id, kw, replace(kw, ' ', '-') slug FROM k)
INSERT INTO stage_proposal_keyword(proposal_id, name, slug)
SELECT proposal_id, kw, slug FROM ks;
-- WHERE length(kw)>100;
EOF

psql  <<EOF
SET search_path TO stage,"\$user",public;
INSERT INTO keyword(name, slug)
SELECT DISTINCT ON (slug) name, slug FROM stage_proposal_keyword
WHERE length(name) <= 100
EXCEPT SELECT name, slug FROM keyword
ORDER BY name, slug
ON CONFLICT ON CONSTRAINT keyword_slug_key DO NOTHING;
EOF

psql  <<EOF
SET search_path TO stage,"\$user",public;
WITH s AS (
    SELECT
        pk.proposal_id AS object_id,
        (SELECT id FROM  django_content_type WHERE app_label='stage' AND model='proposal' LIMIT 1) AS content_type_id,
        k.id AS tag_id
    FROM keyword AS k JOIN stage_proposal_keyword AS pk ON pk.name=k.name)
MERGE INTO keyworded_item AS d
USING s ON
    s.object_id = d.object_id
    AND s.content_type_id = d.content_type_id
    AND s.tag_id = d.tag_id
WHEN NOT MATCHED THEN INSERT (object_id, content_type_id, tag_id) VALUES (s.object_id, s.content_type_id, s.tag_id)
WHEN MATCHED THEN DO NOTHING;
/*
INSERT INTO keyworded_item(object_id, content_type_id, tag_id)
SELECT pk.proposal_id, (SELECT id FROM  django_content_type WHERE app_label='stage' AND model='proposal' LIMIT 1), k.id
FROM keyword AS k JOIN stage_proposal_keyword AS pk ON pk.name=k.name
EXCEPT SELECT object_id, content_type_id, tag_id FROM keyworded_item;
*/
/*
LEFT JOIN keyworded_item AS ki
  ON ki.object_id=pk.proposal_id
  AND ki.content_type_id=(SELECT id FROM  django_content_type WHERE app_label='stage' AND model='proposal' LIMIT 1)
  AND ki.tag_id=k.id
WHERE ki.is IS NULL
*/
EOF


has_table ar_additional_app_info_preliminary && psql <<EOF
SET search_path TO stage,"\$user",public;
UPDATE proposal
SET
  pi_title=s.pi_title,
  is_preliminary=true,
  part_time=UPPER(s.parttime)='YES',
  return_to_nz=UPPER(s.returntonz)='YES',
  is_employed=UPPER(s.employed)='YES',
  long_list=UPPER(s.longlist)='YES',
  interview_list=UPPER(s.interviewlist)='YES',
  fellows_list=UPPER(s.fellowslist)='YES',
  is_phd_exempt=UPPER(s.phd_exempt)='YES'
FROM "${SCHEMA}".ar_additional_app_info_preliminary AS s
WHERE proposal."number"=s.app_id;
EOF

has_table ar_persons && psql <<EOF
SET search_path TO stage,"\$user",public;
ALTER TABLE "${SCHEMA}".ar_persons ADD COLUMN IF NOT EXISTS portal_app_id varchar(255);

INSERT INTO proposal_person(
  person_code, proposal_number, portal_app_id, role_code, person_title,
  first_name, initials, other_names, family_name, label_name,
  department, institution, postal_address, city, postcode, country, work_phone,
  home_address, home_phone, mobile_phone, email_address, phd_date, phd_years_since,
  phd_exemption_requested, phd_exemption_granted, phd_exemption_reason,
  proposed_institution, proposed_department, proposed_college, proposed_supervisor,
  proposed_supervisor_email, postdoc_positions, residency_status, residency_years,
  gender, dobirth, degree_year, maori,
  ethnicity1, ethnicity2, ethnicity3,
  person_id, proposal_id, source_id)
SELECT
  s.person_id, s.proposal, s.portal_app_id, s.role_code, s.person_title,
  s.first_name, s.initials, s.other_names, s.family_name, s.label_name,
  s.department, s.institution, s.postal_address, s.city, s.postcode, s.country, s.work_phone,
  s.home_address, s.home_phone, s.mobile_phone, s.email_address,
  CASE
    WHEN s.phd_date IS NULL THEN NULL::date
    WHEN pg_typeof(s.phd_date)='character varying'::regtype THEN to_date(s.phd_date::varchar, 'DD/MM/YYYY')
    ELSE s.phd_date::date
  END AS phd_date,
  s.phd_years_since,
  s.phd_exemption_requested, s.phd_exemption_granted, s.phd_exemption_reason,
  s.proposed_institution, s.proposed_department, s.proposed_college, s.proposed_supervisor,
  s.proposed_supervisor_email, s.postdoc_positions, s.residency_status, s.residency_years,
  s.gender, s.dobirth, s.degree_year, s.maori,
  s.ethnicity1, s.ethnicity2, s.ethnicity3,
  person.id, proposal.id, "source".id
FROM "${SCHEMA}".ar_persons AS s
LEFT JOIN person ON person.code=s.person_id
LEFT JOIN proposal ON proposal."number"=s.proposal
LEFT JOIN "source" ON "source".institution=s.institution
ON CONFLICT (
  person_id, proposal_id, source_id, first_name, family_name) DO NOTHING;

INSERT INTO affiliation(
  person_id, source_id, role, department)
SELECT
  p.id, s.id, pp.job_title, pp.department
SELECT
FROM "${SCHEMA}".ar_persons pp
JOIN person AS p ON p.code=pp.person_id
JOIN source AS s ON s.institution=pp.institution;
EOF

psql <<EOF
SET search_path TO stage,"\$user",public;
\echo -- proposal_person
UPDATE proposal_person
SET proposal_id=p.id
FROM proposal AS p
WHERE proposal_person.proposal_id IS NULL
  AND proposal_person.proposal_number IS NOT NULL
  AND p."number"=proposal_person.proposal_number;
EOF

has_table collaborator_countries && psql <<EOF
SET search_path TO stage,"\$user",public;
\echo -- "${SCHEMA}"."collaborator_countries"
INSERT INTO collaborator_country(
  proposal_number, country_name, role_code, app_status,
  source_code, country, proposal_id, source_id)
SELECT DISTINCT ON (s.proposal, s.country, s.org_id)
  s.proposal, s.country, s.rolecode, s.app_status,
  upper(s.org_id), c.code, p.id, o.id
FROM "${SCHEMA}".collaborator_countries AS s
LEFT JOIN "source" AS o ON o.code=upper(s.org_id)
LEFT JOIN proposal AS p ON p."number"=s.proposal
LEFT JOIN country AS c ON s.country IS NOT NULL AND upper(trim(c.name))=upper(trim(s.country))
ORDER BY s.proposal, s.org_id, s.country
ON CONFLICT (proposal_id, country, source_id)
DO UPDATE
SET (proposal_number, country_name, role_code, app_status, source_code)
= ROW (
  EXCLUDED.proposal_number, EXCLUDED.country_name, EXCLUDED.role_code,
  EXCLUDED.app_status, EXCLUDED.source_code);
EOF

has_table ar_collaborationpartners &&  psql <<EOF
SET search_path TO stage,"\$user",public;
\echo -- "${SCHEMA}"."ar_collaborationpartners"
INSERT INTO collaboration_partner(
  role_code, app_status, person_id, proposal_id)
SELECT s.rolecode, s.app_status, p.id, pr.id
FROM "${SCHEMA}".ar_collaborationpartners AS s
LEFT JOIN person AS p ON p.code=s.person_id
LEFT JOIN proposal AS pr ON pr."number"=s.proposal
ON CONFLICT (person_id, proposal_id) DO UPDATE
SET (role_code, app_status) = ROW (EXCLUDED.role_code, EXCLUDED.app_status);

\echo -- "${SCHEMA}"."ar_collaborationpartners" into affiliation ...
INSERT INTO affiliation(person_id, person_code, source_id, department, institution)
SELECT DISTINCT p.id, s.person_id, pr.source_id, s.department, s.institution
FROM "${SCHEMA}".ar_collaborationpartners AS s
LEFT JOIN person AS p ON p.code=s.person_id
LEFT JOIN proposal AS pr ON pr."number"=s.proposal
-- ON CONFLICT (person_id, proposal_id, "role", start_date, end_date) DO NOTHING;
ON CONFLICT (person_id, source_id, "role", start_date, end_date) DO NOTHING;
EOF

psql <<EOF
SET search_path TO stage,"\$user",public;
\echo -- insert affiliation from person table with no affiliatons
INSERT INTO affiliation(person_id, "role", source_id, department, institution)
SELECT p.id, p.position, p.source_id, p.department, p.institution FROM person AS p
LEFT JOIN affiliation AS a ON a.person_id=p.id
  AND (a."role"=p.position OR (a."role" IS NULL AND p.position IS NULL))
  AND a.source_id=p.source_id
  AND (a.department=p.department OR (a.department IS NULL AND p.department IS NULL))
  AND (a.institution=p.institution OR (a.institution IS NULL AND p.institution IS NULL))
WHERE a.id IS NULL and p.source_id IS NOT NULL;
EOF

fix_numbers proposal

