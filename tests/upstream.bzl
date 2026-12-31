def register_tests():
    native.http_archive(
        name = "data",
        urls = ["https://github.com/google/brotli/releases/download/v1.2.1/testdata.txz"],
        sha256 = "00a4375c03b7cf6bdb71ecb9ad6bec847f23affd52f27e75270efaf720219589",
        type = "tar.xz",
        strip_prefix = "tests/testdata",
    )

    for group in ["roundtrip", "compatibility"]:
        native.sh_test(
            name = group,
            test = "run.sh",
            args = [group, "$(location //:brotli)", "$(location //:source)", "$(location :data)"],
        )
