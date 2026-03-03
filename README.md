# API Vet - NUTRICIONE Core

Backend RESTful desarrollado en Laravel para la aplicación de nutrición animal de Hastatupunto S.L [cite: 2026-02-04]. Este sistema gestiona una base de datos de formulación diseñada para superar a la competencia en precisión y rigor, basándose en los estándares más fiables (USDA, BEDCA, FEDIAF, NRC) [cite: 2026-02-04].

## 📋 Requisitos Previos

Asegúrate de tener instalados los siguientes componentes en tu entorno local antes de iniciar:
* **PHP** >= 8.2
* **Composer**
* **PostgreSQL** (Motor de base de datos requerido para máxima precisión decimal)
* **Git**

## 🚀 Guía de Instalación

Sigue estos pasos paso a paso para levantar el proyecto en tu máquina local:

1. **Clonar el repositorio:**
   ``
   bash
   git clone [https://github.com/Pablo-Calzada/api_vet.git](https://github.com/Pablo-Calzada/api_vet.git)
   cd api_vet

2. **Instalar dependencias**
    composer install

3. **Configuración de variables**
    cp .env.example .env

4. **Configurar la BBDD**
    DB_CONNECTION=pgsql
    DB_HOST=192.168.1.123
    DB_PORT=5432
    DB_DATABASE=nutricione_utf8
    DB_USERNAME=postgres
    DB_PASSWORD=CarlosNutricione

5. **Generar la clave de la app**
    php artisan key:generate

6. **Ejecutar migraciones**
    php artisan migrate

7. **Levantar el servidor**
    php artisan serve --host=0.0.0.0 --port=8000