# swift-ctranslate2

This package exposes a very small amount of CTranslate2 in Swift and mirrors the Python version of the API.

This runs an inference cycle on autoencoder models like T5 effciently on the CPU. This works on MacOS and iOS.


# Simple API

```
import CTranslate2

let url = URL(filePath: "./t5-small.ct2")
let t = try await Translator.load(url: url)

var opts = ctranslate2.TranslationOptions()
opts.beam_size = 2
opts.num_hypotheses = 2

let results = t.generate(text: "translate English to French: Is this cheese for me?", options: opts)
```


# Converting A Model from Transformers

This script shows an example of converting a T5-based model and simply wraps `ct2-transformers-converter` to fix a few bugs in upstream dependencies.

```
pip install -r requirements.txt
python3 ./convert.py --quantization float16 --tokenizer google-t5/t5-small google-t5/t5-small ./t5-small.ct2
```


# Running A Simple Demo

```
> swift run CT2Main ./t5-small.ct2 "translate English to French: Is this cheese for me?" 2 1
Build of product 'CT2Main' complete! (0.16s)

beam: 0.089s results: 2
output: 1 'Est-ce ce fromage pour moi?'
output: 2 'Ce fromage est-il pour moi?'
```


# Building the XCFramework

```
git submodule update --init --recursive
./build-xcframework.sh
```


# Original Project

* https://github.com/OpenNMT/CTranslate2
* [Python API Documentation](https://opennmt.net/CTranslate2/)

