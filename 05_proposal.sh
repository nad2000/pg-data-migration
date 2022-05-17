#!/usr/bin/env bash

source "$( cd -- "$( dirname -- "${BASH_SOURCE[0]}" )" &> /dev/null && pwd )/common.sh"

psql  <<EOF
WITH proposals AS (
  SELECT
    COALESCE(f.proposal, p.proposal) AS proposal,
    -- 1 AS precenece,
    COALESCE(f.principal, p.principal) AS principal,
    COALESCE(f.coordinator, p.coordinator) AS coordinator,
    COALESCE(f.project, p.project) AS project,
    COALESCE(f.decision, p.decision) AS decision,
    COALESCE(f.active, p.active) AS active,
    COALESCE(f.panels, p.panels) AS panels,
    f.fundsrequested,
    NULL AS notation,
    COALESCE(f.category, p.category) AS category,
    COALESCE(f.keywords, p.keywords) AS keywords,
    NULL AS quartile,
    p.summary,
    COALESCE(f.fund, $DEFAULT_FUND) AS fund,
    f.abstract
  FROM "${SCHEMA}".ar_proposal_preliminary AS p FULL JOIN "${SCHEMA}".ar_proposal_full AS f
    ON f.proposal=p.proposal
  /*
  UNION ALL
  SELECT proposal, 2, principal, coordinator, project, decision, active, panels,
    fundsrequested, notation,
    category, keywords,
    NULL AS quartile,
    NULL AS summary,
    COALESCE(fund, $DEFAULT_FUND) AS fund,
    abstract
  FROM "${SCHEMA}".ar_proposal_full
  UNION ALL
  SELECT proposal, 4, principal, coordinator, project, decision, active, panels,
    NULL AS fundsrequested, NULL AS notation,
    category, keywords,
    NULL AS quartile,
    NULL AS summary,
    COALESCE(fund, $DEFAULT_FUND) AS fund,
    abstract
  FROM "${SCHEMA}".proposal_full
  */
  UNION ALL
  SELECT
    COALESCE(f.proposal, p.proposal) AS proposal,
    -- 2 AS precenece,
    COALESCE(f.principal, p.principal) AS principal,
    COALESCE(f.coordinator, p.coordinator) AS coordinator,
    COALESCE(f.project, p.project) AS project,
    COALESCE(f.decision, p.decision) AS decision,
    COALESCE(f.active, p.active) AS active,
    COALESCE(f.panels, p.panels) AS panels,
    f.fundsrequested,
    NULL AS notation,
    COALESCE(f.category, p.category) AS category,
    COALESCE(f.keywords, p.keywords) AS keywords,
    p.quartile,
    p.summary,
    COALESCE(f.fund, $DEFAULT_FUND) AS fund,
    f.abstract
  FROM "${SCHEMA}".proposal_preliminary p FULL JOIN "${SCHEMA}".ar_proposal_full AS f
    ON f.proposal=p.proposal
)
INSERT INTO proposal(
  state, "number", project, decision, active, panel_list,
  category, keyword_list, summary, abstract,
  funds_requested, notation, quartile,
  coordinator_id,
  principal_id,
  fund_id,
  source_id,
  year)
SELECT DISTINCT ON (s.proposal)
  'submitted', s.proposal, s.project, s.decision, s.active, s.panels,
  s.category, s.keywords, s.summary, s.abstract,
  s.fundsrequested, s.notation, s.quartile,
  c.id AS coordinator_id,
  p.id AS principal_id,
  f.id AS fund_id,
  o.id,
  m.year
FROM proposals AS s
JOIN person AS c ON c.code=s.coordinator
JOIN person AS p ON p.code=s.principal
LEFT JOIN "${SCHEMA}".proposal_master AS m ON m.proposal=s.proposal
LEFT JOIN source AS o ON o.code=m.source
LEFT JOIN fund AS f ON f.code=s.fund
ORDER BY s.proposal -- , s.precenece DESC
ON CONFLICT ("number") DO UPDATE
SET (
  state, "number", project, decision, active, panel_list,
  category, keyword_list, summary, abstract,
  funds_requested, notation, quartile,
  coordinator_id,
  principal_id,
  fund_id,
  source_id,
  year)
= (
  EXCLUDED.state, EXCLUDED."number", EXCLUDED.project, EXCLUDED.decision,
  EXCLUDED.active, EXCLUDED.panel_list,
  EXCLUDED.category, EXCLUDED.keyword_list, EXCLUDED.summary, EXCLUDED.abstract,
  EXCLUDED.funds_requested, EXCLUDED.notation, EXCLUDED.quartile,
  EXCLUDED.coordinator_id,
  EXCLUDED.principal_id,
  EXCLUDED.fund_id,
  EXCLUDED.source_id,
  EXCLUDED.year);
EOF

