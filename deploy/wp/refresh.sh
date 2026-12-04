#!/bin/sh
# Replaces the WordPress inputs in /srv/wp with those in backup.tgz: the upload
# folders, the two plugin folders the importer reads, and the database in the
# wp-mariadb container. The SQL dump is streamed from the archive, never
# written to disk. Progress goes to data/refresh.log.
set -u
cd /srv/wp
L=data/refresh.log
log() { echo "$(date +%T) $*" >> "$L"; }

SQL=$(awk '{print $6}' data/backup.list | grep -E '\.sql$' | head -1)

# Each subsite's copy of the location grid and its activity log are most of the
# dump and the importer never reads them, so their rows are left out. The
# tables themselves are still created, empty.
SKIP_DATA='if (/^-- Table structure for table/) { $skip = 0 } elsif (/^-- Dumping data for table `[^`]*_\d+_(?:dt_location_grid|dt_activity_log)`/) { $skip = 1 } print unless $skip'
[ -n "$SQL" ] || { log "no SQL dump in the archive"; exit 1; }
log "start; dump in archive: $SQL"

(
  mv wp-uploads wp-uploads.old && rm -rf /srv/wp/wp-uploads.old
  rm -rf /srv/wp/extract && mkdir /srv/wp/extract
  tar -xzf backup.tgz -C /srv/wp/extract --strip-components=2 \
    public_html/wp-content/uploads/sites \
    public_html/wp-content/plugins/disciple-tools-prayer-campaigns \
    public_html/wp-content/plugins/ramadan-2023
  rc=$?
  mv /srv/wp/extract/uploads/sites /srv/wp/wp-uploads
  rm -rf /srv/wp/wp-plugins && mv /srv/wp/extract/plugins /srv/wp/wp-plugins
  rm -rf /srv/wp/extract
  log "files done: tar exit $rc, $(ls wp-uploads | wc -l) upload folders, $(du -sh wp-uploads | cut -f1)"
) &

(
  docker exec wp-mariadb mariadb -uroot -pdev -e "DROP DATABASE IF EXISTS wp_prod; CREATE DATABASE wp_prod"
  log "old database dropped"
  tar -xzOf backup.tgz "$SQL" | perl -ne "$SKIP_DATA" | docker exec -i wp-mariadb mariadb -uroot -pdev wp_prod
  rc=$?
  n=$(docker exec wp-mariadb mariadb -uroot -pdev -Nse "select count(*) from information_schema.tables where table_schema='wp_prod'")
  log "database load exit $rc, $n tables"
) &

wait
log "REFRESH_DONE"
