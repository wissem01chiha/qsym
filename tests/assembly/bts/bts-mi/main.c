#include "common.h"
#include <stdint.h>
#include <stdio.h>
#include <unistd.h>

int main(void) {
  uint64_t a[2];
  char b = 0;
  read(0, &a, sizeof(a));

  __asm__("bts $65, %0\n" : "+m"(a) :);

  if (a[0] == 0xdeadbeef)
    good();
  else
    bad();
}
