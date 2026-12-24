# Cloudflare in front of a Hearth app

How to put Cloudflare's proxy in front of Whereabouts, Wishlists, Wherewithal
and Whodunit: what to turn on, in what order, how to check each step and how
to undo it. Checked in December 2026 against Cloudflare's docs and the source
of kamal-proxy 0.9.2 (and, for how it passes on addresses, 0.10.5), Thruster
0.1.28 and Kamal 2.12.0. The sources are at the
end, with what hasn't been tried.

`app.example.com` stands for an app's own address and `SERVER_IPV4` for the
server's. Never write real ones in this repo: it's public.

## What to expect

- **Faster:** stylesheets, scripts and icons, served from a city near the
  visitor. Connections open faster too, and HTTP/3 helps on bad phone signal.
- **Not faster:** the pages. They're private to whoever is signed in, so every
  one still comes from the server. That's on purpose.
- **The cost:** Cloudflare decrypts everything that passes through, signed-in
  pages and passwords included. For a household app on a public server that's a
  usual trade, but it's a real one.

Do one app first, use it for a day, then do the others. Settings in the
dashboard cover the whole domain (the zone), so if the apps share a domain, or
share it with other sites, the settings below reach all of them.

## Before you start

1. **Reboot the server's proxy, before the first deploy with these settings.**
   Once per server, from any one app with the new `deploy.yml`:
   `bin/kamal proxy reboot`. It stops every app there for a moment. Check with
   `bin/kamal proxy details`: version 0.10.5, and ports on `0.0.0.0` only, no
   `[::]`. It does two things:
   - **Updates kamal-proxy** to 0.10.5, which fixes slow connections that could
     tie up every app on the server (GHSA-g8jf-9mcc-x4f2). Kamal 2.13 won't
     deploy until it's done.
   - **Closes IPv6** (`proxy.run.bind_ips: 0.0.0.0`). This matters without
     Cloudflare too. Kamal's Docker network is IPv4 only, so Docker passes IPv6
     visitors on from a private address of its own. The app trusts private
     addresses, and with `forward_headers` believes whatever `X-Forwarded-For`
     the visitor made up, which gets them past the rate limits. Having no AAAA
     record isn't enough: the address still answers anyone who finds it. If
     there is one, remove it.
2. **Deploy the trusted-proxy change to every app, and check it, before
   turning the proxy on.** Without it every visitor seems to come from
   Cloudflare, and one person getting a password wrong too often locks
   everybody out. In `config/deploy.yml` that's `proxy.forward_headers: true`
   and the `TRUSTED_PROXIES` list; `config/environments/production.rb` reads
   the list. It's harmless while the proxy is off, once step 1 has
   closed IPv6.
3. **Certificates come first.** Each app needs its Let's Encrypt certificate
   already, so deploy new apps with the DNS record on "DNS only" (gray cloud).
4. **Lower the DNS record's TTL** to a minute or so if it isn't "Auto", so
   that undoing it is quick.

Check, with the cloud still gray (`bin/kamal` needs the app's own `.env.kamal`
loaded, as for a deploy):

```sh
curl -sI https://app.example.com/up | head -1        # 200
bin/kamal app exec --reuse 'printenv TRUSTED_PROXIES'  # the list below
```

## Turning it on

### 1. SSL mode: Full (strict)

**SSL/TLS > Overview > Configure > Full (strict).** Do this before the first
orange cloud. "Flexible" talks to the server without encryption, which sends
these apps into an endless redirect; plain "Full" accepts any certificate.

- Check: after step 4, pages load with no redirect loop and no error 526.
- Undo: leave it. It does nothing while the proxy is off.

### 2. Turn off what changes pages

The apps' Content Security Policy allows only their own scripts, so anything
that adds one is blocked and fills the console with errors. Some of these are
on to begin with, so look at each.

| Setting | Leave it | Why |
| --- | --- | --- |
| Email Address Obfuscation | **Off** (on by default) | Rewrites email addresses in the page and adds a script to put them back. The script is Cloudflare's, and people would see "[email protected]" wherever it didn't run |
| Rocket Loader | **Off** | Rewrites every script tag |
| Speed Brain | **Off** (on by default on Free) | Makes browsers prefetch pages. Private pages can't be prefetched from the cache, so those answer 503, and Turbo already prefetches |
| Web Analytics (RUM), automatic setup | **Off** | Adds a tracking script |
| Bot Fight Mode, JavaScript Detections | **Off** | Adds an inline script, and Bot Fight Mode can't be skipped for one path. It would also challenge programs using Wherewithal's API |
| AI Labyrinth | **Off** | Adds hidden links to pages |
| Managed `robots.txt`, AI bot preferences | **Off** | Adds to the apps' own `robots.txt`, which already refuses everyone |
| Zaraz | **Off** | Third-party scripts |
| Cloudflare Fonts | **Off** | Rewrites pages; the apps use no web fonts |
| Automatic HTTPS Rewrites | **Off** | Rewrites pages; every link is https already |
| Replace insecure JS libraries | **Off** (on by default on Free) | Goes through every page for nothing |
| Always Online | **Off** | Sends popular addresses to the Internet Archive, and turns off `stale-while-revalidate` |
| Pseudo IPv4 | **Off** | "Overwrite headers" replaces the visitor's address |
| "Remove visitor IP headers" (Managed Transforms) | **Off** | The rate limits need them |

