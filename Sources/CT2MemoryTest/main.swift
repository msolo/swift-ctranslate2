import CTranslate2
import Foundation

func parseArgs() -> (modelPath: String, inputFile: String, iterations: Int, beamSize: Int) {
  guard CommandLine.arguments.count >= 4 else {
    fputs("Usage: CT2MemoryTest <model_path> <input_file> <iterations> [beam_size]\n", stderr)
    exit(1)
  }

  let modelPath = CommandLine.arguments[1]
  let inputFile = CommandLine.arguments[2]
  let iterations = Int(CommandLine.arguments[3]) ?? 1
  let beamSize = CommandLine.arguments.count > 4 ? Int(CommandLine.arguments[4]) ?? 4 : 4

  return (modelPath, inputFile, iterations, beamSize)
}

func readLines(from path: String) throws -> [String] {
  let content = try String(contentsOfFile: path, encoding: .utf8)
  return content.components(separatedBy: .newlines)
    .map { $0.trimmingCharacters(in: .whitespaces) }
    .filter { !$0.isEmpty }
}

func main() async {
  do {
    let args = parseArgs()

    let lines = try readLines(from: args.inputFile)

    for _ in 1...args.iterations {
      let translator = try await Translator.load(url: URL(filePath: args.modelPath))
      var opts = ctranslate2.TranslationOptions()
      opts.beam_size = args.beamSize
      opts.num_hypotheses = args.beamSize

      for line in lines {
        _ = translator.generate(text: line, options: opts)
      }
    }
  } catch {
    fputs("Error: \(error)\n", stderr)
    exit(1)
  }
}

await main()
