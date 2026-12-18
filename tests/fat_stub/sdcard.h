#ifndef TEST_SDCARD_H
#define TEST_SDCARD_H
#include <stdbool.h>
#include <stddef.h>
#include <stdint.h>
typedef unsigned UINT;
typedef enum {FR_OK,FR_DISK_ERR,FR_INT_ERR,FR_NOT_READY,FR_NO_FILE,FR_NO_PATH,FR_INVALID_NAME,FR_NO_FILESYSTEM} FRESULT;
enum {STA_NOINIT=1,AM_DIR=16,FA_READ=1,FA_OPEN_EXISTING=0};
typedef struct {int x;} FATFS;
typedef struct {int x;} FIL;
typedef struct {int x;} DIR;
typedef struct {char fname[32];unsigned fattrib;} FILINFO;
typedef struct {struct {FATFS fatfs;unsigned m_Status;} state;} sd_card_t;
sd_card_t *sd_get_by_num(size_t n);
bool sd_init_driver(void);
void sd_lock(sd_card_t*);
void sd_unlock(sd_card_t*);
FRESULT f_mount(FATFS*,const char*,int);
FRESULT f_opendir(DIR*,const char*);
FRESULT f_readdir(DIR*,FILINFO*);
FRESULT f_closedir(DIR*);
FRESULT f_open(FIL*,const char*,int);
FRESULT f_read(FIL*,void*,UINT,UINT*);
FRESULT f_close(FIL*);
#endif
