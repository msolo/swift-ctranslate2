import CTranslate2
import Foundation

func args() -> (String, String, Int, Int) {
  guard CommandLine.arguments.count > 3 else {
    print("Usage: CT2Main <model path> <input text> <beams> <evals>")
    exit(1)
  }
  let beams = Int(CommandLine.arguments[3])!
  let evals = Int(CommandLine.arguments[4])!
  return (CommandLine.arguments[1], CommandLine.arguments[2], beams, evals)
}

func main() async {
  do {
    let (modelPath, text, numBeams, evals) = args()
    let url = URL(filePath: modelPath)
    // Manually specifying float32 suppresses a warning when loading
    // float16 weights.
    let m = try await Translator.load(url: url, numThreads: 0, computeType: "float32")

    var opts = ctranslate2.TranslationOptions()
    opts.beam_size = numBeams
    opts.num_hypotheses = numBeams
    opts.repetition_penalty = 1.2

    for _ in 0..<evals {
      let start = Date()
      let results = m.generate(text: text, options: opts)
      print()
      print(
        "beam:", String(format: "%.3fs", Date().timeIntervalSince(start)), "results:",
        results.count
      )

      for (i, r) in results.enumerated() {
        print("output: \(i+1) '\(r)'")
      }
    }
  } catch {
    fputs("Error: \(error)\n", stderr)
    exit(1)
  }
}

await main()
