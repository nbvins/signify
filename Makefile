CC 	?= cc
OS      != uname -s

INCS	:= -I$(.CURDIR)	-I$(.CURDIR)/compat/incs

CFLAGS 	?= -O2
CFLAGS	+= $(INCS) -Wall -Wextra
LDFLAGS	?=
LIBS?	?=
LIBS    += -lm

.if $(OS) == "Linux"
CFLAGS  += -D_GNU_SOURCE
.elif $(OS) == "NetBSD"
CFLAGS  += -D_NETBSD_SOURCE
.elif $(OS) == "SunOS"
LIBS    += -lresolv -lrt
.endif

PREFIX 		?= /usr/local
BINDIR 		?= $(PREFIX)/bin
MANDIR 		?= $(PREFIX)/man
SYSCONFDIR	?= $(PREFIX)/etc

INSTALL 	?= install
INSTALL_PROGRAM ?= $(INSTALL) -m 755
INSTALL_MAN	?= $(INSTALL) -m 644

PROG	:= signify
MAN	:= $(PROG).1

.PATH.c: ${.CURDIR}/compat

SRCS	= signify.c crypto_api.c fe25519.c mod_ed25519.c \
          mod_ge25519.c sc25519.c zsig.c \
          pledge.c ohash.c readpassphrase.c sha2.c \
          sha256hl.c sha512_256hl.c sha512hl.c \
          timingsafe_bcmp.c bcrypt_pbkdf.c blowfish.c

.if $(OS) == "NetBSD" || $(OS) == "Darwin"
SRCS	+= explicit_bzero.c freezero.c
.elif ${OS} == "Linux"
SRCS	+= arc4random.c base64.c explicit_bzero.c \
	   freezero.c getentropy_linux.c strlcpy.c
.elif $(OS) == "FreeBSD"
SRCS 	+= freezero.c
.endif

OBJS = $(SRCS:R:S/$/.o/)

all: $(PROG)

$(PROG): $(OBJS)
	$(CC) -o $@ $(OBJS) $(LDFLAGS) $(LIBS)

signify.o: signify.c
	mkdir -p .build
	sed 's|/etc/signify|$(SYSCONFDIR)|g' signify.c \
		> .build/signify.c
	$(CC) $(CFLAGS) -c .build/signify.c -o $@

.c.o:
	$(CC) $(CPPFLAGS) $(CFLAGS) -c $< -o $@

install: install-bin install-man

install-bin: all
	mkdir -p $(DESTDIR)$(BINDIR)
	$(INSTALL_PROGRAM) $(PROG) $(DESTDIR)$(BINDIR)/$(PROG)

install-man: install-bin
	mkdir -p $(DESTDIR)$(MANDIR)/man1
	tmp=$(MAN).tmp.$$$$; \
		trap 'rm -f "$$tmp"' 0; \
		trap 'exit 1' 1 2 3 15; \
		sed -e 's|/etc/signify|$(SYSCONFDIR)/signify|g' \
		    -e 's|@PREFIX@|$(PREFIX)|g' $(MAN) > "$$tmp" && \
		$(INSTALL_MAN) "$$tmp" \
			$(DESTDIR)$(MANDIR)/man1/$(MAN)

uninstall:
	rm -f $(DESTDIR)$(BINDIR)/$(PROG)
	rm -f $(DESTDIR)$(MANDIR)/man1/$(PROG).1

clean:
	rm -f $(PROG) $(OBJS)
	rm -rf .build

.PHONY: all install install-bin install-man
.PHONY: uninstall clean
