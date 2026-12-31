<img src="icon.svg" alt="" width="96">

# Port City

See what is listening on your machine, who is using it, and which repo it runs from.

```
$ port-city
PORT  PROCESS                PID      UPTIME       ADDRESS           USED BY                REPO
80    nginx: worker process  563 +3   05-04:47:43  127.0.0.1         -                      -
3000  node                   4878     12:08        *                 -                      /code/web-shop
5432  postgres               865      05-04:47:35  [::1], 127.0.0.1  node (web-shop), psql  -
8000  Python                 5120     01:15:40     127.0.0.1         node (web-shop)        /code/api
```

`port-city serve` draws the same data as a city in your browser: services are buildings and
open connections are roads. The plan is for it to show crashes too, as fires.

## Requirements

- macOS on Apple silicon. Windows is planned.
- [Blood](https://github.com/anomalyco/blood) 0.0.28 and Clang 16 or newer, to build it.
  Blood is pre-alpha, so other versions may not compile this code.

## Install

```sh
git clone https://github.com/fearhunt/port-city.git
cd port-city
./install.sh
```

This builds `port-city` and puts it in `~/.local/bin`, without `sudo`. If that directory is
not on your `PATH`, the script prints the line to add. Then run `port-city` from anywhere.

- **Install somewhere else:** `BIN_DIR=/some/directory ./install.sh`
- **Update:** `git pull && ./install.sh`
- **Uninstall:** `rm ~/.local/bin/port-city`

## Usage

```
port-city [PORT] [--json]
port-city serve [--port N] [--no-open]
```

| Command | Result |
|---|---|
| `port-city` | Lists every listening TCP port |
| `port-city 3000` | Shows only port 3000 |
| `port-city --json` | Prints JSON instead of a table |
| `port-city serve` | Serves the city view and opens it in your browser |
| `port-city --help` | Prints the usage |

Exit codes: `0` on success, `1` if nothing is listening on the port you asked for or `serve`
cannot start, and `2` for a bad argument.

## City view

`port-city serve` runs until you press Ctrl-C. It listens on `http://127.0.0.1:7717/`;
`--port N` picks another port, and `--no-open` leaves the browser alone.

- **Districts** are one per repo, one for databases (by process name), and one for the
  system: everything else without a repo. Clients that are not services and run outside a
  repo stand in a visitors district.
- **Buildings** are services. Each floor is one process sharing the port, up to 8. Lit
  windows are open connections, until all are lit.
- **Roads** join a client to a service it has open connections to. Wider means more
  connections; the moving dots are decoration, not a measure of traffic.
- **Click a building**, or focus it and press Enter, for its details.

The page asks for new data every 2 seconds while its tab is visible. Drag or use the arrow
keys to move; pinch on a trackpad or use `+` and `-` to zoom. Port City is itself a service, so it
appears in its own city.

## How it works

Port City reads `lsof` for listening ports and working directories, and `ps` for process
names and uptimes. It only reads: it changes nothing and sends nothing off your machine.
Only `serve` uses the network, and only on loopback:

- It listens on `127.0.0.1`, never on other interfaces.
- It answers `GET /` and `GET /api/services` (the same JSON as `--json`), and nothing else.
- It refuses requests whose `Host` is not `127.0.0.1` or `localhost` with its port, and sends
  no CORS headers, so other web pages cannot read your data.
- The page loads nothing from elsewhere.

There is no password: other programs and users on the same machine can read it while it runs.

- **Repo** is the nearest directory with a `.git`, at or above the process's working
  directory. Homebrew's own checkout is ignored, so the services it installs show `-`.
- **`563 +3`** means pid 563 and three more processes with the same name share the port.
- **Used by** lists the processes on this machine with an open TCP connection to the service
  at that moment, and the repo each runs from. Unix sockets, which local database clients
  often use, are not seen. `--json` adds pids and connection counts.
- **Other users' processes** only appear when you run it with `sudo`.
- **UDP** is not listed.

## Roadmap

- [x] Ports, owners and repos
- [x] Connections between services
- [x] The city view
- [ ] Crash detection
- [ ] Logs and restart for each service
- [ ] Windows

## Development

```sh
blood check
blood lint
blood test
```

| File | Contents |
|---|---|
| `main.blood` | Command line |
| `services.blood` | Finds services and parses `lsof` and `ps` |
| `roads.blood` | Matches open connections to services |
| `table.blood` | Table output |
| `server.blood` | The local web server behind `serve` |
| `page.blood` | The city view: one HTML page, held in a string |
| `icon.svg` | The icon; a copy is inlined in `page.blood` as the favicon |
| `install.sh` | Builds and installs the command |
| `*_tests.blood` | Tests |

## License

[MIT](LICENSE)
