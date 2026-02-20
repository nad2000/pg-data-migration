#!/usr/bin/env bash

source "$( cd -- "$( dirname -- "${BASH_SOURCE[0]}" )" &> /dev/null && pwd )/common.sh"

psql <<EOF
SET search_path TO stage,"\$user",public;
ALTER TABLE stage.contract ADD COLUMN IF NOT EXISTS source_db VARCHAR(10) NULL;
-- ALTER TABLE stage.contract ADD COLUMN IF NOT EXISTS is_preliminary boolean NULL;
EOF

# Adjust the proposal number:
psql -t0 -c "SELECT table_name FROM information_schema.columns WHERE column_name='contract' AND table_schema='${SCHEMA}'" | while read -r table
do
  [ -n "${table}" ] && psql <<EOF
ALTER TABLE  "${SCHEMA}"."${table}"
ALTER COLUMN contract TYPE varchar(20);

UPDATE "${SCHEMA}"."${table}"
SET contract=substring(contract,2,100)
WHERE left(contract,1)='-';

UPDATE "${SCHEMA}"."${table}"
SET contract=replace(contract, 'NIWA', 'NIW')
WHERE contract ~ 'NIWA';

UPDATE "${SCHEMA}"."${table}"
SET contract='${DEFAULT_FUND3}-'||contract
WHERE NOT contract ~ '^${DEFAULT_FUND3}-%' AND NOT contract ~ '-';

VACUUM FULL ANALYZE "${SCHEMA}"."${table}";
EOF
done

has_table contract_log && psql <<EOF
ALTER TABLE "${SCHEMA}".contract_log RENAME TO contract_logs;
EOF

has_column contract person && psql <<EOF
ALTER TABLE "${SCHEMA}".contract RENAME COLUMN person TO principal;
EOF

has_column contract notes && psql <<EOF
ALTER TABLE "${SCHEMA}".contract RENAME COLUMN notes TO notation;
EOF

has_column contract enddate && psql <<EOF
ALTER TABLE "${SCHEMA}".contract RENAME COLUMN enddate TO finishdate;
EOF

has_column contract_old enddate && psql <<EOF
ALTER TABLE "${SCHEMA}".contract_old RENAME COLUMN enddate TO finishdate;
EOF

has_column contract_old person && psql <<EOF
ALTER TABLE "${SCHEMA}".contract_old RENAME COLUMN person TO principal;
EOF

has_column contract refcode && psql  <<EOF
SET search_path TO stage,"\$user",public;
CREATE TABLE IF NOT EXISTS "${SCHEMA}".contract_refcode_proposal(
  refcode varchar(40) PRIMARY KEY, proposal varchar(40));

ALTER TABLE "${SCHEMA}".contract
  ADD COLUMN IF NOT EXISTS proposal varchar(40) default NULL;

WITH s AS (
  SELECT
    refcode,
    new_proposal_number(s.refcode) AS proposal,
    split_part(s.refcode, '-', 4) AS p4
  FROM "${SCHEMA}".contract AS s
  WHERE s.proposal IS NULL AND s.refcode IS NOT NULL AND trim(s.refcode) != ''
)
INSERT INTO "${SCHEMA}".contract_refcode_proposal(refcode, proposal)
SELECT DISTINCT s.refcode, s.proposal
FROM s
LEFT JOIN fund AS f ON s.refcode IS NOT NULL AND trim(s.refcode) != ''
  AND (f.code=p4 OR f.code3=p4)
WHERE f.id IS NOT NULL OR p4 IN ('JPF' ,'JST');

UPDATE "${SCHEMA}".contract
SET proposal=crp.proposal
FROM "${SCHEMA}".contract_refcode_proposal AS crp
WHERE contract.proposal IS NULL AND contract.refcode IS NOT NULL
  AND trim(contract.refcode) != ''
  AND crp.refcode=contract.refcode;
EOF

has_column contract_old refcode && psql  <<EOF
SET search_path TO stage,"\$user",public;
CREATE TABLE IF NOT EXISTS "${SCHEMA}".contract_refcode_proposal(
  refcode varchar(40) PRIMARY KEY, proposal varchar(40));
WITH s AS (
  SELECT
    refcode,
    new_proposal_number(s.refcode) AS proposal,
    split_part(s.refcode, '-', 4) AS p4
  FROM "${SCHEMA}".contract_old AS s
  WHERE s.proposal IS NULL AND s.refcode IS NOT NULL AND trim(s.refcode) != ''
)
INSERT INTO "${SCHEMA}".contract_refcode_proposal(refcode, proposal)
SELECT DISTINCT s.refcode, s.proposal
FROM s
LEFT JOIN fund AS f ON s.refcode IS NOT NULL AND trim(s.refcode) != ''
  AND (f.code=p4 OR f.code3=p4)
WHERE f.id IS NOT NULL OR p4 IN ('JPF' ,'JST');

\echo -- ALTER TABLE "${SCHEMA}".contract_old
ALTER TABLE "${SCHEMA}".contract_old
  ADD COLUMN IF NOT EXISTS proposal varchar(40) default NULL;

\echo -- UPDATE "${SCHEMA}".contract_old
UPDATE "${SCHEMA}".contract_old
SET proposal=crp.proposal
FROM "${SCHEMA}".contract_refcode_proposal AS crp
WHERE contract_old.proposal IS NULL AND contract_old.refcode IS NOT NULL
  AND trim(contract_old.refcode) != ''
  AND crp.refcode=contract_old.refcode;
EOF

has_table contract_old && psql <<EOF
SET search_path TO stage,"\$user",public;
\echo -- ALTER TABLE "${SCHEMA}".contract_old
ALTER TABLE "${SCHEMA}".contract_old
  ADD COLUMN IF NOT EXISTS notation text default NULL,
  ADD COLUMN IF NOT EXISTS duration integer default NULL,
  ADD COLUMN IF NOT EXISTS finreceived boolean default NULL,
  ADD COLUMN IF NOT EXISTS finsupp boolean default NULL,
  ADD COLUMN IF NOT EXISTS source varchar(255) default NULL,
  ADD COLUMN IF NOT EXISTS supervisor varchar(255) default NULL,
  ADD COLUMN IF NOT EXISTS panel varchar(10) default NULL,
  ADD COLUMN IF NOT EXISTS rcc varchar(6) default NULL,
  ADD COLUMN IF NOT EXISTS url varchar(120) default NULL,
  ADD COLUMN IF NOT EXISTS keywords varchar(255) default NULL,
  ADD COLUMN IF NOT EXISTS year varchar(4) default NULL,
  ADD COLUMN IF NOT EXISTS coordinator varchar(255) default NULL,
  ADD COLUMN IF NOT EXISTS category character varying(255) default NULL,
  ADD COLUMN IF NOT EXISTS status varchar(255) default NULL,
  ADD COLUMN IF NOT EXISTS completed timestamp default NULL,
  ADD COLUMN IF NOT EXISTS startdate timestamp default NULL,
  ADD COLUMN IF NOT EXISTS finishdate timestamp default NULL,
  ADD COLUMN IF NOT EXISTS mfroundyr timestamp default NULL,
  ADD COLUMN IF NOT EXISTS totalamount integer default NULL,
  ADD COLUMN IF NOT EXISTS currency integer default NULL,
  ADD COLUMN IF NOT EXISTS actualamount integer default NULL;


