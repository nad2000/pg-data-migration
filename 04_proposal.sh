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
  'archived', s.proposal, s.project, s.decision, s.active, s.panels,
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
INSERT INTO proposal(
  state, "number", project, decision, active, panel_list,
  funds_requested,
  notation, rcc, category, keyword_list,
  -- summary,
  abstract, coordinator_id, fund_id, principal_id, year)
SELECT
  'archived', s.proposal, s.project, s.decision, s.active, s.panels,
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
  -- funds_requested, notation,
  rcc, category, keyword_list, summary,
  -- abstract,
  coordinator_id,
  -- fund_id,
  principal_id,
  year,
  history_type,
  history_date)
SELECT
  id, state, "number", project, decision, active, panel_list,
  -- funds_requested, notation,
  rcc, category, keyword_list, summary,
  -- abstract,
  coordinator_id,
  -- fund_id,
  principal_id,
  year,
  '+',
  (year||'-01-01')::timestamp
FROM proposal
WHERE id NOT IN (SELECT id FROM proposal_history)
EOF

# psql  <<EOF
# UPDATE proposal
# SET state='archived',
#         project=s.project,
#         decision=s.decision,
#         active=s.active,
#         panel_list=s.panelists,
# 	funds_requested,
# 	notation,
#         rcc,
#         category,
#         keyword_list,
# 	-- summary,
# 	abstract,
#         coordinator_id,
#         fund_id,
#         principal_id

# 	'archived',
#         s.proposal, s.project, s.decision, s.active, s.panels,
# 	s.fundsrequested,
# 	s.notation, s.rcc, s.category, s.keywords,
# 	-- s.summary,
# 	s.abstract,
# 	c.id AS coordinator_id,
# 	f.id AS fund_id,
# 	p.id AS principal_id
# FROM "${SCHEMA}".ar_proposal_full AS s
# JOIN person AS c ON c.person=s.coordinator
# JOIN person AS p ON p.person=s.principal
# JOIN fund AS f ON f.code=s.fund
# WHERE proposal.number=s.proposal;
# EOF
