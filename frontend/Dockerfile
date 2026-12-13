# ---- build stage (react-scripts 4 needs Node 16) ----
FROM node:16-alpine AS build
WORKDIR /app
ARG REACT_APP_ROOT_SERVER=http://localhost:8080
ENV REACT_APP_ROOT_SERVER=$REACT_APP_ROOT_SERVER \
    PUBLIC_URL=/dev
COPY package.json package-lock.json ./
RUN npm ci --legacy-peer-deps
COPY . .
RUN npm run build

# ---- serve stage ----
FROM nginx:1.27-alpine
COPY nginx.conf /etc/nginx/conf.d/default.conf
COPY --from=build /app/build /usr/share/nginx/html/dev
EXPOSE 80
