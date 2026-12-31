<img src="icon.svg" alt="" width="96">

# Port City

Your machine as a living city. See what is listening on it, who is using it, which repo it
runs from, and what just crashed.

<picture>
  <source media="(prefers-color-scheme: dark)" srcset="docs/city-dark.png">
  <img src="docs/city-light.png" alt="An isometric city. Each repo is a coloured district with its services as buildings, joined by roads. One building is on fire and another is boarded up.">
</picture>

- **Services are buildings**, grouped into a district for each repo.
- **Open connections are roads**, and busy services glow.
- **Crashes are fires**, with an optional notification.
- **Antennas** mark services that other devices can reach.
- **Boarded-up buildings** are dev servers nobody has used for a day.

It all stays on your machine: no account, no telemetry, and the page loads nothing from the
internet.

### See why something crashed, and start it again

<picture>
  <source media="(prefers-color-scheme: dark)" srcset="docs/fire-dark.png">
  <img src="docs/fire-light.png" alt="Details of a burning building: it exited with code 1, with its last CPU, memory and folder, and a command to copy that starts it again.">
</picture>

### Look back at the last 7 days

<picture>
  <source media="(prefers-color-scheme: dark)" srcset="docs/history-dark.png">
  <img src="docs/history-light.png" alt="A history panel listing when each service started, stopped or crashed, grouped by day.">
</picture>

### Or stay in the terminal

```
$ port-city
PORT  PROCESS                PID     UPTIME       CPU  MEMORY  ADDRESS           USED BY                REPO
80    nginx: worker process  563 +3  05-04:47:43  0%   4 MB    127.0.0.1         -                      -
3000  node                   4878    12:08        34%  212 MB  *                 -                      /code/web-shop
5432  postgres               865     05-04:47:35  1%   38 MB   [::1], 127.0.0.1  node (web-shop), psql  -
8000  Python                 5120    01:15:40     2%   64 MB   127.0.0.1         node (web-shop)        /code/api
```

The pictures show invented services.

## Requirements

