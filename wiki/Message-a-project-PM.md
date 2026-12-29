A [`project-lead`](https://github.com/JoshuaHayesWasHere/jstack/blob/main/skills/project-lead/SKILL.md) thread can message its project's PM through a webhook. It sends when a batch is finished, when it is blocked and when it needs a decision. Builders and reviewers never send.

## Add the key

Run this once and paste the key at the hidden prompt:

```sh
~/repos/jstack/skills/project-lead/scripts/pm-notify set-key OWNER/REPO
```

To take the key from a file or a secret prompt instead, add `< "$file"`. The command never prints the key and does not accept it as an argument.

## Add a project

Make the private file before you put the URL in it:

```sh
mkdir -p ~/.config/jstack
touch ~/.config/jstack/pm-webhooks.json
chmod 600 ~/.config/jstack/pm-webhooks.json
```

Add the repository and its webhook URL to that file, then add the key.

```json
{
  "OWNER/REPO": { "url": "https://example.com/webhook", "key": "" }
}
```

Keep this file out of every repository. The script refuses to use it if other users can open it. A repository with no entry or no key is skipped with no output and exit 0.

## Send a message

Run this in the project's checkout. The script picks the PM from the `origin` remote.

```sh
~/repos/jstack/skills/project-lead/scripts/pm-notify done "Batch 3 is merged"
```

The kind is `done`, `blocked`, `question` or `test`. The webhook receives JSON with `message_id`, `thread_id`, `kind` and `note`, and the key as a Bearer token. The thread ID comes from `T3CODE_THREAD_ID`, or from `--thread`.

The script tries four times when the webhook cannot be reached or answers 429 or 5xx, always with the same `message_id`. If it gives up, it exits 1 and prints the `--message-id` option to retry with. Each thread can send 10 messages an hour, and a retry you run yourself counts as one.
