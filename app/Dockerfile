# Etapa de construcción: fijamos Node.js 18-alpine para builds reproducibles y menor superficie de ataque
FROM node:18-alpine AS builder

# Ruta de trabajo dentro del contenedor para evitar paths absolutos en los siguientes comandos
WORKDIR /usr/src/app

# Instalamos solo las dependencias declaradas para aprovechar la caché de capas en cambios de código
COPY package*.json ./

# Instalación de dependencias de runtime exclusivamente; excluye devDependencies en la imagen final
RUN npm install --only=production

# Incorporamos el resto del código fuente; se hace después para maximizar cache hits del paso anterior
COPY . .

# Etapa de runtime: imagen ligera basada en Alpine para reducir tamaño y tiempos de despliegue
FROM node:18-alpine

# Estándar de trabajo consistente con la etapa de build
WORKDIR /usr/src/app

# Traemos artefactos resueltos (node_modules + código) desde la etapa 'builder' para un runtime mínimo
COPY --from=builder /usr/src/app .

# Declaración del puerto que atenderá la aplicación dentro del contenedor
EXPOSE 3000

# Proceso por defecto: arranque explícito del servidor Node sin shell intermedio
CMD [ "node", "src/server.js" ]