Don't use "I'm Under Attack" mode except in an attack: it puts a challenge in
front of everything, live updates and the API included.

**Browser Integrity Check** (on by default) turns away programs with no
`User-Agent` or an odd one. That's fine for the apps' pages. If a program using
Wherewithal's API gets error 1010, give it a `User-Agent` that says what it is,
or add a rule that skips the check for paths starting `/api/`.

- Check: after step 4, sign in, open a few pages with the browser's console
  open, and look for Content Security Policy errors. This should print nothing:

  ```sh
  curl -s https://app.example.com/users/sign_in |
    grep -iE 'cdn-cgi|rocket-loader|email-decode|cloudflareinsights'
  ```
- Undo: each is a switch of its own.

### 3. Caching

**Caching > Configuration**

- Caching Level: **Standard**.
- Browser Cache TTL: **Respect Existing Headers**. The default, four hours,
  would overrule the hour the apps ask for on icons.

**Caching > Cache Rules.** Add one rule, "Only files that are the same for
everyone":

- When (edit expression):

  ```
  not starts_with(http.request.uri.path, "/assets/")
  and not starts_with(http.request.uri.path, "/icon")
  and not starts_with(http.request.uri.path, "/apple-touch-icon")
  ```
- Then: **Bypass cache**.

Cloudflare already leaves pages alone, and anything `private` or `no-store`.
But it goes by the end of the address, and `.zip`, `.csv`, `.svg`, `.jpg` and
`.js` are all on its list, so a backup, an exported spreadsheet or somebody's
photo is only safe because the app says so each time. This rule keeps them out
even if an app one day forgets.

**Never use "Cache Everything", or "Eligible for cache" on anything but
`/assets/`.** On a page it could show one person's lists to another. Don't set
an Edge TTL either: the apps' own headers say how long, and one that ignores
them would keep a missing file missing.

What the apps send, and what Cloudflare does with it:

| What | Header | Cloudflare |
| --- | --- | --- |
| `/assets/…` with a digest in its name | `public, max-age=31536000, immutable` | Keeps it |
| `/assets/…` that isn't there | `no-store` | Never keeps it. Without that header it would remember a 404 for three minutes, long enough to break a page during a deploy |
| Icons | `public, max-age=3600, stale-while-revalidate=86400` | Keeps it an hour |
| Pages, live updates, JSON | `private` or `no-store` | Passes it through |
| Photos, backups, exports | `private` or `no-store` | Passes it through |

**Caching > Tiered Cache: Smart Tiered Cache, on.** Cloudflare's other cities
then ask one of its own rather than the server.

- Check: "Prove it", below.
- Undo: delete the rule, turn the switch off, then purge everything.

### 4. Turn on the proxy

**DNS > Records**, the app's record, **Proxied** (orange cloud). If there's an
AAAA record for the server, change it too; one left gray gives the server away
and lets people round Cloudflare.

Check, from a network other than the server's:

```sh
dig +short app.example.com                           # Cloudflare's addresses, not yours
curl -sI https://app.example.com/up | grep -iE '^HTTP|^server|cf-ray'
```

Then prove the apps see visitors, not Cloudflare. Open a page on your phone
with Wi-Fi off, and look at the addresses in the log:

```sh
bin/kamal app logs --since 5m | grep 'Started GET'
```

It should show the phone's address, not one from the list below. If it shows
Cloudflare's, go back to gray and look at `forward_headers`.

- Undo: **DNS only**. It takes effect within the record's TTL. The apps work
  the same either way.

### 5. Network and speed

| Setting | Where | Set to | Note |
| --- | --- | --- | --- |
| HTTP/3 | Speed > Settings | On | Between the visitor and Cloudflare only |
| Early Hints | Speed > Settings | On | Browsers start on the stylesheets before the page is ready. Cloudflare remembers a page's `Link` headers and may show them to somebody who isn't signed in, so apps must never put anything personal in one |
| WebSockets | Network | On | Whereabouts' and Whodunit's live updates |
| Always Use HTTPS | SSL/TLS | On | kamal-proxy does this too; here it's a round trip sooner. Certificates still renew (see below) |

Check:

```sh
curl -sI --http3 https://app.example.com/up | head -1   # HTTP/3 200, if your curl has HTTP/3
```

