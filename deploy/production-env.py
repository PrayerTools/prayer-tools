#!/usr/bin/env python3
"""Splits .env.production into the droplet's env files.

Usage: production-env.py <.env.production> <output folder> [--mail-off]

Writes admin.env, public.env and worker.env, plus backup.env for the nightly
dump job. Each setting goes to the files named in its group's heading
([admin public worker]) unless ROUTES below says otherwise. Settings left empty
are left out, except:
  - the database URLs, read from stdin, one per line: the admin-role pool, the
    app-role pool, a direct connection as the app role, a direct connection as
    the admin role;
  - the secrets, which are generated.
--mail-off writes MAIL_TRANSPORT=log, so mail is written to the log and never
sent, and keeps the provider's lines as "#EMAIL " comments.
Refuses to overwrite existing files: the secrets in them are the only copy.
"""
import os
import re
import secrets
import sys

APPS = ('admin', 'public', 'worker')

# Settings that go somewhere other than their group's heading says.
ROUTES = {
    'NUXT_PUBLIC_SITE_URL': ['admin'],
    'NUXT_PUBLIC_COOKIE_PREFIX': ['admin'],
    'APP_TITLE': ['admin'],
    'PT_SITE_SCHEME': ['public', 'worker'],
    'PT_TRUST_PROXY': ['public'],
    'PT_MARKETING_URL': ['public'],
    'DB_POOL_MAX': ['public'],
    'DB_POOL_ADMIN': ['worker'],
    'DB_POOL_APP': ['worker'],
    'PT_SECRET': ['admin', 'public', 'worker'],
    'NUXT_SECRET_ENCRYPTION_KEY': ['admin', 'worker'],
    'JWT_SECRET': ['admin'],
    'NUXT_TENANT_FLOW_SECRET': ['admin'],
    'OAUTH_CONSENT_COOKIE_SECRET': ['admin'],
    'MAIL_WEBHOOK_SECRET': ['admin'],
    'MAIL_OUTBOX_PUBLIC_KEY': ['public'],
    'SMTP_FROM': ['admin'],
    'SMTP_FROM_NAME': ['admin'],
    'INBOX_SLUG_ADDRESSES': ['admin', 'public', 'worker'],
    'PT_GO_CRM_URL': ['worker'],
    'PT_GO_CRM_TOKEN': ['worker'],
    'PT_GO_CRM_SITE': ['worker'],
    'PT_GO_CRM_WEBHOOK_SECRET': ['admin'],
}

# The admin image is built without env, so these runtimeConfig keys are also
# given under the name Nuxt reads at run time.
ADMIN_ALIASES = {
    'APP_TITLE': ['NUXT_APP_NAME', 'NUXT_PUBLIC_APP_NAME'],
    'DATABASE_URL': ['NUXT_DATABASE_URL'],
    'APP_DATABASE_URL': ['NUXT_APP_DATABASE_URL'],
    'JWT_SECRET': ['NUXT_JWT_SECRET'],
    'OAUTH_CONSENT_COOKIE_SECRET': ['NUXT_OAUTH_CONSENT_COOKIE_SECRET'],
    'OAUTH_ALLOW_DCR': ['NUXT_OAUTH_ALLOW_DYNAMIC_CLIENT_REGISTRATION'],
    'S3_ENDPOINT': ['NUXT_S3_ENDPOINT'],
    'S3_REGION': ['NUXT_S3_REGION'],
    'S3_ACCESS_KEY_ID': ['NUXT_S3_ACCESS_KEY_ID'],
    'S3_SECRET_ACCESS_KEY': ['NUXT_S3_SECRET_ACCESS_KEY'],
    'S3_BUCKET_NAME': ['NUXT_S3_BUCKET_NAME'],
    'S3_PUBLIC_BUCKET_NAME': ['NUXT_S3_PUBLIC_BUCKET_NAME'],
    'S3_PUBLIC_BASE_URL': ['NUXT_S3_PUBLIC_BASE_URL'],
}

