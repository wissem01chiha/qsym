#define _XOPEN_SOURCE 500

#include "common.h"

#include <fcntl.h>
#include <stdio.h>
#include <sys/mman.h>
#include <sys/stat.h>
#include <sys/types.h>
#include <unistd.h>

int main(int argc, char **argv) {
  int fd = open(argv[1], O_RDONLY);
  int a;
  pread(fd, &a, 4, sizeof(a));

  if (a == 0xdeadbeef)
    good();
  else
    bad();
}
