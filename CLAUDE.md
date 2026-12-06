# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## About this repo

This is a fork of [xHasKx/luamqtt](https://github.com/xHasKx/luamqtt) — a pure-Lua MQTT v3.1.1 and v5.0 client library. The fork fixes async issues and is published to LuaRocks as `luamqttt` (triple t). The `main` branch is the release branch; `master` tracks upstream.

## Running tests

Install dependencies first (once):

```sh
luarocks install busted
luarocks install luacov
luarocks install luasocket
luarocks install luasec
luarocks install copas
luarocks install lualogging
luarocks install ansicolors
```

Run all tests:

```sh
busted
```

Run a single spec file:

```sh
busted tests/spec/06-mqtt-client_spec.lua
```

Run with coverage:

```sh
busted --coverage && luacov
```

Run linting:

```sh
./tests/run-luacheck.sh
```

Run tests across all supported Lua versions (requires hererocks):

```sh
./tests/run-for-all-lua-versions.sh
```

## Architecture

### Core modules (`mqtt/`)

- **`mqtt/init.lua`** — Public API entry point. Exposes `mqtt.client()`, `mqtt.run_ioloop()`, topic validation helpers (`validate_subscribe_topic`, `validate_publish_topic`, `compile_topic_pattern`, `topic_match`).
- **`mqtt/client.lua`** — `Client` class. Handles connection lifecycle, subscriptions, publishing, keepalive/PINGREQ, reconnect logic, and packet dispatch. This is the main implementation file.
- **`mqtt/ioloop.lua`** — `Ioloop` class. Built-in event loop for LuaSocket environments; runs multiple MQTT clients in a single OS thread with sleep-based polling.
- **`mqtt/const.lua`** — Version constants (`v311 = 4`, `v50 = 5`, `_VERSION`). Version bumps start here.
- **`mqtt/protocol.lua`**, **`mqtt/protocol4.lua`**, **`mqtt/protocol5.lua`** — Packet encode/decode for MQTT v3.1.1 and v5.0.
- **`mqtt/log.lua`** — Logging shim: returns LuaLogging's default logger if already loaded, otherwise a no-op stub. Load `lualogging` before `mqtt` to get real log output.

### Connector layer (`mqtt/connector/`)

Connectors abstract the socket implementation. Auto-detection via `mqtt/loop/detect.lua` checks:
1. `ngx` global present → nginx connector
2. `copas` already loaded → copas connector
3. LuaSocket available → luasocket connector (blocking)

Load Copas **before** requiring `mqtt` to ensure the copas connector is selected.

### Loop layer (`mqtt/loop/`)

Mirrors the connector layer. `mqtt/loop/detect.lua` detects the environment; `mqtt/loop/init.lua` returns the correct loop adapter. Loop adapters (`copas.lua`, `nginx.lua`, `ioloop.lua`) wrap client management for each scheduler.

## Release checklist

1. Bump `_VERSION` in `mqtt/const.lua`
2. Update version in `openwrt/Makefile` and `openwrt/make-package-without-openwrt-sources.sh`
3. Copy `luamqtt-scm-1.rockspec` → `rockspecs/luamqtt-X.Y.Z-1.rockspec` and update `package_version`
4. Run luacheck, markdownlint, and all-versions test suite
5. Commit and tag as `tX.Y.Z` (use `t` prefix, not `v`)
6. Push + upload to LuaRocks: `luarocks upload ./rockspecs/luamqtt-X.Y.Z-1.rockspec --api-key=...`
