# Trixie still ships armel (linux/arm/v5) for the ARMv6 Pi Zero and Zero W.
FROM debian:trixie-slim

ARG DEBIAN_FRONTEND=noninteractive

# Debian packages provide a maintained build of the legacy DYMO CUPS driver.
# Keeping the driver in the image avoids downloading an unverified, obsolete
# SDK at build time.
RUN apt-get update \
    && apt-get install --no-install-recommends --yes \
        "cups=2.4.*" \
        "cups-client=2.4.*" \
        "cups-filters=1.28.*" \
        "printer-driver-dymo=1.4.*" \
        "tini=0.19.*" \
        "usbutils=1:018-*" \
    && rm -rf /var/lib/apt/lists/*

COPY cupsd.conf /etc/cups/cupsd.conf
COPY setup.sh /usr/local/bin/configure-printer

RUN chmod 0755 /usr/local/bin/configure-printer

EXPOSE 631

HEALTHCHECK --interval=30s --timeout=5s --start-period=15s --retries=3 \
    CMD ["/bin/sh", "-c", "lpstat -r | grep -q 'scheduler is running' || exit 1"]

ENTRYPOINT ["/usr/bin/tini", "--"]
CMD ["/usr/local/bin/configure-printer"]
