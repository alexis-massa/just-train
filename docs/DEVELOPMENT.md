# Development

just-train is a [Connect IQ](https://developer.garmin.com/connect-iq/) device app written in Monkey C.

## 1. Install the SDK (Linux)

These steps target Ubuntu/Debian. Windows and macOS work the same way with the matching downloads.

### Java

The Monkey C compiler needs Java 17 or newer:

```bash
sudo apt install openjdk-17-jre
java -version
```

### Connect IQ SDK Manager

1. You need a free Garmin account.
2. Download the **SDK Manager for Linux** from <https://developer.garmin.com/connect-iq/sdk/>.
3. Unzip it somewhere permanent, for example `~/garmin/sdkmanager`, and run it:

   ```bash
   ~/garmin/sdkmanager/bin/sdkmanager
   ```

4. Sign in. In the **SDK** tab download the latest SDK and click **Use as Active SDK**.
5. In the **Devices** tab download **Venu**.

The SDK lands in `~/.Garmin/ConnectIQ/Sdks/` and device files in `~/.Garmin/ConnectIQ/Devices/`.

If the SDK Manager or the simulator does not start, a system library is usually missing. Run the binary from a terminal and install the library named in the error (often a `libwebkit2gtk` or `libusb` package).

### Put the SDK on your PATH

The active SDK's path is written to `~/.Garmin/ConnectIQ/current-sdk.cfg`. Add this to `~/.bashrc`:

```bash
export PATH="$PATH:$(cat ~/.Garmin/ConnectIQ/current-sdk.cfg)bin"
```

Open a new terminal and check:

```bash
monkeyc --version
```

### VS Code (optional)

Install the **Monkey C** extension (`garmin.monkey-c`), then run **Monkey C: Verify Installation** from the command palette.

## 2. Developer key

Every build is signed with your own private key. Create it once:

```bash
mkdir -p ~/garmin
openssl genrsa -out ~/garmin/developer_key.pem 4096
openssl pkcs8 -topk8 -inform PEM -outform DER -in ~/garmin/developer_key.pem -out ~/garmin/developer_key.der -nocrypt
```

On a second computer, copy `~/garmin/developer_key.der` over (USB stick, password manager) instead of making a new key. Builds signed with different keys install as different apps.

**Never commit the key.** `.gitignore` already excludes `*.der` and `*.pem`.

## 3. Build, test, run

Build for the Venu:

```bash
monkeyc -d venu -f monkey.jungle -y ~/garmin/developer_key.der -o bin/just-train.prg -l 3
```

`-l 3` turns on strict type checking, the same level CI uses.

Run the unit tests in the simulator:

```bash
monkeyc -d venu -f monkey.jungle -y ~/garmin/developer_key.der -o bin/test.prg -l 3 --unit-test
connectiq &
monkeydo bin/test.prg venu /t
```

Or run the tests without installing the SDK, using the same community image as CI ([matco/connectiq-tester](https://github.com/matco/connectiq-tester)):

```bash
docker run --rm -v "$PWD":/app -w /app ghcr.io/matco/connectiq-tester:latest venu
```

Run the app in the simulator:

```bash
connectiq &
monkeydo bin/just-train.prg venu
```

Releases: publish a GitHub release and the `Release` workflow attaches `just-train.prg` to it.

Install on a real watch: copy `bin/just-train.prg` to `GARMIN/APPS` on the watch.

## Settings while developing

The app reads `server` and `token` (see [FORMAT.md](FORMAT.md)). In the simulator set them from the
**File** menu → **Edit Persistent Storage** → **Edit Application.Properties data**, then restart the app.

A `.prg` copied to `GARMIN/APPS` gets **no settings page** in the Garmin Connect phone app: Garmin only shows
settings for apps installed from the Connect IQ Store, beta apps included (see the distribution issue). Until
then, to try it on a watch, put your values as the defaults in `resources/settings/properties.xml`, build,
and **do not commit them**.

## Project layout

| Path | What |
|------|------|
| `source/JustTrainApp.mc` | App entry |
| `source/ReadyView.mc` | First screen: the next workout, ready to start |
| `source/Ready.mc` | What that screen shows for each server answer, and the saved copy |
| `source/Api.mc` | Settings and the web requests |
| `source/Keys.mc` | `Application.Storage` keys |
| `source/Run.mc` | `startWorkout`, `finishWorkout`, the run state `$.run` and the Garmin recording |
| `source/RunView.mc` | Run screens and the BACK menu |
| `source/Free.mc` | `startFree` and the free session `$.free`: a Garmin recording without a workout |
| `source/FreeView.mc` | The free session screen and its BACK menu |
| `source/RingView.mc` | Ring-of-digits reps editor |
| `source/SummaryView.mc` | Summary and "How hard?" at the end |
| `source/Pending.mc` | Results waiting to be sent |
| `source/Runner.mc` | The clock and log of a running workout |
| `source/RingInput.mc` | The editor's number and tap zones |
| `source/Result.mc` | The result sent back |
| `source/Format.mc` | Small text helpers (`formatDuration`, `setText`, `cut`, `drawLine`) |
| `source/Workout.mc` | Parses and checks a workout from the server |
| `resources/settings/` | The `server` and `token` settings |
| `tests/` | Unit tests (`(:test)` functions, stripped from release builds) |
| `docs/FORMAT.md` | The workout and result format: the contract with servers |

## Conventions

- Keep logic that needs no screen (parsing, the step runner, the result) in plain modules with `(:test)`
  functions; views only draw and forward input.
- Strict typing (`-l 3`) must pass: CI builds with it.
- Time comes from `System.getTimer()` (ms since boot) for countdowns, and `Time.now()` only for the result's
  timestamps.

## Known platform limits (original Venu, API 3.3)

- Two buttons: top-right is START (`KEY_ENTER` in `onKey`), bottom-right is BACK (`onBack`; holding it may send `onMenu`: check on the watch).
  The rest is touch (`onTap`, swipes).
- `Activity.SPORT_TRAINING` (10) with `SUB_SPORT_STRENGTH_TRAINING` (20) or `SUB_SPORT_CARDIO_TRAINING` (26)
  exist at this API level.
- The session `:name` shows as the Garmin Connect title only with the "Location & Device Activity Name"
  display preference. Max 15 characters.
- Web requests go through the Garmin Connect phone app over Bluetooth: HTTPS only, and a JSON response
  costs about 2-3× its size in memory once parsed (about 450 bytes of heap per step).
- `Application.Storage.setValue` of the saved workout copy runs out of memory (a crash, not an exception) at
  about 600 steps / 55 KB in the simulator: hence the 300 steps / 32 KB limit.