psql  <<EOF
INSERT INTO proposal_history(
  id, state, "number", project, decision, active, panel_list,
  funds_requested, notation,
  abstract,
  coordinator_id,
  fund_id,
  principal_id,
  year,
  history_type,
  history_date,
  history_change_reason)
SELECT
  id, state, "number", project, decision, active, panel_list,
  funds_requested, notation,
  abstract,
  coordinator_id,
  fund_id,
  principal_id,
  year,
  '+',
  (year||'-01-01')::timestamp,
  'created and submitted'
FROM proposal
WHERE id NOT IN (SELECT id FROM proposal_history)
EOF

# psql  <<EOF
# INSERT INTO proposal(
#   state, "number", project, decision, active, panel_list,
#   funds_requested,
#   abstract, coordinator_id, fund_id, principal_id, year)
# SELECT
#   'accepted', s.proposal, s.project, s.decision, s.active, s.panels,
#   s.fundsrequested,
#   s.abstract,
#   c.id AS coordinator_id,
#   f.id AS fund_id,
#   p.id AS principal_id,
#   m.year
# FROM "${SCHEMA}".ar_proposal_full AS s
# JOIN person AS c ON c.code=s.coordinator
# JOIN person AS p ON p.code=s.principal
# JOIN fund AS f ON f.code=s.fund
# LEFT JOIN "${SCHEMA}".proposal_master AS m on m.proposal=s.proposal
# LEFT JOIN proposal AS d ON d.number=s.proposal
# WHERE d.id IS NULL;
# EOF

# psql  <<EOF
# INSERT INTO proposal_history(
#   id, state, "number", project, decision, active, panel_list,
#   funds_requested, notation,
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
#   id, state, "number", project, decision, active, panel_list,
#   funds_requested, notation,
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

psql  <<EOF
WITH proposals AS (
  SELECT proposal, principal, coordinator, project, decision, active, panels,
    category, keywords,
    NULL AS quartile,
    NULL AS summary,
    COALESCE(fund, $DEFAULT_FUND) AS fund,
    abstract
  FROM "${SCHEMA}".proposal_full
  UNION ALL
  SELECT proposal, principal, coordinator, project, decision, active, panels,
    category, keywords,
    quartile,
    summary, $DEFAULT_FUND AS fund,
    NULL AS abstract
  FROM "${SCHEMA}".proposal_preliminary
)
UPDATE proposal
SET
  state='accepted',
  project=s.project,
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

