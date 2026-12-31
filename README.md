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

The plan is to turn this list into a living map of your machine: services are buildings,
traffic is roads and crashes are fires. For now it is a plain list.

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
```

| Command | Result |
|---|---|
| `port-city` | Lists every listening TCP port |
| `port-city 3000` | Shows only port 3000 |
| `port-city --json` | Prints JSON instead of a table |
| `port-city --help` | Prints the usage |

Exit codes: `0` on success, `1` if nothing is listening on the port you asked for, and `2`
for a bad argument.

## How it works

Port City reads `lsof` for listening ports and working directories, and `ps` for process
names and uptimes. It only reads: it changes nothing and makes no network requests.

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
- [ ] The city view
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
| `install.sh` | Builds and installs the command |
| `*_tests.blood` | Tests |

## License

[MIT](LICENSE)
