# Example welcome message to send each student

Copy, fill in the `<...>` parts, and send it about a week ahead.

---

**Subject: Night shift on the dock (Containers mentoring session, `<date>`)**

Hi `<name>`,

In our session on `<date>` you'll pack a small web app into a container, connect it to a database, and find out why a mystery container died. You'll need a laptop where you can install Docker.

**Before the session (about 30 minutes, mostly downloads)**

1. Get the code: `git clone https://github.com/ccloes/containers-from-scratch`, then `cd containers-from-scratch`.
2. Install Docker and VS Code, and open the folder in the dev container: follow *Step 0* in the README. On a work laptop, read the note about Docker Desktop's license first.
3. In the VS Code terminal, run `make setup`, then `make images`, then `make check`. You should see ✅ and no ⚠️.

Please do this at home, not on the session's Wi-Fi: the downloads are large, and Docker limits how much one network can download at once.

**Stuck?** Send me the output of `make check` by `<day before>`, and we'll sort it out before class.

You don't need to know any Docker, or any Python.

Questions? `<your Slack channel / email>`

`<your name>`, harbor master
