package main

import (
	"fmt"
	"log"

	"github.com/gosidekick/goconfig"
	"github.com/jmoiron/sqlx"
	_ "github.com/lib/pq"
)

type config struct {
	DatabaseURL string `cfg:"database_url" cfgRequired:"true" cfgHelper:"DB connetion string, e.g., postgresql://postgres@/rfda?host=$HOME/rfda/pgdata"`
	Page        int    `cfg:"page" cfgRequired:"false" cfgDefault:"10" cfgHelper:"The nubmer of the page"`
	Source      string `cfg:"source" cfgRequired:"false" cfgHelper:"The source schema name"`
	Limit       int    `cfg:"limit" cfgRequired:"false" cfgDefault:"10" cfgHelper:"Number of records on the page"`
}

var (
	db  *sqlx.DB
	cfg config
)

func listRecords(page int) {

	offset := cfg.Limit * (page - 1)

	// SQL := `SELECT "id","number" FROM $1."proposal" ORDER BY "id" LIMIT $3 OFFSET $2`
	// SQL := `SELECT "id","number" FROM stage."proposal" ORDER BY "id" LIMIT $2 OFFSET $1`
	SQL := `SELECT "id","number" FROM "proposal" ORDER BY "id" LIMIT $2 OFFSET $1`

	// rows, err := db.Queryx(SQL, "stage", offset, limit)
	rows, err := db.Queryx(SQL, offset, cfg.Limit)
	if err != nil {
		log.Println(err)
		return
	}
	for rows.Next() {
		p := struct {
			ID     int    `db:"id"`
			Number string `db:"number"`
		}{}
		err = rows.StructScan(&p)
		if err != nil {
			log.Println(err)
			return
		}
		fmt.Printf("ID: %v\tNumber: %v\n", p.ID, p.Number)
	}
}

func listTables() {

	// SQL := `SELECT "id","number" FROM $1."proposal" ORDER BY "id" LIMIT $3 OFFSET $2`
	// SQL := `SELECT "id","number" FROM stage."proposal" ORDER BY "id" LIMIT $2 OFFSET $1`
	SQL := `
SELECT
	table_schema,
	table_name
FROM information_schema.tables
WHERE table_schema NOT IN ('information_schema', 'pg_catalog')
ORDER BY 1,2`

	// rows, err := db.Queryx(SQL, "stage", offset, limit)
	rows, err := db.Queryx(SQL)
	if err != nil {
		log.Println(err)
		return
	}
	var rowNum int = 0
	for rows.Next() {
		rowNum++

		p := struct {
			Shcema string `db:"table_schema"`
			Name   string `db:"table_name"`
		}{}
		err = rows.StructScan(&p)
		if err != nil {
			log.Println(err)
			return
		}
		fmt.Printf("Schema: %v\tName: %v\n", p.Shcema, p.Name)

		if rowNum >= cfg.Limit {
			fmt.Println("Press ENTER to continue...")
			fmt.Scanln()
			rowNum = 0
		}
	}
}

func main() {
	// export DATABASE_URL=postgres://rfda@localhost/rfda
	// cfg := config{}
	err := goconfig.Parse(&cfg)
	if err != nil {
		fmt.Println(err)
		return
	}
	db, err = sqlx.Connect("postgres", cfg.DatabaseURL)
	if err != nil {
		fmt.Printf("error open db: %v\n", err)
		return
	}
	if cfg.Source != "" {
		_, err = db.Exec(fmt.Sprintf("set search_path=%s", cfg.Source))
		if err != nil {
			fmt.Printf("error setting search path to '%s': %v\n", cfg.Source, err)
			return
		}
	}

	if cfg.Source != "" {
		listRecords(cfg.Page)
	} else {
		listTables()
	}
}
