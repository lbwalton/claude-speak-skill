// Renders a text file to audio with a Mac Siri voice (the realistic ones, not the robotic basic voices).
//
//   swift render.swift <text-file> <out.caf> [rate] [voice-ids]
//   swift render.swift --list
//
// rate: 0.0 to 1.0 (Apple's default is 0.5).
// voice-ids: comma-separated, tried in order. See them with --list.
// Exits non-zero when no Siri voice is found, so speak.sh can fall back to `say`.
//
// Run it with the `swift` interpreter, not as a compiled binary: a self-compiled
// binary is not allowed to see Siri voices (checked on macOS 27.2), while the
// interpreter is. `say -v` cannot pick Siri voices either.
import AVFoundation

let defaultVoices = [
    "com.apple.siri.natural.Damon",  // Siri Voice 3, American
    "com.apple.siri.natural.Nora",   // Siri Voice 4, American
]

let args = CommandLine.arguments
let siriVoices = AVSpeechSynthesisVoice.speechVoices()
    .filter { $0.identifier.hasPrefix("com.apple.siri.") }
    .sorted { ($0.language, $0.name) < ($1.language, $1.name) }

if args.count == 2 && args[1] == "--list" {
    if siriVoices.isEmpty {
        print("No Siri voices found. Choose one in System Settings > Siri > Voice, then try again.")
    }
    for v in siriVoices {
        print("\(v.identifier)\t\(v.name)\t\(v.language)")
    }
    exit(0)
}

guard args.count >= 3, let text = try? String(contentsOfFile: args[1], encoding: .utf8) else {
    fputs("usage: swift render.swift <text-file> <out.caf> [rate] [voice-ids]\n       swift render.swift --list\n", stderr)
    exit(64)
}
let out = URL(fileURLWithPath: args[2])
let rate = args.count >= 4 ? Float(args[3]) ?? AVSpeechUtteranceDefaultSpeechRate : AVSpeechUtteranceDefaultSpeechRate
let wanted = args.count >= 5 && !args[4].isEmpty
    ? args[4].split(separator: ",").map { $0.trimmingCharacters(in: .whitespaces) }
    : defaultVoices

// The voices asked for, in order, then any English Siri voice.
let voice = wanted.lazy.compactMap { id in siriVoices.first { $0.identifier == id } }.first
    ?? siriVoices.first { $0.language.hasPrefix("en") }
guard let voice else {
    fputs("No Siri voice found\n", stderr)
    exit(3)
}
fputs("voice: \(voice.identifier)\n", stderr)

let utterance = AVSpeechUtterance(string: text)
utterance.voice = voice
utterance.rate = rate

let synth = AVSpeechSynthesizer()
var file: AVAudioFile?
var frames: AVAudioFrameCount = 0
synth.write(utterance) { buffer in
    guard let pcm = buffer as? AVAudioPCMBuffer else { return }
    if pcm.frameLength == 0 { exit(frames > 0 ? 0 : 4) }  // an empty buffer means it is finished
    if file == nil { file = try? AVAudioFile(forWriting: out, settings: pcm.format.settings) }
    try? file?.write(from: pcm)
    frames += pcm.frameLength
}
DispatchQueue.main.asyncAfter(deadline: .now() + 120) { exit(5) }
RunLoop.main.run()
