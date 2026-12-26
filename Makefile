
SHELL=		/bin/sh

CC?=		cc
OS!=		uname -s

CPPFLAGS+=	-I. -I./compat/incs
CFLAGS?=	-O2
CFLAGS+=	-Wall -Wextra
LDFLAGS?=
LIBS?=
LIBS+=		-lm

PLATFORM_CFLAGS!=	case "${OS}" in \
			Linux) printf '%s\n' "-D_GNU_SOURCE" ;; \
			NetBSD) printf '%s\n' "-D_NETBSD_SOURCE" ;; \
			*) : ;; \
			esac

PLATFORM_LIBS!=	case "${OS}" in \
			SunOS) printf '%s\n' "-lresolv -lrt" ;; \
			*) : ;; \
			esac

CFLAGS+=	${PLATFORM_CFLAGS}
LIBS+=		${PLATFORM_LIBS}

PREFIX?=	/usr/local
BINDIR?=	${PREFIX}/bin
MANDIR?=	${PREFIX}/man
SYSCONFDIR?=	${PREFIX}/etc

INSTALL?=	install
INSTALL_PROGRAM?=	${INSTALL} -m 755
INSTALL_MAN?=	${INSTALL} -m 644

PROG=		signify
MAN=		${PROG}.1

SRCS=		signify.c crypto_api.c fe25519.c mod_ed25519.c \
		mod_ge25519.c sc25519.c zsig.c \
		compat/pledge.c compat/ohash.c \
		compat/readpassphrase.c compat/sha2.c \
		compat/sha256hl.c compat/sha512_256hl.c \
		compat/sha512hl.c compat/timingsafe_bcmp.c \
		compat/bcrypt_pbkdf.c compat/blowfish.c

COMPAT_SRCS!=	case "${OS}" in \
		NetBSD|Darwin) \
			printf '%s\n' \
			    compat/explicit_bzero.c \
			    compat/freezero.c ;; \
		Linux) \
			printf '%s\n' \
			    compat/arc4random.c \
			    compat/base64.c \
			    compat/explicit_bzero.c \
			    compat/freezero.c \
			    compat/getentropy_linux.c \
			    compat/strlcpy.c ;; \
		FreeBSD) \
			printf '%s\n' \
			    compat/freezero.c ;; \
		*) \
			: ;; \
		esac

SRCS+=		${COMPAT_SRCS}

OBJS!=		for src in ${SRCS}; do \
			printf '%s\n' "$${src%.c}.o"; \
		done

.SUFFIXES:	.c .o

all: ${PROG}

${PROG}: ${OBJS}
	${CC} -o ${PROG} ${OBJS} ${LDFLAGS} ${LIBS}

signify.o: signify.c
	mkdir -p .build
	sed 's|/etc/signify|${SYSCONFDIR}|g' signify.c \
		> .build/signify.c
	${CC} ${CPPFLAGS} ${CFLAGS} -c .build/signify.c -o $@

.c.o:
	${CC} ${CPPFLAGS} ${CFLAGS} -c $< -o $@

install: install-bin install-man

install-bin: all
	mkdir -p ${DESTDIR}${BINDIR}
	${INSTALL_PROGRAM} ${PROG} ${DESTDIR}${BINDIR}/${PROG}

install-man: ${MAN}
	mkdir -p ${DESTDIR}${MANDIR}/man1
	tmp=${MAN}.tmp.$$$$; \
		trap 'rm -f "$$tmp"' 0; \
		trap 'exit 1' 1 2 3 15; \
		sed -e 's|/etc/signify|${SYSCONFDIR}/signify|g' \
		    -e 's|@PREFIX@|${PREFIX}|g' ${MAN} > "$$tmp" && \
		${INSTALL_MAN} "$$tmp" \
			${DESTDIR}${MANDIR}/man1/${MAN}

uninstall:
	rm -f ${DESTDIR}${BINDIR}/${PROG}
	rm -f ${DESTDIR}${MANDIR}/man1/${MAN}

clean:
	rm -f ${PROG} ${OBJS}
	rm -rf .build

.PHONY: all install install-bin install-man uninstall clean
