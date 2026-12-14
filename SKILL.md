---
name: speak
description: Read out loud, through the Mac's speakers, what Claude just did or said. Use only on demand, when the user types /speak or says "read that out loud", "say that out loud", "speak that", "tell me out loud". Never speak automatically.
---

# Speak

Read the last reply (or what the user points at) out loud on this Mac. On demand only: 1 request, 1 reading.

## Steps

1. Pick what to read. Default: your most recent reply. If the user gave an argument ("/speak the second part", "/speak short"), read only that, or a shorter version.
2. Rewrite it for the ear, not the eye:
   - Plain spoken sentences. No markdown, bullets, headers, code, file paths, commit hashes, or URLs.
   - Say what changed and what the user needs to do or decide. Skip how it was done unless asked.
   - Keep it under about 45 seconds (roughly 120 words) unless the user asks for the full thing.
   - Keep the user's own style rules from their instructions, if they have any.
3. Write the script to a file in the scratchpad directory (avoids shell quoting problems), then speak it in the background so the session is not blocked:

   ```bash
   ~/.claude/skills/speak/speak.sh "<scratchpad>/speak.txt"
   ```

   Run it with `run_in_background: true`. It reads in a Siri voice through `render.swift` and falls back to `say -r 185` (the Mac's basic voice) if no Siri voice is found. Do not swap it for plain `say`: `say -v` cannot pick Siri voices, and macOS updates can reset the system voice setting.
4. Reply with 1 short line: "Reading it out now." Do not paste the script back unless asked.

## Notes

- To stop a reading: stop the background task first (`pkill -f speak.sh`), then `killall afplay say`. Killing only `afplay` during the first few seconds of rendering does not stop it.
- A reading starts about 3 seconds after the command, while the audio renders.
- Voice and speed: `voice.conf` next to the scripts (first line: voice ids, comma-separated), or the `SPEAK_VOICE` and `SPEAK_RATE` environment variables. `swift ~/.claude/skills/speak/render.swift --list` shows the Siri voices on this Mac.
- If the Siri voice stops working, check that `render.swift` still runs through the `swift` interpreter: a compiled binary cannot see Siri voices.
- It only plays on this Mac. If the session is a cloud session with no Mac attached, say so instead of running the command.
