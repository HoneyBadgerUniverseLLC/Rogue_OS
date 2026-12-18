/* Original Rogue/OS storage bridge; GPLv3. */
#include "ro_storage.h"
#include <string.h>
int rs_valid_name(const char* n){unsigned base=0,ext=0,dot=0;for(;*n;n++){unsigned c=(unsigned char)*n;if(c=='.'&&!dot&&base){dot=1;continue;}if(!((c>='A'&&c<='Z')||(c>='0'&&c<='9')||c=='_'||c=='-'))return 0;if(dot){if(++ext>3)return 0;}else if(++base>8)return 0;}return base&&(!dot||ext);}
void rs_init(rs_service*s,const rs_ops*o,void*c){memset(s,0,sizeof *s);s->ops=o;s->ctx=c;}
static void close_stream(rs_service*s){if(s->mode==2)s->ops->close(s->ctx);s->mode=0;s->at=s->len=0;}
void rs_arg(rs_service*s,uint8_t c){if(!c||s->name_len>=12){s->bad=1;return;}s->name[s->name_len++]=(char)c;s->name[s->name_len]=0;}
void rs_cmd(rs_service*s,uint8_t cmd){s->data=0;switch(cmd){
 case RS_RESET: close_stream(s);s->name_len=s->bad=0;s->name[0]=0;s->status=RS_OK;return;
 case RS_CLOSE: close_stream(s);s->status=RS_OK;return;
 case RS_LIST: close_stream(s);s->status=s->ops->list(s->ctx,s->buf,sizeof s->buf,&s->len);if(s->status==RS_OK&&s->len<=sizeof s->buf)s->mode=1;else{if(s->status==RS_OK)s->status=RS_IO;s->len=0;}return;
 case RS_OPEN: close_stream(s);if(s->bad||!rs_valid_name(s->name)){s->status=RS_INVALID;return;}s->status=s->ops->open(s->ctx,s->name);if(s->status==RS_OK)s->mode=2;return;
 case RS_READ: if(!s->mode){s->status=RS_INVALID;return;}if(s->at==s->len&&s->mode==2){s->at=s->len=0;s->status=s->ops->read(s->ctx,s->buf,256,&s->len);if(s->status!=RS_OK||s->len>256){if(s->status==RS_OK)s->status=RS_IO;close_stream(s);return;}}if(s->at==s->len){s->status=RS_EOF;return;}s->status=RS_OK;s->data=s->buf[s->at++];return;
 default: s->status=RS_INVALID;return;
 }}
