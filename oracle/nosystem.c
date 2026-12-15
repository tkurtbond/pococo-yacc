/* nosystem.c: the fuzz oracle's system(), which runs nothing */
int system(const char *s) { (void)s; return 0; }
