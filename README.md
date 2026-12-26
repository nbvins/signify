# Signify

Portable version of OpenBSD's
[`signify(1)`](https://www.openbsd.org/papers/bsdcan-signify.html).

This repository contains a standalone port of `signify`, based on [Leah
Neukirchen's outils](https://github.com/leahneukirchen/outils), with all
other utilities removed.

The source is kept in sync with OpenBSD CVS (31 October 2026).

## Platforms

Tested on:

- Linux
- NetBSD
- FreeBSD
- macOS
- illumos

## Building

The build supports both BSD make and GNU make.
Besides a C compiler, no external dependencies are required.

    $ make

## Installation

The default installation prefix is `/usr/local`.

    $ make install

To install under a different prefix:

    $ make install PREFIX=/opt

The default directory to store trusted public keys can be changed 
by passing `SYSCONFDIR=/path/to/dir`. 

## Release verification

Release tarballs are signed using signify.

The project public key is available as
[signify.pub](https://raw.githubusercontent.com/nbvins/signify/refs/heads/main/signify.pub).

Verify a release with:

    $ signify -V -p signify.pub \
        -m signify-YYYYMMDD.tar.xz \
        -x signify-YYYYMMDD.tar.xz.sig

## Packages

This port is available on pkgsrc as
[`security/signify`](https://pkgsrc.se/security/signify).

## License

The source code retains the original copyright notices and licensing
terms. See the individual source files for details.
