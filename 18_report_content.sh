#!/usr/bin/env bash

source "$( cd -- "$( dirname -- "${BASH_SOURCE[0]}" )" &> /dev/null && pwd )/common.sh"

if has_table report_content ; then

    psql <<EOF
ALTER TABLE "${SCHEMA}".report_content ADD COLUMN IF NOT EXISTS "outreach_notes" text NULL;
ALTER TABLE "${SCHEMA}".report_content ADD COLUMN IF NOT EXISTS "media_work_notes" text NULL;
ALTER TABLE "${SCHEMA}".report_content ADD COLUMN IF NOT EXISTS "impact" text NULL;
ALTER TABLE "${SCHEMA}".report_content ADD COLUMN IF NOT EXISTS "awards" int NULL;
EOF

if [ -n "$(psql -t -n -U rfda  rfda -c "SELECT 'yes' FROM information_schema.columns WHERE table_name='report_content' AND table_schema='${SCHEMA}' AND column_name='outreach' AND data_type ~ 'character'")" ]
then
    psql <<EOF
UPDATE "${SCHEMA}".report_content SET outreach_notes = outreach WHERE NOT outreach ~ '^[0-9]*$' AND outreach IS NOT NULL;
UPDATE "${SCHEMA}".report_content SET outreach=regexp_replace(outreach, '^([0-9]+)[^0-9]*', '\1') WHERE outreach ~ '^[0-9]';
UPDATE "${SCHEMA}".report_content SET outreach=NULL WHERE NOT outreach ~ '^[0-9]';
EOF
fi

if [ -n "$(psql -t -n -U rfda  rfda -c "SELECT 'yes' FROM information_schema.columns WHERE table_name='report_content' AND table_schema='${SCHEMA}' AND column_name='media_work' AND data_type ~ 'character'")" ]
then
    psql <<EOF
UPDATE "${SCHEMA}".report_content SET media_work_notes = media_work WHERE NOT media_work ~ '^[0-9]*$' AND media_work IS NOT NULL;
UPDATE "${SCHEMA}".report_content SET media_work=regexp_replace(media_work, '^([0-9]+)[^0-9]*', '\1') WHERE media_work ~ '^[0-9]';
UPDATE "${SCHEMA}".report_content SET media_work=NULL WHERE NOT media_work ~ '^[0-9]';
EOF
fi


   has_column report_content "media work" && psql <<EOF
ALTER TABLE "${SCHEMA}".report_content RENAME COLUMN "media work" TO "media_work";
EOF
   has_column report_content "notes on awards/grants" && psql <<EOF
ALTER TABLE "${SCHEMA}".report_content RENAME COLUMN "notes on awards/grants" TO "award_notes";
EOF
   has_column report_content "awards/grants" && psql <<EOF
ALTER TABLE "${SCHEMA}".report_content RENAME COLUMN "awards/grants" TO "awards";
EOF
   has_column report_content "achievementenabledbyfellowship" && psql <<EOF
ALTER TABLE "${SCHEMA}".report_content RENAME COLUMN "achievementenabledbyfellowship" TO "achievement_enabled_by_fellowship";
EOF
   has_column report_content "natinal conference presenations" && psql <<EOF
ALTER TABLE "${SCHEMA}".report_content RENAME COLUMN "natinal conference presenations" TO "national_conference_presentations";
EOF
   has_column report_content "national conference presenations" && psql <<EOF
ALTER TABLE "${SCHEMA}".report_content RENAME COLUMN "national conference presenations" TO "national_conference_presentations";
EOF
   has_column report_content "national conference presentations" && psql <<EOF
ALTER TABLE "${SCHEMA}".report_content RENAME COLUMN "national conference presentations" TO "national_conference_presentations";
EOF
   has_column report_content "international conference presentations" && psql <<EOF
ALTER TABLE "${SCHEMA}".report_content RENAME COLUMN "international conference presentations" TO "international_conference_presentations";
EOF
   has_column report_content "progress comment" && psql <<EOF
ALTER TABLE "${SCHEMA}".report_content RENAME COLUMN "progress comment" TO "progress_comment";
EOF

    psql <<EOF
SET search_path TO stage,"\$user",public;
ALTER TABLE "${SCHEMA}".report_content ADD COLUMN IF NOT EXISTS "progress_comment" text NULL;
ALTER TABLE "${SCHEMA}".report_content ADD COLUMN IF NOT EXISTS "achievement_enabled_by_fellowship" text NULL;
ALTER TABLE "${SCHEMA}".report_content ADD COLUMN IF NOT EXISTS "award_notes" text NULL;
ALTER TABLE "${SCHEMA}".report_content ADD COLUMN IF NOT EXISTS "principal" varchar(255) NULL;
ALTER TABLE "${SCHEMA}".report_content ADD COLUMN IF NOT EXISTS "vm" text NULL;
ALTER TABLE "${SCHEMA}".report_content ADD COLUMN IF NOT EXISTS "data repositories" text NULL;
ALTER TABLE "${SCHEMA}".report_content ADD COLUMN IF NOT EXISTS "awards-national" smallint DEFAULT 0;
ALTER TABLE "${SCHEMA}".report_content ADD COLUMN IF NOT EXISTS "awards-international" smallint DEFAULT 0;
ALTER TABLE "${SCHEMA}".report_content ADD COLUMN IF NOT EXISTS "awards (all pre-31/12/2022)" smallint DEFAULT 0;
ALTER TABLE "${SCHEMA}".report_content ADD COLUMN IF NOT EXISTS "national_conference_presentations" smallint DEFAULT 0;
ALTER TABLE "${SCHEMA}".report_content ADD COLUMN IF NOT EXISTS "international_conference_presentations" smallint DEFAULT 0;
EOF

