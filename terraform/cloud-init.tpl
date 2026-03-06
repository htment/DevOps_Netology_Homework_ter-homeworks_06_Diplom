#cloud-config
package_update: true
packages:
  - docker.io
  - docker-compose
  - curl
  - jq

write_files:
  - path: /opt/app/Dockerfile
    content: |
      FROM node:18-alpine
      WORKDIR /app
      COPY package*.json ./
      RUN npm install
      COPY . .
      EXPOSE 3000
      CMD ["node", "app.js"]

  - path: /opt/app/package.json
    content: |
      {
        "name": "web-app",
        "version": "1.0.0",
        "dependencies": {
          "express": "^4.18.2",
          "mysql2": "^3.6.0"
        }
      }

  - path: /opt/app/app.js
    content: |
      const express = require('express');
      const mysql = require('mysql2/promise');
      const app = express();
      const port = 3000;
      app.get('/', async (req, res) => {
        try {
          const conn = await mysql.createConnection({
            host: process.env.DB_HOST,
            user: process.env.DB_USER,
            password: process.env.DB_PASSWORD,
            database: process.env.DB_NAME
          });
          await conn.execute('SELECT 1');
          await conn.end();
          res.json({ status: 'connected', message: 'App is running' });
        } catch (e) {
          res.status(500).json({ error: e.message });
        }
      });
      app.listen(port, () => console.log('App started'));

  - path: /opt/app/docker-compose.yml
    content: |
      version: '3'
      services:
        app:
          build: .
          ports:
            - "80:3000"
          environment:
            DB_HOST: ${db_host}
            DB_NAME: appdb
            DB_USER: appuser
            DB_PASSWORD: ${db_password}
          restart: always

runcmd:
  - mkdir -p /opt/app
  - systemctl start docker
  - systemctl enable docker
  - cd /opt/app && docker-compose up -d