# Dual Deployment Setup Implementation Plan

**Goal:** Preparar el repo para dos despliegues paralelos: `main` orientado a Null Platform y `cloud` orientado a Strapi Cloud, con documentación y variables listas para cada entorno.

**Architecture:** Se mantiene la app Strapi 5 existente; solo se añaden configuraciones declarativas (variables de entorno y documentación) y se establece el flujo Git remoto en GitHub para que Strapi Cloud pueda clonar el branch `cloud` mientras Null Platform consume `main`.

**Tech Stack:** Strapi 5.31.3, Node 22, PostgreSQL administrado, Git + GitHub, Null Platform CLI/pipelines (fuera de este repo).

### Task 1: Completar variables de entorno para ambos targets

**Files:**
- Modify: `.env.example`

**Step 1: Ajustar el archivo de ejemplo**

```bash
# Añade llaves y variables usadas por Strapi Cloud/Null Platform
cat >> .env.example <<'VARS'
APP_KEYS=
API_TOKEN_SALT=
ADMIN_JWT_SECRET=
TRANSFER_TOKEN_SALT=
JWT_SECRET=
ENCRYPTION_KEY=
FRONTEND_URL=
DATABASE_CLIENT=postgres
DATABASE_URL=
DATABASE_SCHEMA=public
STRAPI_HOST=0.0.0.0
STRAPI_PORT=1337
VARS
```

**Step 2: Validar que las nuevas variables no rompen el build**

Run: `npm run build`

Expected: Strapi admin compila sin errores.

### Task 2: Documentar estrategia de despliegue dual

**Files:**
- Modify: `README.md`

**Step 1: Añadir sección "Estrategia de ramas" explicando `main` (Null Platform) y `cloud` (Strapi Cloud)**

```markdown
## Estrategia de despliegue
- `main`: pipeline Null Platform.
- `cloud`: Strapi Cloud con deploy continuo tras cada push.
```

**Step 2: Añadir guía Strapi Cloud**

```markdown
### Deploy en Strapi Cloud
1. Conecta GitHub y selecciona `cloud`.
2. Define las variables (`APP_KEYS`, etc.).
3. Habilita "Deploy on push".
```

**Step 3: Añadir guía Null Platform**

```markdown
### Deploy en Null Platform
1. Usa la imagen Docker.
2. Proporciona los mismos secretos.
```

No se requieren pruebas adicionales; solo revisa ortografía.

### Task 3: Inicializar Git y publicar ramas

**Files:**
- Repository root (nuevo `.git`)

**Step 1: Inicializar repo y crear el commit base**

```bash
git init
git add .
git commit -m "chore: bootstrap academy-cms"
```

**Step 2: Publicar `main` apuntando a Null Platform**

```bash
git branch -M main
git remote add origin git@github.com:nicolascanese/academy-cms.git
git push -u origin main
```

**Step 3: Crear y publicar `cloud`**

```bash
git checkout -b cloud
git push -u origin cloud
```

**Step 4: Verificar estado y documentar próximos pasos**

Run: `git status -sb`

Expected: `## cloud` y árbol limpio.
