FROM nodered/node-red:latest
USER root
RUN apk update && apk add --no-cache ca-certificates
USER node-red