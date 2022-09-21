#!/usr/bin/env bash

source "$( cd -- "$( dirname -- "${BASH_SOURCE[0]}" )" &> /dev/null && pwd )/common.sh"

if has_table ar_proposal_full_team && has_table ar_proposal_prelim_team ; then
psql  <<EOF
SET search_path TO stage,"\$user",public;
WITH pt0 AS (
  SELECT proposal, code, person, role, postdoc, fte FROM  "${SCHEMA}".ar_proposal_prelim_team
  UNION
  SELECT proposal, code, person, role, postdoc, fte FROM "${SCHEMA}".ar_proposal_full_team
  UNION
  SELECT proposal, code, person, role, postdoc, fte FROM  "${SCHEMA}".proposal_prelim_team
  UNION
  SELECT proposal, code, person, role, postdoc, fte FROM "${SCHEMA}".proposal_full_team),
pt AS (
  SELECT pt0.proposal, pft.period, pt0.code, pt0.person, pt0.role, pt0.postdoc, pt0.fte
  FROM pt0 LEFT JOIN
    (
      SELECT proposal, person, period FROM "${SCHEMA}".ar_proposal_full_team
      UNION
      SELECT proposal, person, period FROM "${SCHEMA}".proposal_full_team
    ) AS pft
    ON pft.proposal=pt0.proposal AND pft.person=pt0.person
)
INSERT INTO proposal_team(proposal_id, proposal_number, period, position, person_id, person_code, role, is_postdoc, fte)
SELECT DISTINCT proposal.id, pt.proposal, pt.period, pt.code, person.id, pt.person, pt.role, pt.postdoc, pt.fte
FROM pt
  LEFT JOIN proposal ON proposal.number=pt.proposal
  LEFT JOIN person ON person.code=pt.person
ON CONFLICT (proposal_id, person_id, "role") DO NOTHING;
/*LEFT JOIN proposal_team AS d
  ON d.proposal_id=proposal.id AND d.person_id=person.id
WHERE d.id IS NULL;*/
EOF

psql  <<EOF
SET search_path TO stage,"\$user",public;
INSERT INTO proposal_team_history(
  id, proposal_id, period, position, person_id, role, is_postdoc, fte,
  history_type, history_date, history_change_reason)
SELECT
  pt.id, pt.proposal_id, pt.period, pt.position, pt.person_id, pt.role, pt.is_postdoc, pt.fte,
  '+', (p.year||'-01-01')::timestamp, 'submitted'
FROM proposal_team AS pt
JOIN proposal AS p ON p.id=pt.proposal_id
LEFT JOIN proposal_team_history AS pth ON pth.id=pt.id AND pth.history_type='+'
WHERE pth.id IS NULL;
EOF

psql  <<EOF
SET search_path TO stage,"\$user",public;
WITH pt AS (
  SELECT proposal, person FROM  "${SCHEMA}".ar_proposal_prelim_team
  UNION
  SELECT proposal, person FROM  "${SCHEMA}".proposal_prelim_team
  EXCEPT
  SELECT proposal, person FROM "${SCHEMA}".ar_proposal_full_team
  EXCEPT
  SELECT proposal, person FROM "${SCHEMA}".proposal_full_team),
deleted_pt AS (
  SELECT d.* FROM pt
  JOIN proposal ON proposal.number=pt.proposal
  JOIN person ON person.code=pt.person
  JOIN proposal_team AS d ON d.proposal_id=proposal.id AND d.person_id=person.id
)
INSERT INTO proposal_team_history(
  id, proposal_id, period, position, person_id, role, is_postdoc, fte,
  history_type, history_date, history_change_reason)
SELECT
  deleted_pt.id, deleted_pt.proposal_id, deleted_pt.period, deleted_pt.position,
  deleted_pt.person_id, deleted_pt.role, deleted_pt.is_postdoc, deleted_pt.fte,
  '-', (p.year||'-01-30')::timestamp,
  'accepted'
FROM deleted_pt
JOIN proposal AS p ON p.id=deleted_pt.proposal_id
LEFT JOIN proposal_team_history AS pth
  ON pth.id=deleted_pt.id AND pth.history_type='-'
WHERE pth.id IS NULL;
EOF

psql  <<EOF
SET search_path TO stage,"\$user",public;
WITH pt AS (
  SELECT proposal, person FROM  "${SCHEMA}".ar_proposal_prelim_team
  UNION
  SELECT proposal, person FROM  "${SCHEMA}".proposal_prelim_team
  EXCEPT
  SELECT proposal, person FROM "${SCHEMA}".ar_proposal_full_team
  EXCEPT
  SELECT proposal, person FROM "${SCHEMA}".proposal_full_team),
deleted_pt AS (
  SELECT d.id FROM pt
  JOIN proposal ON proposal.number=pt.proposal
  JOIN person ON person.code=pt.person
  JOIN proposal_team AS d ON d.proposal_id=proposal.id AND d.person_id=person.id
)
DELETE FROM proposal_team AS pt
USING deleted_pt
WHERE pt.id=deleted_pt.id;
EOF
fi

has_table ar_persons &&  psql <<EOF
SET search_path TO stage,"\$user",public;
INSERT INTO proposal_team(
  proposal_id,
  proposal_number,
  person_id,
  person_code)
SELECT DISTINCT pp.id, s.proposal, p.id, s.person_id
FROM "${SCHEMA}".ar_persons AS s
  LEFT JOIN person AS p ON p.code=s.person_id
  LEFT JOIN proposal AS pp ON pp."number"=s.proposal
WHERE s.role_code=0
ON CONFLICT(proposal_id, person_id, "role") DO NOTHING;

INSERT INTO referee(
  proposal_id,
  proposal_number,
  person_id,
  person_code)
SELECT DISTINCT pp.id, s.proposal, p.id, s.person_id
FROM "${SCHEMA}".ar_persons AS s
  LEFT JOIN person AS p ON p.code=s.person_id
  LEFT JOIN proposal AS pp ON pp."number"=s.proposal
WHERE s.role_code=10
ON CONFLICT(proposal_id, person_id) DO NOTHING;
EOF
