import CTWrapper
import Foundation
import Tokenizers
@_exported import libctranslate2

public final class Translator {
  // Use an OpaquePointer because the Swift/C++ interop cannot handle the
  // complexity of underly C++ type here.
  private let translator: OpaquePointer
  private let tokenizer: Tokenizer

  // computeType is String to avoid interop issues.
  public static func load(
    url: URL, numThreads: Int = 0,
    computeType: String = "default"
  )
    async throws -> Translator
  {
    var ctype = ctranslate2.ComputeType.DEFAULT
    guard ct2_str_to_compute_type(computeType, &ctype) else {
      throw CT2Error.invalidComputeType(computeType)
    }

    guard let tr: OpaquePointer = ct2_translator_new(url.path, numThreads, ctype) else {
      throw CT2Error.modelLoadFailed(url.path)
    }
    guard let tk = try? await AutoTokenizer.from(modelFolder: url) else {
      throw CT2Error.tokenizerLoadFailed(url.path)
    }
    return Translator(translator: tr, tokenizer: tk)
  }

  private init(translator: OpaquePointer, tokenizer: Tokenizer) {
    self.translator = translator
    self.tokenizer = tokenizer
  }

  deinit {
    ct2_translator_free(translator)
  }

  private func decode(tokens: [String]) -> String {
    // This non-numerical API is unusual, but seems to work.
    let ntok = tokenizer.convertTokensToIds(tokens)
    return tokenizer.decode(tokens: ntok.compactMap { $0 }, skipSpecialTokens: true)
  }

  // Returns all translated results as decoded strings.
  public func generate(text: String, options: ctranslate2.TranslationOptions) -> [String] {
    // Manually add end of statement because it doesn't seem to
    // get added by the tokenizer.
    let tokens = self.tokenizer.tokenize(text: text + "</s>")
    return translate_batch(tokens: tokens, options: options)
  }

  // Translates a single sequence of tokens
  func translate_batch(tokens: [String], options: ctranslate2.TranslationOptions)
    -> [String]
  {
    var cStrings: [UnsafePointer<CChar>?] = tokens.map { ($0 as NSString).utf8String }
    let result = cStrings.withUnsafeMutableBufferPointer { buf in
      ct2_translate_batch(translator, buf.baseAddress, tokens.count, options)
    }

    var swiftResults: [String] = []
    for i in 0..<result.hypotheses.size() {
      let hypothesis = result.hypotheses[i]
      var tokens: [Int] = []
      for j in 0..<hypothesis.size() {
        tokens.append(tokenizer.convertTokenToId(String(hypothesis[j]))!)
      }
      swiftResults.append(tokenizer.decode(tokens: tokens, skipSpecialTokens: true))
    }
    return swiftResults
  }

  public enum CT2Error: Error {
    case modelLoadFailed(String)
    case tokenizerLoadFailed(String)
    case invalidComputeType(String)
    case err(String)
  }
}
