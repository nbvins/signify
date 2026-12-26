/*	$OpenBSD: explicit_bzero.c,v 1.2 2014/06/10 04:17:37 deraadt Exp $ */
/*
 * Public domain.
 * Written by Matthew Dempsky.
 */

#include <string.h>

__attribute__((weak)) void
__explicit_bzero_hook(void *buf, size_t len)
{
	(void)buf;
	(void)len;
}

void
explicit_bzero(void *buf, size_t len)
{
#ifdef __NetBSD__
	(void)explicit_memset(buf, 0, len);
#else
	memset(buf, 0, len);
#endif
	__explicit_bzero_hook(buf, len);
}
