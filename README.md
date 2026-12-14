# claude-speak-skill

A Claude Code skill that reads Claude's last reply out loud on your Mac, in a realistic Siri voice. Type `/speak` and listen instead of reading.

```
> /speak
Reading it out now.
```

## Why

macOS has a built-in `say` command, but the voices it can pick by name are the old robotic ones. The natural-sounding Siri voices are off-limits to `say -v`, and the only way `say` reaches one is when it's set as your Mac's system voice. A macOS update can reset that setting, and then every reading goes robotic again.

This skill asks for a Siri voice by name, so an update can't swap it out. If no Siri voice is found, it falls back to `say` so a reading never goes silent.

## What you get

- **`/speak`** reads Claude's most recent reply, rewritten for listening: no code, file paths or links, about 45 seconds.
- **`/speak short`** or **`/speak the second part`** reads less.
- **On demand only.** Nothing is read unless you ask.
- **Your choice of voice and speed**, kept in 1 small file.
- **Plain zsh and Swift.** No packages, no API keys, nothing sent anywhere. It all runs on your Mac.

## Requirements

- macOS with at least 1 Siri voice downloaded (choosing one in System Settings > Siri > Voice downloads it)
- Xcode Command Line Tools for the `swift` command (`xcode-select --install`)
- [Claude Code](https://claude.com/claude-code)

Tested on macOS 27.2.1 with Swift 6.4.2.

## Install

```sh
git clone https://github.com/lbwalton/claude-speak-skill.git ~/.claude/skills/speak
```

Start a new Claude Code session and type `/speak`.

## Pick a voice

See the Siri voices on your Mac:

```
$ swift ~/.claude/skills/speak/render.swift --list
com.apple.siri.natural.Catherine   Voice 2   en-AU
com.apple.siri.natural.en-GB-D     Voice 4   en-GB
com.apple.siri.natural.Damon       Voice 3   en-US
com.apple.siri.natural.Nora        Voice 4   en-US
```

Put the ones you want in `~/.claude/skills/speak/voice.conf`, on the first line, comma-separated. The first one found is used:

```sh
echo "com.apple.siri.natural.en-GB-D,com.apple.siri.natural.Nora" > ~/.claude/skills/speak/voice.conf
```

Without a `voice.conf`, it uses Siri Voice 3 (American), then Voice 4 (American), then any English Siri voice.

If a voice you downloaded doesn't show in the list, choose it once in System Settings > Siri > Voice, then list again.

## Change the speed

Set `SPEAK_RATE` (0.0 to 1.0, default 0.52) in `~/.zshenv`:

```sh
export SPEAK_RATE=0.55
```

`SPEAK_VOICE` works the same way and takes priority over `voice.conf`.

## Stop a reading

```sh
pkill -f speak.sh; killall afplay say
```

Or ask Claude to stop it.

## How it works

`speak.sh` runs `render.swift` through the `swift` interpreter, which turns the text into audio with Apple's speech engine (AVSpeechSynthesizer) and a Siri voice, then plays it with `afplay`.

It has to run as a script: a self-compiled Swift program can't see Siri voices, but the `swift` interpreter can. That's also why a reading starts about 3 seconds after you ask.

## Uninstall

```sh
rm -rf ~/.claude/skills/speak
```

## License

MIT
