#define WITH_ACCELERATE 1

#import "CTWrapper.h"
#import <cstdlib>
#import <cstring>
#import <ctranslate2/translator.h>
#import <string>
#import <vector>

ctranslate2::Translator* ct2_translator_new(const char* model_path, size_t num_threads,
                                            ctranslate2::ComputeType compute_type) {
  try {
    return new ctranslate2::Translator(model_path, ctranslate2::Device::CPU, compute_type, {0}, false,
                                       ctranslate2::ReplicaPoolConfig{num_threads, 0, -1});
  } catch (...) {
    return nullptr;
  }
}

void ct2_translator_free(ctranslate2::Translator* t) {
  delete t;
}

ctranslate2::TranslationResult ct2_translate_batch(ctranslate2::Translator* translator, const char** tokens,
                                                   size_t token_count, ctranslate2::TranslationOptions options) {
  if (!translator || !tokens) {
    // Return empty result on error
    std::vector<std::vector<std::string>> empty;
    return ctranslate2::TranslationResult(empty);
  }
  std::vector<std::string> input(tokens, tokens + token_count);
  auto results = translator->translate_batch({input}, options);
  // Return first result (batch size is 1)
  return results[0];
}

bool ct2_str_to_compute_type(const char* compute_type, ctranslate2::ComputeType* out) {
  if (!compute_type || !out) {
    return false;
  }
  try {
    *out = ctranslate2::str_to_compute_type(std::string(compute_type));
    return true;
  } catch (...) {
    return false;
  }
}