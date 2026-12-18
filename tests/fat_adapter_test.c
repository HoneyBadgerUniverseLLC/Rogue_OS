#include <assert.h>
#include <stdio.h>
#include <string.h>
#include "fat_adapter.h"
static sd_card_t card;
static int present=1,filesystem=1,mounts,unmounts,locks,reads,opened,entries;
static const char *filename="TESS.RAP";
sd_card_t *sd_get_by_num(size_t n){return n?NULL:&card;}
bool sd_init_driver(void){return true;}
void sd_lock(sd_card_t *s){assert(s==&card);locks++;}
void sd_unlock(sd_card_t *s){assert(s==&card);locks--;}
FRESULT f_mount(FATFS *f,const char *path,int opt){(void)path;if(!f){unmounts++;return FR_OK;}assert(!locks&&opt==1&&(card.state.m_Status&STA_NOINIT));mounts++;if(!present)return FR_NOT_READY;card.state.m_Status=0;return filesystem?FR_OK:FR_NO_FILESYSTEM;}
FRESULT f_opendir(DIR *d,const char *p){(void)d;assert(!strcmp(p,"/"));entries=0;return FR_OK;}
FRESULT f_readdir(DIR *d,FILINFO *f){(void)d;memset(f,0,sizeof *f);if(!entries++)strcpy(f->fname,filename);return FR_OK;}
FRESULT f_closedir(DIR *d){(void)d;return FR_OK;}
FRESULT f_open(FIL *f,const char *p,int flags){(void)f;assert(flags==FA_READ);if(strcmp(p,filename))return FR_NO_FILE;opened=1;reads=0;return FR_OK;}
FRESULT f_read(FIL *f,void *b,UINT cap,UINT *n){(void)f;assert(opened&&cap);*n=0;if(!present)return FR_NOT_READY;if(!reads++){*(uint8_t*)b=0x60;*n=1;}return FR_OK;}
FRESULT f_close(FIL *f){(void)f;assert(opened);opened=0;return FR_OK;}
int main(void){
 uint8_t b[640];size_t n;
 rs_init(&rogue_storage,&rogue_ops,NULL);
 assert(ro_list(NULL,b,sizeof b,&n)==RS_OK&&n==9&&!memcmp(b,"TESS.RAP\n",9));
 assert(ro_open(NULL,"TES.RAP")==RS_NOT_FOUND);
 present=0;assert(ro_list(NULL,b,sizeof b,&n)==RS_NO_MEDIA);
 present=1;filename="OTHER.RAP";assert(ro_list(NULL,b,sizeof b,&n)==RS_OK&&n==10&&!memcmp(b,"OTHER.RAP\n",10));
 assert(ro_open(NULL,"TESS.RAP")==RS_NOT_FOUND);
 assert(ro_open(NULL,"OTHER.RAP")==RS_OK);assert(ro_read(NULL,b,sizeof b,&n)==RS_OK&&n==1);
 present=0;assert(ro_read(NULL,b,sizeof b,&n)==RS_NO_MEDIA);ro_close(NULL);
 present=1;filesystem=0;assert(ro_list(NULL,b,sizeof b,&n)==RS_BAD_FS);
 filesystem=1;assert(ro_open(NULL,"OTHER.RAP")==RS_OK);ro_close(NULL);
 assert(mounts==8&&unmounts==8&&!locks);
 puts("FAT adapter reinit and error mapping passed");
}
