# Deploy and Host Halo on Railway

[![Deploy on Railway](https://railway.com/button.svg)](https://railway.com/deploy/halo-cms?referralCode=sLjDXb&utm_medium=integration&utm_source=button&utm_campaign=halo-cms)

[Halo](https://github.com/halo-dev/halo) is an open-source website builder and content management system for blogs, documentation and business sites. This template deploys Halo Community Edition 2.28.2 with a private PostgreSQL database.

## About Hosting Halo

Give the Halo service **at least 1 GB of RAM**. With 0.5 GB you will see a setup notice. The first boot starts Halo privately, installs its initial theme and plugins, creates the owner and checks that setup is closed. It then starts the public site. Expect two startup banners in the logs.

Open `/console` on your Railway domain and sign in as `admin` with the generated `ADMIN_PASSWORD` in Variables. Change the password in Halo and add a recovery email. The password and `SITE_TITLE` only initialize a new site. Changing them in Railway will not update an existing account or site. English is selected during setup.

To use your own domain, connect it in Networking, update `HALO_EXTERNAL_URL` to the new HTTPS origin without a trailing slash and check the site address in Halo's settings.

### Upgrading from 2.27

Back up both volumes first. The upgrade keeps the plugins already on your volume, and the bundled MCP Server plugin 1.3.1 no longer starts. Update it and your other plugins under Plugins in the console. The console now needs Safari 16.4, Chrome 111, Firefox 128 or a newer version.

## Common Use Cases

- Publish a personal blog with a theme you control.
- Maintain a company website with several authors.
- Organize a knowledge base with tags and categories.

## Dependencies for Halo Hosting

Postgres stores content, settings and accounts. Its volume is mounted at `/var/lib/postgresql/data`. Halo's volume at `/root/.halo2` holds local uploads, themes, plugins and keys. Back up both before upgrades. Only install plugins you trust. Plugins run in the application and may require more memory.

### Deployment Dependencies

- [Halo documentation](https://docs.halo.run/)
- [Upstream source for this release](https://github.com/halo-dev/halo/tree/v2.28.2)
- [Template source](https://github.com/two-workspaces/halo)

### Implementation Details

The wrapper uses the pinned `halohub/halo:2.28.2` image and the built-in setup form on loopback. It checks the actual database on every start, so replacing an empty database does not expose a public installer. The public domain serves the site and login page. Only health is enabled on the management interface. Railway checks `/actuator/health/readiness`. A setup notice explains invalid settings or insufficient memory. If you see it, fix the settings and redeploy.

**Memory and cost.** With 1 GB per service, Halo used about 450 MiB and Postgres about 60 MiB during a short test with the default theme and a small upload. That level of memory use costs roughly $5 a month, plus CPU, storage and traffic. Leave headroom for plugins, uploads and indexing.

**Registration.** The upstream sign-up form can still be viewed when registration is off. Submitting it does not create an account. Halo may log plugin shutdown errors between the two launches. Check the public homepage and console after the second launch.

## Why Deploy Halo on Railway?

Railway manages the HTTPS endpoint, private network and volumes. Use one replica per volume.

Independent community template with no affiliation with Halo. Halo Community Edition is GPL-3.0 licensed. The wrapper is MIT licensed.
