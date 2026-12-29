import json
import os
import pty
import subprocess
import tempfile
import threading
import time
import unittest
from datetime import datetime, timedelta, timezone
from http.server import BaseHTTPRequestHandler, ThreadingHTTPServer
from pathlib import Path

SCRIPT = Path(__file__).resolve().parent.parent / "scripts/open-card-watcher"
KEY = "stub-key-DO-NOT-PRINT"
TOKEN = "stub-token-DO-NOT-PRINT"
FIELDS = {"message_id", "kind", "environment_id", "project", "thread_id", "request_id", "summary"}


def ago(seconds):
    return (datetime.now(timezone.utc) - timedelta(seconds=seconds)).isoformat().replace("+00:00", "Z")


class Stub(BaseHTTPRequestHandler):
    def answer(self, status, body=None):
        data = json.dumps(body).encode()
        self.send_response(status)
        if status == 302:
            self.send_header("Location", "/elsewhere")
        self.send_header("Content-Length", str(len(data)))
        self.end_headers()
        self.wfile.write(data)

    def do_GET(self):
        t3 = self.server.t3
        if self.path == "/.well-known/t3/environment":
            return self.answer(200, {"environmentId": "env-1"})
        if self.headers["Authorization"] != f"Bearer {TOKEN}":
            return self.answer(401)
        if self.path.startswith("/api/orchestration/shell?"):
            t3["polls"] += 1
            rows = [{"id": i, "projectId": t["project"], "pendingRuntimeRequest": t["shown"]} for i, t in t3["threads"].items()]
            return self.answer(200, {"projects": t3["projects"], "threads": rows})
        return self.answer(200, {"projection": t3["threads"][self.path.split("/")[4]]["detail"]})

    def do_POST(self):
        body = json.loads(self.rfile.read(int(self.headers["Content-Length"])))
        self.server.seen.append((self.path, self.headers["Authorization"], body))
        self.answer(self.server.statuses.pop(0) if self.server.statuses else 200)

    def log_message(self, *args):
        pass


