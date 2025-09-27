FROM node:20-alpine
WORKDIR /app
COPY package.json ./
RUN npm i --no-audit --no-fund
COPY src ./src
COPY tests ./tests
EXPOSE 3000
CMD ["npm", "start"]
