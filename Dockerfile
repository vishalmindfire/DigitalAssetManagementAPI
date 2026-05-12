FROM node:24-alpine AS builder
WORKDIR /app
COPY package.json package-lock.json ./
RUN npm ci
COPY . .
RUN npm run test && npm run build


FROM node:24-alpine AS production
WORKDIR /app
COPY package.json package-lock.json ./

ENV NODE_ENV=production
RUN npm pkg delete scripts.prepare && npm ci --omit=dev && npm cache clean --force
COPY --from=builder /app/dist ./dist
COPY --from=builder /app/certificates ./certificates
EXPOSE 4000
CMD ["node", "dist/src/index.js"]


