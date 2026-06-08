.PHONY: up down logs ps shell verify

up:
	docker compose up -d --build

down:
	docker compose down

logs:
	docker compose logs -f

ps:
	docker compose ps

shell:
	docker compose exec airflow-webserver bash

verify:
	bash scripts/verify-phase1.sh