class OpenCardWatcher(unittest.TestCase):
    def setUp(self):
        temporary = tempfile.TemporaryDirectory()
        self.addCleanup(temporary.cleanup)
        self.home = Path(temporary.name)
        self.server = ThreadingHTTPServer(("127.0.0.1", 0), Stub)
        self.origin = f"http://127.0.0.1:{self.server.server_port}"
        self.server.seen, self.server.statuses = [], []
        projects = [{"id": "scratch", "workspaceRoot": str(self.home / ".t3/scratch")}]
        projects += [{"id": i, "workspaceRoot": f"/repos/{i}"} for i in ("web", "api", "other")]
        self.t3 = self.server.t3 = {"polls": 0, "threads": {}, "projects": projects}
        threading.Thread(target=self.server.serve_forever, daemon=True).start()
        self.addCleanup(self.server.server_close)
        self.addCleanup(self.server.shutdown)
        self.env = {"HOME": str(self.home), "PATH": os.environ["PATH"]}
        runtime = self.home / ".t3/userdata/server-runtime.json"
        runtime.parent.mkdir(parents=True)
        runtime.write_text(json.dumps({"origin": self.origin}))
        self.config = self.home / ".config/jstack/open-card-watcher.json"
        self.state = self.home / ".local/state/jstack/open-card-watcher.json"
        self.config.parent.mkdir(parents=True)
        self.configure()

    def configure(self, **changes):
        names = {"default": [], "secrets": [], "Example PM": ["web", "api"]}
        destinations = {n: {"url": self.url(n), "key": KEY, "projects": p} for n, p in names.items()}
        for name, change in changes.pop("destinations", {}).items():
            destinations[name] |= change
        config = {"t3_token": TOKEN, "poll_seconds": 0.05, "destinations": destinations}
        self.config.write_text(json.dumps(config | changes))
        self.config.chmod(0o600)

    def url(self, name):
        return f"{self.origin}/hook/{name.replace(' ', '-')}/stub-url-secret"

    def started_earlier(self):
        self.state.parent.mkdir(parents=True, exist_ok=True)
        self.state.write_text(json.dumps({"first_started_at": time.time() - 86400, "sent": {}, "attempts": {}}))

    def thread(self, name, project="other", run="running"):
        self.t3["threads"][name] = {"project": project, "shown": None, "detail": {
            "runs": [{"id": "run-1", "status": run}], "runtimeRequests": [], "turnItems": []}}
        return self.t3["threads"][name]

    def question(self, thread, request_id, age=700, capability="live", kind="user_input", status="pending", header="Merge plan",
                 text="PRIVATE-QUESTION", options=()):
        self.t3["threads"][thread]["shown"] = {"id": request_id, "createdAt": ago(age)}
        detail = self.t3["threads"][thread]["detail"]
        detail["runtimeRequests"].append({"id": request_id, "kind": kind, "status": status, "createdAt": ago(age),
                                          "responseCapability": {"type": capability}})
        detail["turnItems"].append({"id": f"item-{request_id}", "type": "user_input_request", "requestId": request_id,
                                    "runId": "run-1", "questions": [{"header": header, "question": text, "options": [dict(zip(("label", "description"), o.split(" | "))) for o in options]}]})

    def secret(self, thread, name, age=400, status="pending"):
        request_id = f"turn-item:secret-request:{name}"
        self.t3["threads"][thread]["shown"] = {"id": request_id, "createdAt": ago(age)}
        self.t3["threads"][thread]["detail"]["turnItems"].append({
            "id": request_id, "type": "secret_request", "secretStatus": status, "runId": "run-1",
            "startedAt": ago(age), "updatedAt": ago(age), "label": "PRIVATE-LABEL", "reason": "PRIVATE-REASON"})
        return request_id

    def wait(self, ready):
        deadline = time.time() + 10
        while not ready():
            self.assertLess(time.time(), deadline, "timed out")
            time.sleep(0.02)

    def watch(self, during=lambda: None, polls=4):
        process = subprocess.Popen([SCRIPT, "run"], env=self.env, stdout=subprocess.PIPE, stderr=subprocess.STDOUT, text=True)
        try:
            start = self.t3["polls"]
            self.wait(lambda: self.t3["polls"] > start + 1)
            during()
            start = self.t3["polls"]
            self.wait(lambda: self.t3["polls"] > start + polls)
        finally:
            process.terminate()
            output = process.communicate()[0]
        self.assert_private(output)
        return output

    def command(self, *args, code=0, stdin=""):
        result = subprocess.run([SCRIPT, *args], env=self.env, input=stdin, capture_output=True, text=True)
        output = result.stdout + result.stderr
        self.assertEqual(result.returncode, code, output)
        self.assert_private(output)
        return output

    def assert_private(self, text):
        for private in (KEY, TOKEN, "stub-url-secret", "PRIVATE-"):
            self.assertNotIn(private, text)

    def sent(self):
        return [(path.split("/")[2], body["request_id"]) for path, _, body in self.server.seen]

    def test_sends_each_open_card_once_across_restarts(self):
        self.started_earlier()
        self.thread("t-1")
        self.question("t-1", "q-1")
        self.watch()
        self.watch()
        self.assertEqual(self.sent(), [("default", "q-1")])
        _, authorization, body = self.server.seen[0]
        self.assertEqual(authorization, f"Bearer {KEY}")
        self.assertEqual(set(body), FIELDS)
        self.assertTrue(all(type(value) is str for value in body.values()))
        self.assertEqual(body | {"message_id": ""}, {
            "message_id": "", "kind": "question", "environment_id": "env-1", "project": "other", "thread_id": "t-1",
            "request_id": "q-1", "summary": "1 question is waiting: Merge plan"})

    def test_cards_open_at_first_start_never_fire(self):
        self.thread("t-1")
        self.question("t-1", "old")

        def later():
            self.thread("t-2")
            self.question("t-2", "new", age=0)
        self.configure(grace_seconds={"question": 0.2})
        self.watch(later, polls=8)
        self.watch()
        self.assertEqual(self.sent(), [("default", "new")])

    def test_waits_for_the_grace_period(self):
        self.started_earlier()
        self.thread("t-1")
        self.question("t-1", "early", age=500)
        self.thread("t-2")
        self.secret("t-2", "early", age=200)
        self.watch()
        self.assertEqual(self.sent(), [])

    def test_a_card_answered_in_time_never_fires(self):
        self.started_earlier()
        self.thread("t-1")
        self.question("t-1", "q-1", age=0)
        self.configure(grace_seconds={"question": 1})
        self.watch(lambda: self.thread("t-1"), polls=30)
        self.assertEqual(self.sent(), [])

    def test_only_cards_that_can_be_answered_fire(self):
        self.started_earlier()
        self.thread("ended", run="completed")
        self.question("ended", "live-dead", capability="live")
        self.question("ended", "gone", capability="not_resumable")
        self.question("ended", "answered", capability="message", status="resolved")
        self.question("ended", "async", capability="message")
        self.thread("approval")
        self.question("approval", "command", kind="command")
        self.thread("saved")
        self.secret("saved", "x", status="saved")
        self.t3["threads"]["saved"]["shown"] = {"id": "turn-item:link-request:x", "createdAt": ago(700)}
        self.watch()
        self.assertEqual(self.sent(), [("default", "async")])

    def test_an_approval_does_not_hide_other_cards(self):
        self.started_earlier()
        self.thread("t-1")
        self.question("t-1", "q-1")
        secret = self.secret("t-1", "s-1")
        self.question("t-1", "command", kind="command")
        self.watch()
        self.assertEqual(sorted(self.sent()), sorted([("default", "q-1"), ("secrets", secret)]))

    def test_routes_by_project_and_kind(self):
        self.started_earlier()
        for project in ("web", "api", "other", "scratch"):
            self.thread(project, project)
            self.question(project, project)
        self.thread("s", "web")
        secret = self.secret("s", "s")
        self.watch()
        self.assertEqual(sorted(self.sent()), sorted([
            ("Example-PM", "web"), ("Example-PM", "api"), ("default", "other"), ("default", "scratch"), ("secrets", secret)]))
        projects = {body["request_id"]: body["project"] for _, _, body in self.server.seen}
        self.assertEqual((projects["scratch"], projects["web"]), ("", "web"))

    def test_bare_merge_approvals_stay_away_from_project_destinations(self):
        hold = ("Merge #7 now (Recommended)", "Keep #7 held for now")
        skipped = {
            "ask": ("PR #7 is green. May I merge it?", ("Yes | Merge PR #7 now.", "No | Leave it open.")),
            "several": ("Merge #7, #8 and #9?", ("Merge now", "Not yet")),
            "bare": ("PR #7 is green and reviewed. Merge #7?", hold),
            "link": ("https://github.com/acme/web/pull/7 is ready. May I merge?", ()),
        }
        sent = {
            "release": ("May I merge PR #7 and release it?", ("Yes", "No")),
            "deploys": ("PR #7 deploys on merge. Merge #7?", hold),
            "security": ("PR #7 changes who has access. Merge #7?", hold),
            "spending": ("PR #7 raises our monthly costs. Merge #7?", hold),
            "choice": ("PR #7 fails one check. Merge #7?", ("Merge #7", "Fix the check first")),
            "mfa": ("PR #7 disables MFA. Merge #7?", hold),
            "bill": ("PR #7 raises our bill by 500 USD. Merge #7?", hold),
            "price": ("Merge PR #7 for $500?", hold),
            "either": ("May I merge PR #7 or should I revert the migration?", ()),
            "close-other": ("Merge PR #7 and close PR #8?", ("Yes", "No")),
            "cancel": ("May I merge PR #7 and cancel CI?", ("Yes", "No")),
            "close": ("Merge #7?", ("Merge #7", "Close #7")),
            "other-pr": ("Merge PR #7?", ("Merge PR #7 | Leave #8 open", "No")),
            "which-pr": ("Merge #7 and #8?", ("Merge #7", "Merge #8")),
            "other-repo": ("Merge #7?", ("Merge https://github.com/acme/api/pull/7", "No")),
            "same-number": ("Merge #7 and https://github.com/acme/api/pull/7?",
                            ("Merge them", "Merge https://github.com/acme/api/pull/7")),
            "unready": ("PR #7 is not reviewed. Merge #7?", hold),
            "extra": ("May I merge PR #7?", ("Yes, merge and turn on the webhook", "No")),
            "topic": ("PR #7 needs a product decision before it can merge. Which one?", ("Red", "Blue")),
            "not-a-pr": ("May I merge the two lists?", ("Yes", "No")),
        }
        self.started_earlier()
        self.thread("mapped", "web")
        self.thread("unmapped")
        for name, (text, options) in (skipped | sent).items():
            self.question("mapped", name, header="Question 1", text=text, options=options)
        self.question("unmapped", "ask-default", header="Question 1", text=skipped["ask"][0], options=skipped["ask"][1])
        log = self.watch()
        self.assertEqual(sorted(self.sent()), sorted([("Example-PM", name) for name in sent] + [("default", "ask-default")]))
        self.assertEqual(log.count("for Example PM: it only asks to merge a pull request"), 4)

    def test_an_unset_destination_holds_the_card_without_fallback(self):
        self.started_earlier()
        self.thread("t-1", "web")
        self.question("t-1", "q-1")
        self.thread("t-2")
        secret = self.secret("t-2", "s-1")
        self.configure(destinations={"Example PM": {"key": ""}, "secrets": {"url": ""}})
        log = self.watch()
        self.assertEqual(self.sent(), [])
        self.assertEqual(log.count("no key is set for Example PM"), 1)
        self.assertEqual(log.count("no url is set for secrets"), 1)
        self.configure()
        self.watch()
        self.assertEqual(sorted(self.sent()), sorted([("Example-PM", "q-1"), ("secrets", secret)]))

    def test_a_failed_send_retries_the_same_message_to_the_same_place(self):
        self.started_earlier()
        self.thread("t-1", "web")
        self.question("t-1", "q-1")
        for status in (500, 401, 302):
            self.server.statuses = [status]
            self.assertIn(f"HTTP {status}. Next try in 30 s", self.watch())
        self.watch()
        self.assertEqual(self.sent(), [("Example-PM", "q-1")] * 4)
        self.assertEqual(len({json.dumps(body) for _, _, body in self.server.seen}), 1)

    def test_caps_each_destination(self):
        self.started_earlier()
        self.thread("t-1")
        for number in range(25):
            self.question("t-1", f"q-{number}")
        self.thread("t-2", "web")
        self.question("t-2", "mapped")
        self.assertIn("default had 20 tries in the last hour", self.watch())
        self.assertEqual(len(self.sent()), 21)
        self.assertIn(("Example-PM", "mapped"), self.sent())

    def test_failed_tries_count_toward_the_cap(self):
        self.started_earlier()
        self.thread("t-1")
        for number in range(25):
            self.question("t-1", f"q-{number}")
        self.server.statuses = [503] * 25
        self.watch()
        self.watch()
        self.assertEqual(len(self.sent()), 20)

    def test_a_secret_card_that_just_closed_never_fires(self):
        self.started_earlier()
        for name, status, run in (("saved", "saved", "running"), ("cancelled", "cancelled", "running"),
                                  ("ended", "pending", "completed"), ("cut-off", "pending", "completed")):
            self.thread(name, run=run)
            self.secret(name, name, status=status)
        self.t3["threads"]["cut-off"]["detail"]["turnItems"] = []
        self.thread("long-run")
        shown = self.secret("long-run", "long-run")
        self.t3["threads"]["long-run"]["detail"]["turnItems"] = []
        self.watch()
        self.assertEqual(self.sent(), [("secrets", shown)])

    def test_long_or_odd_headers_stay_out_of_the_summary(self):
        self.started_earlier()
        self.thread("t-1")
        for number, header in enumerate(("PRIVATE-QUESTION in full, as a header", "key=PRIVATE-1", "Question 2", "", "a" * 23 + "!")):
            self.question("t-1", f"q-{number}", header=header)
        self.watch()
        self.assertEqual({body["summary"] for _, _, body in self.server.seen}, {"1 question is waiting"})
        self.assertEqual(len(self.server.seen), 5)

    def test_one_unreadable_thread_does_not_stop_the_rest(self):
        self.started_earlier()
        self.thread("bad")
        self.question("bad", "bad")
        self.t3["threads"]["bad"]["detail"] = {}
        self.thread("t-1")
        self.question("t-1", "q-1")
        self.watch()
        self.assertEqual(self.sent(), [("default", "q-1")])

    def test_only_one_watcher_runs(self):
        self.watch(lambda: self.assertIn("already running", self.command("run", code=1)))

    def test_message_goes_to_the_named_destinations(self):
        self.command("test", "Example PM")
        self.assertEqual(self.sent(), [("Example-PM", "")])
        body = self.server.seen[0][2]
        self.assertEqual(set(body), FIELDS)
        self.assertEqual((body["kind"], body["environment_id"]), ("test", "env-1"))
        self.command("test", "--all")
        self.assertEqual(len(self.sent()), 4)
        self.configure(destinations={"secrets": {"key": ""}})
        self.assertIn("secrets: not sent, no key is set", self.command("test", "--all", code=1))
        self.assertEqual(len(self.sent()), 6)
        self.command("test", code=1)

    def test_set_url_and_set_key_leave_each_other_alone(self):
        self.command("set-url", "Example PM", self.url("moved"))
        self.command("set-key", "Example PM", stdin="another-key\n")
        self.command("set-url", "default", stdin=self.url("piped"))
        saved = json.loads(self.config.read_text())["destinations"]
        self.assertEqual(saved["Example PM"], {"url": self.url("moved"), "key": "another-key", "projects": ["web", "api"]})
        self.assertEqual((saved["default"]["url"], saved["default"]["key"]), (self.url("piped"), KEY))
        self.assertEqual(self.config.stat().st_mode & 0o777, 0o600)
        before = self.config.read_text()
        self.command("set-url", "default", "http://example.com/hook", code=1)
        self.command("set-key", "default", stdin="\n", code=1)
        self.command("set-key", "nobody", stdin=KEY, code=1)
        self.command("set-key", "default", KEY, code=2)
        self.command(KEY, code=2)
        self.assertEqual(self.config.read_text(), before)

    def test_set_key_prompt_is_hidden(self):
        pid, terminal = pty.fork()
        if pid == 0:
            os.execve(SCRIPT, [str(SCRIPT), "set-key", "default"], self.env)
        output = b""
        while b"Webhook key for default: " not in output:
            output += os.read(terminal, 1024)
        os.write(terminal, b"typed-DO-NOT-PRINT\n")
        try:
            while chunk := os.read(terminal, 1024):
                output += chunk
        except OSError:
            pass
        self.assertEqual(os.waitpid(pid, 0)[1], 0)
        self.assertNotIn(b"typed-", output)
        self.assertEqual(json.loads(self.config.read_text())["destinations"]["default"]["key"], "typed-DO-NOT-PRINT")

    def test_refuses_an_unsafe_or_ambiguous_config(self):
        self.config.chmod(0o644)
        self.assertIn("chmod 600", self.command("list", code=1))
        self.configure(destinations={"Example PM": {"projects": ["web", "web"]}})
        self.assertIn("mapped to two", self.command("list", code=1))
        self.configure(destinations={"secrets": {"projects": ["elsewhere"]}})
        self.assertIn("cannot be mapped", self.command("list", code=1))


if __name__ == "__main__":
    unittest.main()
