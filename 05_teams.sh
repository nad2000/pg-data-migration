#!/usr/bin/env bash

DBUSER=rfda
if [ ! -S /run/postgresql/.s.PGSQL.5432 ] ; then
  export PGHOST=localhost
fi
export PGDATABASE="${2-rfda}"
export SCHEMA="${1-rfda}"
export PGUSER=$DBUSER

psql  <<EOF
WITH pt0 AS (
  SELECT proposal, code, person, role, postdoc, fte FROM  "${SCHEMA}".ar_proposal_prelim_team
  UNION
  SELECT proposal, code, person, role, postdoc, fte FROM "${SCHEMA}".ar_proposal_full_team),
pt AS (
  SELECT pt0.proposal, pft.period, pt0.code, pt0.person, pt0.role, pt0.postdoc, pt0.fte
  FROM pt0 LEFT JOIN "${SCHEMA}".ar_proposal_full_team AS pft
    ON pft.proposal=pt0.proposal AND pft.person=pt0.person
)
INSERT INTO proposal_team(proposal_id, period, position, person_id, role, has_post_doc, fte)
SELECT proposal.id, pt.period, pt.code, person.id, pt.role, pt.postdoc, pt.fte
FROM pt
  JOIN proposal ON proposal.number=pt.proposal
  JOIN person ON person.person=pt.person
LEFT JOIN proposal_team AS d
  ON d.proposal_id=proposal.id AND d.person_id=person.id
WHERE d.id IS NULL;
EOF

psql  <<EOF
INSERT INTO proposal_team_history(
  id, proposal_id, period, position, person_id, role, has_post_doc, fte,
  history_type, history_date, history_change_reason)
SELECT
  pt.id, pt.proposal_id, pt.period, pt.position, pt.person_id, pt.role, pt.has_post_doc, pt.fte,
  '+', (p.year||'-01-01')::timestamp, 'submitted'
FROM proposal_team AS pt
JOIN proposal AS p ON p.id=pt.proposal_id
LEFT JOIN proposal_team_history AS pth ON pth.id=pt.id AND pth.history_type='+'
WHERE pth.id IS NULL;
EOF

psql  <<EOF
WITH pt AS (
  SELECT proposal, person FROM  "${SCHEMA}".ar_proposal_prelim_team
  EXCEPT
  SELECT proposal, person FROM "${SCHEMA}".ar_proposal_full_team),
  deleted_pt AS (
    SELECT d.* FROM pt
    JOIN proposal ON proposal.number=pt.proposal
    JOIN person ON person.person=pt.person
    JOIN proposal_team AS d ON d.proposal_id=proposal.id AND d.person_id=person.id
  )
INSERT INTO proposal_team_history(
  id, proposal_id, period, position, person_id, role, has_post_doc, fte,
  history_type, history_date, history_change_reason)
SELECT
  deleted_pt.id, deleted_pt.proposal_id, deleted_pt.period, deleted_pt.position,
  deleted_pt.person_id, deleted_pt.role, deleted_pt.has_post_doc, deleted_pt.fte,
  '-', (p.year||'-01-30')::timestamp,
  'accepted'
FROM deleted_pt
JOIN proposal AS p ON p.id=deleted_pt.proposal_id
LEFT JOIN proposal_team_history AS pth
  ON pth.id=deleted_pt.id AND pth.history_type='-'
WHERE pth.id IS NULL;
EOF

psql  <<EOF
WITH pt AS (
  SELECT proposal, person FROM  "${SCHEMA}".ar_proposal_prelim_team
  EXCEPT
  SELECT proposal, person FROM "${SCHEMA}".ar_proposal_full_team),
  deleted_pt AS (
    SELECT d.id FROM pt
    JOIN proposal ON proposal.number=pt.proposal
    JOIN person ON person.person=pt.person
    JOIN proposal_team AS d ON d.proposal_id=proposal.id AND d.person_id=person.id
  )
DELETE FROM proposal_team AS pt
USING deleted_pt
WHERE pt.id=deleted_pt.id;
EOF