For live updates, open the same Whereabouts board on two devices and change
something on one. In the browser's network panel, `/cable` should say `101`.
Cloudflare closes a quiet WebSocket and drops them all when it restarts its own
servers; Rails sends a ping every three seconds and reconnects by itself, so
nobody should notice.

- Undo: each is a switch of its own.

### 6. Compression

Look at what arrives now:

```sh
curl -s -o /dev/null -D - -H 'Accept-Encoding: zstd, br, gzip' \
  https://app.example.com/assets/hearth-DIGEST.css | grep -i content-encoding
```

Expect `gzip`. Thruster has already compressed it, and Cloudflare passes on
what the visitor can read. Brotli is about a tenth smaller for these
stylesheets. To try for it: **Rules > Compression Rules**, the template "Enable
Zstandard compression", or your own with the order Zstandard, Brotli, Gzip.
Purge everything and look again.

Cloudflare's docs don't say whether it re-compresses something the server has
already compressed, so trust the curl. If it still says `gzip`, the apps could
send files uncompressed and leave it to Cloudflare, with
`GZIP_COMPRESSION_ENABLED: "false"` under `env.clear` in `deploy.yml`. Only do
that once nobody reaches the server directly, and only if the difference is
worth it: it's a few kilobytes, once per release.

- Undo: delete the rule; take the setting out and deploy.

### 7. Let only Cloudflare in

Until this is done, anybody who knows the server's address can go round
Cloudflare. Do it last, when the rest has worked for a day or two and **every**
app on the server is behind the proxy, because it cuts off any that isn't.

Allow ports 80 and 443 (TCP) from Cloudflare's ranges only, and SSH as you have
it now. Keep port 80: certificates renew through it.

- **Use the hosting provider's firewall**, outside the server. `ufw` won't do:
  Docker sends published ports round it. If the provider has none, the rules
  belong in iptables' `DOCKER-USER` chain; Docker's own docs show how.
- **IPv6 should be closed already** ("Before you start").

Cloudflare's ranges, from <https://www.cloudflare.com/ips-v4> and
<https://www.cloudflare.com/ips-v6>. They rarely change, but look again when
you set this up, and once a year:

```
173.245.48.0/20    103.21.244.0/22    103.22.200.0/22    103.31.4.0/22
141.101.64.0/18    108.162.192.0/18   190.93.240.0/20    188.114.96.0/20
197.234.240.0/22   198.41.128.0/17    162.158.0.0/15     104.16.0.0/13
104.24.0.0/14      172.64.0.0/13      131.0.72.0/22

2400:cb00::/32     2606:4700::/32     2803:f800::/32     2405:b500::/32
2405:8100::/32     2a06:98c0::/29     2c0f:f248::/32
```

If the list changes, change the firewall and every app's `TRUSTED_PROXIES`.

Check, from somewhere that isn't the server:

```sh
curl -sI -m 10 --resolve app.example.com:443:SERVER_IPV4 https://app.example.com/up
# nothing, then "timed out"
curl -sI https://app.example.com/up | head -1        # 200, through Cloudflare
```

This keeps out scanners and people who find the address. It doesn't prove a
request came through *your* Cloudflare account, since every Cloudflare customer
shares those ranges. The apps still do their own sign-in, host check and rate
limits.

- Undo: open 80 and 443 to everyone. **Do this before turning the proxy off**,
  or nobody can reach the apps.

## Prove it

**A stylesheet is kept.** Take its address from the sign-in page and ask twice:

```sh
APP=https://app.example.com
CSS=$(curl -s $APP/users/sign_in | grep -o '/assets/hearth-[^"]*\.css' | head -1)
curl -s -o /dev/null $APP$CSS
curl -s -o /dev/null -D - $APP$CSS | grep -iE '^HTTP|cf-cache-status|cache-control|^age'
# HTTP/2 200
# cache-control: public, max-age=31536000, immutable
# cf-cache-status: HIT
```

`MISS` the first time is right. `X-Cache` is Thruster's own small cache on the
server and says nothing about Cloudflare.

**A signed-in page never is.** In the browser, signed in, open the network
panel, right-click the page's request, choose "Copy as cURL", and run it twice
with `-s -o /dev/null -D -` added:

```
cache-control: … private …  (or no-store)
cf-cache-status: DYNAMIC    (or BYPASS)
```

`HIT`, `MISS`, `EXPIRED` or `REVALIDATED` on a page, a photo, a backup or an
export means Cloudflare is keeping it: turn the proxy off, purge everything,
and find out why. That copied command holds your session, so don't paste it
anywhere, and clear it from the shell's history.

**The same address without the session gets no page:**

```sh
curl -s -o /dev/null -D - $APP/ | grep -iE '^HTTP|location|cf-cache-status'
# a redirect to sign-in, not somebody's page
```

