# just-train

Send a workout from your app to your Garmin watch, then follow it there.

Open **just-train** on the watch: it fetches the next workout from your server and shows it, ready to go. Press
start and the watch walks you through every set and rest. It counts down timed sets, vibrates when a rest ends,
and lets you enter the reps you did. Your heart rate is recorded as a Garmin activity, and the reps go back to
your server.

> **Status: in development.** Built for the original Garmin **Venu**. Nothing to install yet: see the
> [issues](https://github.com/alexis-massa/just-train/issues).

## On the watch

- Open the app: it shows the next workout. Press **START** (top button) to begin it. A Garmin activity is
  recorded while you train.
- During a set, press **START** when it is done (it also ends a timed hold early). Rests count down by
  themselves and vibrate. After a max set, enter your reps on the ring of digits and tap the centre.
- Did fewer reps than the target? During the rest, tap **reps ✎** at the bottom and enter the number
  (**BACK** keeps the old one).
- **BACK** during a workout pauses it: *Resume*, *Skip step*, *Previous step*, *Finish now* or *Discard*.
- After the last step (or *Finish now*) a summary shows the time, sets done and average heart rate. Tap
  **reps ✎** to fix the last set, press **BACK** to return to the workout, or **START** to continue.
- Say how hard it was (1–10, or *Skip*). The activity is saved and the result is sent to your server.
- Without a connection the result is kept and sent the next time you open the app: the first screen says
  *1 result waiting to send*. If you close the app mid-workout, what you did is saved and sent the same way.
- **Free session:** no workout, just train. Swipe up on the first screen (or press **START** when no workout
  is loaded), then press **START** to begin: it records a Garmin strength activity and shows the time, heart
  rate (now, average, max), calories and the clock. **START** pauses and resumes; **BACK** opens *Resume*,
  *Save* or *Discard* (before the first **START**, **BACK** just goes back).
  Nothing is sent to your server, and no reps are asked. Closing the app mid-session saves it.
- On the first screen, **tap** to fetch again, press **BACK** to leave.
- Without a connection it shows the saved copy, marked *Offline · saved copy*.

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
