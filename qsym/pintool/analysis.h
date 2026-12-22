#ifndef QSYM_ANALYZE_H_
#define QSYM_ANALYZE_H_

#include "logging.h"
#include "pin.H"

namespace qsym {

void analyzeTrace(TRACE, VOID *);

void analyzeInstruction(INS);

} // namespace qsym

#endif // QSYM_ANALYZE_H_