GENERATED = {
    'PT_SECRET': lambda: secrets.token_urlsafe(32),
    'NUXT_SECRET_ENCRYPTION_KEY': lambda: secrets.token_hex(32),
    'JWT_SECRET': lambda: secrets.token_urlsafe(32),
    'NUXT_TENANT_FLOW_SECRET': lambda: secrets.token_urlsafe(32),
    'OAUTH_CONSENT_COOKIE_SECRET': lambda: secrets.token_urlsafe(32),
    'MAIL_WEBHOOK_SECRET': lambda: secrets.token_urlsafe(32),
}

MAIL_PROVIDER_KEYS = ('MAIL_TRANSPORT', 'MAIL_DOMAIN', 'MAIL_PROVIDER')


def main():
    args = [a for a in sys.argv[1:] if not a.startswith('--')]
    mail_off = '--mail-off' in sys.argv
    if len(args) != 2:
        sys.exit(__doc__)
    source, out_dir = args
    names = [f'{app}.env' for app in APPS] + ['backup.env']
    for name in names:
        if os.path.exists(os.path.join(out_dir, name)):
            sys.exit(f'{name} exists in {out_dir}; not overwriting')

    urls = [line.strip() for line in sys.stdin.read().splitlines() if line.strip()]
    if len(urls) != 4:
        sys.exit('expected four database URLs on stdin')
    admin_pool, app_pool, app_direct, admin_direct = urls

    out = {name: [] for name in names}
    for app in APPS:
        out[f'{app}.env'].append('NODE_ENV=production')

    def put(app, key, value, comment=False):
        out[f'{app}.env'].append(f'{"#EMAIL " if comment else ""}{key}={value}')
        if app == 'admin':
            for alias in ADMIN_ALIASES.get(key, []):
                out['admin.env'].append(f'{"#EMAIL " if comment else ""}{alias}={value}')

    targets = []
    group = ''
    for raw in open(source, encoding='utf-8'):
        line = raw.rstrip('\n')
        heading = re.match(r'^## (.*)$', line)
        if heading:
            group = heading.group(1)
            tags = re.search(r'\[([a-z ]+)\]', group)
            targets = tags.group(1).split() if tags else []
            continue
        setting = re.match(r'^([A-Z][A-Z0-9_]*)=(.*)$', line)
        if not setting:
            continue
        key, value = setting.group(1), setting.group(2)

        if group.startswith('Backups'):
            if value:
                out['backup.env'].append(f'{key}={value}')
            continue
        if key == 'DATABASE_URL':
            put('admin', key, value or admin_pool)
            continue
        if key == 'APP_DATABASE_URL':
            put('admin', key, value or app_pool)
            continue
        if key == 'DIRECT_APP_DATABASE_URL':
            direct = value or app_direct
            put('public', 'APP_DATABASE_URL', direct)
            put('worker', 'APP_DATABASE_URL', direct)
            put('worker', 'MAIL_LISTEN_DATABASE_URL', direct)
            continue
        if key == 'DIRECT_DATABASE_URL':
            put('worker', 'DATABASE_URL', value or admin_direct)
            continue
        if key == 'MAIL_OUTBOX_PUBLIC_KEY':
            put('public', key, value)
            continue
        if not value and key in GENERATED:
            value = GENERATED[key]()
        if not value:
            continue

        is_mail = group.startswith('Email') and (key in MAIL_PROVIDER_KEYS or key.startswith('MAILGUN_'))
        for app in ROUTES.get(key, targets):
            put(app, key, value, comment=mail_off and is_mail)

    if mail_off:
        for app in ('admin', 'worker'):
            out[f'{app}.env'].append('MAIL_TRANSPORT=log')
    # The dump job connects directly as the admin role.
    out['backup.env'].append(f'BACKUP_DATABASE_URL={admin_direct}')

    os.makedirs(out_dir, mode=0o700, exist_ok=True)
    for name, lines in out.items():
        fd = os.open(os.path.join(out_dir, name), os.O_WRONLY | os.O_CREAT | os.O_EXCL, 0o600)
        with os.fdopen(fd, 'w', encoding='utf-8') as f:
            f.write('\n'.join(lines) + '\n')
        print(f'{name}: {len(lines)} lines')


if __name__ == '__main__':
    main()
