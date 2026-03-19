#pragma once
#include <ctranslate2/translator.h>
#include <stddef.h>

#ifdef __cplusplus

// C++ API - uses C++ types directly
ctranslate2::Translator* ct2_translator_new(const char* model_path, size_t num_threads,
                                            ctranslate2::ComputeType compute_type);
void ct2_translator_free(ctranslate2::Translator* t);

ctranslate2::TranslationResult ct2_translate_batch(ctranslate2::Translator* translator, const char** tokens,
                                                   size_t token_count, ctranslate2::TranslationOptions options);

// Safe wrapper that catches C++ exceptions - returns false if invalid compute type string
bool ct2_str_to_compute_type(const char* compute_type, ctranslate2::ComputeType* out);
#endif
