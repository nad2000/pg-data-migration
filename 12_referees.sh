#!/usr/bin/env bash

DBUSER=rfda
if [ ! -S /run/postgresql/.s.PGSQL.5432 ] ; then
  export PGHOST=localhost
fi
export PGDATABASE="${2-rfda}"
export SCHEMA="${1-rfda}"
export PGUSER=$DBUSER
export APP=stage

psql  <<EOF
ALTER TABLE "${SCHEMA}".referees
  ADD COLUMN IF NOT EXISTS acknowledged character varying(1) DEFAULT NULL,
  ADD COLUMN IF NOT EXISTS url character varying(100) DEFAULT NULL;
INSERT INTO referee(
	proposal_number, person_code, document_date,
	code, response, ic, email, due_date, grade_a, grade_b,
	was_email_sent, post, app_response, is_acknowledged, url,
	person_id, proposal_id)
SELECT DISTINCT ON (s.proposal, s.referee)
	s.proposal, s.referee, s.documents,
	s.code, s.response, s.ic, s.email, s.duedate, s.gradea, s.gradeb,
	s.emailsent, s.post, s.appresponse, s.acknowledged, s.url,
	person.id, proposal.id
FROM "${SCHEMA}".referees AS s
LEFT JOIN person ON person.code=s.referee
LEFT JOIN proposal ON proposal."number"=s.proposal
ORDER BY s.proposal, s.referee
ON CONFLICT (proposal_id, person_id) DO UPDATE
SET (
	proposal_number, person_code, document_date,
	code, response, ic, email, due_date, grade_a, grade_b,
	was_email_sent, post, app_response, is_acknowledged, url,
	person_id, proposal_id)
= ROW (
	EXCLUDED.proposal_number, EXCLUDED.person_code, EXCLUDED.document_date,
	EXCLUDED.code, EXCLUDED.response, EXCLUDED.ic, EXCLUDED.email, EXCLUDED.due_date, EXCLUDED.grade_a, EXCLUDED.grade_b,
	EXCLUDED.was_email_sent, EXCLUDED.post, EXCLUDED.app_response, EXCLUDED.is_acknowledged, EXCLUDED.url,
	EXCLUDED.person_id, EXCLUDED.proposal_id);
EOF
