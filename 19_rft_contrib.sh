#!/usr/bin/env bash

source "$( cd -- "$( dirname -- "${BASH_SOURCE[0]}" )" &> /dev/null && pwd )/common.sh"

has_table rft_contrib && psql  <<EOF
SET search_path TO stage,"\$user",public;
INSERT INTO rft_contrib(
	category, duration, rft_contribution, fund_activity)
SELECT category, duration, rftcontribution, fund_activity
	FROM "${SCHEMA}".rft_contrib
ON CONFLICT (category) DO UPDATE
SET (duration, rft_contribution, fund_activity)
= ROW (EXCLUDED.duration, EXCLUDED.rft_contribution, EXCLUDED.fund_activity);
EOF