\echo -- UPDATE "${SCHEMA}".contract_old
UPDATE "${SCHEMA}".contract_old
SET year=('19'||split_part(proposal, '-', 2))::integer
WHERE proposal IS NOT NULL AND year IS NULL AND  trim(proposal) != '' AND proposal ~ '-[89][0-9]-';

EOF

has_table contract && psql <<EOF
SET search_path TO stage,"\$user",public;
\echo -- ALTER TABLE "${SCHEMA}".contract
ALTER TABLE "${SCHEMA}".contract
  ADD COLUMN IF NOT EXISTS duration integer default NULL,
  ADD COLUMN IF NOT EXISTS finreceived boolean default NULL,
  ADD COLUMN IF NOT EXISTS finsupp boolean default NULL,
  ADD COLUMN IF NOT EXISTS source varchar(255) default NULL,
  ADD COLUMN IF NOT EXISTS refcode varchar(255) default NULL,
  ADD COLUMN IF NOT EXISTS supervisor varchar(255) default NULL,
  ADD COLUMN IF NOT EXISTS panel varchar(10) default NULL,
  ADD COLUMN IF NOT EXISTS rcc varchar(6) default NULL,
  ADD COLUMN IF NOT EXISTS url varchar(120) default NULL,
  ADD COLUMN IF NOT EXISTS keywords varchar(255) default NULL,
  ADD COLUMN IF NOT EXISTS year varchar(4) default NULL,
  ADD COLUMN IF NOT EXISTS coordinator varchar(255) default NULL,
  ADD COLUMN IF NOT EXISTS category character varying(255) default NULL,
  ADD COLUMN IF NOT EXISTS status varchar(255) default NULL,
  ADD COLUMN IF NOT EXISTS completed timestamp default NULL,
  ADD COLUMN IF NOT EXISTS startdate timestamp default NULL,
  ADD COLUMN IF NOT EXISTS finishdate timestamp default NULL,
  ADD COLUMN IF NOT EXISTS mfroundyr timestamp default NULL,
  ADD COLUMN IF NOT EXISTS totalamount integer default NULL,
  ADD COLUMN IF NOT EXISTS currency integer default NULL,
  ADD COLUMN IF NOT EXISTS actualamount integer default NULL;

\echo -- UPDATE "${SCHEMA}".contract ... year 19..
UPDATE "${SCHEMA}".contract
SET year=('19'||split_part(proposal, '-', 2))::integer
WHERE proposal IS NOT NULL AND year IS NULL AND  trim(proposal) != '' AND proposal ~ '-[89][0-9]-';

\echo -- UPDATE "${SCHEMA}".contract ... year 20..
UPDATE "${SCHEMA}".contract
SET year=('20'||split_part(proposal, '-', 2))::integer
WHERE proposal IS NOT NULL AND year IS NULL AND trim(proposal) != '' AND proposal ~ '-[012][0-9]-';

CREATE TABLE IF NOT EXISTS "${SCHEMA}".contracts_withdrawn
AS SELECT * FROM "${SCHEMA}".contract WHERE 1=0;

CREATE TABLE IF NOT EXISTS "${SCHEMA}".contract_old
AS SELECT * FROM "${SCHEMA}".contract WHERE 1=0;

\echo -- ALTER TABLE "${SCHEMA}".contracts_withdrawn
ALTER TABLE "${SCHEMA}".contracts_withdrawn
  ADD COLUMN IF NOT EXISTS duration integer default NULL,
  ADD COLUMN IF NOT EXISTS finreceived boolean default NULL,
  ADD COLUMN IF NOT EXISTS finsupp boolean default NULL,
  ADD COLUMN IF NOT EXISTS source varchar(100) default NULL,
  ADD COLUMN IF NOT EXISTS supervisor varchar(100) default NULL,
  ADD COLUMN IF NOT EXISTS panel varchar(10) default NULL,
  ADD COLUMN IF NOT EXISTS rcc varchar(6) default NULL,
  ADD COLUMN IF NOT EXISTS url varchar(120) default NULL,
  ADD COLUMN IF NOT EXISTS keywords varchar(255) default NULL,
  ADD COLUMN IF NOT EXISTS year varchar(4) default NULL,
  ADD COLUMN IF NOT EXISTS coordinator varchar(255) default NULL,
  ADD COLUMN IF NOT EXISTS category character varying(255) default NULL,
  ADD COLUMN IF NOT EXISTS status varchar(100) default NULL,
  ADD COLUMN IF NOT EXISTS completed timestamp default NULL,
  ADD COLUMN IF NOT EXISTS startdate timestamp default NULL,
  ADD COLUMN IF NOT EXISTS finishdate timestamp default NULL,
  ADD COLUMN IF NOT EXISTS mfroundyr timestamp default NULL,
  ADD COLUMN IF NOT EXISTS proposal varchar(40) default NULL,
  ADD COLUMN IF NOT EXISTS totalamount integer default NULL,
  ADD COLUMN IF NOT EXISTS currency integer default NULL,
  ADD COLUMN IF NOT EXISTS actualamount integer default NULL;
EOF

for t in contract contract_old contracts_withdrawn ; do
    has_table $t && psql <<EOF
\echo -- UPDATE "${SCHEMA}"."${t}".startdate...
WITH s AS (
    SELECT contract, contractyr
    FROM "${SCHEMA}".contract_allocations
    WHERE period=1 AND contractyr IS NOT NULL
    GROUP BY contract, contractyr
)
UPDATE "${SCHEMA}".$t AS d
SET startdate=s.contractyr
FROM s
WHERE d.startdate IS NULL;
EOF
done

