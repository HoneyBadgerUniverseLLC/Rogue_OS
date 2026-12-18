/* Original glue to pinned PICO-56 FatFS API. Read-only FatFS opens. */
#include "ro_storage.h"
#include "sdcard.h"
#include <string.h>
static FIL rogue_file;
/* No socket detect GPIO: start each operation with fresh SPI initialization. */
static int ro_status(FRESULT r){
 switch(r){
 case FR_OK:return RS_OK;
 case FR_NOT_READY:return RS_NO_MEDIA;
 case FR_NO_FILE:case FR_NO_PATH:return RS_NOT_FOUND;
 case FR_INVALID_NAME:return RS_INVALID;
 case FR_NO_FILESYSTEM:return RS_BAD_FS;
 default:return RS_IO;
 }
}
static int ro_mount(void){
 sd_card_t *sd=sd_get_by_num(0);
 if(!sd||!sd_init_driver())return RS_NO_MEDIA;
 sd_lock(sd);sd->state.m_Status|=STA_NOINIT;sd_unlock(sd);
 FRESULT r=f_mount(&sd->state.fatfs,"",1);
 if(r!=FR_OK)f_mount(NULL,"",0);
 return ro_status(r);
}
static void ro_unmount(void){f_mount(NULL,"",0);}
static int ro_list(void*c,uint8_t*out,size_t cap,size_t*n){(void)c;*n=0;int st=ro_mount();if(st)return st;DIR dir;FILINFO f;if(f_opendir(&dir,"/")!=FR_OK){ro_unmount();return RS_IO;}unsigned scanned=0;for(;scanned<64;scanned++){if(f_readdir(&dir,&f)!=FR_OK){st=RS_IO;break;}if(!f.fname[0])break;if(f.fattrib&AM_DIR)continue;char name[13];size_t z=strlen(f.fname);if(z>12)continue;for(size_t i=0;i<=z;i++){char ch=f.fname[i];name[i]=(ch>='a'&&ch<='z')?ch-32:ch;}if(!rs_valid_name(name))continue;if(*n+z+1>cap){st=RS_IO;break;}memcpy(out+*n,name,z);*n+=z;out[(*n)++]=10;}if(scanned==64)st=RS_IO;f_closedir(&dir);ro_unmount();return st;}
static int ro_open(void*c,const char*name){(void)c;int st=ro_mount();if(st)return st;FRESULT r=f_open(&rogue_file,name,FA_READ|FA_OPEN_EXISTING);if(r!=FR_OK)ro_unmount();return ro_status(r);}
static int ro_read(void*c,uint8_t*out,size_t cap,size_t*n){(void)c;UINT count=0;FRESULT r=f_read(&rogue_file,out,(UINT)cap,&count);*n=count;return ro_status(r);}
static void ro_close(void*c){(void)c;f_close(&rogue_file);ro_unmount();}
static const rs_ops rogue_ops={ro_list,ro_open,ro_read,ro_close};
static rs_service rogue_storage;
