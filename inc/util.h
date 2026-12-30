#ifndef BREXX_UTIL_H
#define BREXX_UTIL_H
#include "rxmvsext.h"

typedef enum quotation { UNQUOTED, PARTIALLY_QUOTED, FULL_QUOTED } QuotationType;

/* a data set name with member: 44 + "(" + 8 + ")" (also in dsio.h) */
#ifndef DSN_NAME_MAX
#define DSN_NAME_MAX 54
#endif

#define DSN_LEN_MAX    44 /* a data set name */
#define MEMBER_LEN_MAX  8

QuotationType CheckQuotation(const char *sDSName);
int getDatasetName(RX_ENVIRONMENT_CTX_PTR pEnvironmentCtx,  const char *datasetNameIn, char datasetNameOut[DSN_NAME_MAX + 1]);
int splitDSN(PLstr dsn, PLstr member, PLstr fromDSN);
long getFileSize(FILE *pFile);
int IsReturnCode(char * input);
void DumpHex(const unsigned char* data, size_t size);
void PrintErrno();
/* wait ms milliseconds (in steps of 10); nothing for ms <= 0 */
void sleepMs(long ms);

#endif //BREXX_UTIL_H
