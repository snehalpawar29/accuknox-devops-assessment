FROM ubuntu:22.04
WORKDIR /app
COPY . .
RUN apt-get update -y && apt-get install fortune-mod cowsay bash netcat-openbsd -y && rm -rf /var/lib/apt/lists/*
ENV PATH="/usr/games:${PATH}"
RUN chmod +x wisecow.sh
EXPOSE 4499
CMD ["./wisecow.sh"]