FROM node:22-alpine

WORKDIR /app

COPY Application-Code/package.json Application-Code/package-lock.json ./
RUN npm ci --omit=dev

COPY Application-Code/ ./

ENV NODE_ENV=production
EXPOSE 3000

CMD ["npm", "start"]
