# just-train

Send a workout from your app to your Garmin watch, then follow it there.

Open **just-train** on the watch: it fetches the next workout from your server and shows it, ready to go. Press
start and the watch walks you through every set and rest. It counts down timed sets, vibrates when a rest ends,
and lets you enter the reps you did. Your heart rate is recorded as a Garmin activity, and the reps go back to
your server.

> **Status: in development.** Built for the original Garmin **Venu**. Nothing to install yet: see the
> [issues](https://github.com/alexis-massa/just-train/issues).

## Works with any server

just-train is not tied to one app. Anything that serves the small JSON format in
[docs/FORMAT.md](docs/FORMAT.md) can send workouts to it: your own app, a script, a static file.
The first server is FitTracker, the author's own training app.

On the phone you set two things in the app's settings: the **server** URL and a **token**.

## Supported watches

| Watch       | Status         |
|-------------|----------------|
| Venu (2019) | In development |

## For developers

See [docs/DEVELOPMENT.md](docs/DEVELOPMENT.md) to install the SDK, build, test and run the app, and
[docs/FORMAT.md](docs/FORMAT.md) for the format.

## License

[MIT](LICENSE)