has_table contract && psql <<EOF
SET search_path TO stage,"\$user",public;
\echo -- INSERT INTO contract from "${SCHEMA}".contract, "${SCHEMA}".contract_old, and "${SCHEMA}".contracts_withdrawn
WITH s AS  (
  SELECT
    -1 AS precedence,
    totalamount, currency, actualamount,
    contract,
    proposal, principal, coordinator,
    project, status, mfroundyr, duration, notation, year::varchar,
    startdate, finishdate, completed, category, keywords,
    fund, abstract, url, finreceived, finsupp,
    panel, source, supervisor,
    NULL AS "state" FROM "${SCHEMA}".contract_old AS c
  UNION ALL
  SELECT
    1 AS precedence,
    totalamount, currency, actualamount,
    COALESCE(contract, refcode) AS contract,
    proposal, principal, coordinator,
    project, status, mfroundyr, duration, notation, year::varchar,
    startdate, finishdate, completed, category, keywords,
    fund, abstract, url, finreceived, finsupp,
    panel, source, supervisor,
    NULL AS "state" FROM "${SCHEMA}".contract AS c
  UNION ALL
  SELECT
    2 AS precedence,
    totalamount, currency, actualamount,
    contract, proposal, principal, coordinator,
    project, COALESCE(status, 'WTH') AS status, mfroundyr, duration, notation, year::varchar,
    startdate, finishdate, completed, category, keywords,
    fund, abstract, url, finreceived, finsupp,
    panel, source, supervisor,
    'withdrawn' AS "state" FROM "${SCHEMA}".contracts_withdrawn AS c
)
INSERT INTO contract(
  source_db,
  total_amount, currency, actual_amount,
  -- state,
  "number",
  status,
  proposal_number,
  project_title,
  mf_round_yr,
  duration, notes, "year",
  start_date, end_date,
  completed_on,
  category,
  keyword_list,
  abstract, url, fin_received, fin_supp,
  fund_code, source_code, panel_code,
  fund_id, proposal_id,
  principal_code, coordinator_code, supervisor_code,
  principal_id, coordinator_id, source_id, supervisor_id)
SELECT DISTINCT ON (s.contract)
  '${SCHEMA}' AS source_db,
  s.totalamount, s.currency, s.actualamount,
  -- s.state,
  contract, s.status, s.proposal, s.project,
  date_part('y', mfroundyr)::varchar,
  s.duration, s.notation, s."year",
  s.startdate, s.finishdate,
  s.completed,
  s.category,
  keywords,
  s.abstract, s.url, finreceived, finsupp,
  s.fund, upper(s.source) AS source, s.panel,
  f.id, p.id,
  s.principal, left(s.coordinator, 7) AS coordinator, s.supervisor,
  pr.id, co.id, o.id, su.id
FROM s
LEFT JOIN proposal AS p ON p.number=s.proposal
LEFT JOIN person AS pr ON pr.code=s.principal
LEFT JOIN person AS co ON co.code=s.coordinator
LEFT JOIN person AS su ON su.code=s.supervisor
LEFT JOIN fund AS f ON f.code=s.fund
LEFT JOIN ${PROPOSAL_MASTER} AS m ON m.proposal=s.proposal
LEFT JOIN source AS o ON o.code=upper(COALESCE(m.source, SPLIT_PART(s.proposal, '-', 2)))
ORDER BY s.contract, s.precedence DESC
ON CONFLICT ("number") DO UPDATE
SET (
  total_amount, currency, actual_amount,
  -- state,
  proposal_number, status, project_title, mf_round_yr,
  duration, notes, "year",
  start_date, end_date,
  completed_on, category,
  keyword_list,
  abstract, url, fin_received, fin_supp,
  fund_code, source_code, panel_code,
  fund_id,
  principal_code, coordinator_code, supervisor_code,
  proposal_id, principal_id, coordinator_id, source_id)
= ROW (
  EXCLUDED.total_amount, EXCLUDED.currency, EXCLUDED.actual_amount,
  -- EXCLUDED.state,
  EXCLUDED.proposal_number, EXCLUDED.status, EXCLUDED.project_title,
  EXCLUDED.mf_round_yr, EXCLUDED.duration, EXCLUDED.notes,
  EXCLUDED."year", EXCLUDED.completed_on,
  EXCLUDED.start_date, EXCLUDED.end_date,
  EXCLUDED.category, EXCLUDED.keyword_list, EXCLUDED.abstract, EXCLUDED.url,
  EXCLUDED.fin_received, EXCLUDED.fin_supp,
  EXCLUDED.fund_code, EXCLUDED.source_code, EXCLUDED.panel_code,
  EXCLUDED.fund_id,
  EXCLUDED.principal_code, EXCLUDED.coordinator_code, EXCLUDED.supervisor_code,
  EXCLUDED.proposal_id,
  EXCLUDED.principal_id, EXCLUDED.coordinator_id, EXCLUDED.source_id
);
EOF

fix_numbers contract

has_column contract refcode && psql <<EOF
SET search_path TO stage,"\$user",public;
UPDATE contract SET refcode=s.refcode
FROM "${SCHEMA}".contract AS s
WHERE contract.refcode IS NULL
  AND contract."number"=s.contract
  AND s.refcode IS NOT NULL;
EOF

has_column contract_old refcode && psql <<EOF
SET search_path TO stage,"\$user",public;
UPDATE contract SET refcode=s.refcode
FROM "${SCHEMA}".contract_old AS s
WHERE contract.refcode IS NULL
  AND contract."number"=s.contract
  AND s.refcode IS NOT NULL;
EOF

has_column contract amountyear1 && has_column contract amountyear2 && has_column contract "amountyear 3" && has_column contract amountyear4 && has_column contract amountyear5 && psql <<EOF
SET search_path TO stage,"\$user",public;
WITH s AS (
  SELECT contract, year, amountyear1 AS amount
  FROM "${SCHEMA}".contract
  WHERE amountyear1 IS NOT NULL
  UNION
  SELECT contract, year+1, amountyear2 AS amount
  FROM "${SCHEMA}".contract
  WHERE amountyear2 IS NOT NULL
  UNION
  SELECT contract, year+2, "amountyear 3" AS amount
  FROM "${SCHEMA}".contract
  WHERE "amountyear 3" IS NOT NULL
  UNION
  SELECT contract, year+3, amountyear4 AS amount
  FROM "${SCHEMA}".contract
  WHERE amountyear4 IS NOT NULL
  UNION
  SELECT contract, year+4, amountyear5 AS amount
  FROM "${SCHEMA}".contract
  WHERE amountyear5 IS NOT NULL
)
INSERT INTO contract_amount(contract_id, year, amount)
SELECT c.id, s.year, s.amount
FROM s LEFT JOIN contract AS c
  ON c."number"=s.contract
ON CONFLICT (contract_id, year) DO UPDATE
SET amount=EXCLUDED.amount;
EOF

psql <<EOF
SET search_path TO stage,"\$user",public;
CREATE TABLE IF NOT EXISTS state_contract_keyword(
  contract_id int,
  name varchar(2000),
  slug varchar(2000));
EOF

psql  <<EOF
SET search_path TO stage,"\$user",public;
WITH r AS (
  SELECT unnest(string_to_array(replace(replace(keyword_list, ';', ','), '\r\n', ','), ',')) AS kw, id
  FROM contract
  WHERE keyword_list IS NOT NULL AND trim(keyword_list)!=''),
  k AS (SELECt DISTINCT id AS contract_id, trim(kw) AS kw FROM r EXCEPT SELECT contract_id, name FROM state_contract_keyword),
  ks AS (SELECT contract_id, kw, replace(kw, ' ', '-') slug FROM k)
