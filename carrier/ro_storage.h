#ifndef ROGUE_RO_STORAGE_H
#define ROGUE_RO_STORAGE_H
#include <stdint.h>
#include <stddef.h>
/* One root-only, read-only stream. No persistent or write operation. */
enum { RS_OK, RS_EOF, RS_IO, RS_INVALID, RS_NO_MEDIA, RS_NOT_FOUND, RS_BAD_FS };
enum { RS_RESET, RS_LIST, RS_OPEN, RS_READ, RS_CLOSE };
typedef struct {
 int (*list)(void*,uint8_t*,size_t,size_t*);
 int (*open)(void*,const char*);
 int (*read)(void*,uint8_t*,size_t,size_t*);
 void (*close)(void*);
} rs_ops;
typedef struct {
 const rs_ops* ops; void* ctx; uint8_t status,data,mode,name_len,bad;
 char name[13]; uint8_t buf[640]; size_t at,len;
} rs_service;
void rs_init(rs_service*,const rs_ops*,void*);
void rs_arg(rs_service*,uint8_t);
void rs_cmd(rs_service*,uint8_t);
int rs_valid_name(const char*);
#endif