psql  <<EOF
INSERT INTO proposal_history(
  id, state, "number", project, decision, active, panel_list,
  funds_requested, notation,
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
  id, state, "number", project, decision, active, panel_list,
  funds_requested, notation,
  category, keyword_list, summary,
  abstract,
  coordinator_id,
  fund_id,
  principal_id,
  year,
  '~',
  (year||'-01-30')::timestamp,
  'accepted'
FROM proposal
WHERE id NOT IN (
  SELECT id FROM proposal_history WHERE history_type='~')
EOF

psql  <<EOF
UPDATE proposal SET state='archived'
WHERE state!='archived' AND number IN (
  SELECT proposal FROM "${SCHEMA}".ar_proposal_full
  UNION
  SELECT proposal FROM "${SCHEMA}".ar_proposal_preliminary);
EOF

psql  <<EOF
INSERT INTO proposal_history(
  id, state, "number", project, decision, active, panel_list,
  funds_requested, notation,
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
  id, state, "number", project, decision, active, panel_list,
  funds_requested, notation,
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

psql  <<EOF
WITH pr AS (
  SELECT proposal, rcc  FROM  "${SCHEMA}".ar_rcc_preliminary
  UNION
  SELECT proposal, rcc FROM "${SCHEMA}".ar_rcc_full
  UNION
  SELECT proposal, rcc  FROM  "${SCHEMA}".rcc_preliminary
  UNION
  SELECT proposal, rcc FROM "${SCHEMA}".rcc_full)
INSERT INTO proposal_rcc(proposal_id, rcc_id)
SELECT DISTINCT proposal.id, rcc.id
FROM pr
  JOIN proposal ON proposal.number=pr.proposal
  JOIN rcc ON rcc.rcc=pr.rcc
ON CONFLICT DO NOTHING;
EOF

psql  <<EOF
INSERT INTO proposal_rcc_history(
  id, proposal_id, rcc_id, history_type, history_date, history_change_reason)
SELECT
  pr.id, pr.proposal_id, pr.rcc_id, '+', (p.year||'-01-01')::timestamp, 'submitted'
FROM proposal_rcc AS pr
JOIN proposal AS p ON p.id=pr.proposal_id
LEFT JOIN proposal_rcc_history AS prh ON prh.id=pr.id AND prh.history_type='+'
WHERE prh.id IS NULL;
EOF

psql  <<EOF
WITH pr AS (
  SELECT proposal, rcc  FROM  "${SCHEMA}".ar_rcc_preliminary
  UNION
  SELECT proposal, rcc  FROM  "${SCHEMA}".rcc_preliminary
  EXCEPT
  SELECT proposal, rcc FROM "${SCHEMA}".ar_rcc_full
  EXCEPT
  SELECT proposal, rcc FROM "${SCHEMA}".rcc_full),
  deleted_pr AS (
    SELECT d.*
    FROM pr
      JOIN proposal ON proposal.number=pr.proposal
      JOIN rcc ON rcc.rcc=pr.rcc
      JOIN proposal_rcc AS d ON d.proposal_id=proposal.id AND d.rcc_id=rcc.id)
INSERT INTO proposal_rcc_history(
  id, proposal_id, rcc_id, history_type, history_date, history_change_reason)
SELECT
  deleted_pr.id, deleted_pr.proposal_id, deleted_pr.rcc_id, '-', (p.year||'-02-01')::timestamp, 'accepted'
FROM deleted_pr
JOIN proposal AS p ON p.id=deleted_pr.proposal_id
LEFT JOIN proposal_rcc_history AS prh ON prh.proposal_id=deleted_pr.proposal_id
  AND prh.rcc_id=deleted_pr.rcc_id
  AND prh.history_type='-'
WHERE prh.id IS NULL;
EOF

psql  <<EOF
WITH pr AS (
  SELECT proposal, rcc  FROM  "${SCHEMA}".ar_rcc_preliminary
  UNION
  SELECT proposal, rcc  FROM  "${SCHEMA}".rcc_preliminary
  EXCEPT
  SELECT proposal, rcc FROM "${SCHEMA}".ar_rcc_full
  EXCEPT
  SELECT proposal, rcc FROM "${SCHEMA}".rcc_full),
  deleted_pr AS (
    SELECT d.id
    FROM pr
      JOIN proposal ON proposal.number=pr.proposal
      JOIN rcc ON rcc.rcc=pr.rcc
      JOIN proposal_rcc AS d ON d.proposal_id=proposal.id AND d.rcc_id=rcc.id)
DELETE FROM proposal_rcc AS pr
USING deleted_pr AS d
WHERE pr.id=d.id;
EOF

psql  <<EOF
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

psql <<EOF
CREATE TABLE IF NOT EXISTS proposal_keyword(
  proposal_id bigint,
  name varchar(2000),
  slug varchar(2000));
EOF

psql  <<EOF
WITH r AS (
  SELECT unnest(string_to_array(replace(replace(keyword_list, ';', ','), '\r\n', ','), ',')) AS kw, id
  FROM proposal
  WHERE keyword_list IS NOT NULL AND trim(keyword_list)!=''),
  k AS (SELECt DISTINCT id AS proposal_id, trim(kw) AS kw FROM r EXCEPT SELECT proposal_id, name FROM proposal_keyword),
  ks AS (SELECT proposal_id, kw, replace(kw, ' ', '-') slug FROM k)
INSERT INTO proposal_keyword(proposal_id, name, slug)
SELECT proposal_id, kw, slug FROM ks;
-- WHERE length(kw)>100;
EOF

psql  <<EOF
INSERT INTO keyword(name, slug)
SELECT DISTINCT ON (slug) name, slug FROM proposal_keyword
WHERE length(name) <= 100
EXCEPT SELECT name, slug FROM keyword
ORDER BY name, slug
ON CONFLICT ON CONSTRAINT keyword_slug_key DO NOTHING;
EOF

psql  <<EOF
INSERT INTO keyworded_item(object_id, content_type_id, tag_id)
SELECT pk.proposal_id, (SELECT id FROM  django_content_type WHERE app_label='stage' AND model='proposal' LIMIT 1), k.id
FROM keyword AS k JOIN proposal_keyword AS pk ON pk.name=k.name
EXCEPT SELECT object_id, content_type_id, tag_id FROM keyworded_item;
/*
LEFT JOIN keyworded_item AS ki
  ON ki.object_id=pk.proposal_id
  AND ki.content_type_id=(SELECT id FROM  django_content_type WHERE app_label='stage' AND model='proposal' LIMIT 1)
  AND ki.tag_id=k.id
WHERE ki.is IS NULL
*/
EOF

has_table seo_preliminary && psql <<EOF
WITH s AS (
  SELECT proposal, seo FROM "${SCHEMA}".seo_preliminary
  UNION
  SELECT proposal, seo FROM "${SCHEMA}".seo_full
  UNION
  SELECT proposal, seo FROM "${SCHEMA}".ar_seo_preliminary
  UNION
  SELECT proposal, seo FROM "${SCHEMA}".ar_seo_full
)
INSERT INTO proposal_seo(proposal_id, seo_id)
SELECT p.id, seo.id FROM s
JOIN proposal AS p ON p.number=s.proposal
JOIN socio_economic_objective AS seo ON seo.code=s.seo
ON CONFLICT (proposal_id, seo_id) DO NOTHING;
EOF

has_table ar_additional_app_info_preliminary && psql <<EOF
UPDATE proposal
SET
  pi_title=s.pi_title,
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