- macOS on Apple silicon. Linux and Windows are planned for later.
- [Blood](https://github.com/anomalyco/blood) 0.0.28 and Clang 16 or newer, to build it.
  The build downloads Blood's own `pty` package. Blood is pre-alpha, so other versions may not compile this code.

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
- **Uninstall:** `port-city service uninstall`, then `rm ~/.local/bin/port-city`. To remove the
  [history](#history) too: `rm -r ~/Library/Application\ Support/port-city`

## Usage

```
port-city [PORT] [--json]
port-city serve [--port N] [--no-open] [--notify]
port-city run COMMAND [ARGS...]
port-city service install [--port N] [--no-notify]
port-city service uninstall
```

| Command | Result |
|---|---|
| `port-city` | Lists every listening TCP port |
| `port-city 3000` | Shows only port 3000 |
| `port-city --json` | Prints JSON instead of a table |
| `port-city serve` | Serves the city view and opens it in your browser |
| `port-city run npm run dev` | Runs a command as usual and keeps its output, for [logs](#logs) |
| `port-city service install` | Keeps the city running in the background |
| `port-city service uninstall` | Stops that |
| `port-city --help` | Prints the usage |

Exit codes: `0` on success, `1` if nothing is listening on the port you asked for or `serve`
or `service` fails, and `2` for a bad argument. `run` exits with the code of its command.

## City view

`port-city serve` runs until you press Ctrl-C. It listens on `http://127.0.0.1:7717/`;
`--port N` picks another port, `--no-open` leaves the browser alone, and `--notify` shows a
notification when a service crashes.

- **Districts** are one per repo, one for databases (by process name), and one for the
  system: everything else without a repo. Clients that are not services and run outside a
  repo stand in a visitors district.
- **Buildings** are services. Each floor is one process sharing the port, up to 8. Lit
  windows are open connections, until all are lit.
- **Roads** join a client to a service it has open connections to. Wider means more
  connections; the moving dots are decoration, not a measure of traffic.
- **Glow** is CPU in use. The label shows the number from 10% up.
- **An antenna** marks a service that accepts connections from other devices, not just this
  one.
- **Fires** are services that crashed. A fire burns for a day, until something listens on the
  port again, or until you put it out from the building's details.
- **Boarded-up buildings** are forgotten servers: run from a repo, not a database, and with no
  connections seen for a day or more. Time when Port City is not running does not count. It looks every
  10 seconds (2 while the page is open), so it misses very short visits.
- **Click a building**, or focus it and press Enter, for its details.

The page asks for new data every 2 seconds while its tab is visible. Drag or use the arrow
keys to move; pinch on a trackpad or use `+` and `-` to zoom. Port City is itself a service, so it
appears in its own city.

## Starting a service again

The details of a service run from a repo have a "Show command" button. It gives you a line to
paste into your terminal, such as `cd /code/web-shop && npm run dev`, also after a crash.

Port City works this out from the running processes. When a task runner such as `npm`, `pnpm`,
`make` or `cargo` started the service, you get that command; otherwise the service's own.
Environment variables you had set in the terminal are not included. Some programs hide their
arguments, and then there is no command to show.

Commands can contain passwords, so they are fetched only when you press the button, and kept in
memory, never in a file.

## Logs

The details of a service that writes to a log file have a "Show logs" button, also after a
crash. It shows the last lines, up to 200 from the last 64 KB, with the file's path, a Refresh
button and a choice of files if there are several. It does not refresh by itself. "Hide logs"
puts them away.

The files are those the service has open for writing: where its standard output and error go,
if that is a file, and others named `*.log`, `*.err` or `*.out`. Port City asks `lsof`
for new services and again every 30 seconds, and remembers the names for after a crash.

A dev server usually writes only to its terminal. Put `port-city run` in front of the command to
see its output here too:

```sh
port-city run npm run dev
```

The program still gets a real terminal, so colours, typing and Ctrl-C work as before. Only
Ctrl-Z does nothing. A copy of the output goes to a file in
`~/Library/Application Support/port-city/runs` that only your user can read: up to the last
5 MB of each run, deleted 7 days after its last output, once Port City runs again. Programs
started without `run` are never recorded.

Logs can hold passwords and tokens, and so can what `run` keeps. A file is read only when you
press the button, and showing it makes no further copy. Terminal colours and other control characters are
removed. While `serve` runs, any program or user on this machine can ask it for these lines,
also for files they could not open themselves.

## History

The History button lists what started, stopped and crashed in the last 7 days. "Port City
started watching" marks a gap: nothing is known about the time just before it. Services on
ports from 49152 up outside a repo are left out, because they are mostly apps' own helpers.

`serve` keeps this in `~/Library/Application Support/port-city/history.json`, which only your
user can read: the time, port, process name, repo path and reason of each event, and when each
service was last used. If two copies of `serve` run, only the first saves. To clear the
history, stop Port City and delete that directory.

## Crashes

While `serve` runs, macOS tells it how each service it has seen ends:

| How the process ended | Shown as |
|---|---|
| An error exit code, or a signal such as a segmentation fault or abort | Fire |
| Exit code 0, Ctrl-C, `kill`, `kill -9`, or exit code 129, 130, 137 or 143 | Stopped: the building sinks |

It looks for new services every 10 seconds, or every 2 while the page is open, so it can miss
one that starts and crashes in between. If several processes share a port, there is no fire
while one of them still serves it. Crashes of other users' processes are not seen, and fires
go out when `serve` stops; the history keeps the crash.

To catch crashes while no page is open, and be notified of them, run it in the background:

```sh
port-city service install
```

This adds a launchd job for your user only, in
`~/Library/LaunchAgents/local.port-city.plist`. It starts now and whenever you log in, and
logs errors to `~/Library/Logs/port-city.log`. `port-city serve` then just opens the page.

You get one notification per crash, such as "web-shop on port 3000 crashed", if the service is
still down after a few seconds. More crashes on the same port within 10 minutes are not
announced again, nor are crashes on ports from 49152 up outside a repo, which are mostly apps'
own helper processes. They still burn in the city. macOS lists these notifications under
Script Editor, and that is where to allow or silence them. `--no-notify` turns them off: run
`service install` again to change it.

## How it works

Port City reads `lsof` for listening ports and working directories, and `ps` for process
names, uptimes, CPU and memory. It sends nothing off your machine, and writes no files except the
[history](#history), and the launchd job you ask for with `service install` with its log.
Only `serve` uses the network, and only on loopback:

- It listens on `127.0.0.1`, never on other interfaces.
- It answers `GET /`, `GET /api/services` (the same JSON as `--json`) and `GET /api/city` (the
  same with fires and forgotten servers) and `GET /api/history` and
  `GET /api/launch/PID` (a start command), `GET /api/logs/PID` (a service's log files) and
  `GET /api/logs/PID/INDEX` (the end of one of them), and nothing else. A request never names a
  file: only a process id and a place in the list Port City made itself.
- It refuses requests whose `Host` is not `127.0.0.1` or `localhost` with its port, and sends
  no CORS headers, so other web pages cannot read your data.
- The page loads nothing from elsewhere.

There is no password: other programs and users on the same machine can read it while it runs.

- **Repo** is the nearest directory with a `.git`, at or above the process's working
  directory. Homebrew's own checkout is ignored, so the services it installs show `-`.
- **`563 +3`** means pid 563 and three more processes with the same name share the port.
- **CPU and memory** are what `ps` reports for the processes that listen on the port, added up.
  100% is one core, averaged over up to a minute. Memory that processes share counts for each,
  and helper processes that do not listen themselves are left out.
- **Address** `*` means every network interface: other devices can connect, unless a firewall
  stops them. `--json` says so as `network`.
- **Used by** lists the processes on this machine with an open TCP connection to the service
  at that moment, and the repo each runs from. Unix sockets, which local database clients
  often use, are not seen. `--json` adds pids and connection counts.
- **Other users' processes** only appear when you run it with `sudo`.
- **UDP** is not listed.

## Roadmap

Done:

- [x] Ports, owners and repos
- [x] Connections between services
- [x] The city view
- [x] Crash detection
- [x] Live metrics: CPU and memory for each service
- [x] Network marker: which services accept connections from other devices
- [x] Crash notifications
- [x] Forgotten servers: those with nobody connected for a day or more
- [x] City history: what started, stopped and crashed
- [x] Copy a service's folder and start command, to restart it yourself
- [x] Logs for services that write to a file
- [x] Logs for dev servers, with `port-city run`

Later:

- [ ] A restart button for each service
- [ ] Linux
- [ ] Windows
- [ ] Ready-made downloads, so that installing does not need Blood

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
| `fires.blood` | Watches how services end, and keeps the fires |
| `alerts.blood` | Decides which crashes to announce, and shows the notification |
| `idle.blood` | Remembers when each service was last used |
| `history.blood` | Records what started, stopped and crashed, and saves it |
| `launch.blood` | Works out how a service was started |
| `run.blood` | Runs a command in a terminal of its own and keeps its output |
| `logs.blood` | Finds services' log files and reads the end of one |
| `background.blood` | The launchd job behind `service` |
| `page.blood` | The city view: one HTML page, held in a string |
| `docs/` | The pictures above |
| `icon.svg` | The icon; a copy is inlined in `page.blood` as the favicon |
| `install.sh` | Builds and installs the command |
| `*_tests.blood` | Tests |

## License

[MIT](LICENSE)
