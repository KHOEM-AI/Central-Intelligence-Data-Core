# __TITLE__

PostgreSQL + Flyway migrations. Name new files `V2__description.sql`, `V3__...` (never edit an applied migration).

    export POSTGRES_PASSWORD=change-me
    docker compose up -d db
    docker compose run --rm migrate
