# Используем официальный образ PostgreSQL
FROM postgres:16-alpine

# Устанавливаем переменные окружения по умолчанию
# (Они могут быть переопределены в docker-compose, но полезны как fallback)
ENV POSTGRES_DB=pg-rgp
ENV POSTGRES_USER=postgres
ENV POSTGRES_PASSWORD=secret

# Копируем SQL скрипт инициализации схемы
# Я переименовал файл в create_billing.sql, чтобы отражать суть
# COPY ./create_billing.sql /docker-entrypoint-initdb.d/

# Открываем порт
EXPOSE 5432
