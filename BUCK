http_archive(
    name = "source",
    urls = ["https://codeload.github.com/google/brotli/tar.gz/refs/tags/v1.2.1"],
    sha256 = "98d35d11a78dc453aebb7d10c3748f3f73ff78c8267c0dc697b8631f67bf7e8f",
    strip_prefix = "brotli-1.2.1",
    type = "tar.gz",
    sub_targets = {
        "include": ["c/include"],
        "cli": ["c/tools/brotli.c"],
        "common": [
            "c/common/constants.c",
            "c/common/context.c",
            "c/common/dictionary.c",
            "c/common/platform.c",
            "c/common/shared_dictionary.c",
            "c/common/transform.c",
        ],
        "dec": [
            "c/dec/bit_reader.c",
            "c/dec/decode.c",
            "c/dec/huffman.c",
            "c/dec/prefix.c",
            "c/dec/state.c",
            "c/dec/static_init.c",
        ],
        "enc": [
            "c/enc/backward_references.c",
            "c/enc/backward_references_hq.c",
            "c/enc/bit_cost.c",
            "c/enc/block_splitter.c",
            "c/enc/brotli_bit_stream.c",
            "c/enc/cluster.c",
            "c/enc/command.c",
            "c/enc/compound_dictionary.c",
            "c/enc/compress_fragment.c",
            "c/enc/compress_fragment_two_pass.c",
            "c/enc/dictionary_hash.c",
            "c/enc/encode.c",
            "c/enc/encoder_dict.c",
            "c/enc/entropy_encode.c",
            "c/enc/fast_log.c",
            "c/enc/histogram.c",
            "c/enc/literal_cost.c",
            "c/enc/memory.c",
            "c/enc/metablock.c",
            "c/enc/static_dict.c",
            "c/enc/static_dict_lut.c",
            "c/enc/static_init.c",
            "c/enc/utf8_util.c",
        ],
    },
    visibility = ["//tests:"],
)

prebuilt_cxx_library(
    name = "headers",
    header_only = True,
    header_dirs = [":source[include]"],
)

cxx_library(
    name = "brotlicommon",
    srcs = [":source[common]"],
    exported_deps = [":headers"],
    linker_flags = ["-Wl,--as-needed"],
    soname = "libbrotlicommon.so.1",
    visibility = ["PUBLIC"],
)

# The dynamic loader searches each codec's RUNPATH for its common library.
[
    cxx_library(
        name = "brotli" + codec,
        srcs = [":source[{}]".format(codec)],
        exported_deps = [":brotlicommon"],
        linker_flags = ["-Wl,--as-needed", "-Wl,-rpath,$ORIGIN"],
        exported_linker_flags = ["-lm"] if codec == "enc" else [],
        soname = "libbrotli" + codec + ".so.1",
        visibility = ["PUBLIC"],
    )
    for codec in ["dec", "enc"]
]

cxx_binary(
    name = "brotli",
    srcs = [":source[cli]"],
    deps = [":brotlidec", ":brotlienc"],
    visibility = ["PUBLIC"],
)