INSERT INTO state_contract_keyword(contract_id, name, slug)
SELECT contract_id, kw, slug FROM ks;
-- WHERE length(kw)>100;
EOF

psql  <<EOF
SET search_path TO stage,"\$user",public;
INSERT INTO keyword(name, slug)
SELECT DISTINCT ck.name, ck.slug FROM state_contract_keyword AS ck
LEFT JOIN keyword AS k ON k.name=ck.name OR k.slug=ck.slug
WHERE k.id IS NULL AND length(ck.name) <= 100
ORDER BY ck.name, ck.slug
ON CONFLICT ON CONSTRAINT keyword_slug_key DO NOTHING;
EOF

psql  <<EOF
SET search_path TO stage,"\$user",public;
INSERT INTO keyworded_item(object_id, content_type_id, tag_id)
SELECT pk.contract_id, (SELECT id FROM  django_content_type WHERE app_label='${APP}' AND model='contract' LIMIT 1), k.id
FROM keyword AS k JOIN state_contract_keyword AS pk ON pk.name=k.name
EXCEPT SELECT object_id, content_type_id, tag_id FROM keyworded_item;
/*
LEFT JOIN keyworded_item AS ki
  ON ki.object_id=pk.contract_id
  AND ki.content_type_id=(SELECT id FROM  django_content_type WHERE app_label='${APP}' AND model='contract' LIMIT 1)
  AND ki.tag_id=k.id
WHERE ki.is IS NULL
*/
EOF

psql <<EOF
SET search_path TO stage,"\$user",public;
INSERT INTO contract_history(
  id,
  -- state,
  "number", proposal_number, project_title, mf_round_yr,
  duration, notes, year, completed_on, category,
  keyword_list, abstract, url, fin_received,
  fin_supp, code, coordinator_id, fund_id, principal_id, proposal_id, source_id,
  --
  history_date, history_type)
SELECT
  s.id,
  -- s.state,
  s."number", s.proposal_number, s.project_title, s.mf_round_yr,
  s.duration, s.notes, s.year, s.completed_on, s.category,
  s.keyword_list, s.abstract, s.url, s.fin_received,
  s.fin_supp, s.code, s.coordinator_id, s.fund_id, s.principal_id, s.proposal_id, s.source_id,
  -- s.*,
  coalesce(s.start_date, (coalesce(s.year, s.mf_round_yr)||'-01-01')::date, s.end_date), '+'
FROM contract AS s LEFT JOIN contract_history AS d ON d.id=s.id AND d.history_type='+'
WHERE d.history_id IS NULL AND NOT (s.start_date IS NULL OR s.year IS NULL OR s.mf_round_yr IS NULL);
EOF

has_table contract_logs && psql <<EOF
SET search_path TO stage,"\$user",public;
INSERT INTO contract_history(
  id,
  -- state,
  "number", proposal_number, project_title, mf_round_yr,
  duration, notes, year, completed_on, category,
  keyword_list, abstract, url, fin_received,
  fin_supp, code, coordinator_id, fund_id, principal_id, proposal_id, source_id,
  --
  history_change_reason, history_date, history_type)
SELECT
  s.id,
  -- s.state,
  s."number", s.proposal_number, s.project_title, s.mf_round_yr,
  s.duration, s.notes, s.year, s.completed_on, s.category,
  s.keyword_list, s.abstract, s.url, s.fin_received,
  s.fin_supp, s.code, s.coordinator_id, s.fund_id, s.principal_id, s.proposal_id, s.source_id,
  -- s.*,
  cl.lognote,
  coalesce(cl.logdate, (coalesce(s.year, s.mf_round_yr)||'-01-01')::timestamp)
, '~'
FROM "${SCHEMA}".contract_logs AS cl
JOIN contract AS s ON s.number=cl.contract
LEFT JOIN contract_history AS d ON d.id=s.id
  AND d.history_type='~'
  AND d.history_date=cl.logdate
WHERE d.history_id IS NULL;
EOF

has_column contract_allocations id && psql <<EOF
SET search_path TO stage,"\$user",public;
ALTER TABLE "${SCHEMA}".contract_allocations RENAME COLUMN "id" TO "recno";
EOF

has_column contract_allocations nzallocation && psql <<EOF
SET search_path TO stage,"\$user",public;
ALTER TABLE "${SCHEMA}".contract_allocations RENAME COLUMN "nzallocation" TO "allocation";
EOF

if has_table contract_allocations ; then
  psql <<EOF
SET search_path TO stage,"\$user",public;
ALTER TABLE "${SCHEMA}".contract_allocations
  ADD COLUMN IF NOT EXISTS reptype varchar(1) default NULL,
  ADD COLUMN IF NOT EXISTS duration integer default NULL,
  ADD COLUMN IF NOT EXISTS reported boolean default false,
  ADD COLUMN IF NOT EXISTS assessed boolean default false,
  ADD COLUMN IF NOT EXISTS exported boolean default false,
  ADD COLUMN IF NOT EXISTS "financialyr" timestamp default NULL,
  ADD COLUMN IF NOT EXISTS reporteddate timestamp default NULL,
  ADD COLUMN IF NOT EXISTS assesseddate timestamp default NULL,
  ADD COLUMN IF NOT EXISTS exporteddate timestamp default NULL,
  ADD COLUMN IF NOT EXISTS "reportdue" timestamp default NULL;

INSERT INTO contract_allocation(
  "period",
  -- rep_type,
  allocation, contract_yr, financial_yr,
  /*report_due, reported, reported_date, assessed, assessed_date,
  exported, exported_date, duration, */
  contract_id, contract_number)
SELECT DISTINCT ON (s.contract, s."period"
-- , s.reptype
)
  "period",
  -- reptype,
  allocation, contractyr, financialyr,
  /*reportdue, reported, reporteddate, assessed, assesseddate,
  exported, exporteddate, s.duration,*/
  c.id, s.contract
FROM "${SCHEMA}".contract_allocations AS s LEFT JOIN contract AS c
  ON c.number=s.contract
WHERE s.allocation IS NOT NULL
ORDER BY s.contract, s."period", s.reptype, s.recno DESC
ON CONFLICT (contract_id, contract_number, period
 -- , rep_type
) DO UPDATE
SET (allocation, contract_yr, financial_yr,
  /*report_due, reported, reported_date, assessed, assessed_date,
  exported, exported_date, duration,*/
  contract_id, contract_number)
= ROW (EXCLUDED.allocation,
  EXCLUDED.contract_yr, EXCLUDED.financial_yr,
  /*EXCLUDED.report_due, EXCLUDED.reported, EXCLUDED.reported_date,
  EXCLUDED.assessed, EXCLUDED.assessed_date,
  EXCLUDED.exported, EXCLUDED.exported_date, EXCLUDED.duration,*/
  EXCLUDED.contract_id, EXCLUDED.contract_number);
EOF
fi

