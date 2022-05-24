#!/usr/bin/env bash

DBUSER=rfda
if [ ! -S /run/postgresql/.s.PGSQL.5432 ] ; then
  export PGHOST=localhost
fi
export PGDATABASE="${2-rfda}"
export SCHEMA="${1-rfda}"
export PGUSER=$DBUSER
export APP=stage
export PROPOSAL_MASTER=fm.proposal_master

function has_table() {
  psql -XSn10ztq -c "SELECT 1 FROM \"${SCHEMA}\".\"$1\" LIMIT 0" >&/dev/null; return $?;
}

function has_column() {
  psql -XSn10ztq -c "SELECT \"$2\" FROM \"${SCHEMA}\".\"$1\" LIMIT 0" >&/dev/null; return $?;
}

case $SCHEMA in
  'fm')
    DEFAULT_FUND="'MF'"
    ;;
  'rdf')
    DEFAULT_FUND="'RD'"
    ;;
  'rf')
    DEFAULT_FUND="'RF'"
    ;;
  'mdf')
    DEFAULT_FUND="'FW'"
    ;;
  'jcf')
    DEFAULT_FUND="'JC'"
    ;;
  *)
    DEFAULT_FUND=NULL
    ;;
esac
