# Byte-for-byte compression check

**The order-four text model can drive a self-contained lossless stream.** A Lean decoder recovered all 389,335 bytes of the original SNLI development hypothesis corpus. Direct byte comparison found zero differences. The decoder starts with empty count tables and reads only the saved compressed file. [Compressed stream](snli-dev-k4.lwb) · [Independent Lean decoder](../checks/DecodeLWB.lean)

## Measured sizes

The compressed hypotheses come from the Stanford NLP Group's SNLI corpus and carry its CC BY-SA 4.0 license. [Source and attribution](../THIRD_PARTY_NOTICES.md#stanford-natural-language-inference)

| Method | Complete bytes on disk | Bits per original byte | Byte comparison |
|---|---:|---:|---|
| Order-four Witten–Bell, LWB1 | 86,728 | 1.782075 | Identical |
| bzip2, level 9 | 87,604 | 1.800074 | Identical |
| LZMA in XZ, default preset | 97,344 | 2.000211 | Identical |
| gzip, level 9 | 117,119 | 2.406544 | Identical |
| Original UTF-8 corpus | 389,335 | 8.000000 | Reference |

The complete LWB1 stream saves **30,391 bytes (25.95%)** against gzip and **876 bytes** against bzip2 on this corpus. The corpus consists of the nonempty `sentence2` fields joined with one newline between consecutive hypotheses, as in the archived loader. The input to compression is the extracted text. The original JSONL also contains premises, annotations and metadata.

## What the archive measured

Running the original scorer gives **693,668.418347243 ideal bits**, or **1.781674954338 bits per input byte**. Its CSV rounds the ideal cost up to **86,709 bytes**. The original program writes scores but has no encoder or decoder for this model. The measured stream is **19 bytes larger** than that estimate. Two distinct one-byte inputs already expose the difference between a length and a code. Both ASCII `A` and `B` cost eight ideal bits at the start, yet the decoder must distinguish them. Their complete streams differ by one byte.

```text
A  4c5742310000000000000001010041000000000000
B  4c5742310000000000000001010042000000000000
```

The new encoder follows the historical order-zero through order-four update rules, including the original behavior on short prefixes. It evaluates Witten–Bell cumulative probabilities as exact fractions and allocates them to 2⁴⁸ integer slots, reserving one per byte value. This small change gives a quantized ideal data cost of **693,666.444479584 bits** on the same input. Comparing the probability assigned to the actual next byte at every one of the 389,335 positions against the archived scorer gave a maximum absolute difference of 9.095 × 10⁻¹³. Range asymmetric numeral system coding (rANS) emits the bytes. The 86,728 bytes include four bytes of format identification, eight for the original length, eight for the terminal coding state, and 86,708 refill bytes. The archive’s theoretical two-bit arithmetic-coding bound concerns a different coding and termination rule. The 19-byte difference here measures the complete LWB1 file against the historical score. The file carries zero trained parameters. The specified format and decoder are shared between encoder and recipient. [Encoder and Python decoder](../checks/compression_roundtrip.py)

## What Lean and the byte tests establish

Lean proves that encoding any state into a legal positive-frequency interval and decoding it recovers the prior state, that the remainder identifies the interval, and that the byte refill reverses the corresponding shift. It also proves strict order of the integer boundaries given ordered cumulative counts. The complete implementation was exercised on the corpus and **262 additional binary inputs** including the empty input, every one-byte value, both orders of the full byte alphabet, invalid UTF-8, repeated bytes and seeded random bytes. The Python and Lean decoders each recovered the input exactly. Both rejected a short header, a truncated one-byte file and an empty file with a trailing byte. The whole-file findings are execution results. The universal proofs cover the specified arithmetic operations. [Lean theorems](../Livnium/CompressionStream.lean) · [Replay and fixtures](../checks/verify_compression.py)

The empty input produces a 20-byte file and a single byte produces a 21-byte file. These are counterexamples to a claim that the format shrinks every input. The measured savings above apply to the SNLI corpus.

| SHA-256 | Digest |
|---|---|
| Original development JSONL | `9c03faff70182ef086ebfeed2cffbabb5fcc6a84a8b3314decbbb5b01f07f4bf` |
| Extracted text and Lean-decoded text | `b932bd2036fd9cf324ad44a4655ab16e7b72eaefbd4689e4c5ba3a6bd82a1588` |
| Compressed LWB1 file | `8a4610badeb712dce0dc8327f59db4a13b416be4747cacb7a3172bbc184269cc` |

## Reproduce

From the project directory with Lean 4.36.0 selected, the first two commands decode the saved stream without the research archive. The third additionally reruns the original corpus extraction, score, two independent decoders, byte comparisons and the standard-library baselines.

```sh
lake build decodeLwb
lake exe decodeLwb compression/snli-dev-k4.lwb /tmp/livnium-restored.bin
python3 checks/verify_compression.py "/path/to/ALL LIVNIUM"
```

## PNG round trip

A separate archive utility optimizes PNG images. For a 2×1 red/blue fixture, its lossless setting retained all eight decoded RGBA bytes, `ff 00 00 ff 00 00 ff ff`. The PNG file itself went from 77 to 74 bytes. Its first differing byte was at zero-based offset 36, where `14` became `11` in hexadecimal. With a one-color palette both pixels became blue and the file grew to 95 bytes. The Lean fixture contains the three complete files and the decoded pixel arrays. [PNG fixture and proofs](../Livnium/RemainingProductsPng.lean)

The same utility preserved all **4,194,304 RGBA bytes** of the original 1024×1024 LivGPT logo in lossless mode. The container shrank from **443,773** to **382,393 bytes**, with the first differing byte at offset 34. Default 64-color mode produced **47,462 bytes** and changed **1,008,931 of 1,048,576 pixels**. At pixel (0,0), the RGB components went from (9,9,9) to (2,2,2) while alpha stayed at 255. [Original utility replay](../checks/verify_png.py)

The PNG checks can be rerun with `python3 checks/verify_png.py "/path/to/ALL LIVNIUM"` from the project directory. The captured file checksums use Pillow 12.0.0 and zlib-ng 1.3.1.