has_table contract_panel_allocations && psql <<EOF
SET search_path TO stage,"\$user",public;
INSERT INTO contract_panel_allocation(
  id, contract_number, period, allocation, panel_code, contract_id, panel_id)
SELECT DISTINCT ON(s.id) s.id, s.contract, s.period, s.allocation, s.panel, c.id, p.id
FROM "${SCHEMA}".contract_panel_allocations AS s
LEFT JOIN contract AS c ON c.number=s.contract
LEFT JOIN panel AS p ON p.code=s.panel -- AND p.active
ORDER BY s.id, p.id DESC
ON CONFLICT (id) DO UPDATE
SET (contract_number, period, panel_code, contract_id, panel_id)
= ROW (EXCLUDED.contract_number,
   EXCLUDED.period, EXCLUDED.panel_code, EXCLUDED.contract_id, EXCLUDED.panel_id);
EOF

has_table contract_team && psql <<EOF
SET search_path TO stage,"\$user",public;
INSERT INTO contract_team(
  contract_number, period, contract_date,
  code, "role", is_postdoc, fte,
  contract_id, person_id)
SELECT
  s.contract, s.period, s.contractyr,
  s.code, upper(s."role"), s.postdoc, s.fte,
  c.id, p.id
FROM "${SCHEMA}".contract_team AS s
LEFT JOIN person AS p ON p.code=s.person
LEFT JOIN contract AS c ON c.number=s.contract
ON CONFLICT ("contract_id", "contract_number", "person_id", "person_name")
DO UPDATE
SET (
  period, contract_date,
  code, "role", is_postdoc, fte)
= ROW (
  EXCLUDED.period, EXCLUDED.contract_date,
  EXCLUDED.code, EXCLUDED."role", EXCLUDED.is_postdoc, EXCLUDED.fte);
EOF

if has_table teamsplit_merged ; then
  psql << EOF
SET search_path TO stage,"\$user",public;
ALTER TABLE "${SCHEMA}".teamsplit_merged
  ADD COLUMN IF NOT EXISTS firstname varchar(255),
  ADD COLUMN IF NOT EXISTS lastname varchar(255),
  ADD COLUMN IF NOT EXISTS is_postdoc boolean,
  ADD COLUMN IF NOT EXISTS name varchar(255);

UPDATE "${SCHEMA}".teamsplit_merged SET source='LVL' WHERE source='LVL (TO CHANGE)';
UPDATE "${SCHEMA}".teamsplit_merged SET source='NIW' WHERE source='NIWA';
UPDATE "${SCHEMA}".teamsplit_merged SET source='VUW' WHERE source='UVUW';
UPDATE "${SCHEMA}".teamsplit_merged
SET source=upper(source)
WHERE source IS NOT NULL AND source != upper(source);

WITH pp AS (
    SELECT
      s.id,
      replace(trim(investigator), '  ', ' ') AS name,
      person AS code
    FROM "${SCHEMA}".teamsplit_merged AS s LEFT JOIN person AS p ON p.code=person
    WHERE (person IS NULL OR trim(person)='' OR p.id IS NULL) AND investigator IS NOT NULL
), ppp AS (
    SELECT
      id, code, name,
      CASE
        WHEN count_substr(name, ',')>0 THEN trim(split_part(name,',',1))
        ELSE trim(split_part(name,' ',-1))
      END AS lastname,

      CASE
        WHEN count_substr(name, ',')>0 THEN
            CASE
                WHEN count_substr(name,' ')>2 THEN trim(split_part(name,' ',-2))
                ELSE trim(split_part(name,' ',-1))
            END
        ELSE
            CASE
                WHEN count_substr(name,' ')>2 THEN trim(split_part(name,' ',-3))
                ELSE trim(split_part(name,' ',-2))
            END
      END AS firstname
    FROM pp)
UPDATE "${SCHEMA}".teamsplit_merged AS tm
SET (name, firstname, lastname, is_postdoc, person)
= ROW (
  ppp.name,
  ppp.firstname,
  ppp.lastname,
  ppp.name ~* 'dr[\. ]',
  CASE
    WHEN ppp.code IS NULL THEN
      person_code(ppp.firstname, ppp.lastname, ppp.firstname)
    ELSE ppp.code
  END)
FROM ppp
WHERE tm.id=ppp.id AND ppp.firstname IS NOT NULL AND ppp.firstname IS NOT NULL
  AND trim(ppp.firstname)!='' AND trim(ppp.firstname)!='';

UPDATE "${SCHEMA}".teamsplit_merged
SET "role"='NP'
WHERE "role"='NZPI';

INSERT INTO source(code, institution, is_active)
SELECT upper(source), institution, false
FROM "${SCHEMA}".teamsplit_merged
WHERE source IS NOT NULL AND trim(source)!=''
ON CONFLICT DO NOTHING;

INSERT INTO contract_team(
  contract_number,
  person_name, institution, is_postdoc,
  country_name, notes,
  contract_id, country, person_id, role)
SELECT
  contract,
  investigator, s.institution, s.is_postdoc,
  s.country, s.notes,
  c.id, ctry.code, p.id, r."code"
FROM "${SCHEMA}".teamsplit_merged AS s
LEFT JOIN contract AS c ON c."number"=s.contract
LEFT JOIN country AS ctry ON s.country IS NOT NULL AND upper(trim(ctry.name))=upper(trim(s.country))
LEFT JOIN role_type AS r ON r.code=s."role"
LEFT JOIN person AS p ON p.code=s.person
ON CONFLICT ("contract_id", "contract_number", "person_id", "person_name")
DO NOTHING;

UPDATE contract AS c
SET notes=CASE
  WHEN c.notes IS NULL OR trim(c.notes)=''
  THEN s.notes
  ELSE c.notes ||'

============================================

'|| s.notes
END
FROM "${SCHEMA}".teamsplit_merged AS s
WHERE s.contract=c.number AND s.notes IS NOT NULL
  AND trim(s.notes)!=''
  AND c.notes NOT LIKE '%'||s.notes||'%';
EOF

fi

has_table contract_visits && psql <<EOF
SET search_path TO stage,"\$user",public;
ALTER TABLE "${SCHEMA}".contract_visits
    ADD COLUMN IF NOT EXISTS "visited by" text NULL,
    ADD COLUMN IF NOT EXISTS "completed" boolean NULL;
