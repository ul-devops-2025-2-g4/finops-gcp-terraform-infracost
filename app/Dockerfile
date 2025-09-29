# Etapa 1: Usar una imagen base de Node.js para construir la aplicación
# Usamos una versión específica para asegurar la consistencia.
FROM node:18-alpine AS builder

# Establecer el directorio de trabajo dentro del contenedor
WORKDIR /usr/src/app

# Copiar los archivos de definición de dependencias
COPY package*.json ./

# Instalar las dependencias de producción
RUN npm install --only=production

# Copiar el resto del código fuente de la aplicación
COPY . .

# Etapa 2: Crear la imagen final, más ligera
FROM node:18-alpine

WORKDIR /usr/src/app

# Copiar las dependencias instaladas y el código desde la etapa 'builder'
COPY --from=builder /usr/src/app .

# Exponer el puerto en el que la aplicación se ejecuta
EXPOSE 3000

# Comando para iniciar la aplicación cuando el contenedor se inicie
CMD [ "node", "src/server.js" ]