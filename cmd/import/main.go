package main

import (
	"fmt"
	"log"

	"github.com/gosidekick/goconfig"
	"github.com/jmoiron/sqlx"
	_ "github.com/lib/pq"
)

type config struct {
	DatabaseURL string `cfg:"database_url" cfgRequired:"true"`
	Page        int    `cfg:"page" cfgRequired:"true"`
	Source      string `cfg:"source" cfgRequired:"true"`
}

var db *sqlx.DB

func listRecords(page int) {

	limit := 10
	offset := limit * (page - 1)

	// SQL := `SELECT "id","number" FROM $1."proposal" ORDER BY "id" LIMIT $3 OFFSET $2`
	// SQL := `SELECT "id","number" FROM stage."proposal" ORDER BY "id" LIMIT $2 OFFSET $1`
	SQL := `SELECT "id","number" FROM "proposal" ORDER BY "id" LIMIT $2 OFFSET $1`

	// rows, err := db.Queryx(SQL, "stage", offset, limit)
	rows, err := db.Queryx(SQL, offset, limit)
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

func main() {
	// export DATABASE_URL=postgres://rfda@localhost/rfda
	cfg := config{}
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
	_, err = db.Exec(fmt.Sprintf("set search_path=%s", cfg.Source))
	if err != nil {
		fmt.Printf("error setting search path: %v\n", err)
		return
	}

	listRecords(cfg.Page)
}
