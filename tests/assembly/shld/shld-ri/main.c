#include "common.h"
#include <stdint.h>
#include <stdio.h>
#include <unistd.h>

int main(void) {
  uint64_t a, b;
  read(0, &a, sizeof(a));

  if ((a << 8) == 0xdeadbeef00)
    good();
  else
    bad();
}
