# The just-train workout format, version 1

just-train fetches **one workout** from a server you choose, runs it on the watch, then sends back what you did.
Anything that serves this JSON can drive it: an app, a script, a static file. This document is the whole
contract. The watch app never edits a workout and never decides what comes next: the server does.

## Settings on the watch

| Setting  | Example                                   | Use |
|----------|-------------------------------------------|-----|
| `server` | `https://example.org/api/watch` | Base URL, no trailing slash. Must be `https://` with a valid certificate: the phone refuses plain HTTP. |
| `token`  | `k3J9…`                                   | Sent as `Authorization: Bearer <token>`. May be empty for a server that needs none. |

## Endpoints

Every request carries `Authorization: Bearer <token>` and `Accept: application/json`.

### `GET {server}/workout`: the workout to do next

| Status | Body | The watch |
|--------|------|-----------|
| 200 | a [workout](#workout) | shows it, ready to start, and keeps a copy |
| 204 | none | shows "No workout. Send one from your app." and forgets its copy |
| 401 | any | shows "Token refused: check the settings" |
| other, or no connection | any | keeps its copy if it has one and shows it as offline |

The server keeps the body **under 16 KB**. Bigger bodies fail on the watch (Connect IQ errors -402/-403).

### `POST {server}/workout/{id}/result`: what was done

`{id}` is the workout's `id`, URL-encoded. Body: a [result](#result), `Content-Type: application/json`.

| Status | The watch |
|--------|-----------|
| 2xx | done: forgets the result |
| 409 | done: the server already has a result for this workout (the watch may resend after a timeout) |
| 404 | the workout is gone: forgets the result and says so |
| 401, other, no connection | keeps the result and retries at the next launch |

A server must answer a second identical POST with 2xx or 409, never by saving twice.

## Workout

```json
{
  "format": 1,
  "id": "412",
  "name": "Push · Lafay L3",
  "sport": "strength",
  "steps": [
    { "kind": "work", "ref": "0:1", "section": "Warmup", "name": "Jumping jacks", "seconds": 60 },
    { "kind": "rest", "seconds": 30 },
    { "kind": "work", "ref": "1:1", "section": "Workout", "name": "Push-up", "detail": "Diamond", "set": 1, "sets": 3, "reps": 12, "note": "Elbows in" },
    { "kind": "rest", "seconds": 90 },
    { "kind": "work", "ref": "1:2", "section": "Workout", "name": "Push-up", "detail": "Diamond", "set": 2, "sets": 3, "reps": 12 },
    { "kind": "rest", "seconds": 90 },
    { "kind": "work", "ref": "1:3", "section": "Workout", "name": "Push-up", "detail": "Diamond", "set": 3, "sets": 3 }
  ]
}
```

| Field    | Type   | Required | Rule |
|----------|--------|----------|------|
| `format` | int    | yes | `1`. A bigger number: the watch shows "Update just-train" and does not run it. |
| `id`     | string | yes | 1–64 characters, opaque to the watch, echoed in the result URL. A new workout has a new `id`. |
| `name`   | string | yes | Shown on the ready screen and used as the activity name (Garmin keeps the first 15 characters). |
| `sport`  | string | no  | `strength` (default), `cardio` or `other`; any other value is `other`. Sets the recorded activity type. |
| `steps`  | array  | yes | 1–150 [steps](#step), run in order. |

### Step

The server expands sets and rests: the watch runs the list as given, one step after the other.

| Field     | Kind | Type   | Required | Rule |
|-----------|------|--------|----------|------|
| `kind`    | both | string | yes | `work` or `rest`. Another value makes the workout invalid. |
| `seconds` | rest | int    | yes | 1–3600. Counts down, vibrates, goes on to the next step. |
| `seconds` | work | int    | no  | 1–3600: a **timed** step (a hold, a plank). Counts down, vibrates, goes on. |
| `reps`    | work | int    | no  | 1–999: a **reps** step. Shows the target; you press when done. |
| `ref`     | work | string | yes | 1–16 characters, unique in the workout, echoed in the result. |
| `name`    | work | string | yes | Exercise name. The watch shows what fits (about 20 characters). |
| `detail`  | work | string | no  | Variant or load, shown under the name ("Diamond", "+10 kg"). |
| `section` | work | string | no  | Group shown small above the name ("Warmup"). |
| `set`, `sets` | work | int | no | Shown as "set 2/3" when both are there. |
| `note`    | work | string | no  | A short tip, up to 80 characters. |

A work step with neither `reps` nor `seconds` is a **max** step: as many reps as you can, you press when done.
A work step with both is invalid. Unknown fields are ignored, so a server may add its own.

When anything breaks a rule, the watch shows "Invalid workout: <first problem>" and does not run it.

## Result

```json
{
  "format": 1,
  "started_at": "2026-12-10T18:02:11Z",
  "ended_at": "2026-12-10T18:41:50Z",
  "rpe": 7,
  "steps": [
    { "ref": "0:1", "seconds": 60 },
    { "ref": "1:1", "reps": 12 },
    { "ref": "1:2", "reps": 10 },
    { "ref": "1:3", "reps": 8 }
  ]
}
```

| Field        | Type   | Required | Rule |
|--------------|--------|----------|------|
| `format`     | int    | yes | `1` |
| `started_at`, `ended_at` | string | yes | UTC, `YYYY-MM-DDTHH:MM:SSZ`: when START was pressed and when the workout was saved. |
| `rpe`        | int    | no  | 1–10, how hard the whole workout was (session RPE); absent when skipped. |
| `steps`      | array  | yes | One entry per **work** step that was done, in order; skipped steps are absent. May be empty. |
| `steps[].ref` | string | yes | The step's `ref`. |
| `steps[].reps` | int | reps and max steps | 0–999, what you entered (the target when you changed nothing). |
| `steps[].seconds` | int | timed steps | Seconds held: the full time, or less when you stopped early. |

## Example

[`example-workout.json`](example-workout.json) is a valid workout and [`example-result.json`](example-result.json)
a result for it. A server answers `GET …/workout` with `Content-Type: application/json`: the watch may reject
JSON served as `text/plain`.