\echo MERGE INTO contract_visit ...
WITH s AS (
    SELECT
      s.contract AS contract_number,
      s.dateproposed::date AS proposed_on,
      s.visited,
      s.datevisited::date AS visited_on,
      s.visittype AS visit_type,
      s.completed AS is_completed,
      c.id AS contract_id,
      "visited by" AS visited_by
    FROM "${SCHEMA}".contract_visits AS s
    LEFT JOIN contract AS c ON c.number=s.contract
)
MERGE INTO contract_visit AS d
USING s ON d.contract_number=s.contract_number
  AND d.contract_id=s.contract_id
  AND (d.is_completed=s.is_completed OR (d.is_completed IS NULL AND s.is_completed IS NULL))
  AND (d.visited_by=s.visited_by OR (d.visited_by IS NULL AND s.visited_by IS NULL))
  AND (d.visit_type=s.visit_type OR (d.visit_type IS NULL AND s.visit_type IS NULL))
  AND (d.visited_on=s.visited_on OR (d.visited_on IS NULL AND s.visited_on IS NULL))
  AND (d.visited=s.visited OR (d.visited IS NULL AND s.visited IS NULL))
  AND (d.proposed_on=s.proposed_on OR (d.proposed_on IS NULL AND s.proposed_on IS NULL))
WHEN NOT MATCHED THEN INSERT (
  contract_number, proposed_on, visited, visited_on,
  visit_type, is_completed, contract_id, visited_by)
VALUES (
  s.contract_number, s.proposed_on, s.visited, s.visited_on,
  s.visit_type, s.is_completed, s.contract_id, s.visited_by)
WHEN MATCHED THEN UPDATE SET
  contract_number = COALESCE(d.contract_number, s.contract_number),
  proposed_on = COALESCE(d.proposed_on, s.proposed_on),
  visited = COALESCE(d.visited, s.visited),
  visited_on = COALESCE(d.visited_on, s.visited_on),
  visit_type = COALESCE(d.visit_type, s.visit_type),
  is_completed = COALESCE(d.is_completed, s.is_completed),
  contract_id = COALESCE(d.contract_id, s.contract_id),
  visited_by = COALESCE(d.visited_by, s.visited_by);
EOF

has_table panel_contract && psql <<EOF
SET search_path TO stage,"\$user",public;
INSERT INTO panel_contract(contract_id, panel_id)
SELECT contract.id, panel.id
  FROM "${SCHEMA}".panel_contract AS s
LEFT JOIN panel ON panel.code=s.panel
JOIN contract ON contract.proposal_number=s.proposal
ON CONFLICT (contract_id, panel_id) DO NOTHING;
EOF

has_column seo_contract seo_percent && psql <<EOF
ALTER TABLE "${SCHEMA}".seo_contract  RENAME COLUMN seo_percent TO "share";
EOF

has_column seo_contract seo_code && psql <<EOF
ALTER TABLE "${SCHEMA}".seo_contract RENAME COLUMN seo_code TO "seo";
EOF

has_table seo_contract && psql <<EOF
SET search_path TO stage,"\$user",public;
ALTER TABLE "${SCHEMA}".seo_contract ADD COLUMN IF NOT EXISTS "share" smallint NULL;
INSERT INTO contract_seo(contract_id, seo_id, share)
SELECT c.id, seo.id, s.share
FROM "${SCHEMA}".seo_contract AS s
JOIN contract AS c ON c.number=s.contract
JOIN socio_economic_objective AS seo ON seo.code=s.seo
ON CONFLICT (contract_id, seo_id) DO UPDATE SET share=EXCLUDED.share;
EOF

has_column contract_reporting reportnotes && psql <<EOF
ALTER TABLE "${SCHEMA}".contract_reporting RENAME COLUMN reportnotes TO notes;
EOF

has_column contract_reporting lognote && psql <<EOF
ALTER TABLE "${SCHEMA}".contract_reporting RENAME COLUMN lognote TO notes;
EOF

has_column contract_reporting "email date" && psql <<EOF
ALTER TABLE "${SCHEMA}".contract_reporting RENAME COLUMN "email date" TO datefirstremind;
EOF

has_column contract_reporting report_id && psql <<EOF
ALTER TABLE "${SCHEMA}".contract_reporting RENAME COLUMN report_id TO reportid;
EOF

has_column contract_reporting repdue && psql <<EOF
ALTER TABLE "${SCHEMA}".contract_reporting RENAME COLUMN repdue TO reportdue;
EOF

has_column contract_reporting recno && psql <<EOF
ALTER TABLE "${SCHEMA}".contract_reporting RENAME COLUMN recno TO "id";
EOF

has_column contract_reporting "requestinfodate" && psql <<EOF
ALTER TABLE "${SCHEMA}".contract_reporting RENAME COLUMN requestinfodate TO datefirstremind;
EOF

has_table contract_reporting && psql <<EOF
SET search_path TO stage,"\$user",public;
-- ALTER TABLE "${SCHEMA}".contract_reporting ADD COLUMN IF NOT EXISTS datefirstremind date;
ALTER TABLE "${SCHEMA}".contract_reporting
  ADD COLUMN IF NOT EXISTS datefirstremind date,
  ADD COLUMN IF NOT EXISTS reportid varchar(255),
  ADD COLUMN IF NOT EXISTS assessor varchar(255),
  ADD COLUMN IF NOT EXISTS principal varchar(255),
  ADD COLUMN IF NOT EXISTS notes text,
  ADD COLUMN IF NOT EXISTS notes2 text,
  ADD COLUMN IF NOT EXISTS "email acknowledgement" varchar(255),
  ADD COLUMN IF NOT EXISTS "exporteddate" date,
  ADD COLUMN IF NOT EXISTS "duration" integer,
  ADD COLUMN IF NOT EXISTS "confidential" boolean,
  ADD COLUMN IF NOT EXISTS "highlight" boolean,
  ADD COLUMN IF NOT EXISTS "exported" boolean;

\echo MERGE INTO contract_reporting...
WITH s AS (
    SELECT DISTINCT ON (c.id, s.reportid, s.contract, s.period, s.reptype, s.reportdue)
      contract AS contract_number,
      reportid AS report_id,
      period,
      reptype AS "type",
      reportdue AS due_date,
      reported,
      reporteddate AS reported_date,
      assessed,
      assesseddate AS assessed_date,
      exported,
      exporteddate AS exported_date,
      datefirstremind AS date_first_remind,
      assessor,
      "email acknowledgement" AS "email_acknowledgement",
      s.notes, s.notes2,
      confidential AS is_confidential,
      highlight AS is_highlighted,
      c.id AS contract_id
    FROM "${SCHEMA}".contract_reporting AS s LEFT JOIN contract AS c
      ON c."number"=s.contract -- AND c."number"=s.contract
    ORDER BY c.id, s.reportid, s.contract, s.period, s.reptype, s.reportdue, s.id DESC
)
MERGE INTO contract_reporting AS d
USING s ON d.report_id=s.report_id OR
    d.contract_id=s.contract_id AND d.contract_number=s.contract_number AND d.period=s.period
    AND d."type"=s."type" AND d.due_date=s.due_date
WHEN NOT MATCHED THEN INSERT (
  contract_number, report_id,
  period, "type", due_date, reported,
  reported_date, assessed, assessed_date,
  exported, exported_date, date_first_remind,
  assessor, email_acknowledgement, notes, notes2,
  is_confidential, is_highlighted,
  contract_id)
