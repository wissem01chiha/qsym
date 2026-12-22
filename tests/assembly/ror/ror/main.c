#include "common.h"
#include <stdint.h>
#include <stdio.h>
#include <unistd.h>

int main(void) {
  int a, b;
  read(0, &a, sizeof(a));

  __asm__("ror $0x8, %0\n" : "+r"(a)::);

  if (a == 0xdeadbeef)
    good();
  else
    bad();
}
