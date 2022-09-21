#!/usr/bin/env bash

source "$( cd -- "$( dirname -- "${BASH_SOURCE[0]}" )" &> /dev/null && pwd )/common.sh"

has_table seo_preliminary && psql  <<EOF
ALTER TABLE "${SCHEMA}".seo_preliminary ADD COLUMN IF NOT EXISTS seo_share varchar(255) default null;
EOF

has_table ar_seo_preliminary && psql  <<EOF
ALTER TABLE "${SCHEMA}".ar_seo_preliminary ADD COLUMN IF NOT EXISTS seo_share varchar(255) default null;
EOF

has_table seo_full && psql  <<EOF
ALTER TABLE "${SCHEMA}".seo_full ADD COLUMN IF NOT EXISTS seo_share varchar(255) default null;
EOF

has_table ar_seo_full && psql  <<EOF
ALTER TABLE "${SCHEMA}".ar_seo_full ADD COLUMN IF NOT EXISTS seo_share varchar(255) default null;
EOF

has_table ar_seo_preliminary && psql <<EOF
SET search_path TO stage,"\$user",public;
WITH s AS (
  SELECT proposal, seo, seo_share FROM "${SCHEMA}".ar_seo_preliminary
)
INSERT INTO proposal_seo(proposal_id, seo_id, share)
SELECT DISTINCT ON (p.id, seo.id) p.id, seo.id, seo_share::integer FROM s
JOIN proposal AS p ON p.number=s.proposal
JOIN socio_economic_objective AS seo ON seo.code=s.seo
ORDER BY p.id, seo.id, seo_share::integer DESC
ON CONFLICT (proposal_id, seo_id) DO UPDATE SET share=EXCLUDED.share;
EOF

has_table ar_seo_full && psql <<EOF
SET search_path TO stage,"\$user",public;
WITH s AS (
  SELECT proposal, seo, seo_share FROM "${SCHEMA}".ar_seo_full
)
INSERT INTO proposal_seo(proposal_id, seo_id, share)
SELECT DISTINCT ON (p.id, seo.id) p.id, seo.id, seo_share::integer FROM s
JOIN proposal AS p ON p.number=s.proposal
JOIN socio_economic_objective AS seo ON seo.code=s.seo
ORDER BY p.id, seo.id, seo_share::integer DESC
ON CONFLICT (proposal_id, seo_id) DO UPDATE SET share=EXCLUDED.share;
EOF

has_table seo_preliminary && psql <<EOF
SET search_path TO stage,"\$user",public;
WITH s AS (
  SELECT proposal, seo, seo_share FROM "${SCHEMA}".seo_preliminary
)
INSERT INTO proposal_seo(proposal_id, seo_id, share)
SELECT DISTINCT ON (p.id, seo.id) p.id, seo.id, seo_share::integer FROM s
JOIN proposal AS p ON p.number=s.proposal
JOIN socio_economic_objective AS seo ON seo.code=s.seo
ORDER BY p.id, seo.id, seo_share::integer DESC
ON CONFLICT (proposal_id, seo_id) DO UPDATE SET share=EXCLUDED.share;
EOF

has_table seo_full && psql <<EOF
SET search_path TO stage,"\$user",public;
WITH s AS (
  SELECT proposal, seo, seo_share FROM "${SCHEMA}".seo_full
)
INSERT INTO proposal_seo(proposal_id, seo_id, share)
SELECT DISTINCT ON (p.id, seo.id) p.id, seo.id, seo_share::integer FROM s
JOIN proposal AS p ON p.number=s.proposal
JOIN socio_economic_objective AS seo ON seo.code=s.seo
ORDER BY p.id, seo.id, seo_share::integer DESC
ON CONFLICT (proposal_id, seo_id) DO UPDATE SET share=EXCLUDED.share;
EOF

has_table ar_seo && psql <<EOF
SET search_path TO stage,"\$user",public;
WITH s AS (
  SELECT proposal, seo_code, seo_share FROM "${SCHEMA}".ar_seo
)
INSERT INTO proposal_seo(proposal_id, seo_id, share)
SELECT DISTINCT ON (p.id, seo.id) p.id, seo.id, seo_share::integer FROM s
JOIN proposal AS p ON p.number=s.proposal
JOIN socio_economic_objective AS seo ON seo.code=s.seo_code
ORDER BY p.id, seo.id, s.seo_share DESC
ON CONFLICT (proposal_id, seo_id) DO NOTHING;
EOF

has_table ar_seo_proposal_tabular && psql <<EOF
SET search_path TO stage,"\$user",public;
WITH s AS (
  SELECT proposal, seo, seo_share FROM "${SCHEMA}".ar_seo_proposal_tabular
)
INSERT INTO proposal_seo(proposal_id, seo_id, share)
SELECT DISTINCT ON (p.id, seo.id) p.id, seo.id, seo_share::integer FROM s
JOIN proposal AS p ON p.number=s.proposal
LEFT JOIN socio_economic_objective AS seo ON seo.code=s.seo
ORDER BY p.id, seo.id, seo_share::integer DESC
ON CONFLICT (proposal_id, seo_id) DO UPDATE SET share=EXCLUDED.share
WHERE EXCLUDED.share IS NULL;
EOF
