# Changelog

All notable changes to this project will be documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.1.0/),
and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [Unreleased]

### Changed

- Change review ratings from a 5-point scale to a 10-point scale and double existing scores
- Show Nioh as the currently playing game
- Paginate reviews ten per page while retaining type, search, and sort selections
- Add First and Last review page links and remove the extra separator below the pager
- Audit gems with bundler-audit in CI (`scan_gems` job, `bin/bundler-audit`)

### Security

- Upgrade the image's ca-certificates to drop the compromised eMudhra and Sectigo AAA chains
- Rebuild Thruster's binary from source with Go 1.27.3 (GO-2026-6809 and net/http fixes)
- Apply Debian bookworm security updates to all image packages, since the Ruby base tag is no longer rebuilt
- Upgrade Ruby to 3.4.11 (bookworm base) for the zlib 3.2.3 (CVE-2026-27820) and resolv 0.7.2 (CVE-2025-24294, CVE-2026-80212) default gem fixes, and align `.ruby-version` with the image
- Upgrade Ruby to 3.4.13 for Ruby2Shell (CVE-2026-132825, a pre-auth heap overflow in string case conversion) and the six regexp/string flaws fixed with it

## [0.1.50] - 2026-12-30

### Changed

- Bump rubocop-erb from 0.8.2 to 0.11.0
- Bump sqlite3 from 2.10.2 to 2.12.0
- Bump thruster from 0.1.29 to 0.1.30
- Bump json from 3.3.1 to 3.3.2
- Bump puma from 8.2.0 to 8.2.1

## [0.1.49] - 2026-12-25

### Changed

- Bump debug from 1.13.2 to 1.13.3

## [0.1.48] - 2026-12-22

### Changed

- Bump kamal from 2.12.0 to 2.13.0

### Security

- Bump rubyzip from 3.7.0 to 3.9.0 (GHSA-52ff-mjh2-chm5, GHSA-8r6w-687c-6m4x, GHSA-fmhr-2h97-2qjq)

## [0.1.47] - 2026-12-21

### Changed

- Bump debug from 1.11.2 to 1.13.2
- Bump json from 3.3.0 to 3.3.1

## [0.1.46] - 2026-12-18

### Changed

- Bump thruster from 0.1.28 to 0.1.29

## [0.1.45] - 2026-12-16

### Changed

- Bump bootsnap from 1.26.2 to 1.27.0

## [0.1.44] - 2026-12-15

### Changed

- Bump json from 3.2.0 to 3.3.0

## [0.1.43] - 2026-12-14

### Changed

- Bump rss from 0.3.3 to 0.3.4
- Bump debug from 1.11.1 to 1.11.2
- Bump selenium-webdriver from 4.54.0 to 4.55.0
- Bump puma from 8.1.4 to 8.2.0

## [0.1.42] - 2026-12-07

### Security

- Stop subscription bombing: the subscribe form needs a signed proof token that its JavaScript fetches (rejected when missing, forged, used under 2 s after issue, or older than 2 h), plus a honeypot field
- Send each unconfirmed address at most one confirmation email per 24 hours, cap confirmation emails at 10 per hour and 30 per day, and rate-limit signups to 5 per hour per IPv4 address or IPv6 /64
- Give the same notice for new, pending, and already-subscribed addresses so the form can't enumerate subscribers
- Confirm subscriptions with a button (POST) on the confirmation page so mail scanners that prefetch links can't confirm addresses
- Purge unconfirmed signups older than 48 hours hourly

### Added

- One-click `List-Unsubscribe` / `List-Unsubscribe-Post` headers (RFC 8058) on new post and review emails
- Mail links use https

## [0.1.41] - 2026-12-04

### Changed

- Bump puma from 8.1.3 to 8.1.4

## [0.1.40] - 2026-11-30

### Changed

- Bump json from 3.1.0 to 3.2.0
- Bump puma from 8.1.2 to 8.1.3

## [0.1.39] - 2026-11-26

### Changed

- Bump bootsnap from 1.26.1 to 1.26.2
- Bump brakeman from 8.1.0 to 8.1.1

## [0.1.38] - 2026-11-23

### Changed

- Bump rubocop-erb from 0.7.2 to 0.8.2 (pin widened to `~> 0.8`; herb 0.7.1 to 0.11.2)

## [0.1.37] - 2026-11-23

### Changed

- Bump selenium-webdriver from 4.52.0 to 4.54.0

## [0.1.36] - 2026-11-20

### Changed

- Bump thruster from 0.1.27 to 0.1.28
- Bump puma from 8.1.1 to 8.1.2

## [0.1.35] - 2026-11-16

### Changed

- Bump puma from 8.0.2 to 8.1.1

## [0.1.34] - 2026-11-13

### Changed

- Bump addressable from 2.9.0 to 2.9.2

## [0.1.33] - 2026-11-13

### Changed

- Bump msgpack from 1.8.5 to 1.8.7

## [0.1.32] - 2026-11-10

### Changed

- Bump rack from 3.2.6 to 3.2.8

## [0.1.31] - 2026-11-09

### Changed

- Bump solid_queue from 1.7.0 to 1.7.2
- Bump rails from 8.1.4 to 8.1.4.1 (with nokogiri 1.19.7, loofah 2.25.3, rails-html-sanitizer 1.7.2)

## [0.1.30] - 2026-11-02

### Changed

- Bump selenium-webdriver from 4.51.0 to 4.52.0

