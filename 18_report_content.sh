#!/usr/bin/env bash

source "$( cd -- "$( dirname -- "${BASH_SOURCE[0]}" )" &> /dev/null && pwd )/common.sh"

if has_table report_content ; then

#   has_column report_content reportid && psql <<EOF
# INSERT INTO report_content(
#   report_id, ja, cp, bk, bc, international_collaborations, awards,
#   international_exchanges, natinal_conference_presenations,
#   international_conference_presentations, other, outreach, media_work,
#   employment_post_award)
# SELECT
#   report_id, ja, cp, bk, bc, "international collaborations", awards,
#   "international exchanges", "natinal conference presenations",
#   "international conference presentations", other, outreach, "media work",
#   "employment post award"
# FROM "${SCHEMA}".report_content
# ON CONFLICT (report_id) DO UPDATE
# SET (ja, cp, bk, bc, international_collaborations, awards,
#   international_exchanges, natinal_conference_presenations,
#   international_conference_presentations, other, outreach, media_work,
#   employment_post_award)
# = ROW (EXCLUDED.ja, EXCLUDED.cp, EXCLUDED.bk, EXCLUDED.bc, EXCLUDED.international_collaborations, EXCLUDED.awards,
#   EXCLUDED.international_exchanges, EXCLUDED.natinal_conference_presenations,
#   EXCLUDED.international_conference_presentations, EXCLUDED.other, EXCLUDED.outreach, EXCLUDED.media_work,
#   EXCLUDED.employment_post_award);
# EOF

  has_column report_content report_id && psql <<EOF
SET search_path TO stage,"\$user",public;
INSERT INTO report_content(
  report_id, ja, cp, bk, bc, international_collaborations, awards,
  international_exchanges, natinal_conference_presenations,
  international_conference_presentations, other, outreach, media_work,
  employment_post_award)
SELECT report_id, ja, cp, bk, bc, "international collaborations", awards,
  "international exchanges", "natinal conference presenations",
  "international conference presentations", other, outreach, "media work",
  "employment post award"
FROM "${SCHEMA}".report_content
ON CONFLICT (report_id) DO UPDATE
SET (ja, cp, bk, bc, international_collaborations, awards,
  international_exchanges, natinal_conference_presenations,
  international_conference_presentations, other, outreach, media_work,
  employment_post_award)
= ROW (EXCLUDED.ja, EXCLUDED.cp, EXCLUDED.bk, EXCLUDED.bc, EXCLUDED.international_collaborations, EXCLUDED.awards,
  EXCLUDED.international_exchanges, EXCLUDED.natinal_conference_presenations,
  EXCLUDED.international_conference_presentations, EXCLUDED.other, EXCLUDED.outreach, EXCLUDED.media_work,
  EXCLUDED.employment_post_award);
EOF

fi
