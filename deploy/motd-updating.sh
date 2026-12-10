#!/bin/sh
# Login message pointing at the update instructions. Installed on the droplet
# as /etc/update-motd.d/99-prayertools-updating.
printf '\n'
printf 'prayer.tools: Ubuntu security updates install themselves each morning.\n'
printf 'Other updates (Docker, Caddy, bug fixes) and reboots are done by hand:\n'
printf '  less /srv/prayertools/UPDATING.md\n'
if [ -f /var/run/reboot-required ]; then
  printf 'A reboot is waiting: see step 5 in that file.\n'
fi
printf '\n'
