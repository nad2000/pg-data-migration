#!/usr/bin/env bash

# install mdbtools first!
# mdbtools: https://github.com/brianb/mdbtools
# ref: https://wiki.postgresql.org/wiki/Converting_from_other_Databases_to_PostgreSQL

DBMS=postgres
DBUSER=rfda
# export PGHOST=localhost


MDB="${1:-TEST.mdb}"
EXT="${MDB##*.}"

# extract the mdb file basename, and substitute upcase letters to lowercase
MdbBASE=`basename "${MDB}" ".${EXT}"`
lMdbBASE=`basename "${MDB}" ".${EXT}" | tr 'A-Z' 'a-z'`

echo "... Processing ${MdbBASE}"
# create mdb file basename and create directory for output
if [ ! -d ${lMdbBASE} ]; then
    mkdir -p ${lMdbBASE}
fi

# check if the target database exists or not
# if the database exists, back it up first
checkdb=`psql -U postgres -qA -t postgres -c "SELECT datname FROM pg_database where datname='${lMdbBASE}'"`
if [[ ${checkdb} == ${lMdbBASE} ]]; then
    # backup existed database first
    pg_dump -U postgres ${lMdbBASE} | gzip > ${lMdbBASE}.sql.gz
    dropdb -U postgres ${lMdbBASE}
fi

# create database and import table schema
createdb -U postgres -O $DBUSER ${lMdbBASE}
# mdb-schema "${MDB}" ${DBMS} | tr 'A-Z' 'a-z' | psql -U $DBUSER -d ${lMdbBASE}
psql -U $DBUSER -d "${lMdbBASE}" -c "CREATE SCHEMA IF NOT EXISTS \"${lMdbBASE}\";"
mdb-schema "${MDB}" ${DBMS} > "${lMdbBASE}/db-schema.sql"
sed -i "/SET / a SET search_path=\"${lMdbBASE}\",public;" "${lMdbBASE}/db-schema.sql"
sed -i "s/CREATE TABLE IF NOT EXISTS /\0 \"${lMdbBASE}\"./" "${lMdbBASE}/db-schema.sql"
psql -U $DBUSER -d ${lMdbBASE} -f "${lMdbBASE}/db-schema.sql"
psql -U postgres -d ${lMdbBASE} <<END
UPDATE pg_cast SET castcontext = 'a' WHERE oid IN (
  SELECT c.oid
  FROM pg_cast c
  inner join pg_type src ON src.oid = c.castsource
  inner join pg_type tgt ON tgt.oid = c.casttarget
  WHERE (src.typname ILIKE '%int%' AND tgt.typname ILIKE 'bool%')
);
END


# import data
mdb-tables -1 "${MDB}" | while read T ; do
  echo "*** ${T}"
  mdb-export "${MDB}" "${T}" > "${lMdbBASE}/${T}.csv"
  mdb-export -q "'" -I ${DBMS} "${MDB}" "${T}" | sed "s/'1900-01-00 00:00:00'/NULL/g" > "${lMdbBASE}/${T}.data.sql"
  sed -i "1 i SET search_path=\"${lMdbBASE}\",public;" "${lMdbBASE}/${T}.data.sql"
  # mdb-export -q "'" -I ${DBMS} "${MDB}" ${T} | tr 'A-Z' 'a-z' | psql -U $DBUSER -d ${lMdbBASE}
  # mdb-export -q "'" -I ${DBMS} "${MDB}" "${T}" | sed "s/'1900-01-00 00:00:00'/NULL/g" | psql -U $DBUSER -d ${lMdbBASE}
  psql -U $DBUSER -d "${lMdbBASE}" -f "${lMdbBASE}/${T}.data.sql"
done
