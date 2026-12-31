#include <brotli/decode.h>
#include <brotli/encode.h>
#include <string.h>

int main(void) {
    const unsigned char input[] = "column data column data";
    unsigned char packed[128], output[sizeof(input)];
    size_t n = sizeof(packed), len = sizeof(output);
    if (!BrotliEncoderCompress(5, BROTLI_DEFAULT_WINDOW, BROTLI_MODE_GENERIC,
                               sizeof(input), input, &n, packed))
        return 1;
    if (BrotliDecoderDecompress(n, packed, &len, output) != BROTLI_DECODER_RESULT_SUCCESS)
        return 2;
    return len != sizeof(input) || memcmp(output, input, len);
}
