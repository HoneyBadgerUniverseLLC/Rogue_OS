#include <stdio.h>
#include <stdint.h>
#include <stdbool.h>
#include <string.h>
#include <assert.h>
#include "vrEmu6502.h"
#include "vrEmuTms9918.h"
static uint8_t ram[32768],rom[32768];
static VrEmuTms9918 *v;
static uint8_t rd(uint16_t a,bool dbg){(void)dbg;if(a>=0x8000)return rom[a-0x8000];if(a<0x7f00)return ram[a];if(a==0x7f11)return vrEmuTms9918ReadStatus(v);return 0;}
static void wr(uint16_t a,uint8_t b){if(a<0x7f00)ram[a]=b;else if(a==0x7f10)vrEmuTms9918WriteData(v,b);else if(a==0x7f11)vrEmuTms9918WriteAddr(v,b);}
int main(int argc,char **argv){assert(argc==3);FILE*f=fopen(argv[1],"rb");assert(f&&fread(rom,1,32768,f)==32768);fclose(f);v=vrEmuTms9918New();VrEmu6502*c=vrEmu6502New(CPU_W65C02,rd,wr);vrEmu6502Reset(c);for(int i=0;i<200000;i++)vrEmu6502InstCycle(c);printf("PC=%04x SP=%02x VDP R1=%02x\n",vrEmu6502GetPC(c),vrEmu6502GetStackPointer(c),vrEmuTms9918RegValue(v,1));for(size_t x=0;x<strlen(argv[2]);x++)assert(vrEmuTms9918VramValue(v,x)==(uint8_t)argv[2][x]);assert(vrEmuTms9918VramValue(v,40)=='R');assert(vrEmuTms9918VramValue(v,41)=='>');assert(vrEmuTms9918RegValue(v,1)==0xd0);for(int y=0;y<4;y++){for(int x=0;x<40;x++){uint8_t ch=vrEmuTms9918VramValue(v,y*40+x);putchar(ch>=32&&ch<127?ch:'.');}puts("");}return 0;}