#   has_column report_content reportid && psql <<EOF
# INSERT INTO report_content(
#   report_id, ja, cp, bk, bc, international_collaborations, awards,
#   international_exchanges, national_conference_presentations,
#   international_conference_presentations, other, outreach, media_work,
#   employment_post_award)
# SELECT
#   report_id, ja, cp, bk, bc, "international collaborations", awards,
#   "international exchanges", "national conference presentations",
#   "international conference presentations", other, outreach, "media work",
#   "employment post award"
# FROM "${SCHEMA}".report_content
# ON CONFLICT (report_id) DO UPDATE
# SET (ja, cp, bk, bc, international_collaborations, awards,
#   international_exchanges, national_conference_presentations,
#   international_conference_presentations, other, outreach, media_work,
#   employment_post_award)
# = ROW (EXCLUDED.ja, EXCLUDED.cp, EXCLUDED.bk, EXCLUDED.bc, EXCLUDED.international_collaborations, EXCLUDED.awards,
#   EXCLUDED.international_exchanges, EXCLUDED.national_conference_presentations,
#   EXCLUDED.international_conference_presentations, EXCLUDED.other, EXCLUDED.outreach, EXCLUDED.media_work,
#   EXCLUDED.employment_post_award);
# EOF

  has_column report_content report_id && psql <<EOF
SET search_path TO stage,"\$user",public;
INSERT INTO report_content(
  report_id,
  ja,
  cp,
  bk,
  bc,
  international_collaborations,
  awards,
  international_exchanges,
  national_conference_presentations,
  international_conference_presentations,
  other,
  outreach,
  media_work,
  employment_post_award,
  -----
  "progress_comment",
  "achievement_enabled_by_fellowship",
  "award_notes",
  "principal",
  "vm",
  "data_repositories",
  "awards_national",
  "awards_international",
  impact
  -----
)
SELECT
  report_id,
  ja,
  cp,
  bk,
  bc,
  "international collaborations",
  COALESCE(awards::int, 0) + COALESCE("awards (all pre-31/12/2022)"::int, 0) AS awards,
  "international exchanges", "national_conference_presentations",
  "international_conference_presentations", other, outreach::int, "media_work"::int,
  "employment post award",
  ----------
  "progress_comment",
  "achievement_enabled_by_fellowship",
  "award_notes",
  "principal",
  "vm",
  "data repositories",
  "awards-national",
  "awards-international",
  impact
  ----------
FROM "${SCHEMA}".report_content
ON CONFLICT (report_id) DO UPDATE
SET (ja, cp, bk, bc,
  international_collaborations,
  awards,
  international_exchanges,
  national_conference_presentations,
  international_conference_presentations,
  other,
  outreach,
  media_work,
  employment_post_award,
  -----
  "progress_comment",
  "achievement_enabled_by_fellowship",
  "award_notes",
  "principal",
  "vm",
  "data_repositories",
  "awards_national",
  "awards_international",
  impact
  -----
)
= ROW (
  COALESCE(report_content.ja, EXCLUDED.ja),
  COALESCE(report_content.cp, EXCLUDED.cp),
  COALESCE(report_content.bk, EXCLUDED.bk),
  COALESCE(report_content.bc, EXCLUDED.bc),
  COALESCE(report_content.international_collaborations, EXCLUDED.international_collaborations),
  COALESCE(report_content.awards, EXCLUDED.awards),
  COALESCE(report_content.international_exchanges, EXCLUDED.international_exchanges),
  COALESCE(report_content.national_conference_presentations, EXCLUDED.national_conference_presentations),
  COALESCE(report_content.international_conference_presentations, EXCLUDED.international_conference_presentations),
  COALESCE(report_content.other, EXCLUDED.other),
  COALESCE(report_content.outreach::int, EXCLUDED.outreach::int),
  COALESCE(report_content.media_work::int, EXCLUDED.media_work::int),
  COALESCE(report_content.employment_post_award, EXCLUDED.employment_post_award),
  -----
  COALESCE(report_content."progress_comment", EXCLUDED."progress_comment"),
  COALESCE(report_content."achievement_enabled_by_fellowship", EXCLUDED."achievement_enabled_by_fellowship"),
  COALESCE(report_content."award_notes", EXCLUDED."award_notes"),
  COALESCE(report_content."principal", EXCLUDED."principal"),
  COALESCE(report_content."vm", EXCLUDED."vm"),
  COALESCE(report_content."data_repositories", EXCLUDED."data_repositories"),
  COALESCE(report_content."awards_national", EXCLUDED."awards_national"),
  COALESCE(report_content."awards_international", EXCLUDED."awards_international"),
  COALESCE(report_content.impact, EXCLUDED.impact)
  -----
);
EOF

fi