**A missing asset isn't remembered:**

```sh
curl -s -o /dev/null -D - $APP/assets/nothing-00000000.css | grep -iE '^HTTP|cache'
# 404, cache-control: no-store, never HIT
```

## Limits to know about

**Uploads.** Cloudflare refuses anything over 100 MB on Free and Pro (200 MB on
Business) with error 413. Photos, spreadsheets and imports are far below that.
**Restoring a backup may not be**, because the zip holds every photo. For a
bigger one, either:

- copy the zip to the server and restore it there, on a new server with no
  accounts yet: `bin/rails "backup:restore[path/to/backup.zip]"`; or
- open the firewall if you did step 7, set the record to DNS only, restore in
  the browser, and put both back.

Downloads have no such limit.

**Time.** kamal-proxy gives an app 30 seconds to answer, and Thruster stops
after 30 too, long before Cloudflare's own two minutes (error 524). So nothing
gets slower, or less patient, than it was. Anything that long belongs in a job.

## Purging

There's rarely a need to. A changed stylesheet or script has a new name, so a
deploy needs no purge, and an icon puts itself right in an hour or so (the first
visitor after that may get the old one once more, for up to a day).

- One file: **Caching > Configuration > Custom Purge**, with its full address.
- Everything: **Purge Everything**. It's safe: the next visitors fetch the
  files again.

A purge clears Cloudflare, not people's browsers.

## Certificates keep renewing

kamal-proxy renews each Let's Encrypt certificate at the latest 30 days before
it runs out, or with a third of its life left if that's sooner. It tries two
ways to prove the address is yours. The first needs a direct connection and
fails behind Cloudflare; the second is a request to
`/.well-known/acme-challenge/…`, which Cloudflare passes on and kamal-proxy
answers on port 80 and 443 alike. So leave port 80 open to Cloudflare, and
never add a rule that blocks, challenges or caches `/.well-known/`.

Look a month before the first renewal is due, on the server itself:

```sh
echo | openssl s_client -connect 127.0.0.1:443 -servername app.example.com 2>/dev/null |
  openssl x509 -noout -enddate
```

From outside you'd see Cloudflare's certificate, not this one. If it ever runs
out, Full (strict) shows error 526: open the firewall, set the record to DNS
only, load a page so it renews, and turn the proxy back on.

## Undo everything

1. Open the server's firewall to everyone (step 7), if it was limited.
2. Set the DNS records to DNS only.
3. Leave the apps alone: `forward_headers` and `TRUSTED_PROXIES` do no harm.

## Where this comes from

| What | Source |
| --- | --- |
| `forward_headers: true` keeps `X-Forwarded-For` and adds the address that connected at the end; `false` drops what arrived | kamal-proxy `internal/server/target.go`, `forwardHeaders`; tried with the real programs |
| With `ssl: true` headers aren't forwarded unless asked | Kamal `lib/kamal/configuration/docs/proxy.yml` |
| Thruster adds its own peer to the header, compresses with gzip or zstd, keeps only `public` responses, never says so in `Age` | Thruster `internal/config.go`, `compression_handler.go`, `cache_handler.go`; tried |
| Certificates: which ways are tried, and when they renew | kamal-proxy `internal/server/service.go`; `golang.org/x/crypto/acme/autocert` |
| What's cached without being asked | <https://developers.cloudflare.com/cache/concepts/default-cache-behavior/> |
| Browser Cache TTL | <https://developers.cloudflare.com/cache/how-to/edge-browser-cache-ttl/> |
| Compression | <https://developers.cloudflare.com/speed/optimization/content/compression/>, <https://developers.cloudflare.com/rules/compression-rules/> |
| Upload size | <https://developers.cloudflare.com/support/troubleshooting/http-status-codes/4xx-client-error/error-413/> |
| Timeouts | <https://developers.cloudflare.com/fundamentals/reference/connection-limits/> |
| WebSockets | <https://developers.cloudflare.com/network/websockets/> |
| Early Hints | <https://developers.cloudflare.com/cache/advanced-configuration/early-hints/> |
| Speed Brain | <https://developers.cloudflare.com/speed/optimization/content/speed-brain/> |
| What works with a Content Security Policy | <https://developers.cloudflare.com/fundamentals/reference/policies-compliances/content-security-policies/> |
| Allowing Cloudflare's addresses, and what that doesn't prove | <https://developers.cloudflare.com/fundamentals/concepts/cloudflare-ip-addresses/> |
| Docker and `ufw`; IPv6 to an IPv4-only network | <https://docs.docker.com/engine/network/packet-filtering-firewalls/>, <https://docs.docker.com/engine/network/port-publishing/> |

**Not tried, only read:** a real certificate renewal behind the proxy;
Cloudflare compressing again what Thruster has compressed; the IPv6 way round
the rate limits on a real server. The checks above cover the first two.
