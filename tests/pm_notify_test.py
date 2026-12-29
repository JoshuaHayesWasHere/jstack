import json
import os
import pty
import subprocess
import tempfile
import threading
import unittest
from http.server import BaseHTTPRequestHandler, HTTPServer
from pathlib import Path

SCRIPT = Path(__file__).resolve().parent.parent / "skills/project-lead/scripts/pm-notify"
REPO = "acme/web"
KEY = "stub-key-DO-NOT-PRINT"
SECRET_PATH = "/hook/stub-url-secret"


class Receiver(BaseHTTPRequestHandler):
    def do_POST(self):
        body = json.loads(self.rfile.read(int(self.headers["Content-Length"])))
        self.server.seen.append((self.path, dict(self.headers), body))
        status = self.server.statuses.pop(0) if self.server.statuses else 200
        if status == "drop":
            self.connection.close()
            return
        self.send_response(status)
        if status == 302:
            self.send_header("Location", "/elsewhere")
        self.send_header("Content-Length", "0")
        self.end_headers()

    def do_GET(self):
        self.server.seen.append((self.path, dict(self.headers), None))
        self.send_response(200)
        self.end_headers()

    def log_message(self, *args):
        pass


class PmNotify(unittest.TestCase):
    def setUp(self):
        temporary = tempfile.TemporaryDirectory()
        self.addCleanup(temporary.cleanup)
        self.home = Path(temporary.name)
        self.config = self.home / ".config/jstack/pm-webhooks.json"
        self.project = self.checkout("https://github.com/Acme/web.git")
        self.server = HTTPServer(("127.0.0.1", 0), Receiver)
        self.server.seen, self.server.statuses = [], []
        threading.Thread(target=self.server.serve_forever, daemon=True).start()
        self.addCleanup(self.server.server_close)
        self.addCleanup(self.server.shutdown)
        self.env = {"HOME": str(self.home), "PATH": os.environ["PATH"], "T3CODE_THREAD_ID": "lead-1"}

    def checkout(self, origin):
        path = Path(tempfile.mkdtemp(dir=self.home))
        subprocess.run(["git", "init", "-q", path], check=True)
        subprocess.run(["git", "-C", path, "remote", "add", "origin", origin], check=True)
        return path

    def configure(self, key=KEY, mode=0o600):
        self.config.parent.mkdir(parents=True, exist_ok=True)
        url = f"http://127.0.0.1:{self.server.server_port}{SECRET_PATH}"
        self.config.write_text(json.dumps({REPO: {"url": url, "key": key}}))
        self.config.chmod(mode)

    def run_script(self, *args, code=0, cwd=None, stdin=""):
        result = subprocess.run([SCRIPT, *args], cwd=cwd or self.project, env=self.env,
                                input=stdin, capture_output=True, text=True)
        output = result.stdout + result.stderr
        self.assertEqual(result.returncode, code, output)
        self.assertNotIn(KEY, output)
        self.assertNotIn(SECRET_PATH, output)
        return output

    def bodies(self):
        return [body for _, _, body in self.server.seen]

    def test_sends_exact_fields_with_bearer_key(self):
        self.configure()
        for kind in ("done", "blocked", "question", "test"):
            self.run_script(kind, "Batch 3 merged")
        for (path, headers, body), kind in zip(self.server.seen, ("done", "blocked", "question", "test"), strict=True):
            self.assertEqual(path, SECRET_PATH)
            self.assertEqual(headers["Authorization"], f"Bearer {KEY}")
            self.assertEqual(headers["Content-Type"], "application/json")
            self.assertEqual(body, {"message_id": body["message_id"], "thread_id": "lead-1",
                                    "kind": kind, "note": "Batch 3 merged"})
        self.assertEqual(len({body["message_id"] for body in self.bodies()}), 4)

    def test_retries_reuse_the_message_id(self):
        self.configure()
        self.server.statuses = [503, 429, "drop"]
        self.run_script("blocked", "Need a decision")
        self.assertEqual(len(self.bodies()), 4)
        self.assertEqual(len({json.dumps(body) for body in self.bodies()}), 1)

    def test_gives_up_and_names_the_id_to_retry_with(self):
        self.configure()
        self.server.statuses = [500] * 4
        output = self.run_script("done", "x", code=1)
        self.assertEqual(len(self.bodies()), 4)
        message_id = self.bodies()[0]["message_id"]
        self.assertIn(f"--message-id {message_id}", output)
        self.run_script("done", "x", "--message-id", message_id)
        self.assertEqual(self.bodies()[-1]["message_id"], message_id)

    def test_client_errors_and_redirects_are_final(self):
        self.configure()
        self.server.statuses = [401, 302]
        self.assertIn("HTTP 401", self.run_script("done", "x", code=1))
        self.assertIn("HTTP 302", self.run_script("done", "x", code=1))
        self.assertEqual(len(self.server.seen), 2)

    def test_malformed_key_is_not_echoed(self):
        self.configure(key=f"{KEY}\nX: y")
        self.run_script("done", "x", code=1)
        self.assertEqual(self.server.seen, [])

    def test_caps_each_thread(self):
        self.configure()
        for _ in range(10):
            self.run_script("done", "x")
        self.assertIn("not sent", self.run_script("done", "x", code=1))
        self.assertEqual(len(self.server.seen), 10)
        self.run_script("done", "x", "--thread", "lead-2")
        self.assertEqual(self.bodies()[-1]["thread_id"], "lead-2")

    def test_skips_quietly_when_not_set_up(self):
        self.assertEqual(self.run_script("done", "x"), "")
        self.configure(key="")
        self.assertEqual(self.run_script("done", "x"), "")
        self.configure()
        other = self.checkout("git@github.com:acme/other.git")
        self.assertEqual(self.run_script("done", "x", cwd=other), "")
        self.assertEqual(self.run_script("done", "x", cwd=self.home), "")
        self.assertEqual(self.server.seen, [])

    def test_matches_only_github_remotes(self):
        self.configure()
        for origin in ("ssh://git@github.com:22/acme/web.git", "git@github.com:acme/web.git"):
            self.run_script("done", "x", cwd=self.checkout(origin))
        self.assertEqual(len(self.server.seen), 2)
        for origin in ("https://mirror.example/github.com/acme/web.git", "https://notgithub.com/acme/web"):
            self.assertEqual(self.run_script("done", "x", cwd=self.checkout(origin)), "")
        self.assertEqual(len(self.server.seen), 2)

    def test_misplaced_key_is_not_echoed(self):
        self.configure(key="")
        for args in ((REPO, KEY), (REPO, "--key", KEY), (REPO, f"--key={KEY}")):
            self.run_script("set-key", *args, code=2)
        self.run_script("set-key", KEY, code=1)
        self.run_script(KEY, code=2)

    def test_refuses_a_config_other_users_can_read(self):
        self.configure(mode=0o644)
        self.assertIn("chmod 600", self.run_script("done", "x", code=1))
        self.assertEqual(self.server.seen, [])

    def test_set_key_from_stdin(self):
        self.configure(key="")
        self.run_script("set-key", REPO, stdin=KEY + "\n")
        self.assertEqual(self.config.stat().st_mode & 0o777, 0o600)
        self.run_script("test", "hello")
        self.assertEqual(self.server.seen[0][1]["Authorization"], f"Bearer {KEY}")
        before = self.config.read_text()
        self.run_script("set-key", REPO, stdin="\n", code=1)
        self.run_script("set-key", "acme/other", stdin=KEY, code=1)
        self.assertEqual(self.config.read_text(), before)

    def test_set_key_prompt_is_hidden(self):
        self.configure(key="")
        pid, terminal = pty.fork()
        if pid == 0:
            os.execve(SCRIPT, [str(SCRIPT), "set-key", REPO], self.env)
        output = b""
        while b"Webhook key: " not in output:
            output += os.read(terminal, 1024)
        os.write(terminal, KEY.encode() + b"\n")
        try:
            while chunk := os.read(terminal, 1024):
                output += chunk
        except OSError:
            pass
        self.assertEqual(os.waitpid(pid, 0)[1], 0)
        self.assertNotIn(KEY.encode(), output)
        self.assertEqual(json.loads(self.config.read_text())[REPO]["key"], KEY)


if __name__ == "__main__":
    unittest.main()
