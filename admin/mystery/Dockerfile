# SPOILERS for Quest 6. The broken image. Two faults, both fixable from `docker run`, without a rebuild:
#   1. SHIP_CONFIG points at harbour.conf, but the file is harbor.conf. The entrypoint gives up with exit code 78.
#   2. The config sets port 8080, but the image says EXPOSE 8000.
FROM python:3.14-slim
WORKDIR /ship
COPY harbor.conf /etc/ship/
COPY entrypoint.sh ghost.py ./
RUN chmod +x entrypoint.sh && useradd --no-create-home sailor
USER sailor
ENV SHIP_CONFIG=/etc/ship/harbour.conf
EXPOSE 8000
ENTRYPOINT ["/ship/entrypoint.sh"]
