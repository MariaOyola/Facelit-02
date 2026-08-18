# Dockerfile para Frontend (React Native/Expo)
FROM node:20-alpine

WORKDIR /app

# Copiar archivos de dependencias
COPY package*.json ./

# Instalar dependencias
RUN npm ci

# Copiar código fuente
COPY . .

EXPOSE 3000

# Iniciar Expo Web Server
CMD ["npm", "start"]
