#include "ro_storage.h"
#include <assert.h>
#include <stdio.h>
#include <string.h>
typedef struct {int fail,opens,closes;size_t pos;} fake;
int list(void*c,uint8_t*b,size_t cap,size_t*n){fake*f=c;if(f->fail)return RS_NO_MEDIA;assert(cap>=10);memcpy(b,"TESS.RAP\n",9);*n=9;return RS_OK;}
int open_file(void*c,const char*n){fake*f=c;f->opens++;f->pos=0;return strcmp(n,"TESS.RAP")?RS_NOT_FOUND:RS_OK;}
int read_file(void*c,uint8_t*b,size_t cap,size_t*n){fake*f=c;if(f->fail)return RS_IO;*n=0;while(f->pos<600&&*n<cap)b[(*n)++]=(uint8_t)f->pos++;return RS_OK;}
void close_file(void*c){((fake*)c)->closes++;}
int main(void){rs_ops ops={list,open_file,read_file,close_file};fake f={0};rs_service s;rs_init(&s,&ops,&f);assert(rs_valid_name("TESS.RAP"));assert(!rs_valid_name("../X"));assert(!rs_valid_name("A/B"));assert(!rs_valid_name("123456789.RAP"));assert(!rs_valid_name("A."));rs_cmd(&s,RS_LIST);assert(s.status==RS_OK);for(int i=0;i<9;i++){rs_cmd(&s,RS_READ);assert(s.status==RS_OK&&s.data=="TESS.RAP\n"[i]);}rs_cmd(&s,RS_READ);assert(s.status==RS_EOF);rs_cmd(&s,RS_RESET);for(const char*p="TESS.RAP";*p;p++)rs_arg(&s,*p);rs_cmd(&s,RS_OPEN);assert(s.status==RS_OK);for(int i=0;i<600;i++){rs_cmd(&s,RS_READ);assert(s.status==RS_OK&&s.data==(uint8_t)i);}rs_cmd(&s,RS_READ);assert(s.status==RS_EOF);rs_cmd(&s,RS_CLOSE);assert(f.closes==1);rs_cmd(&s,RS_RESET);for(int i=0;i<13;i++)rs_arg(&s,'A');rs_cmd(&s,RS_OPEN);assert(s.status==RS_INVALID&&f.opens==1);f.fail=1;rs_cmd(&s,RS_LIST);assert(s.status==RS_NO_MEDIA);rs_cmd(&s,RS_RESET);for(const char*p="TESS.RAP";*p;p++)rs_arg(&s,*p);rs_cmd(&s,RS_OPEN);rs_cmd(&s,RS_READ);assert(s.status==RS_IO&&f.closes==2);f.fail=0;rs_cmd(&s,RS_RESET);for(const char*p="TES.RAP";*p;p++)rs_arg(&s,*p);rs_cmd(&s,RS_OPEN);assert(s.status==RS_NOT_FOUND);rs_cmd(&s,RS_LIST);assert(s.status==RS_OK);puts("Storage protocol checks passed");}