VALUES(
  s.contract_number, s.report_id,
  s.period, s."type", s.due_date, s.reported,
  s.reported_date, s.assessed, s.assessed_date,
  s.exported, s.exported_date, s.date_first_remind,
  s.assessor, s.email_acknowledgement, s.notes, s.notes2,
  s.is_confidential, s.is_highlighted,
  s.contract_id)
WHEN MATCHED THEN UPDATE SET (
  report_id,
  period, due_date, reported,
  reported_date, assessed, assessed_date,
  exported, exported_date, date_first_remind,
  assessor, email_acknowledgement,
  is_confidential, is_highlighted,
  notes, notes2)
= ROW (
  COALESCE(s.report_id, d.report_id),
  COALESCE(s.period, d.period),
  COALESCE(s.due_date, d.due_date),
  COALESCE(s.reported, d.reported),
  COALESCE(s.reported_date, d.reported_date),
  COALESCE(s.assessed, d.assessed),
  COALESCE(s.assessed_date, d.assessed_date),
  COALESCE(s.exported, d.exported),
  COALESCE(s.exported_date, d.exported_date),
  COALESCE(s.date_first_remind, d.date_first_remind),
  COALESCE(s.assessor, d.assessor),
  COALESCE(s.email_acknowledgement, d.email_acknowledgement),
  COALESCE(s.is_confidential, d.is_confidential),
  COALESCE(s.is_highlighted, d.is_highlighted),
  COALESCE(s.notes, d.notes),
  COALESCE(s.notes2, d.notes2)
);
EOF

has_table contract_allocations && psql <<EOF
SET search_path TO stage,"\$user",public;
\echo MERGE INTO contract_reporting... from "${SCHEMA}".contract_allocations
WITH s AS (
    SELECT DISTINCT ON (s.contract, s."period", s.reptype, s.reportdue)
      s.contract AS contract_number,
      c.id AS contract_id,
      "period",
      reptype AS "type",
      reportdue AS due_date,
      reported,
      reporteddate AS reported_date,
      assessed,
      assesseddate AS assessed_date,
      exported,
      exporteddate AS exported_date,
      s.duration
    FROM "${SCHEMA}".contract_allocations AS s LEFT JOIN contract AS c
      ON c.number=s.contract
    WHERE reporteddate IS NOT NULL OR assesseddate IS NOT NULL OR exporteddate IS NOT NULL
    ORDER BY s.contract, s."period", s.reptype, s.reportdue
)
MERGE INTO contract_reporting AS d
USING s ON (s.contract_id=d.contract_id OR s.contract_number=d.contract_number)
    AND s.period = d.period
    AND s.type = d.type
    AND s.due_date = d.due_date
WHEN NOT MATCHED THEN INSERT (
  "period", type,
  due_date, reported, reported_date,
  assessed, assessed_date,
  exported, exported_date,
  duration, contract_id, contract_number)
VALUES (
  s."period", s.type,
  s.due_date, s.reported, s.reported_date,
  s.assessed, s.assessed_date,
  s.exported, s.exported_date,
  s.duration, s.contract_id, s.contract_number)
WHEN MATCHED THEN UPDATE SET (
  due_date, reported, reported_date, assessed, assessed_date,
  exported, exported_date, duration, contract_id, contract_number)
= ROW (
  COALESCE(d.due_date, s.due_date),
  COALESCE(d.reported, s.reported),
  COALESCE(d.reported_date, s.reported_date),
  COALESCE(d.assessed, s.assessed),
  COALESCE(d.assessed_date, s.assessed_date),
  COALESCE(d.exported, s.exported),
  COALESCE(d.exported_date, s.exported_date),
  COALESCE(d.duration, s.duration),
  COALESCE(d.contract_id, s.contract_id),
  COALESCE(d.contract_number, s.contract_number)
);
EOF

has_table contract_host && psql <<EOF
SET search_path TO stage,"\$user",public;
INSERT INTO contract_host(
  source_id, source_code, coordinator_id, coordinator_code, grant_type)
SELECT
  o.id, upper(s.source), c.id, coordinator, granttype
FROM "${SCHEMA}".contract_host AS s
LEFT JOIN person AS c ON c."code"=s.coordinator
LEFT JOIN source AS o ON o."code"=upper(s.source)
ON CONFLICT (source_id, source_code, coordinator_id, coordinator_code)
DO UPDATE SET grant_type=EXCLUDED.grant_type;
EOF

has_table contract_events && psql <<EOF
SET search_path TO stage,"\$user",public;
INSERT INTO contract_event(
  id, contract_number, event_no, event_name, city,
  from_country_code3, to_country_code3, start_date, end_date,
  predicted_amount, currency, note,
  contract_id, event_type, from_country, to_country)
SELECT s.id, contract, event_no, "event name", city,
  fromcountry, tocountry, "start date", "end date",
  predictedamount, s.currency, lognote,
  c.id, "event type", fc.code, tc.code
FROM "${SCHEMA}".contract_events AS s
LEFT JOIN contract AS c ON c."number"=s.contract
-- LEFT JOIN event_type AS et ON et.code=s."event type"
LEFT JOIN  country AS fc ON fc.code3=s.fromcountry
LEFT JOIN  country AS tc ON tc.code3=s.fromcountry
ON CONFLICT (id) DO UPDATE
SET (contract_number, event_no, event_name, city,
  from_country_code3, to_country_code3, start_date, end_date,
  predicted_amount, currency, note,
  contract_id, event_type, from_country, to_country)
= ROW (
  EXCLUDED.contract_number, EXCLUDED.event_no, EXCLUDED.event_name, EXCLUDED.city,
  EXCLUDED.from_country_code3, EXCLUDED.to_country_code3, EXCLUDED.start_date, EXCLUDED.end_date,
  EXCLUDED.predicted_amount, EXCLUDED.currency, EXCLUDED.note,
  EXCLUDED.contract_id, EXCLUDED.event_type, EXCLUDED.from_country, EXCLUDED.to_country
);
EOF

psql <<EOF
SET search_path TO stage,"\$user",public;
UPDATE contract
SET proposal_id=p.id
FROM proposal AS p
WHERE contract.proposal_id IS NULL
  AND contract.proposal_number IS NOT NULL
  AND trim(contract.proposal_number) !=''
  AND p.number=contract.proposal_number;
EOF

has_table contract_logs && psql <<EOF
SET search_path TO stage,"\$user",public;
INSERT INTO contract_log(
  contract_id, contract_number, note, logged_on, state)
SELECT
  c.id, s.contract, s.lognote, s.logdate, 'new'
FROM "${SCHEMA}".contract_logs AS s
LEFT JOIN contract AS c ON c.number=s.contract
LEFT JOIN contract_log AS d ON
	d.contract_number=s.contract
	AND d.logged_on=s.logdate
WHERE d.id IS NULL;
EOF

