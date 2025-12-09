# Dockerfile de desarrollo para Strapi 5
# Usa Node 22 basado en Debian para evitar problemas de certificados en apk.

FROM node:22-bookworm

RUN apt-get update \
    && apt-get install -y --no-install-recommends \
        build-essential \
        python3 \
        pkg-config \
        libcairo2-dev \
        libpango1.0-dev \
        libpng-dev \
        libjpeg62-turbo-dev \
        libgif-dev \
        libvips \
        git \
    && rm -rf /var/lib/apt/lists/*

ARG NODE_ENV=development
ENV NODE_ENV=${NODE_ENV}

WORKDIR /opt/

# Copiar archivos de dependencias primero para aprovechar la cache
COPY package.json package-lock.json ./

RUN npm install -g node-gyp \
    && npm install

WORKDIR /opt/app
COPY . .

RUN chown -R node:node /opt/app
USER node

RUN npm run build

EXPOSE 1337
CMD ["npm", "run", "develop"]
