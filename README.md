# academy-cms
Itti academy Content Management System

Strapi 5 project that stores the generated curriculum content (lessons, retos, prompts) requested through the `async_content` flow of the academy backend. The repository contains only the Strapi application plus the artefacts required to run it locally or build a container image for deployment (Null Platform, Kubernetes, etc.).

## Requisitos

- Node.js 22.x y npm
- Docker (opcional pero recomendado)
- PostgreSQL (solo si deseas usar una instancia externa al docker-compose)

## Configuración

1. Copia `.env.example` a `.env` y reemplaza los valores `replace-with-*` por claves reales. El mismo archivo se usa tanto para ejecución local como para Docker Compose.
2. Instala dependencias:
   ```bash
   npm install
   ```
3. Ejecuta Strapi en modo desarrollo:
   ```bash
   npm run develop
   ```
4. Accede a `http://localhost:1337/admin`, crea el usuario administrador y genera el API token que consumirá el backend.

## Uso con Docker Compose

```bash
cp .env.example .env   # o reutiliza tu archivo existente
npm install            # solo la primera vez para construir la admin
npm run build          # genera la UI antes de crear la imagen
docker compose up -d   # levanta Postgres y Strapi
```

El volumen `postgres-data` persiste la base de datos y `public/uploads` queda montado para conservar archivos locales. Para apagar los servicios:

```bash
docker compose down
```

## Construir imagen para producción

```bash
npm install
npm run build
docker build -t <registry>/academy-cms:latest .
```

Al ejecutar en producción define las mismas variables que aparecen en `.env.example` (APP_KEYS, APP_TOKEN_SALT, credenciales de DB, etc.) y apunta `DATABASE_HOST` a tu Postgres administrado.

## Estrategia de despliegue

- `main`: rama pensada para Null Platform u otro orquestador que use la imagen Docker publicada. Cualquier cambio estable que deba gozar de un pipeline clásico debe fusionarse acá.
- `cloud`: rama dedicada a Strapi Cloud; cada `git push` dispara un deploy automático en el proyecto enlazado. Mantén esta rama con commits probados porque Strapi Cloud compila directamente desde ella.

## Deploy en Strapi Cloud

1. Asegúrate de que el repositorio esté en GitHub y concede acceso a Strapi Cloud al repo `nicolascanese/academy-cms`.
2. En el panel de Strapi Cloud crea un proyecto nuevo, elige la región más cercana y selecciona la rama `cloud`.
3. Define las variables del `.env.example`: `APP_KEYS`, `API_TOKEN_SALT`, `ADMIN_JWT_SECRET`, `TRANSFER_TOKEN_SALT`, `JWT_SECRET`, `ENCRYPTION_KEY`, `DATABASE_URL`, `DATABASE_SCHEMA`, `HOST`, `PORT`, `APP_URL`, `STRAPI_ADMIN_BACKEND_URL` y `FRONTEND_URL`.
4. Activa "Deploy on push" para que cada actualización del branch genere un nuevo build.
5. Cuando el despliegue termine, entra al panel `/admin`, crea tu usuario y genera los API tokens necesarios.

### Consejos

- Si necesitas revisar logs o reconstruir la aplicación, usa los botones de "Redeploy" o "View Logs" en el panel de Strapi Cloud.
- Añade `DATABASE_SSL=true` y `DATABASE_SSL_REJECT_UNAUTHORIZED=true` para que la conexión administrada de Strapi Cloud se mantenga cifrada.

## Deploy en Null Platform

1. Construye la imagen usando el `Dockerfile` del repositorio y súbela a tu registro (`docker build -t <registry>/academy-cms:<tag> .`).
2. Configura la aplicación Null Platform para apuntar a la misma imagen y define los secretos equivalentes a los del `.env.example`.
3. Usa Postgres administrado (por ejemplo RDS o Cloud SQL). Solo necesitas que la base sea alcanzable desde el clúster donde Null Platform ejecute la app.
4. Cuando valides cambios en Null Platform, fusiónalos en `main`. Si también deben llegar a Strapi Cloud, haz cherry-pick o merges de `main` hacia `cloud`.

## Content-type principal

El schema clave (`src/api/content-request`) registra cada solicitud generada por el agente:
- `route_id`, `module_id`, `user_request`
- `status` (`pending | fulfilled | failed`)
- `agent_config`, `content_package` (JSON completo)
- `lesson_markdown`, `error_message`

El backend del chatbot realiza un `POST /api/content-requests` interno después de producir el paquete, así que no es necesario exponer un endpoint adicional.

## Próximos pasos sugeridos

- Añadir un script de bootstrap (en `src/index.ts`) para crear admin + API token automáticamente en nuevos entornos.
- Automatizar la construcción y publicación de la imagen usando el pipeline de Null Platform o GitHub Actions.
- Configurar Strapi Upload para almacenar los assets en S3 si necesitas persistencia compartida.
