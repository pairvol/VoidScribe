# Vendored pandoc

`pandoc-linux-amd64.tar.gz` is the official statically-linked pandoc release
for Linux x86-64, vendored here so `make install` never needs network
access for this dependency — the whole point of the `pairvol` suite's
"zero reliance on the internet to install" goal.

- **Source**: https://github.com/jgm/pandoc/releases/tag/3.10.1
- **Asset**: `pandoc-3.10.1-linux-amd64.tar.gz`
- **SHA-256**: `72948bf5784f560d5ad1876709daca27e0667f262da727bb33f77b58e52df2f5`
- **Verified**: statically linked (`ldd` reports "not a dynamic
  executable"), zero runtime dependencies beyond the kernel itself.
- **License**: GPL-2.0-or-later — see `COPYING.md` in this directory
  (pandoc's own license file, fetched from the same tagged release).

`Makefile`'s `install` target extracts `bin/pandoc` from this tarball into
the app's data directory at install time. To update the vendored version,
replace this tarball (and `COPYING.md`) with a newer release and update the
version/checksum above.
