# Build static site (Eleventy -> _site/)
FROM node:22-alpine AS build

WORKDIR /app

COPY package.json package-lock.json ./
RUN npm ci

COPY . .
RUN npm run build

# Serve _site (Railway and others set PORT)
FROM node:22-alpine AS runtime

WORKDIR /app
RUN npm install -g serve@14

COPY --from=build /app/_site ./_site

ENV NODE_ENV=production
EXPOSE 3000

# Bind all interfaces; default 3000 for local docker run
CMD ["sh", "-c", "serve _site -s -l tcp://0.0.0.0:${PORT:-3000}"]
