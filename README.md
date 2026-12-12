# Traceway on Render

Deploy [Traceway](https://github.com/tracewayapp/traceway), an open source
observability platform, on Render. It collects errors, traces, logs, metrics
and session recordings from your apps through its SDKs and OpenTelemetry.

[![Deploy to Render](https://render.com/images/deploy-to-render-button.svg)](https://render.com/deploy?repo=https://github.com/render-examples/traceway)

## What this creates

The Blueprint creates a `traceway` project with a `production` environment,
all in the Virginia region:

| Resource | Type | Plan | Notes |
|---|---|---|---|
| `traceway` | Web service (Docker) | Standard | Dashboard and API; 10 GB disk at `/app/storage` |
| `traceway-clickhouse` | Private service (image) | Pro | ClickHouse 24.8 for telemetry; 50 GB disk at `/var/lib/clickhouse` |
| `traceway-db` | Postgres 17 | Basic 1 GB | Users, orgs and projects; internal connections only |
| `traceway-app` | Environment group | | App settings and a generated JWT secret |
| `traceway-clickhouse` | Environment group | | ClickHouse user and generated password, shared by the app and ClickHouse |

The web service builds from a two-line [`Dockerfile`](Dockerfile) on top of
the upstream `ghcr.io/tracewayapp/traceway` minimal image. Its
[start script](render-start.sh) adds the ClickHouse port to the private
service's hostname and sets `APP_BASE_URL` from `RENDER_EXTERNAL_URL`. Traceway
runs its Postgres and ClickHouse migrations on each start.

## Deploy

1. Click **Deploy to Render** above, or create a Blueprint in the Render
   Dashboard that points at this repository.
2. When the `traceway` service is live, open its `onrender.com` URL and go to
   `/register` **right away** to create the first account. Anyone who can
   reach the URL can register until you do.
3. Create a project in the dashboard and follow its setup steps to send data
   from your app with a [Traceway SDK](https://docs.tracewayapp.com/) or
   an OpenTelemetry exporter.

## Configuration

Change settings in the `traceway-app` environment group. See the
[Traceway server docs](https://docs.tracewayapp.com/server/minimal) for every
variable. Some you may want to set:

- **`APP_BASE_URL`**: set this to `https://<your-domain>` if you add a custom
  domain. Links in emails and SSO callbacks use it.
- **SSO**: `GOOGLE_CLIENT_ID`/`GOOGLE_CLIENT_SECRET` or
  `GITHUB_CLIENT_ID`/`GITHUB_CLIENT_SECRET`. The callback URL is
  `<APP_BASE_URL>/api/auth/callback/google` (or `/github`).
- **Email**: `SMTP_ENABLED=true` and the `SMTP_*` variables, for invites,
  password resets and alerts.
- **`STORAGE_TYPE=s3`** and the `S3_*` variables: store source maps and
  session recordings in S3 instead of on the disk.

Keep a copy of `JWT_SECRET`. Changing it signs everyone out.

## Notes

- **Sizing.** Grow the ClickHouse disk in the Dashboard as telemetry grows,
  and raise its plan if queries get slow. See Traceway's
  [hardware requirements](https://docs.tracewayapp.com/server/hardware-requirements).
- **One instance.** Services with a disk run as one instance and have a few
  seconds of downtime on each deploy. To run several app instances, switch to
  `STORAGE_TYPE=s3` and remove the web service's disk.
- **Client IPs.** `TRUSTED_PROXY_HEADER=True-Client-IP` makes per-IP rate
  limits use the real client address. Render sets that header on every
  request and replaces any value the client sends.
- **Image version.** The Dockerfile pins a Traceway release. To upgrade,
  change the tag to a `-minimal` tag from the
  [package page](https://github.com/tracewayapp/traceway/pkgs/container/traceway).
