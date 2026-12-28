# V1 specification: Google Health integration

Status: working draft. Requirements marked as open need further decisions or verification.

## Purpose

Bring supported Google Health data into the user's self-hosted Hanois account while allowing them to continue using their existing devices and applications.

## Connection and permissions

- Google is the first provider for signing in to Hanois.
- The user must separately authorise access to Google Health data using the same verified Google identity as Hanois sign-in. Different identities are rejected. The exact connection, identity verification and consent flow remain to be designed.
- Each user's Google Health connection and personal health data are isolated from other users.
- If Google Health access is revoked or expires, stop syncing and keep previously imported data for now. Show the connection problem and provide a reconnect action.

## Data and synchronisation

- Import available historical data, subject to API access and data availability.
- Synchronise every 15 minutes and provide a manual **Sync now** action. If Google Health revises an existing reading, update the Hanois copy on the next successful sync. If a reading is deleted in Google Health, delete the corresponding Hanois copy when the deletion is synchronised.
- Show the last successful sync time and display an error when a sync fails. Continue showing the last successfully synced data until it can be refreshed.
- Synchronise available weight, body measurements, calorie burn, steps and activities. The project creator has proven access to weight and measurements in a proof of concept; precise coverage and historical availability for each type remain to be confirmed.
- Show synced activities on the daily timeline. Automatically group related Hanois and Google Health activities, using recorded workout session start and end times as an input, with both sets of details available. A detected activity does not automatically complete planned cardio or sport; the user confirms completion.
- A synced measurement does not automatically complete a planned measurement activity; the user confirms completion.

## Dashboard and targets

- Show daily steps and progress toward a step goal. Verify whether the goal is available from Google Health; if not, the user can set one in Hanois.
- Show calorie burn alongside logged calorie intake.
- Estimate daily burn from available data in the previous seven completed days, excluding the current day. Exclude days without burn data from the average; use the average of the days that have data to calculate an estimated intake target using the user's chosen deficit. Label the result as an estimate.
- When none of the previous seven completed days has usable burn data, use a clearly labelled provisional sex-based fallback. The fallback values remain open.

## Open questions

- Which API data types and sources supply the required measurements, total calorie burn, steps and activities? What historical coverage is available?
- Does the API expose the user's step goal?
- How should sync detect deletions and handle duplicate data, retries and delayed or missing readings?
- How should temporary connection failures be distinguished from revoked or expired access?
- What matching rules should determine automatic activity grouping, and how should uncertain matches be handled?
- What sex-based fallback values apply when no usable burn history is available, and how is a day's data determined to be usable?
- What Google Cloud and OAuth requirements apply to a self-hosted installation?

See [project scope](../../project-scope.md), [planning](../planning/specification.md) and [nutrition](../nutrition/specification.md).
