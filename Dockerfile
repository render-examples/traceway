# Upstream Traceway minimal image (backend + dashboard in one binary), with a
# small start script for Render. Change the tag to upgrade:
# https://github.com/tracewayapp/traceway/pkgs/container/traceway
FROM ghcr.io/tracewayapp/traceway:v2.1.19-minimal

COPY --chmod=755 render-start.sh /usr/local/bin/render-start.sh

ENTRYPOINT ["/usr/local/bin/render-start.sh"]
