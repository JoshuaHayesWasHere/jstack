[`open-card-watcher`](https://github.com/JoshuaHayesWasHere/jstack/blob/main/scripts/open-card-watcher) sends one webhook alert for each T3 question card or secret card that is still open after a grace period. It covers every project, threads with no project and child threads. It reads T3 through a token that can only read, so it cannot answer a card or change anything in T3.

## Install

1. Write the private config. Keep it out of every repository, because the watcher refuses a file that other users can open.

	```sh
	mkdir -p ~/.config/jstack
	touch ~/.config/jstack/open-card-watcher.json
	chmod 600 ~/.config/jstack/open-card-watcher.json
	```

	```json
	{
	  "destinations": {
	    "default": { "url": "", "key": "" },
	    "secrets": { "url": "", "key": "" },
	    "Example PM": { "url": "", "key": "", "projects": ["T3-PROJECT-ID"] }
	  }
	}
	```

2. Save a T3 token that lasts a year. The pipe keeps it off the screen.

	```sh
	t3 auth session issue --scope orchestration:read --ttl 365d --label open-card-watcher --token-only |
	  ~/repos/jstack/scripts/open-card-watcher set-token
	```

3. Set the URL of each destination. A destination without one sends nothing.

	```sh
	~/repos/jstack/scripts/open-card-watcher set-url "Example PM" WEBHOOK-URL
	```

4. [Add the keys](#add-the-keys).

5. Send a test message to every destination:

	```sh
	~/repos/jstack/scripts/open-card-watcher test --all
	```

6. Install and start the service:

	```sh
	mkdir -p ~/.config/systemd/user
	cp ~/repos/jstack/scripts/open-card-watcher.service ~/.config/systemd/user/
	systemctl --user daemon-reload
	systemctl --user enable --now open-card-watcher
	```

	It starts again at each login. Cards that are already open at the very first start never send an alert.

7. Check the log. `T3 can be read` means it is working.

	```sh
	journalctl --user -u open-card-watcher -f
	```

## Add the keys

Start a new T3 thread yourself and paste this message. An agent may refuse to open a secret prompt when another agent asks for it.

```text
Run `~/repos/jstack/scripts/open-card-watcher list`. For each destination whose key is unset, one at a time and in that order:

1. Call request_secret with the label "Webhook key for <destination name>", the reason "Paste the webhook key for <destination name>.", delivery "file" and timeoutMs 3600000.
2. When it is saved, run `~/repos/jstack/scripts/open-card-watcher set-key "<destination name>" < "<file>"`.
3. Only then open the next prompt.

If a prompt times out, open it again for the same destination. If I decline one, skip it. Never print, read or repeat a key. Finish with the output of `open-card-watcher list`.
```

T3 closes a secret prompt after 10 minutes by default. This message asks for 60 minutes, which is the most T3 allows. Each prompt opens after the previous key is saved, so its time starts when you reach it.

To add one key in your own terminal, run `~/repos/jstack/scripts/open-card-watcher set-key "Example PM"` and paste it at the hidden prompt. The command does not accept a key as an argument.

## Change a URL

```sh
~/repos/jstack/scripts/open-card-watcher set-url "Example PM" WEBHOOK-URL
```

Leave out the URL to pass it on stdin. The keys stay as they are, and the running service reads the change at its next check.

## Where alerts go

| Card | Destination |
| --- | --- |
| Any secret card | `secrets` |
| A question in a project that a destination lists | That destination |
| Any other question, or one in a thread with no project | `default` |

- Several projects can share one destination. A child thread uses its own project's destination.
- A destination without a URL or key never falls back to `default`. The watcher logs the card and sends it later if the card is still open once you add the missing part.
- A failed send is tried again after 30 seconds, then at growing intervals of up to 10 minutes, while the card is open. Every try carries the same `message_id`.
- The watcher tries each destination at most 20 times an hour, and failed tries count. Cards over that limit wait.
- A question that only asks to merge a pull request is not sent to a project's destination. The watcher logs that it skipped the card. The check is strict. The card is still sent if it says or offers anything more, such as what the change does or an option to close the pull request. This does not apply to `default` or `secrets`.

## Which cards count as open

- A Codex question can be answered after its run ends, so it still sends an alert.
- A question that waits inside a run, and every secret card, closes when that run ends.
- Permission prompts never send an alert.

## Settings

| Key | Default | Meaning |
| --- | --- | --- |
| `grace_seconds.question` | 600 | How long a question card must be open. |
| `grace_seconds.secret` | 300 | The same for a secret card. It is shorter because T3 closes a secret card after 10 minutes by default. |
| `poll_seconds` | 30 | Time between checks. |

## The message

The webhook receives a POST with `Authorization: Bearer <key>` and these JSON fields. Every value is a string.

| Field | Value |
| --- | --- |
| `message_id` | The same for every try of one card. |
| `kind` | `question`, `secret` or `test` |
| `environment_id` | The T3 environment. |
| `project` | The T3 project ID, or empty for a thread with no project. |
| `thread_id` | The thread that shows the card. |
| `request_id` | The card's ID. |
| `summary` | A short description. It never holds the question text or a secret's label. |

To check that a card is still open through T3's MCP tools:

- **Question.** `t3_pending_request` with action `list` and the `thread_id` still returns the `request_id`. Once the card is answered or dismissed, it does not.
- **Secret.** `t3_pending_request` never lists secret cards. Call `t3_thread_read` with view `activity` and find the item whose `itemId` is the `request_id`. Its `type` is `secret_request`. The card is open while `status` is `waiting`. `completed` means saved. `cancelled` means declined, timed out or stopped.

## Uninstall

```sh
systemctl --user disable --now open-card-watcher
rm ~/.config/systemd/user/open-card-watcher.service
systemctl --user daemon-reload
rm ~/.config/jstack/open-card-watcher.json ~/.local/state/jstack/open-card-watcher.json
t3 auth session list
t3 auth session revoke SESSION-ID
```

`t3 auth session list` shows the session ID next to the label `open-card-watcher`.
