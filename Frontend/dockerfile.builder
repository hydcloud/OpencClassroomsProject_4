FROM node:22 AS build

WORKDIR /app

COPY package.json package-lock.json ./
RUN npm install

COPY angular.json ./
COPY tsconfig*.json ./
COPY src/ src/

RUN npm run build