## [0.1.29] - 2026-10-30

### Changed

- Bump crass from 1.0.7 to 1.0.8

## [0.1.28] - 2026-10-30

### Changed

- Bump sqlite3 from 2.10.1 to 2.10.2
- Bump bootsnap from 1.26.0 to 1.26.1

## [0.1.27] - 2026-10-23

### Changed

- Bump sqlite3 from 2.10.0 to 2.10.1

## [0.1.26] - 2026-10-19

### Changed

- Bump json from 3.0.2 to 3.1.0
- Bump sqlite3 from 2.9.6 to 2.10.0

## [0.1.25] - 2026-10-14

### Changed

- Bump selenium-webdriver from 4.50.0 to 4.51.0

## [0.1.24] - 2026-10-12

### Changed

- Bump thruster from 0.1.26 to 0.1.27

## [0.1.23] - 2026-10-09

### Changed

- Bump rubocop-erb from 0.7.1 to 0.7.2

## [0.1.22] - 2026-10-05

### Changed

- Bump brakeman from 8.0.6 to 8.1.0
- Bump selenium-webdriver from 4.49.0 to 4.50.0

## [0.1.21] - 2026-09-30

### Added

- Make the deploy health gate replay the session cookie the app issues on `/session/new`, so a release that breaks cookie decoding rolls back even though `/up` stays healthy

### Changed

- Bump json from 2.21.2 to 3.0.2 (Rails 8.1.4 decodes cookies with json 3; the json 2 pin is removed)

## [0.1.20] - 2026-09-28

### Changed

- Bump rails from 8.1.3.1 to 8.1.4
- Bump solid_cable from 4.0.2 to 4.1.0

## [0.1.19] - 2026-09-26

### Changed

- Bump rubyzip from 3.2.1 to 3.7.0

## [0.1.18] - 2026-09-25

### Fixed

- Pin json to 2.21.2: json 3.0.2 broke ActiveSupport 8.1.3.1 JSON decoding, so every request carrying a session cookie (sign-in, admin, returning visitors) returned 500 and Solid Queue could not start

## [0.1.17] - 2026-09-25

### Changed

- Bump addressable from 2.8.7 to 2.9.0
- Bump websocket-driver from 0.8.0 to 0.8.2

## [0.1.16] - 2026-09-25

### Changed

- Bump mail from 2.9.0 to 2.9.1
- Bump msgpack from 1.8.0 to 1.8.5
- Bump json from 2.21.1 to 3.0.2 (also bump rubocop 1.80.2 → 1.91.0, rubocop-ast 1.46.0 → 1.50.0, prism 1.6.0 → 1.9.0 to lift rubocop's `json ~> 2.3` pin)
- Bump action_text-trix from 2.1.15 to 2.1.19
- Bump net-imap from 0.5.12 to 0.6.7

## [0.1.15] - 2026-09-14

### Changed

- Bump selenium-webdriver from 4.48.0 to 4.49.0

## [0.1.14] - 2026-09-08

### Changed

- Bump bootsnap from 1.25.0 to 1.26.0

## [0.1.13] - 2026-08-31

### Changed

- Bump selenium-webdriver from 4.47.0 to 4.48.0

## [0.1.12] - 2026-08-28

### Changed

- Bump thruster from 0.1.25 to 0.1.26

## [0.1.11] - 2026-08-25

### Changed

- Bump solid_queue from 1.6.0 to 1.7.0

## [0.1.10] - 2026-08-18

### Changed

- Bump sqlite3 from 2.9.5 to 2.9.6
- Bump brakeman from 8.0.5 to 8.0.6
- Bump thruster from 0.1.23 to 0.1.25

## [0.1.9] - 2026-08-14

### Changed

- Bump selenium-webdriver from 4.46.0 to 4.47.0

## [0.1.8] - 2026-08-13

### Changed

- Bump bootsnap from 1.24.6 to 1.25.0

## [0.1.7] - 2026-07-31

### Changed

- Bump rails from 8.1.3 to 8.1.3.1
- Bump solid_queue from 1.5.0 to 1.6.0

## [0.1.6] - 2026-07-20

### Changed

- Bump solid_cable from 4.0.0 to 4.0.2
- Bump thruster from 0.1.22 to 0.1.23
- Bump selenium-webdriver from 4.45.0 to 4.46.0

## [0.1.5] - 2026-06-30

### Changed

- Bump thruster from 0.1.21 to 0.1.22

## [0.1.4] - 2026-06-19

### Changed

- Bump kamal from 2.11.0 to 2.12.0

## [0.1.3] - 2026-06-16

### Changed

- Bump selenium-webdriver from 4.44.0 to 4.45.0

## [0.1.2] - 2026-06-15

### Changed

- Bump brakeman from 8.0.4 to 8.0.5

## [0.1.1] - 2026-06-12

### Changed

- Bump solid_queue from 1.2.4 to 1.4.0

## [0.1.0] - 2026-06-12

### Changed

- Bump web-console from 4.2.1 to 4.3.0
- Bump rails from 8.1.1 to 8.1.3
- Bump solid_cable from 3.0.12 to 4.0.0
- Bump jbuilder from 2.14.1 to 2.15.1
- Bump turbo-rails from 2.0.20 to 2.0.23
- Bump propshaft from 1.3.1 to 1.3.2
- Bump puma from 7.1.0 to 8.0.2
- Bump rubocop-erb from 0.7.0 to 0.7.1