psql <<EOF
SET search_path TO stage,"\$user",public;
\echo INSERT INTO contract_team... (SU)
INSERT INTO contract_team(
  contract_id, contract_number,
  person_id,
  person_code,
  person_name,
  institution,
  is_postdoc,
  -- notes,
  country_name,
  country,
  role)
SELECT
  c.id, c.number,
  COALESCE(c.supervisor_id, p.id), c.supervisor_code, p.firstname||' '||p.lastname,
  p.institution,
  p.title ~* 'dr' AS is_postdoc,
  -- NULL,
  p.country_name,
  p.country,
  'SU'
FROM contract AS c
LEFT JOIN person AS p ON p.code=c.supervisor_code
LEFT JOIN contract_team AS d
  ON d.contract_number=c.number AND d.person_code=c.supervisor_code AND d."role"='SU'
WHERE (c.supervisor_id IS NOT NULL OR c.supervisor_code IS NOT NULL) AND d.id IS NULL;
EOF

psql <<EOF
SET search_path TO stage,"\$user",public;
\echo INSERT INTO contract_team... (CR)
INSERT INTO contract_team(
  contract_id, contract_number,
  person_id,
  person_code, person_name,
  institution,
  is_postdoc,
  -- notes,
  country_name,
  country,
  role)
SELECT
  c.id, c.number,
  COALESCE(c.coordinator_id, p.id), c.coordinator_code, p.firstname||' '||p.lastname,
  p.institution,
  p.title ~* 'dr' AS is_postdoc,
  -- NULL,
  p.country_name,
  p.country,
  'CR'
FROM contract AS c
LEFT JOIN person AS p ON p.code=c.coordinator_code
LEFT JOIN contract_team AS d
  ON d.contract_number=c.number AND d.person_code=c.coordinator_code AND d."role"='CR'
WHERE (c.coordinator_id IS NOT NULL OR c.coordinator_code IS NOT NULL) AND d.id IS NULL;
EOF

has_column rcc_contract share || has_table rcc_contract && psql <<EOF
ALTER TABLE "${SCHEMA}".rcc_contract
ADD COLUMN IF NOT EXISTS share smallint NULL;
EOF

has_table rcc_contract && psql <<EOF
SET search_path TO stage,"\$user",public;
\echo MERGE INTO contract_rcc...
MERGE INTO contract_rcc AS d
-- (contract_id, rcc_id, share)
USING (
    SELECT DISTINCT
        c.id AS contract_id, r.id AS rcc_id, s.share
    FROM "${SCHEMA}".rcc_contract AS s
    JOIN contract AS c ON c.number=s.contract
    JOIN rcc AS r ON r.rcc=s.rcc
    -- LEFT JOIN contract_rcc AS d ON d.rcc_id=r.id AND d.contract_id=c.id
) AS s ON d.rcc_id=s.rcc_id AND d.contract_id=s.contract_id
WHEN MATCHED AND s.share IS NOT NULL THEN UPDATE SET share = s.share
WHEN NOT MATCHED THEN INSERT (contract_id, rcc_id, share) VALUES (s.contract_id, s.rcc_id, s.share);
EOF

fix_numbers contract

psql <<EOF
SET search_path TO stage,"${SCHEMA}",public;
WITH d AS (
	SELECT
		c.id, c.proposal_id, c.number, c.start_date, c.end_date, c.year, c.duration,
		max(due_date -
			CASE
				WHEN 'fellow' ~* f.description THEN INTERVAL '3 months'
				WHEN f.catalyst_cost_centre IS NOT NULL AND f.catalyst_cost_centre!=0 OR 'catalyst' ~* f.description THEN INTERVAL '1 months'
				ELSE INTERVAL '2 months'
			END
		) AS last_reporting_due_date,
		min(a.contract_yr) AS first_allocation_start_date,
		count(DISTINCT cr.period) AS reporting_period_count,
		count(DISTINCT a.period) AS allocation_period_count
	FROM stage.contract AS c
	LEFT JOIN stage.contract_reporting AS cr
		ON cr.contract_id = c.id
	LEFT JOIN stage.fund AS f
		ON f.id=c.fund_id
	LEFT JOIN stage.contract_allocation AS a
		ON a.contract_id=c.id
	WHERE c.end_date IS NULL OR c.start_date IS NULL OR c.year IS NULL OR c.duration IS NULL
	GROUP BY c.id, c.proposal_id, c.number, c.start_date, c.end_date, c.year, c.duration
	-- ORDER BY c.year
), guessed_year AS (
	SELECT c.id, c.proposal_id, COALESCE(
		EXTRACT(YEAR FROM (COALESCE(c.start_date, d.first_allocation_start_date, p.start_date))),
		p."year"::int+1
	) AS "year"
	FROM d JOIN stage.contract AS c ON c.id=d.id
	JOIN stage.proposal AS p ON p.id=c.proposal_id
	WHERE c."year" IS NULL
), guessed_start_date AS (
	SELECT c.id, COALESCE(
			d.first_allocation_start_date,
			FORMAT('%s-03-01', COALESCE(c.year::int, gy.year, 1789))::date,
			p.start_date
	) AS start_date
	FROM d JOIN stage.contract AS c ON c.id=d.id
	JOIN stage.proposal AS p ON p.id=c.proposal_id
	LEFT JOIN guessed_year AS gy ON gy.id=c.id
	WHERE c.start_date IS NULL
), guessed_end_date AS (
	SELECT c.id, COALESCE(
			c.start_date,
			gsd.start_date,
			FORMAT('%s-03-01', COALESCE(c.year::int, gy.year, 1789))::date
	) + (COALESCE(c.duration, GREATEST(d.reporting_period_count, d.allocation_period_count))) * INTERVAL '1 year' - INTERVAL '1 day'
	AS end_date
	FROM d JOIN stage.contract AS c ON c.id=d.id
	LEFT JOIN guessed_year AS gy ON gy.id=c.id
	LEFT JOIN guessed_start_date AS gsd ON gsd.id=c.id
	WHERE c.end_date IS NULL
		AND (
			c.duration IS NOT NULL OR
			d.reporting_period_count IS NOT NULL OR
			d.allocation_period_count IS NOT NULL
		)
)
UPDATE stage.contract AS c
SET
	"year"=COALESCE(c."year", gy."year"::varchar),
	start_date=COALESCE(c.start_date, gsd.start_date),
	end_date=COALESCE(c.end_date, ged.end_date),
	duration=COALESCE(c.duration, GREATEST(d.reporting_period_count, d.allocation_period_count))
FROM d LEFT JOIN guessed_year AS gy ON gy.id=d.id
LEFT JOIN guessed_start_date AS gsd ON gsd.id=d.id
LEFT JOIN guessed_end_date AS ged ON ged.id=d.id
WHERE d.id=c.id AND (c.year IS NULL OR c.start_date IS NULL OR c.end_date IS NULL OR c.duration IS NULL);
EOF

##
