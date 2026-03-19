#!/usr/bin/env python3

import argparse
import os
import shutil
import subprocess

from transformers import T5Tokenizer


def export_tokenizer(model_path, output_dir):
    # BUG: This an upstream issue with transformers/swift-transformers.
    # The short-term fix is to copy the canonical tokenizer.
    # https://github.com/huggingface/swift-transformers/issues/329
    tokenizer = T5Tokenizer.from_pretrained(
        model_path,
        local_files_only=True,
        legacy=False,
    )
    src_path = os.path.dirname(tokenizer.vocab_file)
    os.makedirs(output_dir, exist_ok=True)
    for name in (
        "tokenizer.json",
        "tokenizer_config.json",
    ):
        shutil.copy(os.path.join(src_path, name), os.path.join(output_dir, name))


def export_model(model_path, output_dir, quantization):
    cmd = [
        "ct2-transformers-converter",
        "--model",
        model_path,
        "--output_dir",
        output_dir,
    ]
    if quantization:
        cmd += ["--quantization", quantization]
    subprocess.run(cmd)


def main():
    ap = argparse.ArgumentParser(
        description="Convert a transformers model for use with swift-ctranslate2."
    )
    ap.add_argument("model_path")
    ap.add_argument("output_dir")
    ap.add_argument(
        "--quantization",
        help="Refer to ct2-transformers-converter -h for more information.",
    )

    ap.add_argument(
        "--tokenizer",
        default="google/flan-t5-small",
        help="Copy through the tokenizer from the base model to avoid bugs in Swift-Transformers.",
    )

    args = ap.parse_args()

    model_path = args.model_path.rstrip("/")
    output_dir = args.output_dir.rstrip("/")

    export_model(model_path, output_dir, args.quantization)
    export_tokenizer(args.tokenizer, output_dir)


if __name__ == "__main__":
    main()
