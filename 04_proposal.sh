#!/usr/bin/env bash

DBUSER=rfda
if [ ! -S /run/postgresql/.s.PGSQL.5432 ] ; then
  export PGHOST=localhost
fi
export PGDATABASE="${2-rfda}"
export SCHEMA="${1-rfda}"
export PGUSER=$DBUSER

psql  <<EOF
INSERT INTO proposal(
  state, "number", project, decision, active, panel_list,
  -- funds_requested, notation,
  rcc, category, keyword_list, summary,
  -- abstract,
  coordinator_id,
  -- fund_id,
  principal_id,
  year)
SELECT
  'submitted', s.proposal, s.project, s.decision, s.active, s.panels,
  -- s.fundsrequested, s.notation,
  s.rcc, s.category, s.keywords, s.summary,
  -- s.abstract,
  c.id AS coordinator_id,
  -- f.id AS fund_id,
  p.id AS principal_id,
  m.year
FROM "${SCHEMA}".ar_proposal_preliminary AS s
JOIN person AS c ON c.person=s.coordinator
JOIN person AS p ON p.person=s.principal
LEFT JOIN "${SCHEMA}".proposal_master AS m on m.proposal=s.proposal
-- JOIN fund AS f ON f.code=s.fund
LEFT JOIN proposal AS d ON d.number=s.proposal
WHERE d.id IS NULL;
EOF

psql  <<EOF
INSERT INTO proposal_history(
  id, state, "number", project, decision, active, panel_list,
  funds_requested, notation,
  rcc, category, keyword_list, summary,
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
  rcc, category, keyword_list, summary,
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

psql  <<EOF
INSERT INTO proposal(
  state, "number", project, decision, active, panel_list,
  funds_requested,
  notation, rcc, category, keyword_list,
  -- summary,
  abstract, coordinator_id, fund_id, principal_id, year)
SELECT
  'accepted', s.proposal, s.project, s.decision, s.active, s.panels,
  s.fundsrequested,
  s.notation, s.rcc, s.category, s.keywords,
  -- s.summary,
  s.abstract,
  c.id AS coordinator_id,
  f.id AS fund_id,
  p.id AS principal_id,
  m.year
FROM "${SCHEMA}".ar_proposal_full AS s
JOIN person AS c ON c.person=s.coordinator
JOIN person AS p ON p.person=s.principal
JOIN fund AS f ON f.code=s.fund
LEFT JOIN "${SCHEMA}".proposal_master AS m on m.proposal=s.proposal
LEFT JOIN proposal AS d ON d.number=s.proposal
WHERE d.id IS NULL;
EOF

psql  <<EOF
INSERT INTO proposal_history(
  id, state, "number", project, decision, active, panel_list,
  funds_requested, notation,
  rcc, category, keyword_list, summary,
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
  rcc, category, keyword_list, summary,
  abstract,
  coordinator_id,
  fund_id,
  principal_id,
  year,
  '+',
  (year||'-01-01')::timestamp,
  'created and submitted and accepted'
FROM proposal
WHERE id NOT IN (SELECT id FROM proposal_history)
EOF

psql  <<EOF
UPDATE proposal
SET
  state='accepted',
  project=s.project,
  decision=s.decision,
  active=s.active,
  panel_list=s.panels,
  funds_requested=s.fundsrequested,
  notation=s.notation,
  rcc=s.rcc,
  category=s.category,
  keyword_list=s.keywords,
  -- summary=s.summary,
  abstract=s.abstract,
  coordinator_id=c.id,
  fund_id=f.id,
  principal_id=p.id
FROM "${SCHEMA}".ar_proposal_full AS s
JOIN person AS c ON c.person=s.coordinator
JOIN person AS p ON p.person=s.principal
JOIN fund AS f ON f.code=s.fund
WHERE proposal.number=s.proposal AND proposal.state NOT IN ('accepted', 'archived');
EOF

psql  <<EOF
INSERT INTO proposal_history(
  id, state, "number", project, decision, active, panel_list,
  funds_requested, notation,
  rcc, category, keyword_list, summary,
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
  rcc, category, keyword_list, summary,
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
  rcc, category, keyword_list, summary,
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
  rcc, category, keyword_list, summary,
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
  SELECT proposal, rcc FROM "${SCHEMA}".ar_rcc_full)
INSERT INTO proposal_rcc(proposal_id, rcc_id)
SELECT proposal.id, rcc.id
FROM pr
  JOIN proposal ON proposal.number=pr.proposal
  JOIN rcc ON rcc.rcc=pr.rcc
-- LEFT JOIN proposal_rcc AS d
--   ON d.proposal_id=proposal.id AND d.rcc_id=rcc.id
LEFT JOIN proposal_rcc_history AS prh ON prh.proposal_id=proposal.id AND prh.rcc_id=rcc.id
-- WHERE d.id IS NULL;
WHERE prh.id IS NULL;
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
  EXCEPT
  SELECT proposal, rcc FROM "${SCHEMA}".ar_rcc_full),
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
  EXCEPT
  SELECT proposal, rcc FROM "${SCHEMA}".ar_rcc_full),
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
