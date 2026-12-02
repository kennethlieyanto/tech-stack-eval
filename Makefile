.PHONY: setup db-up db-down db-logs db-migrate db-seed db-reset api-up run

setup: db-up db-migrate db-seed

db-up:
	docker compose up -d --wait

db-down:
	docker compose down

db-logs:
	docker compose logs -f mariadb

db-migrate:
	dotnet tool restore
	dotnet ef database update --project Demo.Data

db-seed:
	dotnet run --project Demo.Seeder

api:
	dotnet run --project Demo.Api --launch-profile http

run: api-up

db-reset:
	docker compose down -v
	docker compose up -d --wait
	dotnet ef database update --project Demo.Data
